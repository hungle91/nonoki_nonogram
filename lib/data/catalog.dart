import 'dart:convert';

import 'package:flutter/services.dart';

import '../puzzle/puzzle.dart';

typedef Names = Map<String, String>;

String titleIn(Names title, String languageCode) =>
    title[languageCode] ?? title['en'] ?? '';

class SingleEntry {
  SingleEntry(this.puzzle, this.free, this.title);
  final Puzzle puzzle;
  final bool free;
  final Names title;
}

class MosaicPiece {
  MosaicPiece(this.puzzle, this.row, this.col);
  final Puzzle puzzle;
  final int row, col;
}

class Mosaic {
  Mosaic({
    required this.id,
    required this.width,
    required this.height,
    required this.free,
    required this.theme,
    required this.title,
    required this.colorAsset,
    required this.pieces,
  });
  final String id;
  final int width, height;
  final bool free;
  final String theme;
  final Names title;
  final String colorAsset;
  final List<MosaicPiece> pieces;

  int get pieceRows => height ~/ 15;
  int get pieceCols => width ~/ 15;
}

/// Immutable content: puzzles, mosaics, lock rules, daily pick.
class Catalog {
  Catalog(this.singles, this.mosaics) {
    for (final s in singles) {
      _puzzles[s.puzzle.id] = s.puzzle;
      _free[s.puzzle.id] = s.free;
    }
    for (final m in mosaics) {
      for (final p in m.pieces) {
        _puzzles[p.puzzle.id] = p.puzzle;
        _free[p.puzzle.id] = m.free; // a piece is free when its mosaic is free
        _mosaicOf[p.puzzle.id] = m;
      }
    }
  }

  factory Catalog.fromJson(Map<String, dynamic> json) {
    Names title(Object? t) => (t as Map).cast<String, String>();
    return Catalog(
      [
        for (final s in (json['singles'] as List).cast<Map<String, dynamic>>())
          SingleEntry(
            Puzzle.fromRows(s['id'] as String, (s['rows'] as List).cast()),
            s['free'] == true,
            title(s['title']),
          ),
      ],
      [
        for (final m in (json['mosaics'] as List).cast<Map<String, dynamic>>())
          Mosaic(
            id: m['id'] as String,
            width: m['w'] as int,
            height: m['h'] as int,
            free: m['free'] == true,
            theme: m['theme'] as String? ?? '',
            title: title(m['title']),
            colorAsset: m['color'] as String,
            pieces: [
              for (final p in (m['pieces'] as List).cast<Map<String, dynamic>>())
                MosaicPiece(
                  Puzzle.fromRows(p['id'] as String, (p['rows'] as List).cast()),
                  p['row'] as int,
                  p['col'] as int,
                ),
            ],
          ),
      ],
    );
  }

  static Future<Catalog> load(AssetBundle bundle) async => Catalog.fromJson(
      jsonDecode(await bundle.loadString('assets/puzzles/catalog.json'))
          as Map<String, dynamic>);

  final List<SingleEntry> singles;
  final List<Mosaic> mosaics;
  final _puzzles = <String, Puzzle>{};
  final _free = <String, bool>{};
  final _mosaicOf = <String, Mosaic>{};

  Puzzle? puzzle(String id) => _puzzles[id];

  /// The mosaic a piece belongs to; null for a single puzzle.
  Mosaic? mosaicOf(String pieceId) => _mosaicOf[pieceId];

  Names? titleOf(String puzzleId) {
    final m = _mosaicOf[puzzleId];
    if (m != null) return m.title;
    for (final s in singles) {
      if (s.puzzle.id == puzzleId) return s.title;
    }
    return null;
  }

  bool isFree(String id) => _free[id] ?? false;

  /// The only place that decides locking (system-design.md section 8.1).
  /// [id] may be a puzzle, a piece, or a mosaic.
  bool canOpen(String id, {required bool unlocked, required DateTime today}) {
    if (unlocked) return true;
    final mosaic = mosaics.where((m) => m.id == id).firstOrNull;
    if (mosaic != null) return mosaic.free;
    return isFree(id) || id == dailyId(today);
  }

  /// Local calendar day → a single puzzle, spread across the library (D10).
  String dailyId(DateTime date) {
    final day = DateTime.utc(date.year, date.month, date.day)
        .difference(DateTime.utc(1970))
        .inDays;
    return singles[(day * 2654435761) % singles.length].puzzle.id;
  }
}
