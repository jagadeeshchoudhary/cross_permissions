/// Android implementation of [CrossPermissionsPlatform].
///
/// Uses [MethodChannel] and [EventChannel] to communicate with the Kotlin
/// native code that wraps Android's Activity Result APIs for permission
/// management.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'package:cross_permissions_platform_interface/cross_permissions_platform_interface.dart';

/// The Android implementation of [CrossPermissionsPlatform].
///
/// This class delegates all permission operations to the native Kotlin side
/// via a [MethodChannel]. Permission status changes (e.g., when the user
/// returns from system settings) are received through an [EventChannel].
class CrossPermissionsAndroid extends CrossPermissionsPlatform {
  /// The method channel used to communicate with the native platform.
  @visibleForTesting
  static const MethodChannel channel = MethodChannel(
    'com.crossperms/permissions',
  );

  /// The event channel used to receive permission status change events.
  @visibleForTesting
  static const EventChannel eventChannel = EventChannel(
    'com.crossperms/permissions/status',
  );

  /// Registers this class as the default [CrossPermissionsPlatform] instance.
  ///
  /// Called automatically by Flutter's plugin registration system.
  static void registerWith() {
    CrossPermissionsPlatform.instance = CrossPermissionsAndroid();
  }

  @override
  Future<PermissionStatus> checkPermission(Permission permission) async {
    final result = await channel.invokeMethod<String>(
      'checkPermission',
      {'permission': PermissionCodec.encodePermission(permission)},
    );
    return PermissionCodec.decodeStatus(result!);
  }

  @override
  Future<PermissionStatus> requestPermission(Permission permission) async {
    final result = await channel.invokeMethod<String>(
      'requestPermission',
      {'permission': PermissionCodec.encodePermission(permission)},
    );
    return PermissionCodec.decodeStatus(result!);
  }

  @override
  Future<Map<Permission, PermissionStatus>> requestPermissions(
    List<Permission> permissions,
  ) async {
    final result = await channel.invokeMapMethod<String, String>(
      'requestPermissions',
      {'permissions': PermissionCodec.encodePermissions(permissions)},
    );
    return PermissionCodec.decodePermissionStatusMap(result!);
  }

  @override
  Future<bool> openSettings() async {
    final result = await channel.invokeMethod<bool>('openSettings');
    return result ?? false;
  }

  @override
  Stream<PermissionStatus> permissionStatusStream(Permission permission) {
    return eventChannel.receiveBroadcastStream(
      {'permission': PermissionCodec.encodePermission(permission)},
    ).map((event) => PermissionCodec.decodeStatus(event as String));
  }

  @override
  Future<bool> shouldShowRationale(Permission permission) async {
    final result = await channel.invokeMethod<bool>(
      'shouldShowRationale',
      {'permission': PermissionCodec.encodePermission(permission)},
    );
    return result ?? false;
  }

  @override
  Future<LocationAccuracy> getLocationAccuracy() async {
    final result = await channel.invokeMethod<String>('getLocationAccuracy');
    switch (result) {
      case 'precise':
        return LocationAccuracy.precise;
      case 'reduced':
        return LocationAccuracy.reduced;
      default:
        return LocationAccuracy.precise;
    }
  }

  @override
  Future<PermissionStatus> requestTemporaryPreciseLocation({
    required String purposeKey,
  }) async {
    // Android doesn't support temporary precise location (iOS 14+ only).
    // Return the current location permission status instead.
    final result = await channel.invokeMethod<String>(
      'requestTemporaryPreciseLocation',
      {'purposeKey': purposeKey},
    );
    return PermissionCodec.decodeStatus(result!);
  }
}
