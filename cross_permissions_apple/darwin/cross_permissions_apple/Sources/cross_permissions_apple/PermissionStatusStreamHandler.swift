#if os(iOS)
import Flutter
import UIKit
#elseif os(macOS)
import FlutterMacOS
import AppKit
#endif

/// Handles EventChannel for streaming permission status changes.
///
/// Listens for app-becoming-active notifications (e.g., returning from Settings)
/// and re-checks the requested permission, emitting updates to the Dart side.
class PermissionStatusStreamHandler: NSObject, FlutterStreamHandler {
    private let registry: PermissionHandlerRegistry
    private var eventSink: FlutterEventSink?
    private var observedPermission: String?
    private var notificationObserver: NSObjectProtocol?

    init(registry: PermissionHandlerRegistry) {
        self.registry = registry
        super.init()
    }

    func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
        self.eventSink = events

        // Extract the permission to observe from arguments.
        if let args = arguments as? [String: Any],
           let permission = args["permission"] as? String {
            self.observedPermission = permission
        }

        // Observe app-becoming-active to detect changes made in Settings.
        #if os(iOS)
        let notificationName = UIApplication.didBecomeActiveNotification
        #elseif os(macOS)
        let notificationName = NSApplication.didBecomeActiveNotification
        #endif

        notificationObserver = NotificationCenter.default.addObserver(
            forName: notificationName,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.recheckAndEmit()
        }

        return nil
    }

    func onCancel(withArguments arguments: Any?) -> FlutterError? {
        if let observer = notificationObserver {
            NotificationCenter.default.removeObserver(observer)
            notificationObserver = nil
        }
        eventSink = nil
        observedPermission = nil
        return nil
    }

    private func recheckAndEmit() {
        guard let sink = eventSink,
              let permissionName = observedPermission,
              let handler = registry.handler(for: permissionName) else {
            return
        }

        Task {
            let status = await handler.checkStatus()
            DispatchQueue.main.async {
                sink(status)
            }
        }
    }
}
