import 'package:cross_permissions_platform_interface/cross_permissions_platform_interface.dart';

/// The main entry point for the cross_permissions plugin.
///
/// All methods delegate to the registered [CrossPermissionsPlatform] instance,
/// which is set automatically by the platform-specific implementation package.
///
/// ```dart
/// final status = await CrossPermissions.check(Permission.camera);
/// ```
class CrossPermissions {
  CrossPermissions._();

  // ── Core Permission Methods ────────────────────────────────────────────

  /// Checks the current status of [permission] without triggering a request.
  static Future<PermissionStatus> check(Permission permission) =>
      CrossPermissionsPlatform.instance.checkPermission(permission);

  /// Requests [permission] from the user.
  ///
  /// Returns the resulting [PermissionStatus] after the user responds.
  static Future<PermissionStatus> request(Permission permission) =>
      CrossPermissionsPlatform.instance.requestPermission(permission);

  /// Requests multiple [permissions] at once.
  ///
  /// On Android, this shows a single system dialog for all permissions.
  /// On other platforms, permissions may be requested sequentially.
  static Future<Map<Permission, PermissionStatus>> requestMultiple(
    List<Permission> permissions,
  ) =>
      CrossPermissionsPlatform.instance.requestPermissions(permissions);

  // ── Settings ───────────────────────────────────────────────────────────

  /// Opens the platform's app settings page.
  ///
  /// Useful when a permission is [PermissionStatus.permanentlyDenied].
  /// Returns `true` if the settings page was successfully opened.
  static Future<bool> openSettings() =>
      CrossPermissionsPlatform.instance.openSettings();

  // ── Status Stream ──────────────────────────────────────────────────────

  /// Returns a stream of [PermissionStatus] changes for [permission].
  ///
  /// Emits new values when the user changes the permission in settings,
  /// or when the app returns to the foreground with a changed status.
  static Stream<PermissionStatus> statusStream(Permission permission) =>
      CrossPermissionsPlatform.instance.permissionStatusStream(permission);

  // ── Rationale Support ──────────────────────────────────────────────────

  /// Whether a rationale should be shown before requesting [permission].
  ///
  /// On Android, returns `true` if the user previously denied the permission
  /// but didn't check "Don't ask again". On other platforms, returns `false`.
  static Future<bool> shouldShowRationale(Permission permission) =>
      CrossPermissionsPlatform.instance.shouldShowRationale(permission);

  // ── Location Accuracy ──────────────────────────────────────────────────

  /// Gets the current location accuracy level.
  ///
  /// Returns [LocationAccuracy.precise] or [LocationAccuracy.reduced].
  static Future<LocationAccuracy> locationAccuracy() =>
      CrossPermissionsPlatform.instance.getLocationAccuracy();

  /// Requests temporary precise location access (iOS 14+ only).
  ///
  /// [purposeKey] must match a key in your app's Info.plist under
  /// `NSLocationTemporaryUsageDescriptionDictionary`.
  static Future<PermissionStatus> requestTemporaryPreciseLocation({
    required String purposeKey,
  }) =>
      CrossPermissionsPlatform.instance.requestTemporaryPreciseLocation(
        purposeKey: purposeKey,
      );
}
