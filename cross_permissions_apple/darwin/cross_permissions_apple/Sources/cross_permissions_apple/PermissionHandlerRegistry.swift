import Foundation

/// Central registry that maps permission name strings to their handlers.
///
/// All permission handlers are registered at initialization. The plugin
/// looks up handlers by the permission name string sent from Dart.
class PermissionHandlerRegistry {
    private var handlers: [String: PermissionHandler] = [:]

    /// All registered and supported permission names, for error messages.
    var supportedPermissionNames: [String] {
        handlers.keys.sorted()
    }

    init() {
        registerAll()
    }

    /// Returns the handler for the given permission name, or nil if unsupported.
    func handler(for permission: String) -> PermissionHandler? {
        return handlers[permission]
    }

    /// Registers all available permission handlers, filtering by platform support.
    private func registerAll() {
        let allHandlers: [PermissionHandler] = [
            CameraPermissionHandler(),
            MicrophonePermissionHandler(),
            PhotosPermissionHandler(permission: "photos", accessLevel: .readWrite),
            PhotosPermissionHandler(permission: "photosAddOnly", accessLevel: .addOnly),
            LocationPermissionHandler(permission: "location", locationType: .whenInUse),
            LocationPermissionHandler(permission: "locationWhenInUse", locationType: .whenInUse),
            LocationPermissionHandler(permission: "locationAlways", locationType: .always),
            NotificationPermissionHandler(),
            ContactsPermissionHandler(permission: "contacts"),
            ContactsPermissionHandler(permission: "contactsReadOnly"),
            ContactsPermissionHandler(permission: "contactsWriteOnly"),
            CalendarPermissionHandler(permission: "calendar", accessType: .full),
            CalendarPermissionHandler(permission: "calendarReadOnly", accessType: .full),
            CalendarPermissionHandler(permission: "calendarWriteOnly", accessType: .writeOnly),
            RemindersPermissionHandler(),
            BluetoothPermissionHandler(),
            #if os(iOS)
            SpeechPermissionHandler(),
            TrackingPermissionHandler(),
            #endif
        ]

        for handler in allHandlers where handler.isSupported {
            handlers[handler.permission] = handler
        }
    }
}
