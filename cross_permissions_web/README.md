# cross_permissions_web

The Web implementation of [`cross_permissions`](https://github.com/jagadeeshchoudhary/cross_permissions).

## Usage

This package is [endorsed](https://dart.dev/tools/pub/dependencies#endorsed-packages) and will be automatically included when you depend on `cross_permissions`. There is no need to add this package to your `pubspec.yaml` directly.

**Users should depend on [`cross_permissions`](https://pub.dev/packages/cross_permissions) instead of this package.**

## Implementation Details

- **WASM-safe** — uses [`package:web`](https://pub.dev/packages/web) and `dart:js_interop` (no legacy `dart:html`).
- Leverages the browser **Permissions API** for checking permission status, and real trigger APIs for requesting access.

## Supported Permissions

| Permission     | Supported |
|----------------|-----------|
| Camera         | ✅        |
| Microphone     | ✅        |
| Location       | ✅        |
| Notifications  | ✅        |

## Issues

Please file any issues or feature requests at the [issue tracker](https://github.com/jagadeeshchoudhary/cross_permissions/issues).
