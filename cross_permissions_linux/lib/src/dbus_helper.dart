import 'dart:async';

import 'package:dbus/dbus.dart';

/// Helper for communicating with XDG Desktop Portals via D-Bus.
///
/// XDG portals are used by sandboxed Linux applications (Flatpak, Snap) to
/// request access to resources like camera, location, and notifications.
///
/// Portal D-Bus interface:
/// - Bus name: `org.freedesktop.portal.Desktop`
/// - Object path: `/org/freedesktop/portal/desktop`
///
/// The portal request pattern:
/// 1. Call a method on the portal interface → returns a request object path
/// 2. Listen for a `Response` signal on that request path
/// 3. The signal carries (uint32 response, dict details)
///    - response 0 = success/granted
///    - response 1 = user cancelled
///    - response 2 = other error
class DBusHelper {
  DBusClient? _client;

  /// The portal bus name.
  static const String portalBusName = 'org.freedesktop.portal.Desktop';

  /// The portal object path.
  static const String portalObjectPath = '/org/freedesktop/portal/desktop';

  /// Gets or creates a session D-Bus client.
  DBusClient get client => _client ??= DBusClient.session();

  /// The portal remote object.
  DBusRemoteObject get _portal => DBusRemoteObject(
        client,
        name: portalBusName,
        path: DBusObjectPath(portalObjectPath),
      );

  /// Calls a portal method and returns the response code.
  ///
  /// Portal methods typically return an object path to a Request object.
  /// We subscribe to the Response signal on that path to get the result.
  ///
  /// Returns the response code:
  /// - `0` = success (permission granted / action completed)
  /// - `1` = user cancelled
  /// - `2` = error
  ///
  /// [interface] is the D-Bus interface name (e.g., 'org.freedesktop.portal.Camera').
  /// [method] is the method name (e.g., 'AccessCamera').
  /// [args] are the method arguments as D-Bus values.
  /// [timeout] is how long to wait for the response signal.
  Future<PortalResponse> callPortalMethod({
    required String interface_,
    required String method,
    List<DBusValue> args = const [],
    Duration timeout = const Duration(seconds: 30),
  }) async {
    try {
      final result = await _portal.callMethod(
        interface_,
        method,
        args,
        replySignature: DBusSignature('o'),
      );

      // The method returns an object path where the Response signal will be emitted.
      final requestPath = result.returnValues[0].asObjectPath();

      // Listen for the Response signal on the request path.
      final responseCompleter = Completer<PortalResponse>();

      final signalStream = DBusSignalStream(
        client,
        interface: 'org.freedesktop.portal.Request',
        name: 'Response',
        path: requestPath,
      );

      final subscription = signalStream.listen((signal) {
        if (signal.values.length >= 2) {
          final responseCode = signal.values[0].asUint32();
          final details = signal.values[1];
          responseCompleter.complete(PortalResponse(
            code: responseCode,
            details: details,
          ));
        } else {
          responseCompleter.complete(const PortalResponse(code: 2));
        }
      });

      try {
        return await responseCompleter.future.timeout(
          timeout,
          onTimeout: () => const PortalResponse(code: 2),
        );
      } finally {
        await subscription.cancel();
      }
    } on DBusServiceUnknownException {
      // Portal service not available — likely not running in a sandbox.
      return const PortalResponse(code: 2, serviceUnavailable: true);
    } on DBusUnknownMethodException {
      // Method not supported by this portal version.
      return const PortalResponse(code: 2, serviceUnavailable: true);
    } on DBusAccessDeniedException {
      // Access denied by the portal.
      return const PortalResponse(code: 1);
    } catch (e) {
      // Any other D-Bus error — treat as unavailable.
      return const PortalResponse(code: 2, serviceUnavailable: true);
    }
  }

  /// Checks whether a portal interface is available by attempting to introspect it.
  ///
  /// Returns `true` if the portal service is reachable and the interface exists.
  Future<bool> isPortalAvailable(String interface_) async {
    try {
      // Try to get a property to check if the interface exists.
      await _portal.getProperty(interface_, 'version');
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Closes the D-Bus client and releases resources.
  Future<void> close() async {
    final c = _client;
    _client = null;
    if (c != null) {
      await c.close();
    }
  }
}

/// The result of a portal request.
class PortalResponse {
  /// The response code from the portal.
  ///
  /// - `0` = success (granted)
  /// - `1` = user cancelled / denied
  /// - `2` = error or other failure
  final int code;

  /// Additional details returned with the response signal.
  final DBusValue? details;

  /// Whether the failure was due to the portal service being unavailable.
  final bool serviceUnavailable;

  const PortalResponse({
    required this.code,
    this.details,
    this.serviceUnavailable = false,
  });

  /// Whether the request was successful (granted).
  bool get isGranted => code == 0;

  /// Whether the user explicitly cancelled or denied.
  bool get isDenied => code == 1;
}
