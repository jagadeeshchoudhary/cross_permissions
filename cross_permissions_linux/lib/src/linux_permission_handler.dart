import 'dart:io';

import 'package:cross_permissions_platform_interface/cross_permissions_platform_interface.dart';
import 'package:dbus/dbus.dart';

import 'dbus_helper.dart';

/// Handles permission checking and requesting on Linux.
///
/// Linux desktop applications generally run without a permission system —
/// they have unrestricted access to most resources (camera, microphone,
/// files, etc.) through direct device access.
///
/// The exception is sandboxed environments:
/// - **Flatpak**: Uses XDG Desktop Portals via D-Bus to mediate access.
///   Detected via the `FLATPAK_ID` environment variable.
/// - **Snap**: Uses AppArmor and optional portal integration.
///   Detected via the `SNAP` environment variable.
///
/// For non-sandboxed apps, most permissions return [PermissionStatus.granted].
/// For sandboxed apps, we query the appropriate XDG portal.
class LinuxPermissionHandler {
  /// D-Bus helper for portal communication.
  final DBusHelper _dbusHelper = DBusHelper();

  /// Whether the app is running inside a Flatpak sandbox.
  bool get isFlatpak => Platform.environment.containsKey('FLATPAK_ID');

  /// Whether the app is running inside a Snap sandbox.
  bool get isSnap => Platform.environment.containsKey('SNAP');

  /// Whether the app is running in any sandboxed environment.
  bool get isSandboxed => isFlatpak || isSnap;

  /// The Flatpak app ID, if running in Flatpak.
  String? get flatpakId => Platform.environment['FLATPAK_ID'];

  /// Checks the current status of [permission].
  Future<PermissionStatus> checkPermission(Permission permission) async {
    if (!isSandboxed) {
      // Non-sandboxed Linux apps have unrestricted access to most resources.
      return _nonSandboxedStatus(permission);
    }

    // In a sandbox, check via XDG portals.
    return _checkPortalPermission(permission);
  }

  /// Requests [permission] from the user.
  Future<PermissionStatus> requestPermission(Permission permission) async {
    if (!isSandboxed) {
      return _nonSandboxedStatus(permission);
    }

    return _requestPortalPermission(permission);
  }

  /// Requests multiple [permissions] at once.
  Future<Map<Permission, PermissionStatus>> requestPermissions(
    List<Permission> permissions,
  ) async {
    // Linux portals don't support batch requests, so we request one at a time.
    final results = <Permission, PermissionStatus>{};
    for (final permission in permissions) {
      results[permission] = await requestPermission(permission);
    }
    return results;
  }

  /// Whether a rationale should be shown before requesting [permission].
  ///
  /// Linux does not have a concept of "should show rationale" — the portal
  /// will always show its own dialog if needed.
  Future<bool> shouldShowRationale(Permission permission) async => false;

  /// Gets the current location accuracy level.
  ///
  /// Linux does not distinguish between precise and reduced location.
  /// If location access is available, it is always precise.
  Future<LocationAccuracy> getLocationAccuracy() async =>
      LocationAccuracy.precise;

  /// Requests temporary precise location access.
  ///
  /// This is an iOS-specific concept. On Linux, we simply return the
  /// current location permission status.
  Future<PermissionStatus> requestTemporaryPreciseLocation({
    required String purposeKey,
  }) async {
    return checkPermission(Permission.location);
  }

  /// Cleans up D-Bus resources.
  Future<void> dispose() async {
    await _dbusHelper.close();
  }

  // ── Private Methods ─────────────────────────────────────────────────────

  /// Returns the permission status for non-sandboxed Linux apps.
  ///
  /// Most permissions are implicitly granted on traditional Linux desktops.
  /// Permissions that are iOS/Android-specific return [PermissionStatus.granted]
  /// to avoid blocking app functionality.
  PermissionStatus _nonSandboxedStatus(Permission permission) {
    switch (permission) {
      case Permission.camera:
      case Permission.microphone:
      case Permission.photos:
      case Permission.photosAddOnly:
      case Permission.location:
      case Permission.locationAlways:
      case Permission.locationWhenInUse:
      case Permission.notification:
      case Permission.contacts:
      case Permission.contactsReadOnly:
      case Permission.contactsWriteOnly:
      case Permission.calendar:
      case Permission.calendarReadOnly:
      case Permission.calendarWriteOnly:
      case Permission.storage:
      case Permission.storageReadOnly:
      case Permission.storageWriteOnly:
      case Permission.bluetooth:
      case Permission.sensors:
      case Permission.mediaLibrary:
        // On non-sandboxed Linux, all these are accessible directly.
        return PermissionStatus.granted;

      case Permission.speech:
        // Speech recognition depends on an installed service; we return
        // granted since there's no system-level permission gate.
        return PermissionStatus.granted;

      case Permission.reminders:
        // Reminders are an iOS/macOS concept. Return granted so the app
        // doesn't block on a non-applicable permission.
        return PermissionStatus.granted;

      case Permission.phone:
      case Permission.sms:
        // Phone/SMS are Android-specific. Not applicable on desktop Linux.
        return PermissionStatus.granted;

      case Permission.appTrackingTransparency:
      case Permission.criticalAlerts:
        // iOS-specific. Not applicable on Linux.
        return PermissionStatus.granted;

      case Permission.accessibilityFeatures:
        // Accessibility on Linux is always available via AT-SPI.
        return PermissionStatus.granted;
    }
  }

  /// Checks a permission's status via XDG Desktop Portal.
  Future<PermissionStatus> _checkPortalPermission(
    Permission permission,
  ) async {
    switch (permission) {
      case Permission.camera:
        return _checkCameraPortal();
      case Permission.location:
      case Permission.locationAlways:
      case Permission.locationWhenInUse:
        return _checkLocationPortal();
      case Permission.notification:
        // Notifications are always available through the portal.
        return PermissionStatus.granted;

      // These permissions don't have portal equivalents. In a sandbox, access
      // may be restricted, but there's no portal to query — treat as granted
      // since Flatpak manifests declare these at install time.
      case Permission.microphone:
      case Permission.photos:
      case Permission.photosAddOnly:
      case Permission.contacts:
      case Permission.contactsReadOnly:
      case Permission.contactsWriteOnly:
      case Permission.calendar:
      case Permission.calendarReadOnly:
      case Permission.calendarWriteOnly:
      case Permission.storage:
      case Permission.storageReadOnly:
      case Permission.storageWriteOnly:
      case Permission.bluetooth:
      case Permission.sensors:
      case Permission.mediaLibrary:
      case Permission.speech:
      case Permission.reminders:
      case Permission.phone:
      case Permission.sms:
      case Permission.appTrackingTransparency:
      case Permission.criticalAlerts:
      case Permission.accessibilityFeatures:
        return PermissionStatus.granted;
    }
  }

  /// Requests a permission via XDG Desktop Portal.
  Future<PermissionStatus> _requestPortalPermission(
    Permission permission,
  ) async {
    switch (permission) {
      case Permission.camera:
        return _requestCameraPortal();
      case Permission.location:
      case Permission.locationAlways:
      case Permission.locationWhenInUse:
        return _requestLocationPortal();
      case Permission.notification:
        return PermissionStatus.granted;

      default:
        // No portal for this permission — treat as granted.
        return PermissionStatus.granted;
    }
  }

  /// Checks camera access via the Camera portal.
  ///
  /// The Camera portal (org.freedesktop.portal.Camera) provides:
  /// - `IsCameraPresent` property to check if a camera is available.
  /// - `AccessCamera` method to request access.
  Future<PermissionStatus> _checkCameraPortal() async {
    final available = await _dbusHelper.isPortalAvailable(
      'org.freedesktop.portal.Camera',
    );
    if (!available) {
      // Camera portal not available — can't determine status.
      // Return granted to avoid blocking the app.
      return PermissionStatus.granted;
    }

    try {
      final portal = DBusRemoteObject(
        _dbusHelper.client,
        name: DBusHelper.portalBusName,
        path: DBusObjectPath(DBusHelper.portalObjectPath),
      );
      final isCameraPresent = await portal.getProperty(
        'org.freedesktop.portal.Camera',
        'IsCameraPresent',
        signature: DBusSignature('b'),
      );
      if (!isCameraPresent.asBoolean()) {
        // No camera hardware detected.
        return PermissionStatus.restricted;
      }
    } catch (_) {
      // Could not check camera presence — assume available.
    }

    // The portal doesn't provide a "check without requesting" API,
    // so we can only confirm the portal is available.
    return PermissionStatus.notDetermined;
  }

  /// Requests camera access via the Camera portal.
  Future<PermissionStatus> _requestCameraPortal() async {
    final response = await _dbusHelper.callPortalMethod(
      interface_: 'org.freedesktop.portal.Camera',
      method: 'AccessCamera',
      args: [
        // options: a{sv} — empty dict for default behavior.
        DBusDict(DBusSignature('s'), DBusSignature('v'), {}),
      ],
    );

    if (response.serviceUnavailable) {
      // Portal not available — assume unrestricted access.
      return PermissionStatus.granted;
    }

    return response.isGranted
        ? PermissionStatus.granted
        : PermissionStatus.denied;
  }

  /// Checks location access via the Location portal.
  Future<PermissionStatus> _checkLocationPortal() async {
    final available = await _dbusHelper.isPortalAvailable(
      'org.freedesktop.portal.Location',
    );
    if (!available) {
      return PermissionStatus.granted;
    }
    return PermissionStatus.notDetermined;
  }

  /// Requests location access via the Location portal.
  ///
  /// The Location portal (org.freedesktop.portal.Location) provides:
  /// - `CreateSession` to establish a location session.
  Future<PermissionStatus> _requestLocationPortal() async {
    final response = await _dbusHelper.callPortalMethod(
      interface_: 'org.freedesktop.portal.Location',
      method: 'CreateSession',
      args: [
        // options: a{sv}
        DBusDict(DBusSignature('s'), DBusSignature('v'), {
          DBusString('session_handle_token'):
              DBusVariant(DBusString('cross_perms_${DateTime.now().millisecondsSinceEpoch}')),
        }),
      ],
    );

    if (response.serviceUnavailable) {
      return PermissionStatus.granted;
    }

    return response.isGranted
        ? PermissionStatus.granted
        : PermissionStatus.denied;
  }
}
