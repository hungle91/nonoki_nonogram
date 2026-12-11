import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../puzzle/puzzle.dart';
import 'analytics.dart';

class PuzzleProgress {
  PuzzleProgress({
    this.cells,
    this.seconds = 0,
    this.hints = 0,
    this.undos = 0,
    this.startedAt,
    this.completedAt,
  });

  factory PuzzleProgress.fromJson(Map<String, dynamic> j) => PuzzleProgress(
        cells: j['cells'] as String?,
        seconds: (j['seconds'] as num?)?.toInt() ?? 0,
        hints: (j['hints'] as num?)?.toInt() ?? 0,
        undos: (j['undos'] as num?)?.toInt() ?? 0,
        startedAt: _date(j['startedAt']),
        completedAt: _date(j['completedAt']),
      );

  /// One char per cell, row-major: `0` unknown, `1` filled, `2` X. Null when no marks.
  String? cells;
  int seconds, hints, undos;
  DateTime? startedAt;

  /// Set once, never cleared ("Play again" resets [cells] only).
  DateTime? completedAt;

  bool get completed => completedAt != null;

  Map<String, dynamic> toJson() => {
        if (cells != null) 'cells': cells,
        'seconds': seconds,
        'hints': hints,
        'undos': undos,
        'startedAt': startedAt?.toUtc().toIso8601String(),
        'completedAt': completedAt?.toUtc().toIso8601String(),
      };

  static DateTime? _date(Object? v) => v is String ? DateTime.tryParse(v) : null;
}

String? encodeCells(List<Cell> cells) =>
    cells.every((c) => c == Cell.unknown) ? null : cells.map((c) => c.index).join();

/// Null when [s] is missing or its length does not match the puzzle.
List<Cell>? decodeCells(String? s, int count) => s == null || s.length != count
    ? null
    : [for (final ch in s.codeUnits) Cell.values[ch - 0x30]];

/// progress.json: load, save, export, import (system-design.md section 7.1).
class ProgressStore extends ChangeNotifier {
  ProgressStore._(this._dir, this._analytics, this._puzzles, this._last);

  static const fileName = 'progress.json';
  static const format = 'nonoki-progress';
  static const version = 1;

  final Directory _dir;
  final Analytics _analytics;
  Map<String, PuzzleProgress> _puzzles;
  String? _last;
  Timer? _timer;
  Future<void> _writing = Future.value();
  bool _notifyPending = false, _disposed = false;

  File get file => File('${_dir.path}/$fileName');

  /// Loads [dir]/progress.json. A file that does not parse is renamed to
  /// `progress.corrupt-<timestamp>.json`, never deleted, and progress starts empty.
  static Future<ProgressStore> open(Directory dir, Analytics analytics) async {
    final f = File('${dir.path}/$fileName');
    if (await f.exists()) {
      try {
        final (puzzles, last) = parse(await f.readAsString());
        return ProgressStore._(dir, analytics, puzzles, last);
      } on FormatException {
        final ts = DateTime.now().millisecondsSinceEpoch;
        await f.rename('${dir.path}/progress.corrupt-$ts.json');
      }
    }
    return ProgressStore._(dir, analytics, {}, null);
  }

  /// Validates a progress file. Throws [FormatException] on any problem.
  static (Map<String, PuzzleProgress>, String?) parse(String text) {
    final json = jsonDecode(text);
    if (json is! Map<String, dynamic> ||
        json['format'] != format ||
        json['version'] != version ||
        json['puzzles'] is! Map<String, dynamic>) {
      throw const FormatException('Not a Nonoki progress file');
    }
    final puzzles = <String, PuzzleProgress>{};
    for (final MapEntry(:key, :value) in (json['puzzles'] as Map<String, dynamic>).entries) {
      if (value is! Map<String, dynamic>) throw FormatException('Bad entry $key');
      final cells = value['cells'];
      if (cells != null && (cells is! String || cells.contains(RegExp('[^012]')))) {
        throw FormatException('Bad cells in $key');
      }
      try {
        puzzles[key] = PuzzleProgress.fromJson(value);
      } on TypeError {
        throw FormatException('Bad entry $key');
      }
    }
    final last = json['last'];
    return (puzzles, last is String ? last : null);
  }

  String? get last => _last;

  PuzzleProgress? operator [](String id) => _puzzles[id];

  Iterable<String> get ids => _puzzles.keys;

  /// Changes one entry (created if missing), notifies, and saves after 0.5 s (D8).
  /// Listeners hear about it in a microtask: the board updates progress while
  /// it is being built and disposed, when rebuilding other widgets is not allowed.
  void update(String id, void Function(PuzzleProgress p) change) {
    change(_puzzles.putIfAbsent(id, PuzzleProgress.new));
    _last = id;
    if (!_notifyPending) {
      _notifyPending = true;
      scheduleMicrotask(() {
        _notifyPending = false;
        if (!_disposed) notifyListeners();
      });
    }
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 500), flush);
  }

  /// Writes now. Goes through a .tmp file so a crash cannot leave a half file.
  /// Writes are chained so two flushes never race on the .tmp file.
  Future<void> flush() {
    _timer?.cancel();
    _timer = null;
    final text = jsonEncode({
      'format': format,
      'version': version,
      'savedAt': DateTime.now().toUtc().toIso8601String(),
      'last': _last,
      'puzzles': _puzzles,
    });
    return _writing = _writing.catchError((_) {}).then((_) async {
      final tmp = File('${file.path}.tmp');
      await tmp.writeAsString(text, flush: true);
      await tmp.rename(file.path);
    });
  }

  /// Flushes and returns the file to hand to the share sheet.
  Future<File> exportFile() async {
    await flush();
    _analytics.progressExport();
    return file;
  }

  /// Replaces all progress with [text]. Throws [FormatException] and changes
  /// nothing when the file is bad. The caller asks for confirmation first.
  Future<void> import(String text) async {
    final (puzzles, last) = parse(text);
    _puzzles = puzzles;
    _last = last;
    notifyListeners();
    await flush();
    _analytics.progressImport();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}
