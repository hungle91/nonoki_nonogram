import 'package:material_ui/material_ui.dart';

import '../app.dart';
import 'board/board_screen.dart';
import 'mosaic/mosaic_screen.dart';
import 'paywall/paywall_screen.dart';

/// Opens a puzzle or piece, going through the paywall when it is locked.
Future<void> openPuzzle(BuildContext context, String id, {bool isDaily = false}) async {
  if (!await _unlockIfNeeded(context, id) || !context.mounted) return;
  await Navigator.push(context,
      MaterialPageRoute<void>(builder: (_) => BoardScreen(puzzleId: id, isDaily: isDaily)));
}

Future<void> openMosaic(BuildContext context, String mosaicId) async {
  if (!await _unlockIfNeeded(context, mosaicId) || !context.mounted) return;
  await Navigator.push(
      context, MaterialPageRoute<void>(builder: (_) => MosaicScreen(mosaicId: mosaicId)));
}

/// Purchase flow (system-design.md section 9): locked tap → paywall → back
/// with true once unlocked.
Future<bool> _unlockIfNeeded(BuildContext context, String id) async {
  final scope = AppScope.of(context);
  if (canOpen(context, id)) return true;
  scope.analytics.lockedPuzzleTap(id);
  final unlocked = await Navigator.push<bool>(context,
      MaterialPageRoute(builder: (_) => const PaywallScreen(source: 'locked_puzzle')));
  return unlocked ?? false;
}

bool canOpen(BuildContext context, String id) {
  final scope = AppScope.of(context);
  return scope.catalog.canOpen(id, unlocked: scope.purchase.unlocked, today: DateTime.now());
}
