import 'dart:js_interop';

import 'package:cross_permissions_platform_interface/cross_permissions_platform_interface.dart';
import 'package:web/web.dart' as web;

/// Extension type for constructing a permission descriptor to pass to
/// `navigator.permissions.query()`.
///
/// The `package:web` type `PermissionDescriptor` may not be directly
/// constructable in all SDK versions, so we define our own minimal interop
/// type here.
@JS()
@anonymous
extension type _PermissionDescriptor._(JSObject _) implements JSObject {
  external factory _PermissionDescriptor({String name});
}

/// Handles permission status checking via the browser Permissions API.
class WebPermissionHandler {
  /// Returns the browser permission name for the given [permission], or
  /// `null` if the permission has no browser equivalent.
  static String? browserPermissionName(Permission permission) {
    return switch (permission) {
      Permission.camera => 'camera',
      Permission.microphone => 'microphone',
      Permission.location => 'geolocation',
      Permission.locationWhenInUse => 'geolocation',
      Permission.locationAlways => 'geolocation',
      Permission.notification => 'notifications',
      Permission.sensors => 'accelerometer',
      _ => null,
    };
  }

  /// Queries the current status of [permission] using the browser
  /// Permissions API.
  ///
  /// Returns [PermissionStatus.granted] for permissions that have no
  /// browser equivalent (e.g., contacts, calendar), because the web
  /// platform does not restrict them.
  static Future<PermissionStatus> checkPermission(
    Permission permission,
  ) async {
    final browserName = browserPermissionName(permission);
    if (browserName == null) {
      // Permission has no browser equivalent — treat as granted since
      // the web platform does not restrict this capability.
      return PermissionStatus.granted;
    }

    return _queryBrowserPermission(browserName);
  }

  /// Queries the browser Permissions API for the given [browserName].
  ///
  /// Wraps the call in try/catch because not all browsers support all
  /// permission names (e.g., Safari doesn't support 'camera' queries).
  static Future<PermissionStatus> _queryBrowserPermission(
    String browserName,
  ) async {
    try {
      final permissions = web.window.navigator.permissions;
      final descriptor = _PermissionDescriptor(name: browserName);
      final status = await permissions.query(descriptor).toDart;
      return mapBrowserState(status.state);
    } catch (_) {
      // Browser does not support querying this permission name.
      // Return notDetermined since we can't know the current state.
      return PermissionStatus.notDetermined;
    }
  }

  /// Queries the raw browser [web.PermissionStatus] object for the given
  /// [permission], or `null` if the permission has no browser equivalent
  /// or the browser doesn't support querying it.
  static Future<web.PermissionStatus?> queryRawStatus(
    Permission permission,
  ) async {
    final browserName = browserPermissionName(permission);
    if (browserName == null) return null;

    try {
      final permissions = web.window.navigator.permissions;
      final descriptor = _PermissionDescriptor(name: browserName);
      return await permissions.query(descriptor).toDart;
    } catch (_) {
      return null;
    }
  }

  /// Maps a browser permission state string to a [PermissionStatus].
  ///
  /// Browser states:
  /// - `'granted'` → [PermissionStatus.granted]
  /// - `'denied'`  → [PermissionStatus.permanentlyDenied]
  ///   (on the web, "denied" means the user must change it in site settings)
  /// - `'prompt'`  → [PermissionStatus.notDetermined]
  static PermissionStatus mapBrowserState(String state) {
    return switch (state) {
      'granted' => PermissionStatus.granted,
      'denied' => PermissionStatus.permanentlyDenied,
      'prompt' => PermissionStatus.notDetermined,
      _ => PermissionStatus.notDetermined,
    };
  }
}
