// Builds assets/puzzles/catalog.json and assets/mosaics/*.png from art/.
// Run: dart run tool/gen_puzzles.dart
// Never drops a picture silently: any problem is reported and the exit code is 1.
// See docs/system_design/system-design.md section 6.
import 'dart:convert';
import 'dart:io';

import 'package:image/image.dart' as img;
import 'package:nonoki/puzzle/grid_solver.dart';
import 'package:nonoki/puzzle/puzzle.dart';

const pieceSize = 15;
const singleSizes = {5, 10, 15};
const mosaicSizes = {(30, 30), (30, 45), (45, 30), (45, 45)};
const freeSingles = 30;

void main() {
  final errors = generate(
    artDir: Directory('art'),
    tokensFile: File('docs/ui_ux_design/tokens.json'),
    assetsDir: Directory('assets'),
  );
  if (errors.isEmpty) {
    stdout.writeln('catalog.json written.');
    return;
  }
  for (final e in errors) {
    stderr.writeln('ERROR: $e');
  }
  exitCode = 1;
}

/// Returns every problem found. Writes the catalog only when there are none.
List<String> generate({
  required Directory artDir,
  required File tokensFile,
  required Directory assetsDir,
}) {
  final errors = <String>[];
  final manifest =
      jsonDecode(File('${artDir.path}/manifest.json').readAsStringSync())
          as Map<String, dynamic>;
  final singles = (manifest['singles'] as List).cast<Map<String, dynamic>>();
  final mosaics = (manifest['mosaics'] as List).cast<Map<String, dynamic>>();
  final palette = pictureColors(tokensFile);

  // Step 1: listed files exist, no unlisted PNG.
  final expected = {
    for (final s in singles) 'singles/${s['id']}.png',
    for (final m in mosaics) ...{
      'mosaics/${m['id']}.mask.png',
      'mosaics/${m['id']}.color.png',
    },
  };
  final present = {
    for (final sub in ['singles', 'mosaics'])
      if (Directory('${artDir.path}/$sub').existsSync())
        for (final f in Directory('${artDir.path}/$sub').listSync())
          if (f.path.endsWith('.png'))
            '$sub/${f.uri.pathSegments.last}',
  };
  for (final f in expected.difference(present)) {
    errors.add('missing file art/$f');
  }
  for (final f in present.difference(expected)) {
    errors.add('art/$f is not listed in manifest.json');
  }
  final ids = [...singles.map((s) => s['id']), ...mosaics.map((m) => m['id'])];
  if (ids.toSet().length != ids.length) errors.add('duplicate id in manifest');
  if (errors.isNotEmpty) return errors;

  // Steps 2-3: singles.
  final outSingles = <Map<String, dynamic>>[];
  for (final s in singles) {
    final id = s['id'] as String;
    final image = _decode('${artDir.path}/singles/$id.png');
    if (image.width != image.height || !singleSizes.contains(image.width)) {
      errors.add('$id: size ${image.width}x${image.height}, want 5x5, 10x10 or 15x15');
      continue;
    }
    final rows = maskRows(image);
    if (solveGrid(Puzzle.fromRows(id, rows)) != SolveStatus.solved) {
      errors.add('$id: not line-solvable');
      continue;
    }
    outSingles.add({
      'id': id,
      'w': image.width,
      'h': image.height,
      'free': s['free'] == true,
      'title': s['title'],
      'rows': rows,
    });
  }

  // Step 4: mosaics.
  final outMosaics = <Map<String, dynamic>>[];
  for (final m in mosaics) {
    final id = m['id'] as String;
    final mask = _decode('${artDir.path}/mosaics/$id.mask.png');
    final color = _decode('${artDir.path}/mosaics/$id.color.png');
    final problems = <String>[
      if (!mosaicSizes.contains((mask.width, mask.height)))
        'size ${mask.width}x${mask.height}, want 30x30, 30x45, 45x30 or 45x45',
      if (color.width != mask.width || color.height != mask.height)
        'color PNG size differs from mask',
    ];
    if (problems.isEmpty) {
      problems.addAll(colorProblems(color, palette));
      final pieces = cutPieces(id, maskRows(mask));
      problems.addAll(pieceProblems(pieces));
      if (problems.isEmpty) {
        outMosaics.add({
          'id': id,
          'w': mask.width,
          'h': mask.height,
          'free': m['free'] == true,
          'theme': m['theme'],
          'title': m['title'],
          'color': 'assets/mosaics/$id.png',
          'pieces': [
            for (final p in pieces)
              {'id': p.id, 'row': p.row, 'col': p.col, 'rows': p.rows},
          ],
        });
      }
    }
    errors.addAll(problems.map((p) => '$id: $p'));
  }

  // Step 5: free set.
  final freeS = singles.where((s) => s['free'] == true).length;
  if (freeS != freeSingles) {
    errors.add('$freeS free singles, want exactly $freeSingles');
  }
  final freeM = mosaics.where((m) => m['free'] == true).toList();
  final freeVn = freeM.where((m) => m['theme'] == 'vietnam').length;
  if (freeM.length != 2 || freeVn != 1) {
    errors.add('free mosaics must be exactly 2, one with theme vietnam '
        '(found ${freeM.length}, $freeVn vietnam)');
  }
  if (errors.isNotEmpty) return errors;

  // Step 6: write.
  File('${assetsDir.path}/puzzles/catalog.json')
    ..createSync(recursive: true)
    ..writeAsStringSync(const JsonEncoder.withIndent(' ').convert(
        {'version': 1, 'singles': outSingles, 'mosaics': outMosaics}));
  final colorDir = Directory('${assetsDir.path}/mosaics')
    ..createSync(recursive: true);
  for (final f in colorDir.listSync().whereType<File>()) {
    f.deleteSync();
  }
  for (final m in mosaics) {
    File('${artDir.path}/mosaics/${m['id']}.color.png')
        .copySync('${colorDir.path}/${m['id']}.png');
  }
  return errors;
}

img.Image _decode(String path) {
  final image = img.decodePng(File(path).readAsBytesSync());
  if (image == null) throw FormatException('$path is not a PNG');
  return image;
}

/// One string per row, `1` where the pixel is opaque and dark (luminance < 50%).
List<String> maskRows(img.Image image) => [
      for (var y = 0; y < image.height; y++)
        [
          for (var x = 0; x < image.width; x++)
            _isFilled(image.getPixel(x, y)) ? '1' : '0',
        ].join(),
    ];

bool _isFilled(img.Pixel p) =>
    p.aNormalized >= 0.5 && img.getLuminanceNormalized(p) < 0.5;

typedef Piece = ({String id, int row, int col, List<String> rows});

/// Cuts [rows] into 15x15 pieces, row-major, ids `<mosaic>#r<row>c<col>`.
List<Piece> cutPieces(String mosaicId, List<String> rows) => [
      for (var r = 0; r < rows.length ~/ pieceSize; r++)
        for (var c = 0; c < rows.first.length ~/ pieceSize; c++)
          (
            id: '$mosaicId#r${r}c$c',
            row: r,
            col: c,
            rows: [
              for (var y = r * pieceSize; y < (r + 1) * pieceSize; y++)
                rows[y].substring(c * pieceSize, (c + 1) * pieceSize),
            ],
          ),
    ];

/// Blank, fully filled and not line-solvable pieces, with their position (D12).
List<String> pieceProblems(List<Piece> pieces) => [
      for (final p in pieces)
        if (!p.rows.any((r) => r.contains('1')))
          'piece r${p.row}c${p.col} is blank'
        else if (!p.rows.any((r) => r.contains('0')))
          'piece r${p.row}c${p.col} is fully filled'
        else if (solveGrid(Puzzle.fromRows(p.id, p.rows)) != SolveStatus.solved)
          'piece r${p.row}c${p.col} is not line-solvable',
    ];

/// The 16 colors under `picture` in tokens.json, as 0xRRGGBB.
Set<int> pictureColors(File tokens) {
  final json = jsonDecode(tokens.readAsStringSync()) as Map<String, dynamic>;
  final picture = json['picture'] as Map<String, dynamic>;
  return {
    for (final v in picture.values)
      if (v is Map && v[r'$value'] is String)
        int.parse((v[r'$value'] as String).substring(1), radix: 16),
  };
}

List<String> colorProblems(img.Image color, Set<int> palette) {
  for (var y = 0; y < color.height; y++) {
    for (var x = 0; x < color.width; x++) {
      final p = color.getPixel(x, y);
      final rgb = (p.r.toInt() << 16) | (p.g.toInt() << 8) | p.b.toInt();
      if (p.aNormalized < 1 || !palette.contains(rgb)) {
        return ['color PNG pixel ($x, $y) is not a picture-palette color'];
      }
    }
  }
  return const [];
}
