/// Windows implementation of the cross_permissions plugin.
///
/// This is a Dart-only plugin — no native C++ code is required.
/// Most permissions are not gated on Windows desktop. Unpackaged Win32
/// apps generally have unrestricted access to camera, microphone, etc.
///
/// Key features:
/// - [openSettings] opens the correct Windows Settings privacy page
/// - All permission checks return [PermissionStatus.granted] for ungated
///   permissions with helpful debug messages
/// - No crashes, no native code dependencies
library;

import 'package:cross_permissions_platform_interface/cross_permissions_platform_interface.dart';
import 'package:flutter/foundation.dart';

import 'src/windows_permission_handler.dart';
import 'src/windows_settings_opener.dart';

/// The Windows implementation of [CrossPermissionsPlatform].
///
/// This class is registered as the platform implementation via the
/// `dartPluginClass` mechanism in `pubspec.yaml`. The Flutter engine calls
/// [registerWith] automatically — app code does not need to call it.
class CrossPermissionsWindows extends CrossPermissionsPlatform {
  /// Creates a new [CrossPermissionsWindows] instance.
  CrossPermissionsWindows()
      : _handler = const WindowsPermissionHandler(),
        _settingsOpener = const WindowsSettingsOpener();

  final WindowsPermissionHandler _handler;
  final WindowsSettingsOpener _settingsOpener;

  /// Registers this class as the default instance of
  /// [CrossPermissionsPlatform].
  ///
  /// Called automatically by the Flutter framework via `dartPluginClass`.
  static void registerWith() {
    CrossPermissionsPlatform.instance = CrossPermissionsWindows();
  }

  @override
  Future<PermissionStatus> checkPermission(Permission permission) {
    return _handler.checkPermission(permission);
  }

  @override
  Future<PermissionStatus> requestPermission(Permission permission) {
    return _handler.requestPermission(permission);
  }

  @override
  Future<Map<Permission, PermissionStatus>> requestPermissions(
    List<Permission> permissions,
  ) {
    return _handler.requestPermissions(permissions);
  }

  @override
  Future<bool> openSettings() {
    return _settingsOpener.openSettings();
  }

  @override
  Stream<PermissionStatus> permissionStatusStream(Permission permission) {
    debugPrint(
      'cross_permissions_windows: permissionStatusStream() is not supported '
      'on Windows. Returning an empty stream for ${permission.name}.',
    );
    return const Stream<PermissionStatus>.empty();
  }

  @override
  Future<bool> shouldShowRationale(Permission permission) {
    return _handler.shouldShowRationale(permission);
  }

  @override
  Future<LocationAccuracy> getLocationAccuracy() {
    return _handler.getLocationAccuracy();
  }

  @override
  Future<PermissionStatus> requestTemporaryPreciseLocation({
    required String purposeKey,
  }) {
    return _handler.requestTemporaryPreciseLocation(purposeKey: purposeKey);
  }
}
