import 'dart:async';
import 'dart:js_interop';

import 'package:cross_permissions_platform_interface/cross_permissions_platform_interface.dart';
import 'package:web/web.dart' as web;

import 'web_permission_handler.dart';

/// Provides a [Stream] of [PermissionStatus] changes for a given permission
/// by listening to the browser's `PermissionStatus.onchange` event.
class WebPermissionStream {
  /// Creates a stream that emits [PermissionStatus] values whenever the
  /// browser's permission state changes for [permission].
  ///
  /// If the permission has no browser equivalent or the browser doesn't
  /// support querying it, returns an empty stream.
  static Stream<PermissionStatus> statusStream(Permission permission) {
    late StreamController<PermissionStatus> controller;
    web.PermissionStatus? browserStatus;
    JSFunction? changeHandler;

    controller = StreamController<PermissionStatus>(
      onListen: () async {
        browserStatus = await WebPermissionHandler.queryRawStatus(permission);
        final status = browserStatus;
        if (status == null) {
          // No browser equivalent — close the stream immediately.
          await controller.close();
          return;
        }

        // Emit the current state immediately.
        controller.add(WebPermissionHandler.mapBrowserState(status.state));

        // Listen for changes.
        changeHandler = ((web.Event _) {
          if (!controller.isClosed) {
            controller.add(
              WebPermissionHandler.mapBrowserState(status.state),
            );
          }
        }).toJS;

        status.onchange = changeHandler;
      },
      onCancel: () {
        // Remove the event listener by setting onchange to null.
        final status = browserStatus;
        if (status != null) {
          status.onchange = null;
        }
        changeHandler = null;
      },
    );

    return controller.stream;
  }
}
