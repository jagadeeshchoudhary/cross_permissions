#if os(iOS)
import Flutter
import UIKit
#elseif os(macOS)
import FlutterMacOS
import AppKit
#endif

/// Main entry point for the cross_permissions Apple plugin.
///
/// Registers MethodChannel and EventChannel handlers, routing permission
/// operations to the appropriate [PermissionHandler] via [PermissionHandlerRegistry].
public class CrossPermissionsApplePlugin: NSObject, FlutterPlugin {
    private let registry: PermissionHandlerRegistry
    private let statusStreamHandler: PermissionStatusStreamHandler

    init(registry: PermissionHandlerRegistry, statusStreamHandler: PermissionStatusStreamHandler) {
        self.registry = registry
        self.statusStreamHandler = statusStreamHandler
        super.init()
    }

    public static func register(with registrar: FlutterPluginRegistrar) {
        #if os(iOS)
        let messenger = registrar.messenger()
        #elseif os(macOS)
        let messenger = registrar.messenger
        #endif

        let methodChannel = FlutterMethodChannel(
            name: "com.crossperms/permissions",
            binaryMessenger: messenger
        )
        let eventChannel = FlutterEventChannel(
            name: "com.crossperms/permissions/status",
            binaryMessenger: messenger
        )

        let handlerRegistry = PermissionHandlerRegistry()
        let statusStreamHandler = PermissionStatusStreamHandler(registry: handlerRegistry)

        let instance = CrossPermissionsApplePlugin(
            registry: handlerRegistry,
            statusStreamHandler: statusStreamHandler
        )

        registrar.addMethodCallDelegate(instance, channel: methodChannel)
        eventChannel.setStreamHandler(statusStreamHandler)
    }

    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "checkPermission":
            handleCheckPermission(call: call, result: result)
        case "requestPermission":
            handleRequestPermission(call: call, result: result)
        case "requestPermissions":
            handleRequestPermissions(call: call, result: result)
        case "openSettings":
            handleOpenSettings(result: result)
        case "shouldShowRationale":
            handleShouldShowRationale(call: call, result: result)
        case "getLocationAccuracy":
            handleGetLocationAccuracy(result: result)
        case "requestTemporaryPreciseLocation":
            handleRequestTemporaryPreciseLocation(call: call, result: result)
        default:
            result(FlutterMethodNotImplemented)
        }
    }

    // MARK: - Method Handlers

    private func handleCheckPermission(call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let args = call.arguments as? [String: Any],
              let permissionName = args["permission"] as? String else {
            result(FlutterError(
                code: "INVALID_ARGS",
                message: "Missing 'permission' argument for checkPermission.",
                details: nil
            ))
            return
        }

        guard let handler = registry.handler(for: permissionName) else {
            result(FlutterError(
                code: "UNSUPPORTED_PERMISSION",
                message: "Permission '\(permissionName)' is not supported on this Apple platform. "
                    + "Supported permissions: \(registry.supportedPermissionNames.joined(separator: ", ")).",
                details: nil
            ))
            return
        }

        Task {
            let status = await handler.checkStatus()
            DispatchQueue.main.async {
                result(status)
            }
        }
    }

    private func handleRequestPermission(call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let args = call.arguments as? [String: Any],
              let permissionName = args["permission"] as? String else {
            result(FlutterError(
                code: "INVALID_ARGS",
                message: "Missing 'permission' argument for requestPermission.",
                details: nil
            ))
            return
        }

        guard let handler = registry.handler(for: permissionName) else {
            result(FlutterError(
                code: "UNSUPPORTED_PERMISSION",
                message: "Permission '\(permissionName)' is not supported on this Apple platform. "
                    + "Supported permissions: \(registry.supportedPermissionNames.joined(separator: ", ")).",
                details: nil
            ))
            return
        }

        Task {
            let status = await handler.request()
            DispatchQueue.main.async {
                result(status)
            }
        }
    }

    private func handleRequestPermissions(call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let args = call.arguments as? [String: Any],
              let permissionNames = args["permissions"] as? [String] else {
            result(FlutterError(
                code: "INVALID_ARGS",
                message: "Missing 'permissions' argument for requestPermissions.",
                details: nil
            ))
            return
        }

        Task {
            var results: [String: String] = [:]
            for name in permissionNames {
                if let handler = registry.handler(for: name) {
                    results[name] = await handler.request()
                } else {
                    results[name] = "notDetermined"
                }
            }
            DispatchQueue.main.async {
                result(results)
            }
        }
    }

    private func handleOpenSettings(result: @escaping FlutterResult) {
        SettingsOpener.openSettings { success in
            result(success)
        }
    }

    private func handleShouldShowRationale(call: FlutterMethodCall, result: @escaping FlutterResult) {
        // Apple platforms never use shouldShowRationale — the OS controls prompts.
        result(false)
    }

    private func handleGetLocationAccuracy(result: @escaping FlutterResult) {
        guard let locationHandler = registry.handler(for: "location") as? LocationPermissionHandler else {
            result("precise")
            return
        }
        let accuracy = locationHandler.getAccuracy()
        result(accuracy)
    }

    private func handleRequestTemporaryPreciseLocation(call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let args = call.arguments as? [String: Any],
              let purposeKey = args["purposeKey"] as? String else {
            result(FlutterError(
                code: "INVALID_ARGS",
                message: "Missing 'purposeKey' argument for requestTemporaryPreciseLocation.",
                details: nil
            ))
            return
        }

        guard let locationHandler = registry.handler(for: "location") as? LocationPermissionHandler else {
            result("notDetermined")
            return
        }

        locationHandler.requestTemporaryPreciseLocation(purposeKey: purposeKey) { status in
            result(status)
        }
    }
}
