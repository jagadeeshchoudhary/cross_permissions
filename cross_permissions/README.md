# cross_permissions

A cross-platform permissions plugin for Flutter supporting **Android, iOS, macOS, Windows, Linux, and Web**.

[![pub package](https://img.shields.io/pub/v/cross_permissions.svg)](https://pub.dev/packages/cross_permissions)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

## Features

- ✅ **Check** permission status without prompting the user
- ✅ **Request** individual or multiple permissions with a single call
- ✅ **Stream** permission status changes in real time
- ✅ **Open app settings** when a permission is permanently denied
- ✅ **25 permission types** including read/write variants for contacts, calendar, and storage
- ✅ **Location accuracy** — query precise vs. reduced and request temporary precise location (iOS 14+)
- ✅ **WASM-safe** web implementation
- ✅ **Ergonomic extension syntax** on `Permission` and `List<Permission>`

## Getting Started

Add `cross_permissions` to your `pubspec.yaml`:

```yaml
dependencies:
  cross_permissions: ^0.0.1
```

Then run:

```sh
flutter pub get
```

## Usage

Import the package:

```dart
import 'package:cross_permissions/cross_permissions.dart';
```

### Check a permission

```dart
final status = await CrossPermissions.check(Permission.camera);
if (status.isGranted) {
  // Use the camera
}
```

### Request a permission

```dart
final status = await CrossPermissions.request(Permission.camera);
```

### Extension syntax

For a more ergonomic API, use the extensions on `Permission`:

```dart
final status = await Permission.camera.request();
```

### Request multiple permissions

```dart
final results = await [Permission.camera, Permission.microphone].request();
// results is Map<Permission, PermissionStatus>
```

### Open app settings

When a permission is permanently denied, guide the user to the settings page:

```dart
if (status.isPermanentlyDenied) {
  await CrossPermissions.openSettings();
}
```

### Stream status changes

Listen for real-time permission status updates (e.g., when the user toggles permissions in system settings):

```dart
Permission.location.statusStream.listen((status) {
  print('Location: $status');
});
```

### Check if rationale should be shown

On Android, check whether you should display a rationale before requesting:

```dart
if (await Permission.camera.shouldShowRationale) {
  // Show an explanation to the user
}
```

### Location accuracy (iOS 14+)

```dart
final accuracy = await CrossPermissions.locationAccuracy();
if (accuracy == LocationAccuracy.reduced) {
  final status = await CrossPermissions.requestTemporaryPreciseLocation(
    purposeKey: 'NavigationPreciseLocation',
  );
}
```

## Platform Setup

### Android

1. Ensure your `MainActivity` extends `FlutterFragmentActivity`:

   ```kotlin
   // android/app/src/main/kotlin/.../MainActivity.kt
   import io.flutter.embedding.android.FlutterFragmentActivity

   class MainActivity : FlutterFragmentActivity()
   ```

2. Add the required permissions to your `AndroidManifest.xml`:

   ```xml
   <uses-permission android:name="android.permission.CAMERA" />
   <uses-permission android:name="android.permission.RECORD_AUDIO" />
   <!-- Add other permissions as needed -->
   ```

### iOS / macOS

Add the appropriate usage description keys to your `Info.plist`:

```xml
<key>NSCameraUsageDescription</key>
<string>This app needs camera access to take photos.</string>
<key>NSMicrophoneUsageDescription</key>
<string>This app needs microphone access to record audio.</string>
<!-- Add other usage descriptions as needed -->
```

> **Note:** This plugin uses Swift Package Manager for native dependency management — no CocoaPods setup is required.

### Windows / Linux / Web

No additional setup is required. The platform implementations work out of the box.

## Supported Permissions

| Permission | Android | iOS | macOS | Windows | Linux | Web |
|---|:---:|:---:|:---:|:---:|:---:|:---:|
| `camera` | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| `microphone` | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| `photos` | ✅ | ✅ | ✅ | | | |
| `photosAddOnly` | | ✅ | | | | |
| `location` | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| `locationAlways` | ✅ | ✅ | | | | |
| `locationWhenInUse` | ✅ | ✅ | | | | |
| `notification` | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| `contacts` | ✅ | ✅ | ✅ | | | |
| `contactsReadOnly` | ✅ | | | | | |
| `contactsWriteOnly` | ✅ | | | | | |
| `calendar` | ✅ | ✅ | ✅ | | | |
| `calendarReadOnly` | ✅ | | | | | |
| `calendarWriteOnly` | ✅ | | | | | |
| `reminders` | | ✅ | ✅ | | | |
| `storage` | ✅ | | | | | |
| `storageReadOnly` | ✅ | | | | | |
| `storageWriteOnly` | ✅ | | | | | |
| `bluetooth` | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |
| `speech` | ✅ | ✅ | ✅ | | | |
| `mediaLibrary` | | ✅ | ✅ | | | |
| `sensors` | ✅ | | | | | |
| `phone` | ✅ | | | | | |
| `sms` | ✅ | | | | | |
| `appTrackingTransparency` | | ✅ | | | | |
| `criticalAlerts` | | ✅ | | | | |
| `accessibilityFeatures` | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ |

## Permission Status Values

| Status | Description |
|---|---|
| `notDetermined` | Permission has not been requested yet |
| `granted` | Permission has been granted |
| `denied` | Permission denied but can be re-requested (Android) |
| `permanentlyDenied` | Permission denied permanently — user must open app settings |
| `restricted` | Restricted by system policy (iOS parental controls, Windows group policy) |
| `limited` | Limited access granted (iOS photo picker) |
| `provisional` | Provisional/quiet permission granted (iOS notifications) |

Use the convenience getters on `PermissionStatus`:

```dart
status.isGranted          // true for granted or limited
status.isDenied           // true for denied or permanentlyDenied
status.isPermanentlyDenied
status.isRestricted
status.isLimited
status.isProvisional
status.isNotDetermined
```

## Architecture

`cross_permissions` is a **federated plugin** following the standard Flutter pattern:

```
cross_permissions  (app-facing)
    └── cross_permissions_platform_interface  (shared contract)
            ├── cross_permissions_android
            ├── cross_permissions_apple   (iOS + macOS)
            ├── cross_permissions_windows
            ├── cross_permissions_linux
            └── cross_permissions_web
```

Each platform package is an **endorsed implementation** — it is automatically included when you add `cross_permissions` to your dependencies. No manual platform registration is needed.

## Issues

Please file bugs, feature requests, and questions on the [GitHub issue tracker](https://github.com/jagadeeshchoudhary/cross_permissions/issues).

## License

This project is licensed under the MIT License — see the [LICENSE](LICENSE) file for details.
