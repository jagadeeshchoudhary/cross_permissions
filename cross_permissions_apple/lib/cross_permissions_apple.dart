import 'package:flutter/services.dart';
import 'package:cross_permissions_platform_interface/cross_permissions_platform_interface.dart';

/// Apple (iOS & macOS) implementation of [CrossPermissionsPlatform].
///
/// Uses a shared MethodChannel backed by Swift code in the `darwin/` directory,
/// compiled for both iOS and macOS via `sharedDarwinSource: true`.
class CrossPermissionsApple extends CrossPermissionsPlatform {
  /// The method channel used to interact with the native platform.
  static const MethodChannel _channel =
      MethodChannel('com.crossperms/permissions');

  /// The event channel for permission status change streams.
  static const EventChannel _eventChannel =
      EventChannel('com.crossperms/permissions/status');

  /// Registers this class as the default [CrossPermissionsPlatform] instance.
  ///
  /// Called automatically by the Flutter framework via the `pluginClass`
  /// declaration in pubspec.yaml.
  static void registerWith() {
    CrossPermissionsPlatform.instance = CrossPermissionsApple();
  }

  @override
  Future<PermissionStatus> checkPermission(Permission permission) async {
    final String result = await _channel.invokeMethod<String>(
      'checkPermission',
      {'permission': PermissionCodec.encodePermission(permission)},
    ) ?? 'notDetermined';
    return PermissionCodec.decodeStatus(result);
  }

  @override
  Future<PermissionStatus> requestPermission(Permission permission) async {
    final String result = await _channel.invokeMethod<String>(
      'requestPermission',
      {'permission': PermissionCodec.encodePermission(permission)},
    ) ?? 'notDetermined';
    return PermissionCodec.decodeStatus(result);
  }

  @override
  Future<Map<Permission, PermissionStatus>> requestPermissions(
    List<Permission> permissions,
  ) async {
    final Map<Object?, Object?> result =
        await _channel.invokeMethod<Map<Object?, Object?>>(
      'requestPermissions',
      {'permissions': PermissionCodec.encodePermissions(permissions)},
    ) ?? {};
    final Map<String, String> typed = result.map(
      (key, value) => MapEntry(key! as String, value! as String),
    );
    return PermissionCodec.decodePermissionStatusMap(typed);
  }

  @override
  Future<bool> openSettings() async {
    final bool result = await _channel.invokeMethod<bool>(
      'openSettings',
    ) ?? false;
    return result;
  }

  @override
  Stream<PermissionStatus> permissionStatusStream(Permission permission) {
    return _eventChannel.receiveBroadcastStream(
      {'permission': PermissionCodec.encodePermission(permission)},
    ).map((event) => PermissionCodec.decodeStatus(event as String));
  }

  @override
  Future<bool> shouldShowRationale(Permission permission) async {
    // Apple platforms never show rationale — the system handles it.
    final bool result = await _channel.invokeMethod<bool>(
      'shouldShowRationale',
      {'permission': PermissionCodec.encodePermission(permission)},
    ) ?? false;
    return result;
  }

  @override
  Future<LocationAccuracy> getLocationAccuracy() async {
    final String result = await _channel.invokeMethod<String>(
      'getLocationAccuracy',
    ) ?? 'precise';
    switch (result) {
      case 'reduced':
        return LocationAccuracy.reduced;
      case 'precise':
      default:
        return LocationAccuracy.precise;
    }
  }

  @override
  Future<PermissionStatus> requestTemporaryPreciseLocation({
    required String purposeKey,
  }) async {
    final String result = await _channel.invokeMethod<String>(
      'requestTemporaryPreciseLocation',
      {'purposeKey': purposeKey},
    ) ?? 'notDetermined';
    return PermissionCodec.decodeStatus(result);
  }
}
