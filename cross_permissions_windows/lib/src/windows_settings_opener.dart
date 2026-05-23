import 'dart:io';

import 'package:flutter/foundation.dart';

/// Opens Windows Settings pages for permission management.
///
/// Windows uses `ms-settings:` protocol URIs to deep-link into specific
/// Settings pages. This class maps permission-related contexts to the
/// correct URI and opens it via the system shell.
///
/// See: https://learn.microsoft.com/en-us/windows/uwp/launch-resume/launch-settings-app
class WindowsSettingsOpener {
  /// Creates a [WindowsSettingsOpener].
  const WindowsSettingsOpener();

  /// The default privacy settings URI used as a fallback.
  static const _defaultSettingsUri = 'ms-settings:privacy';

  /// Mapping of common permission-related keywords to their Windows Settings
  /// privacy URIs.
  ///
  /// These URIs work on Windows 10 version 1703+ and Windows 11.
  static const _settingsUriMap = <String, String>{
    'camera': 'ms-settings:privacy-webcam',
    'microphone': 'ms-settings:privacy-microphone',
    'location': 'ms-settings:privacy-location',
    'locationAlways': 'ms-settings:privacy-location',
    'locationWhenInUse': 'ms-settings:privacy-location',
    'notification': 'ms-settings:notifications',
    'speech': 'ms-settings:privacy-speech',
    'contacts': 'ms-settings:privacy-contacts',
    'contactsReadOnly': 'ms-settings:privacy-contacts',
    'contactsWriteOnly': 'ms-settings:privacy-contacts',
    'calendar': 'ms-settings:privacy-calendar',
    'calendarReadOnly': 'ms-settings:privacy-calendar',
    'calendarWriteOnly': 'ms-settings:privacy-calendar',
    'bluetooth': 'ms-settings:bluetooth',
  };

  /// Opens the Windows Settings page.
  ///
  /// Opens the general privacy settings page (`ms-settings:privacy`).
  /// Returns `true` if the settings page was successfully launched.
  Future<bool> openSettings() async {
    return _launchSettingsUri(_defaultSettingsUri);
  }

  /// Opens the Windows Settings page most relevant to [permissionName].
  ///
  /// If a specific settings page exists for the permission, opens that page.
  /// Otherwise, falls back to the general privacy settings page.
  Future<bool> openSettingsForPermission(String permissionName) async {
    final uri = _settingsUriMap[permissionName] ?? _defaultSettingsUri;
    return _launchSettingsUri(uri);
  }

  /// Launches a `ms-settings:` URI using the system shell.
  ///
  /// Uses `cmd /c start <uri>` which is the standard way to open protocol
  /// URIs on Windows without requiring any additional dependencies.
  Future<bool> _launchSettingsUri(String uri) async {
    try {
      final result = await Process.run('cmd', ['/c', 'start', uri]);

      if (result.exitCode == 0) {
        debugPrint(
          'cross_permissions_windows: Successfully opened settings: $uri',
        );
        return true;
      }

      debugPrint(
        'cross_permissions_windows: Failed to open settings URI "$uri". '
        'Exit code: ${result.exitCode}, stderr: ${result.stderr}',
      );
      return false;
    } on ProcessException catch (e) {
      debugPrint(
        'cross_permissions_windows: Could not launch settings. '
        'ProcessException: ${e.message}',
      );
      return false;
    }
  }
}
