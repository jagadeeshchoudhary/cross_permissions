package com.crossperms.cross_permissions_android

import android.Manifest
import android.os.Build

/**
 * Maps cross_permissions [Permission] string names to their corresponding
 * Android manifest permission constants.
 *
 * Each permission may map to one or more Android permissions (e.g., contacts
 * maps to both READ_CONTACTS and WRITE_CONTACTS). Some permissions are only
 * available on specific API levels.
 */
object PermissionMapper {

    /**
     * Returns the list of Android manifest permission strings for the given
     * cross_permissions [permissionName].
     *
     * @param permissionName The permission name as received from the Dart side
     *   (e.g., "camera", "contactsReadOnly").
     * @return A list of Android manifest permission strings, or `null` if the
     *   permission is not supported on Android.
     */
    fun toAndroidPermissions(permissionName: String): List<String>? {
        return when (permissionName) {
            // ── Camera & Microphone ──────────────────────────────────────
            "camera" -> listOf(Manifest.permission.CAMERA)
            "microphone" -> listOf(Manifest.permission.RECORD_AUDIO)

            // ── Photos / Media ───────────────────────────────────────────
            "photos" -> {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                    listOf(Manifest.permission.READ_MEDIA_IMAGES)
                } else {
                    listOf(Manifest.permission.READ_EXTERNAL_STORAGE)
                }
            }
            "photosAddOnly" -> {
                // On Android, adding photos is storage write access.
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                    // Scoped storage: no permission needed for MediaStore inserts.
                    // Return empty to indicate auto-granted.
                    emptyList()
                } else {
                    listOf(Manifest.permission.WRITE_EXTERNAL_STORAGE)
                }
            }

            // ── Location ─────────────────────────────────────────────────
            "location", "locationWhenInUse" -> {
                listOf(Manifest.permission.ACCESS_FINE_LOCATION)
            }
            "locationAlways" -> {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                    listOf(Manifest.permission.ACCESS_BACKGROUND_LOCATION)
                } else {
                    // Pre-Q: ACCESS_FINE_LOCATION implicitly includes background.
                    listOf(Manifest.permission.ACCESS_FINE_LOCATION)
                }
            }

            // ── Notifications ────────────────────────────────────────────
            "notification" -> {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                    listOf(Manifest.permission.POST_NOTIFICATIONS)
                } else {
                    // Pre-33: notifications are allowed by default.
                    emptyList()
                }
            }

            // ── Contacts ─────────────────────────────────────────────────
            "contacts" -> listOf(
                Manifest.permission.READ_CONTACTS,
                Manifest.permission.WRITE_CONTACTS
            )
            "contactsReadOnly" -> listOf(Manifest.permission.READ_CONTACTS)
            "contactsWriteOnly" -> listOf(Manifest.permission.WRITE_CONTACTS)

            // ── Calendar ─────────────────────────────────────────────────
            "calendar" -> listOf(
                Manifest.permission.READ_CALENDAR,
                Manifest.permission.WRITE_CALENDAR
            )
            "calendarReadOnly" -> listOf(Manifest.permission.READ_CALENDAR)
            "calendarWriteOnly" -> listOf(Manifest.permission.WRITE_CALENDAR)

            // ── Storage ──────────────────────────────────────────────────
            "storage" -> {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                    listOf(Manifest.permission.MANAGE_EXTERNAL_STORAGE)
                } else {
                    listOf(
                        Manifest.permission.READ_EXTERNAL_STORAGE,
                        Manifest.permission.WRITE_EXTERNAL_STORAGE
                    )
                }
            }
            "storageReadOnly" -> {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                    listOf(
                        Manifest.permission.READ_MEDIA_IMAGES,
                        Manifest.permission.READ_MEDIA_VIDEO,
                        Manifest.permission.READ_MEDIA_AUDIO
                    )
                } else {
                    listOf(Manifest.permission.READ_EXTERNAL_STORAGE)
                }
            }
            "storageWriteOnly" -> {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                    // Scoped storage on Android 10+: write is implicitly allowed
                    // via MediaStore for app-specific files.
                    emptyList()
                } else {
                    listOf(Manifest.permission.WRITE_EXTERNAL_STORAGE)
                }
            }

            // ── Bluetooth ────────────────────────────────────────────────
            "bluetooth" -> {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                    listOf(Manifest.permission.BLUETOOTH_CONNECT)
                } else {
                    // Pre-31: Bluetooth permissions are normal permissions.
                    emptyList()
                }
            }

            // ── Phone ────────────────────────────────────────────────────
            "phone" -> listOf(Manifest.permission.CALL_PHONE)

            // ── SMS ──────────────────────────────────────────────────────
            "sms" -> listOf(Manifest.permission.SEND_SMS)

            // ── Sensors ──────────────────────────────────────────────────
            "sensors" -> listOf(Manifest.permission.BODY_SENSORS)

            // ── Speech ───────────────────────────────────────────────────
            "speech" -> listOf(Manifest.permission.RECORD_AUDIO)

            // ── Not supported on Android ─────────────────────────────────
            "reminders",
            "mediaLibrary",
            "appTrackingTransparency",
            "criticalAlerts",
            "accessibilityFeatures" -> null

            else -> null
        }
    }

    /**
     * Returns the primary Android permission string for a cross_permissions
     * [permissionName]. This is used for single-permission requests.
     *
     * For multi-permission groups (e.g., contacts = READ + WRITE), returns
     * the first permission in the list.
     *
     * @return The primary permission string, or `null` if not supported.
     */
    fun toPrimaryAndroidPermission(permissionName: String): String? {
        return toAndroidPermissions(permissionName)?.firstOrNull()
    }

    /**
     * Returns `true` if the given permission requires no runtime request on the
     * current API level (either because it's a normal permission, handled by
     * scoped storage, or implicitly granted).
     */
    fun isAutoGranted(permissionName: String): Boolean {
        val permissions = toAndroidPermissions(permissionName)
        // null = not supported; emptyList = auto-granted
        return permissions != null && permissions.isEmpty()
    }

    /**
     * Returns `true` if the given permission is not supported on Android at all.
     */
    fun isUnsupported(permissionName: String): Boolean {
        return toAndroidPermissions(permissionName) == null
    }
}
