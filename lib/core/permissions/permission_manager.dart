import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'app_permission.dart';

enum PermissionResult { granted, denied, permanentlyDenied }

class PermissionManager {
  /// Requests the permission and returns the outcome.
  /// Use [showSettingsDialog] when [permanentlyDenied] is returned.
  Future<PermissionResult> request(AppPermission permission) async {
    final status = await _resolve(permission).request();
    return _toResult(status);
  }

  /// Checks current status without prompting the user.
  Future<PermissionResult> check(AppPermission permission) async {
    final status = await _resolve(permission).status;
    return _toResult(status);
  }

  PermissionResult _toResult(PermissionStatus status) {
    if (status.isGranted || status.isLimited) return PermissionResult.granted;
    if (status.isPermanentlyDenied)           return PermissionResult.permanentlyDenied;
    return PermissionResult.denied;
  }

  Permission _resolve(AppPermission permission) => switch (permission) {
        AppPermission.camera       => Permission.camera,
        AppPermission.contacts     => Permission.contacts,
        AppPermission.photos       => Permission.photos,
        AppPermission.notification => Permission.notification,
      };

  /// Shows a rationale dialog with a "Try Again" option.
  /// Returns `true` if the user wants to retry, `false` if they cancel.
  /// Call this when [request] returns [PermissionResult.denied].
  static Future<bool> showDeniedDialog(
    BuildContext context,
    AppPermission permission,
  ) async {
    if (!context.mounted) return false;

    return await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (_) => AlertDialog(
            title: Text('${permission.label} Permission Needed'),
            content: Text(permission.rationale),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Try Again'),
              ),
            ],
          ),
        ) ??
        false;
  }

  /// Shows a dialog explaining the permission and offering to open Settings.
  /// Call this when [request] returns [PermissionResult.permanentlyDenied].
  static Future<void> showSettingsDialog(
    BuildContext context,
    AppPermission permission,
  ) async {
    if (!context.mounted) return;

    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: Text('${permission.label} Permission Required'),
        content: Text('${permission.rationale}\n\nPlease enable it in Settings.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );

    if (confirmed == true) await openAppSettings();
  }
}