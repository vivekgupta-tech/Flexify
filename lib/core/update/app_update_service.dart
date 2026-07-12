import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:in_app_update/in_app_update.dart';

class AppUpdateService {
  /// Called once on app start.
  ///
  /// Priority 4-5 (critical security / forced upgrade) → immediate update,
  /// which blocks the app until the user installs.
  /// Everything else → flexible update that downloads silently in the background.
  /// [completeIfPending] must be called on the next app resume to install it.
  Future<void> checkAndPrompt() async {
    if (kIsWeb || !Platform.isAndroid) return;
    try {
      final info = await InAppUpdate.checkForUpdate();
      if (info.updateAvailability != UpdateAvailability.updateAvailable) return;

      if (info.immediateUpdateAllowed && (info.updatePriority) >= 4) {
        await InAppUpdate.performImmediateUpdate();
      } else if (info.flexibleUpdateAllowed) {
        await InAppUpdate.startFlexibleUpdate();
      }
    } catch (e) {
      debugPrint('[AppUpdate] checkAndPrompt failed: $e');
    }
  }

  /// Install any flexible update that finished downloading in the background.
  /// Safe to call on every app resume — no-op if nothing is pending.
  Future<void> completeIfPending() async {
    if (kIsWeb || !Platform.isAndroid) return;
    try {
      await InAppUpdate.completeFlexibleUpdate();
    } catch (_) {}
  }
}
