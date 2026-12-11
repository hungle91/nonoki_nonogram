import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app.dart';
import '../../data/catalog.dart';
import '../../theme.dart';
import '../complete/complete_screen.dart';
import 'board_controller.dart';
import 'board_painter.dart';

/// S3: play board (system-design.md section 10).
class BoardScreen extends StatefulWidget {
  const BoardScreen({super.key, required this.puzzleId, this.isDaily = false});

  final String puzzleId;
  final bool isDaily;

  @override
  State<BoardScreen> createState() => _BoardScreenState();
}

class _BoardScreenState extends State<BoardScreen> {
  late final BoardController _c;
  late final Timer _clock;
  late final AppLifecycleListener _lifecycle;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final scope = AppScope.of(context);
    final settings = scope.settings;
    _c = BoardController(
      puzzle: scope.catalog.puzzle(widget.puzzleId)!,
      progress: scope.progress,
      analytics: scope.analytics,
      mosaicId: scope.catalog.mosaicOf(widget.puzzleId)?.id ?? '',
      isDaily: widget.isDaily,
    )..onCellChanged = () {
        if (settings.haptics) HapticFeedback.selectionClick();
        if (settings.sound) SystemSound.play(SystemSoundType.click);
      };
    // Counts while the board is the top route and the app is resumed; never shown.
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted &&
          ModalRoute.of(context)?.isCurrent == true &&
          WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
        _c.seconds++;
      }
    });
    _lifecycle = AppLifecycleListener(onPause: () {
      _c.persist();
      scope.progress.flush();
    });
  }

  @override
  void dispose() {
    _clock.cancel();
    _lifecycle.dispose();
    _c.persist();
    _c.progress.flush();
    _c.dispose();
    super.dispose();
  }

  void _solved() {
    final first = _c.complete();
    if (AppScope.of(context).settings.haptics) HapticFeedback.mediumImpact();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(
        builder: (_) => CompleteScreen(puzzleId: widget.puzzleId, firstCompletion: first),
      ),
    );
  }

  void _hint() {
    if (_c.hint() == HintResult.mistake) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text(context.l10n.hintMistake),
          duration: const Duration(seconds: 4),
        ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final catalog = AppScope.of(context).catalog;
    final names = catalog.titleOf(widget.puzzleId);
    return Scaffold(
      appBar: AppBar(
        title: Text(names == null ? '' : titleIn(names, context.lang)),
        actions: [
          if (_c.completedBefore)
            TextButton(onPressed: _c.playAgain, child: Text(l10n.playAgain)),
        ],
      ),
      body: SafeArea(
        child: Column(children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(8), // board.margin
              child: LayoutBuilder(
                builder: (context, box) => Center(
                  child: _BoardView(
                    controller: _c,
                    geo: BoardGeometry(_c.puzzle, box.biggest),
                    onSolved: _solved,
                  ),
                ),
              ),
            ),
          ),
          ListenableBuilder(
            listenable: _c,
            builder: (context, _) => _Toolbar(controller: _c, onHint: _hint),
          ),
        ]),
      ),
    );
  }
}

class _Toolbar extends StatelessWidget {
  const _Toolbar({required this.controller, required this.onHint});

  final BoardController controller;
  final VoidCallback onHint;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    Widget toolButton(Tool tool, IconData icon, String label) {
      final selected = controller.tool == tool;
      return IconButton(
        tooltip: label,
        isSelected: selected,
        onPressed: () => controller.setTool(tool),
        style: IconButton.styleFrom(
          minimumSize: const Size(48, 48),
          backgroundColor: selected ? scheme.primaryContainer : null,
          foregroundColor: selected ? scheme.primary : scheme.onSurfaceVariant,
        ),
        icon: Icon(icon, semanticLabel: label),
      );
    }

    return SizedBox(
      height: 64,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Row(mainAxisSize: MainAxisSize.min, children: [
            toolButton(Tool.fill, Icons.square, l10n.toolFill),
            toolButton(Tool.x, Icons.close, l10n.toolX),
          ]),
          IconButton(
            tooltip: l10n.undo,
            onPressed: controller.canUndo ? controller.undo : null,
            icon: Icon(Icons.undo, semanticLabel: l10n.undo),
          ),
          IconButton(
            tooltip: l10n.redo,
            onPressed: controller.canRedo ? controller.redo : null,
            icon: Icon(Icons.redo, semanticLabel: l10n.redo),
          ),
          IconButton(
            tooltip: l10n.hint,
            onPressed: onHint,
            icon: Icon(Icons.lightbulb_outline, semanticLabel: l10n.hint),
          ),
        ],
      ),
    );
  }
}

/// One raw pointer handler: one finger strokes, two fingers zoom and pan
/// (system-design.md 10.2). Not InteractiveViewer: its one-finger pan is the fill gesture.
class _BoardView extends StatefulWidget {
  const _BoardView({required this.controller, required this.geo, required this.onSolved});

  final BoardController controller;
  final BoardGeometry geo;
  final VoidCallback onSolved;

  @override
  State<_BoardView> createState() => _BoardViewState();
}

class _BoardViewState extends State<_BoardView> {
  double _scale = 1;
  Offset _offset = Offset.zero;

  final _pointers = <int, Offset>{};
  int? _strokePointer;
  bool _zooming = false;
  double _scale0 = 1, _dist0 = 1;
  Offset _offset0 = Offset.zero, _focal0 = Offset.zero;

  BoardController get _c => widget.controller;
  BoardGeometry get _g => widget.geo;

  Offset get _gridOrigin => Offset(_g.stripW * _scale, _g.stripH * _scale) + _offset;

  (int, int) _rawCell(Offset p) {
    final q = (p - _gridOrigin) / (_g.cell * _scale);
    return (q.dy.floor(), q.dx.floor());
  }

  int? _cellAt(Offset p) {
    if (p.dx < _g.stripW * _scale || p.dy < _g.stripH * _scale) return null;
    final (r, c) = _rawCell(p);
    final pz = _c.puzzle;
    if (r < 0 || c < 0 || r >= pz.height || c >= pz.width) return null;
    return r * pz.width + c;
  }

  void _down(PointerDownEvent e) {
    _pointers[e.pointer] = e.localPosition;
    if (_pointers.length == 1 && !_zooming) {
      final cell = _cellAt(e.localPosition);
      if (cell != null) {
        _strokePointer = e.pointer;
        _c.beginStroke(cell);
      }
    } else if (_pointers.length >= 2) {
      if (_strokePointer != null) {
        _c.cancelStroke();
        _strokePointer = null;
      }
      _zooming = true;
      _startZoom();
    }
  }

  void _move(PointerMoveEvent e) {
    _pointers[e.pointer] = e.localPosition;
    if (_zooming && _pointers.length >= 2) {
      _updateZoom();
    } else if (e.pointer == _strokePointer) {
      final (r, c) = _rawCell(e.localPosition);
      _c.extendStroke(r, c);
    }
  }

  void _up(PointerEvent e, {required bool cancelled}) {
    _pointers.remove(e.pointer);
    if (e.pointer == _strokePointer) {
      _strokePointer = null;
      if (cancelled) {
        _c.cancelStroke();
      } else if (_c.endStroke()) {
        widget.onSolved();
      }
    }
    if (_pointers.isEmpty) {
      _zooming = false;
    } else if (_zooming && _pointers.length >= 2) {
      _startZoom();
    }
  }

  (Offset, double) _focalAndDistance() {
    final ps = _pointers.values.take(2).toList();
    return ((ps[0] + ps[1]) / 2, (ps[0] - ps[1]).distance);
  }

  void _startZoom() {
    final (focal, dist) = _focalAndDistance();
    _focal0 = focal;
    _dist0 = dist;
    _scale0 = _scale;
    _offset0 = _offset;
  }

  void _updateZoom() {
    final (focal, dist) = _focalAndDistance();
    final scale = (_scale0 * dist / (_dist0 < 1 ? 1 : _dist0)).clamp(1.0, 3.0); // board.zoomMin/Max
    // Keep the grid point under the starting focal point under the fingers.
    final origin0 = Offset(_g.stripW * _scale0, _g.stripH * _scale0) + _offset0;
    final gridPoint = (_focal0 - origin0) / (_g.cell * _scale0);
    final origin = focal - gridPoint * (_g.cell * scale);
    var offset = origin - Offset(_g.stripW * scale, _g.stripH * scale);
    final pz = _c.puzzle;
    final minX = (_g.size.width - _g.stripW * scale) - pz.width * _g.cell * scale;
    final minY = (_g.size.height - _g.stripH * scale) - pz.height * _g.cell * scale;
    offset = Offset(
      offset.dx.clamp(minX < 0 ? minX : 0, 0),
      offset.dy.clamp(minY < 0 ? minY : 0, 0),
    );
    if (scale > 1 && !_c.zoomLogged) {
      _c.zoomLogged = true;
      AppScope.of(context).analytics.zoomUsed(_c.size);
    }
    setState(() {
      _scale = scale;
      _offset = offset;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = BoardColors.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Listener(
      onPointerDown: _down,
      onPointerMove: _move,
      onPointerUp: (e) => _up(e, cancelled: false),
      onPointerCancel: (e) => _up(e, cancelled: true),
      child: ClipRect(
        child: ListenableBuilder(
          listenable: _c,
          builder: (context, _) => TweenAnimationBuilder<double>(
            key: ValueKey(_c.hintGeneration),
            tween: Tween(begin: 0, end: 1),
            duration: motion(context, Motion.base),
            builder: (context, t, _) => CustomPaint(
              size: _g.size,
              painter: BoardPainter(
                puzzle: _c.puzzle,
                cells: _c.cells,
                geo: _g,
                scale: _scale,
                offset: _offset,
                hintLines: _c.hintLines,
                hintOpacity: t,
                colors: colors,
                scheme: scheme,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
