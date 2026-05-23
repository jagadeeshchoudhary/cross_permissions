/// All supported permission types across platforms.
///
/// Not all permissions are available on every platform. Requesting an
/// unsupported permission will return [PermissionStatus.granted] or throw
/// a helpful error depending on the platform implementation.
enum Permission {
  // ── Camera & Microphone ──────────────────────────────────────────────
  /// Access to the device camera.
  camera,

  /// Access to the device microphone.
  microphone,

  // ── Photos / Media ───────────────────────────────────────────────────
  /// Full read-write access to the photo library.
  photos,

  /// Write-only access to the photo library (iOS: add photos without reading).
  photosAddOnly,

  // ── Location ─────────────────────────────────────────────────────────
  /// Location access (defaults to "when in use" on platforms that distinguish).
  location,

  /// Location access at all times (background).
  locationAlways,

  /// Location access only while the app is in use.
  locationWhenInUse,

  // ── Notifications ────────────────────────────────────────────────────
  /// Permission to send notifications.
  notification,

  // ── Contacts ─────────────────────────────────────────────────────────
  /// Full read-write access to contacts.
  contacts,

  /// Read-only access to contacts.
  contactsReadOnly,

  /// Write-only access to contacts.
  contactsWriteOnly,

  // ── Calendar ─────────────────────────────────────────────────────────
  /// Full read-write access to the calendar.
  calendar,

  /// Read-only access to the calendar.
  calendarReadOnly,

  /// Write-only access to the calendar.
  calendarWriteOnly,

  // ── Reminders (iOS/macOS) ────────────────────────────────────────────
  /// Access to reminders.
  reminders,

  // ── Storage ──────────────────────────────────────────────────────────
  /// Full storage access (Android: MANAGE_EXTERNAL_STORAGE).
  storage,

  /// Read-only storage access (Android: READ_EXTERNAL_STORAGE / READ_MEDIA_*).
  storageReadOnly,

  /// Write-only storage access (Android: WRITE_EXTERNAL_STORAGE).
  storageWriteOnly,

  // ── Bluetooth ────────────────────────────────────────────────────────
  /// Bluetooth scan/connect access.
  bluetooth,

  // ── Speech Recognition ───────────────────────────────────────────────
  /// Speech recognition access.
  speech,

  // ── Media Library ────────────────────────────────────────────────────
  /// Access to the media library (e.g., Apple Music on iOS).
  mediaLibrary,

  // ── Sensors ──────────────────────────────────────────────────────────
  /// Access to body sensors (e.g., accelerometer, gyroscope).
  sensors,

  // ── Phone ────────────────────────────────────────────────────────────
  /// Phone call permission (Android).
  phone,

  // ── SMS ──────────────────────────────────────────────────────────────
  /// SMS permission (Android).
  sms,

  // ── App Tracking Transparency (iOS) ──────────────────────────────────
  /// App tracking transparency (iOS 14+).
  appTrackingTransparency,

  // ── Critical Alerts (iOS) ────────────────────────────────────────────
  /// Critical alerts that bypass Do Not Disturb (iOS).
  criticalAlerts,

  // ── Accessibility ────────────────────────────────────────────────────
  /// Accessibility features permission.
  accessibilityFeatures,
}
