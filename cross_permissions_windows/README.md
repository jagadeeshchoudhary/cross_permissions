# cross_permissions_windows

The Windows implementation of [`cross_permissions`](https://github.com/jagadeeshchoudhary/cross_permissions).

## Usage

This package is [endorsed](https://dart.dev/tools/pub/dependencies#endorsed-packages) and will be automatically included when you depend on `cross_permissions`. There is no need to add this package to your `pubspec.yaml` directly.

**Users should depend on [`cross_permissions`](https://pub.dev/packages/cross_permissions) instead of this package.**

## Implementation Details

- **Pure Dart** implementation — no native code required.
- Most permissions on Windows are ungated (always granted at the OS level).
- Key value: `openSettings()` opens the correct `ms-settings:privacy-*` pages so users can manage privacy settings directly from your app.

## Issues

Please file any issues or feature requests at the [issue tracker](https://github.com/jagadeeshchoudhary/cross_permissions/issues).
