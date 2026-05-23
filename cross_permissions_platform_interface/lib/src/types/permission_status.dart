/// The status of a permission on the current platform.
enum PermissionStatus {
  /// Permission has not been requested yet.
  ///
  /// The system will show a native prompt when requested.
  notDetermined,

  /// Permission has been granted by the user.
  granted,

  /// Permission has been denied by the user.
  ///
  /// On Android, this means the user denied but can still be re-asked
  /// (i.e., [shouldShowRationale] returns true).
  /// On iOS, this status is not used — denial maps to [permanentlyDenied].
  denied,

  /// Permission has been permanently denied.
  ///
  /// The user must manually enable this permission from the app settings.
  /// Call [CrossPermissions.openSettings] to navigate the user there.
  ///
  /// - **iOS**: Any denial is permanent (system prompt never re-appears).
  /// - **Android**: User denied with "Don't ask again" checked.
  /// - **Web**: Browser shows "denied" (user must change in site settings).
  permanentlyDenied,

  /// Permission is restricted by a system-level policy.
  ///
  /// - **iOS**: Parental Controls / Screen Time / MDM restrictions.
  /// - **Windows**: Group Policy blocks the capability.
  /// The user cannot change this setting themselves.
  restricted,

  /// Limited access was granted.
  ///
  /// - **iOS Photos**: User selected specific photos via the limited picker.
  limited,

  /// Provisional (quiet) permission was granted.
  ///
  /// - **iOS Notifications**: Notifications delivered quietly to the
  ///   notification center without interrupting the user.
  provisional,
}

/// Convenience extensions on [PermissionStatus].
extension PermissionStatusX on PermissionStatus {
  /// Whether the permission is effectively granted (includes [limited]).
  bool get isGranted =>
      this == PermissionStatus.granted || this == PermissionStatus.limited;

  /// Whether the permission has been denied in any form.
  bool get isDenied =>
      this == PermissionStatus.denied ||
      this == PermissionStatus.permanentlyDenied;

  /// Whether the permission is permanently denied (user must open settings).
  bool get isPermanentlyDenied => this == PermissionStatus.permanentlyDenied;

  /// Whether the permission is restricted by the system.
  bool get isRestricted => this == PermissionStatus.restricted;

  /// Whether limited access was granted (e.g., iOS limited photos).
  bool get isLimited => this == PermissionStatus.limited;

  /// Whether provisional/quiet permission was granted.
  bool get isProvisional => this == PermissionStatus.provisional;

  /// Whether the permission has not been determined yet.
  bool get isNotDetermined => this == PermissionStatus.notDetermined;
}
