import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nonoki/data/analytics.dart';
import 'package:nonoki/data/progress_store.dart';

void main() {
  late Directory dir;
  final analytics = Analytics(null);
  final opened = <ProgressStore>[];
  setUp(() => dir = Directory.systemTemp.createTempSync('nonoki'));
  tearDown(() async {
    for (final s in opened) {
      await s.flush();
      s.dispose();
    }
    opened.clear();
    dir.deleteSync(recursive: true);
  });
  Future<ProgressStore> open() async {
    final s = await ProgressStore.open(dir, analytics);
    opened.add(s);
    return s;
  }

  test('save then load round trip', () async {
    final a = await open();
    a.update('s1', (p) {
      p.cells = '0120';
      p.seconds = 12;
      p.completedAt = DateTime.utc(2026, 12, 11);
    });
    await a.flush();
    final b = await open();
    expect(b['s1']!.cells, '0120');
    expect(b['s1']!.seconds, 12);
    expect(b['s1']!.completed, isTrue);
    expect(b.last, 's1');
  });

  test('corrupt file is renamed, never deleted, and progress starts empty', () async {
    File('${dir.path}/progress.json').writeAsStringSync('{not json');
    final s = await open();
    expect(s.ids, isEmpty);
    final names = dir.listSync().map((f) => f.uri.pathSegments.last).toList();
    expect(names.any((n) => n.startsWith('progress.corrupt-')), isTrue);
  });

  group('import rejects and keeps current progress', () {
    String file({Object format = 'nonoki-progress', Object version = 1, Object? cells = '012'}) =>
        jsonEncode({
          'format': format,
          'version': version,
          'puzzles': {
            'x': {'cells': cells},
          },
        });

    for (final (name, text) in [
      ('bad format', file(format: 'other')),
      ('unknown version', file(version: 2)),
      ('bad cells', file(cells: '0193')),
      ('not json', 'hello'),
    ]) {
      test(name, () async {
        final s = await open();
        s.update('keep', (p) => p.cells = '1');
        await expectLater(s.import(text), throwsFormatException);
        expect(s['keep']!.cells, '1');
        expect(s['x'], isNull);
      });
    }

    test('a good file replaces everything', () async {
      final s = await open();
      s.update('keep', (p) => p.cells = '1');
      await s.import(file());
      expect(s['keep'], isNull);
      expect(s['x']!.cells, '012');
    });
  });
}
