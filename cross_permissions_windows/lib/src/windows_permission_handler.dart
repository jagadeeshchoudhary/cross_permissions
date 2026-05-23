import 'package:cross_permissions_platform_interface/cross_permissions_platform_interface.dart';
import 'package:flutter/foundation.dart';

/// Handles permission checks and requests on Windows.
///
/// Windows desktop (unpackaged Win32 apps) does not gate most permissions the
/// way mobile platforms do. The OS may manage camera, microphone, and location
/// privacy settings at the system level, but applications are generally not
/// required to request permissions programmatically.
///
/// This handler returns [PermissionStatus.granted] for most permissions and
/// logs helpful debug messages so developers understand the behavior.
class WindowsPermissionHandler {
  /// Creates a [WindowsPermissionHandler].
  const WindowsPermissionHandler();

  /// Permissions that Windows manages via system-level privacy settings.
  ///
  /// These can be toggled on/off by the user in Windows Settings → Privacy,
  /// but unpackaged Win32 apps are generally not blocked by these toggles
  /// (they primarily affect UWP/packaged apps). We still acknowledge them
  /// as "OS-managed" for documentation purposes.
  static const _osManaged = <Permission>{
    Permission.camera,
    Permission.microphone,
    Permission.location,
    Permission.locationAlways,
    Permission.locationWhenInUse,
  };

  /// Permissions that are mobile-specific concepts and have no meaningful
  /// equivalent on Windows desktop.
  static const _mobileOnly = <Permission>{
    Permission.phone,
    Permission.sms,
    Permission.appTrackingTransparency,
    Permission.criticalAlerts,
    Permission.reminders,
    Permission.mediaLibrary,
  };

  /// Checks the current status of [permission].
  ///
  /// On Windows, most permissions are implicitly granted. For OS-managed
  /// permissions (camera, microphone, location), we return granted since
  /// unpackaged Win32 apps are not blocked by the Windows privacy toggles.
  Future<PermissionStatus> checkPermission(Permission permission) async {
    if (_osManaged.contains(permission)) {
      debugPrint(
        'cross_permissions_windows: ${permission.name} is managed by Windows '
        'privacy settings (Settings → Privacy & security). Unpackaged Win32 '
        'apps generally have access. Returning granted.',
      );
      return PermissionStatus.granted;
    }

    if (_mobileOnly.contains(permission)) {
      debugPrint(
        'cross_permissions_windows: ${permission.name} is a mobile-only '
        'permission and has no equivalent on Windows desktop. '
        'Returning granted.',
      );
      return PermissionStatus.granted;
    }

    debugPrint(
      'cross_permissions_windows: ${permission.name} is not gated on Windows '
      'desktop. Returning granted.',
    );
    return PermissionStatus.granted;
  }

  /// Requests [permission] from the user.
  ///
  /// On Windows, there is no interactive permission prompt for most
  /// permissions. The OS handles access control at the system level.
  /// This method returns [PermissionStatus.granted] and logs a debug message.
  Future<PermissionStatus> requestPermission(Permission permission) async {
    if (_osManaged.contains(permission)) {
      debugPrint(
        'cross_permissions_windows: ${permission.name} — Windows does not show '
        'an interactive permission prompt. The OS grants or blocks access based '
        'on system-level privacy settings. Returning granted for unpackaged '
        'Win32 apps.',
      );
      return PermissionStatus.granted;
    }

    if (_mobileOnly.contains(permission)) {
      debugPrint(
        'cross_permissions_windows: ${permission.name} is not applicable on '
        'Windows desktop. Returning granted.',
      );
      return PermissionStatus.granted;
    }

    debugPrint(
      'cross_permissions_windows: ${permission.name} does not require an '
      'explicit grant on Windows desktop. Returning granted.',
    );
    return PermissionStatus.granted;
  }

  /// Requests multiple [permissions] at once.
  ///
  /// Returns a map of each [Permission] to [PermissionStatus.granted].
  Future<Map<Permission, PermissionStatus>> requestPermissions(
    List<Permission> permissions,
  ) async {
    final results = <Permission, PermissionStatus>{};
    for (final permission in permissions) {
      results[permission] = await requestPermission(permission);
    }
    return results;
  }

  /// Whether the platform recommends showing a rationale before requesting
  /// [permission].
  ///
  /// Always returns `false` on Windows — there is no concept of a rationale
  /// dialog on desktop platforms.
  Future<bool> shouldShowRationale(Permission permission) async {
    return false;
  }

  /// Gets the current location accuracy level.
  ///
  /// Windows does not distinguish between precise and approximate location
  /// at the permission level. Always returns [LocationAccuracy.precise].
  Future<LocationAccuracy> getLocationAccuracy() async {
    debugPrint(
      'cross_permissions_windows: Location accuracy is always precise on '
      'Windows desktop. There is no reduced/approximate location mode.',
    );
    return LocationAccuracy.precise;
  }

  /// Requests temporary precise location access.
  ///
  /// This is an iOS 14+ concept. On Windows, location is always precise,
  /// so we return [PermissionStatus.granted].
  Future<PermissionStatus> requestTemporaryPreciseLocation({
    required String purposeKey,
  }) async {
    debugPrint(
      'cross_permissions_windows: requestTemporaryPreciseLocation() is an '
      'iOS-only concept. Windows always provides precise location. '
      'Returning granted.',
    );
    return PermissionStatus.granted;
  }
}
