import 'package:flutter_test/flutter_test.dart';
import 'package:nonoki/data/catalog.dart';
import 'package:nonoki/puzzle/puzzle.dart';

void main() {
  Puzzle pz(String id) => Puzzle.fromRows(id, ['1']);
  final catalog = Catalog(
    [
      SingleEntry(pz('free'), true, {'en': 'Free'}),
      for (var i = 0; i < 9; i++) SingleEntry(pz('pro$i'), false, {'en': 'Pro'}),
    ],
    [
      Mosaic(
        id: 'm-free', width: 15, height: 15, free: true, theme: 'vietnam',
        title: {'en': 'M'}, colorAsset: '', pieces: [MosaicPiece(pz('m-free#r0c0'), 0, 0)],
      ),
      Mosaic(
        id: 'm-pro', width: 15, height: 15, free: false, theme: '',
        title: {'en': 'M'}, colorAsset: '', pieces: [MosaicPiece(pz('m-pro#r0c0'), 0, 0)],
      ),
    ],
  );
  final day = DateTime(2026, 12, 11);

  test('dailyId is stable for a date and changes across days', () {
    expect(catalog.dailyId(DateTime(2026, 12, 11, 8)), catalog.dailyId(DateTime(2026, 12, 11, 23)));
    final week = {for (var d = 0; d < 7; d++) catalog.dailyId(day.add(Duration(days: d)))};
    expect(week.length, greaterThan(1));
  });

  test('canOpen: free, pro, daily, unlocked', () {
    bool open(String id, {bool unlocked = false}) =>
        catalog.canOpen(id, unlocked: unlocked, today: day);
    expect(open('free'), isTrue);
    expect(open('m-free'), isTrue);
    expect(open('m-free#r0c0'), isTrue, reason: 'a piece is free when its mosaic is');
    expect(open('m-pro'), isFalse);
    expect(open('m-pro#r0c0'), isFalse);
    expect(open('m-pro#r0c0', unlocked: true), isTrue);

    final daily = catalog.dailyId(day);
    final otherPro = ['pro0', 'pro1'].firstWhere((id) => id != daily);
    expect(open(daily), isTrue, reason: 'daily opens even when Pro');
    expect(open(otherPro), isFalse);
    expect(open(otherPro, unlocked: true), isTrue);
  });
}
