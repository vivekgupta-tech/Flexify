enum AppPermission {
  camera,
  contacts,
  photos,
  notification,
}

extension AppPermissionX on AppPermission {
  String get label => switch (this) {
        AppPermission.camera       => 'Camera',
        AppPermission.contacts     => 'Contacts',
        AppPermission.photos       => 'Photos',
        AppPermission.notification => 'Notifications',
      };

  String get rationale => switch (this) {
        AppPermission.camera =>
          'Camera access is required to scan QR codes for login.',
        AppPermission.contacts =>
          'Contacts access is required to share contact cards in chat.',
        AppPermission.photos =>
          'Photos access is required to save images to your gallery.',
        AppPermission.notification =>
          'Notification access is required to receive chat alerts.',
      };
}