# cross_permissions_apple

The Apple (iOS & macOS) implementation of [`cross_permissions`](https://github.com/jagadeeshchoudhary/cross_permissions).

## Usage

This package is [endorsed](https://dart.dev/tools/pub/dependencies#endorsed-packages) and will be automatically included when you depend on `cross_permissions`. There is no need to add this package to your `pubspec.yaml` directly.

**Users should depend on [`cross_permissions`](https://pub.dev/packages/cross_permissions) instead of this package.**

## Implementation Details

- Written in **Swift** using **Swift Package Manager** (no CocoaPods dependency).
- Uses **shared darwin source** for both iOS and macOS from a single codebase.

## Supported Permissions

| Permission      | iOS | macOS |
|-----------------|-----|-------|
| Camera          | ✅  | ✅    |
| Microphone      | ✅  | ✅    |
| Photos          | ✅  | ✅    |
| Location        | ✅  | ✅    |
| Notifications   | ✅  | ✅    |
| Contacts        | ✅  | ✅    |
| Calendar        | ✅  | ✅    |
| Reminders       | ✅  | ✅    |
| Bluetooth       | ✅  | ✅    |
| Speech          | ✅  | ❌    |
| App Tracking    | ✅  | ❌    |

## Issues

Please file any issues or feature requests at the [issue tracker](https://github.com/jagadeeshchoudhary/cross_permissions/issues).
