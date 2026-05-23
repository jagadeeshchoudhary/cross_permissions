import 'dart:async';
import 'dart:js_interop';

import 'package:cross_permissions_platform_interface/cross_permissions_platform_interface.dart';
import 'package:web/web.dart' as web;

import 'web_permission_handler.dart';

/// Triggers browser permission prompts by invoking the relevant browser APIs.
///
/// The Permissions API only allows *checking* permission state; to actually
/// trigger the browser's permission dialog you must call the underlying API
/// (e.g., `getUserMedia`, `Notification.requestPermission()`).
class WebPermissionRequester {
  /// Requests [permission] by triggering the appropriate browser API.
  ///
  /// After the user responds to the browser prompt, queries the Permissions
  /// API again to get the definitive status.
  static Future<PermissionStatus> requestPermission(
    Permission permission,
  ) async {
    switch (permission) {
      case Permission.camera:
        return _requestMediaPermission(video: true, audio: false);
      case Permission.microphone:
        return _requestMediaPermission(video: false, audio: true);
      case Permission.location:
      case Permission.locationWhenInUse:
      case Permission.locationAlways:
        return _requestLocationPermission();
      case Permission.notification:
        return _requestNotificationPermission();
      default:
        // For permissions without a browser trigger API, just return the
        // current query status.
        return WebPermissionHandler.checkPermission(permission);
    }
  }

  /// Triggers a camera and/or microphone permission prompt via
  /// `navigator.mediaDevices.getUserMedia()`.
  static Future<PermissionStatus> _requestMediaPermission({
    required bool video,
    required bool audio,
  }) async {
    try {
      final constraints = web.MediaStreamConstraints(
        video: video.toJS,
        audio: audio.toJS,
      );
      final stream =
          await web.window.navigator.mediaDevices.getUserMedia(constraints).toDart;

      // Stop all tracks immediately — we only needed to trigger the prompt.
      final tracks = stream.getTracks().toDart;
      for (final track in tracks) {
        track.stop();
      }

      return PermissionStatus.granted;
    } catch (e) {
      // DOMException: NotAllowedError means the user denied.
      // DOMException: NotFoundError means no device available.
      final errorString = e.toString();
      if (errorString.contains('NotAllowedError')) {
        // Check whether the browser considers it permanently denied.
        final permission = video ? Permission.camera : Permission.microphone;
        return WebPermissionHandler.checkPermission(permission);
      }
      // Device not found or other error — treat as denied.
      return PermissionStatus.denied;
    }
  }

  /// Triggers a geolocation permission prompt via
  /// `navigator.geolocation.getCurrentPosition()`.
  static Future<PermissionStatus> _requestLocationPermission() async {
    final completer = Completer<PermissionStatus>();

    try {
      web.window.navigator.geolocation.getCurrentPosition(
        ((web.GeolocationPosition position) {
          if (!completer.isCompleted) {
            completer.complete(PermissionStatus.granted);
          }
        }).toJS,
        ((web.GeolocationPositionError error) {
          if (!completer.isCompleted) {
            if (error.code == 1) {
              // PERMISSION_DENIED
              completer.complete(PermissionStatus.permanentlyDenied);
            } else {
              // POSITION_UNAVAILABLE or TIMEOUT — permission was granted but
              // location could not be determined.
              completer.complete(PermissionStatus.granted);
            }
          }
        }).toJS,
      );
    } catch (_) {
      if (!completer.isCompleted) {
        completer.complete(PermissionStatus.denied);
      }
    }

    return completer.future;
  }

  /// Triggers a notification permission prompt via
  /// `Notification.requestPermission()`.
  static Future<PermissionStatus> _requestNotificationPermission() async {
    try {
      final result = await web.Notification.requestPermission().toDart;
      return switch (result.toDart) {
        'granted' => PermissionStatus.granted,
        'denied' => PermissionStatus.permanentlyDenied,
        'default' => PermissionStatus.notDetermined,
        _ => PermissionStatus.notDetermined,
      };
    } catch (_) {
      // Notification API not available in this browser / context.
      return PermissionStatus.denied;
    }
  }
}
