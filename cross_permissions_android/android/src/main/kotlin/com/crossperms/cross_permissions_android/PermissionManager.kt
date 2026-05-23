package com.crossperms.cross_permissions_android

import android.Manifest
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import androidx.activity.result.ActivityResultLauncher
import androidx.activity.result.contract.ActivityResultContracts
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodChannel

/**
 * Manages all permission operations using Android's Activity Result APIs.
 *
 * Registers [ActivityResultLauncher]s for single and multiple permission
 * requests and uses [SharedPreferences] to track whether each permission
 * has been requested before (needed for permanently-denied detection).
 */
class PermissionManager(
    private val activity: FlutterFragmentActivity,
    private val binding: ActivityPluginBinding
) {

    companion object {
        private const val PREFS_NAME = "cross_permissions_prefs"
        private const val KEY_PREFIX_ASKED = "asked_"
    }

    private val prefs: SharedPreferences =
        activity.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

    // ── Activity Result Launchers ────────────────────────────────────────

    /**
     * Pending result for a single permission request.
     * Set before launching the request, cleared when the result arrives.
     */
    private var pendingSingleResult: MethodChannel.Result? = null
    private var pendingSinglePermission: String? = null
    private var pendingSinglePermissionName: String? = null

    /**
     * Pending result for a multi-permission request.
     */
    private var pendingMultiResult: MethodChannel.Result? = null
    private var pendingMultiPermissionNames: List<String>? = null
    private var pendingMultiAndroidToName: Map<String, String>? = null

    private val singlePermissionLauncher: ActivityResultLauncher<String> =
        activity.registerForActivityResult(
            ActivityResultContracts.RequestPermission()
        ) { isGranted ->
            handleSingleResult(isGranted)
        }

    private val multiplePermissionLauncher: ActivityResultLauncher<Array<String>> =
        activity.registerForActivityResult(
            ActivityResultContracts.RequestMultiplePermissions()
        ) { results ->
            handleMultiResult(results)
        }

    // ── Public Methods ──────────────────────────────────────────────────

    /**
     * Checks the current status of [permissionName] without requesting it.
     */
    fun checkPermission(permissionName: String, result: MethodChannel.Result) {
        // Handle unsupported permissions
        if (PermissionMapper.isUnsupported(permissionName)) {
            result.error(
                "UNSUPPORTED_PERMISSION",
                "Permission '$permissionName' is not supported on Android. " +
                    "This permission may be iOS/macOS only.",
                null
            )
            return
        }

        // Handle auto-granted permissions (e.g., notifications on API < 33)
        if (PermissionMapper.isAutoGranted(permissionName)) {
            result.success(PermissionStatusMapper.GRANTED)
            return
        }

        // Handle special case: MANAGE_EXTERNAL_STORAGE
        if (permissionName == "storage" && Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            val status = if (android.os.Environment.isExternalStorageManager()) {
                PermissionStatusMapper.GRANTED
            } else {
                val hasAsked = hasAskedBefore(Manifest.permission.MANAGE_EXTERNAL_STORAGE)
                if (hasAsked) PermissionStatusMapper.PERMANENTLY_DENIED
                else PermissionStatusMapper.NOT_DETERMINED
            }
            result.success(status)
            return
        }

        val androidPermission = PermissionMapper.toPrimaryAndroidPermission(permissionName)
        if (androidPermission == null) {
            result.error(
                "UNSUPPORTED_PERMISSION",
                "Permission '$permissionName' could not be mapped to an " +
                    "Android permission.",
                null
            )
            return
        }

        val hasAsked = hasAskedBefore(androidPermission)
        val status = PermissionStatusMapper.getStatus(activity, androidPermission, hasAsked)
        result.success(status)
    }

    /**
     * Requests [permissionName] from the user.
     */
    fun requestPermission(permissionName: String, result: MethodChannel.Result) {
        // Handle unsupported permissions
        if (PermissionMapper.isUnsupported(permissionName)) {
            result.error(
                "UNSUPPORTED_PERMISSION",
                "Permission '$permissionName' is not supported on Android.",
                null
            )
            return
        }

        // Handle auto-granted permissions
        if (PermissionMapper.isAutoGranted(permissionName)) {
            result.success(PermissionStatusMapper.GRANTED)
            return
        }

        // Handle special case: MANAGE_EXTERNAL_STORAGE (requires intent)
        if (permissionName == "storage" && Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            markAsAsked(Manifest.permission.MANAGE_EXTERNAL_STORAGE)
            if (android.os.Environment.isExternalStorageManager()) {
                result.success(PermissionStatusMapper.GRANTED)
            } else {
                try {
                    val intent = Intent(Settings.ACTION_MANAGE_APP_ALL_FILES_ACCESS_PERMISSION)
                    intent.data = Uri.fromParts("package", activity.packageName, null)
                    activity.startActivity(intent)
                    // User has to come back from settings; we can't get result directly.
                    // Return notDetermined; the app should re-check on resume.
                    result.success(PermissionStatusMapper.NOT_DETERMINED)
                } catch (e: Exception) {
                    result.error(
                        "SETTINGS_ERROR",
                        "Could not open MANAGE_EXTERNAL_STORAGE settings: ${e.message}",
                        null
                    )
                }
            }
            return
        }

        val androidPermissions = PermissionMapper.toAndroidPermissions(permissionName)
        if (androidPermissions == null || androidPermissions.isEmpty()) {
            result.error(
                "UNSUPPORTED_PERMISSION",
                "Permission '$permissionName' could not be mapped to an " +
                    "Android permission for request.",
                null
            )
            return
        }

        if (pendingSingleResult != null) {
            result.error(
                "CONCURRENT_REQUEST",
                "Another single permission request is already in progress. " +
                    "Wait for it to complete before requesting another.",
                null
            )
            return
        }

        // If the permission group has multiple Android permissions, use multi-launcher
        if (androidPermissions.size > 1) {
            requestMultipleAndroidPermissions(permissionName, androidPermissions, result)
            return
        }

        val androidPermission = androidPermissions.first()

        // Check if already granted
        if (ContextCompat.checkSelfPermission(activity, androidPermission)
            == PackageManager.PERMISSION_GRANTED
        ) {
            result.success(PermissionStatusMapper.GRANTED)
            return
        }

        // Launch the request
        pendingSingleResult = result
        pendingSinglePermission = androidPermission
        pendingSinglePermissionName = permissionName
        markAsAsked(androidPermission)
        singlePermissionLauncher.launch(androidPermission)
    }

    /**
     * Requests multiple permissions at once.
     */
    fun requestPermissions(permissionNames: List<String>, result: MethodChannel.Result) {
        if (pendingMultiResult != null) {
            result.error(
                "CONCURRENT_REQUEST",
                "Another multi-permission request is already in progress.",
                null
            )
            return
        }

        val resultMap = mutableMapOf<String, String>()
        val toRequest = mutableListOf<String>()
        val androidToName = mutableMapOf<String, String>()

        for (name in permissionNames) {
            if (PermissionMapper.isUnsupported(name)) {
                // Unsupported permissions default to notDetermined
                resultMap[name] = PermissionStatusMapper.NOT_DETERMINED
                continue
            }

            if (PermissionMapper.isAutoGranted(name)) {
                resultMap[name] = PermissionStatusMapper.GRANTED
                continue
            }

            // Special case: MANAGE_EXTERNAL_STORAGE
            if (name == "storage" && Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                resultMap[name] = if (android.os.Environment.isExternalStorageManager()) {
                    PermissionStatusMapper.GRANTED
                } else {
                    PermissionStatusMapper.NOT_DETERMINED
                }
                continue
            }

            val androidPermissions = PermissionMapper.toAndroidPermissions(name)
            if (androidPermissions != null) {
                for (ap in androidPermissions) {
                    if (ContextCompat.checkSelfPermission(activity, ap)
                        != PackageManager.PERMISSION_GRANTED
                    ) {
                        toRequest.add(ap)
                        androidToName[ap] = name
                        markAsAsked(ap)
                    } else {
                        // Already granted, but might be set later if another
                        // permission in the group isn't granted
                        if (!resultMap.containsKey(name)) {
                            resultMap[name] = PermissionStatusMapper.GRANTED
                        }
                    }
                }
            } else {
                resultMap[name] = PermissionStatusMapper.NOT_DETERMINED
            }
        }

        if (toRequest.isEmpty()) {
            // All permissions already resolved
            result.success(resultMap)
            return
        }

        pendingMultiResult = result
        pendingMultiPermissionNames = permissionNames
        pendingMultiAndroidToName = androidToName

        multiplePermissionLauncher.launch(toRequest.toTypedArray())
    }

    /**
     * Returns whether the app should show a rationale for [permissionName].
     */
    fun shouldShowRationale(permissionName: String, result: MethodChannel.Result) {
        val androidPermission = PermissionMapper.toPrimaryAndroidPermission(permissionName)
        if (androidPermission == null) {
            result.success(false)
            return
        }
        val shouldShow = ActivityCompat.shouldShowRequestPermissionRationale(
            activity, androidPermission
        )
        result.success(shouldShow)
    }

    /**
     * Opens the application's system settings page.
     */
    fun openSettings(result: MethodChannel.Result) {
        try {
            val intent = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                data = Uri.fromParts("package", activity.packageName, null)
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            activity.startActivity(intent)
            result.success(true)
        } catch (e: Exception) {
            result.error(
                "SETTINGS_ERROR",
                "Could not open app settings: ${e.message}",
                null
            )
        }
    }

    /**
     * Returns the current location accuracy level.
     *
     * - If ACCESS_FINE_LOCATION is granted → "precise"
     * - If only ACCESS_COARSE_LOCATION is granted → "reduced"
     * - If neither → "reduced" (default when no location access)
     */
    fun getLocationAccuracy(result: MethodChannel.Result) {
        val hasFine = ContextCompat.checkSelfPermission(
            activity, Manifest.permission.ACCESS_FINE_LOCATION
        ) == PackageManager.PERMISSION_GRANTED

        result.success(if (hasFine) "precise" else "reduced")
    }

    /**
     * Returns the current location permission status as a PermissionStatus
     * string. Used for the requestTemporaryPreciseLocation method, which is
     * not supported on Android (iOS 14+ only).
     */
    fun getLocationAccuracyAsPermissionStatus(result: MethodChannel.Result) {
        val hasFine = ContextCompat.checkSelfPermission(
            activity, Manifest.permission.ACCESS_FINE_LOCATION
        ) == PackageManager.PERMISSION_GRANTED

        val hasCoarse = ContextCompat.checkSelfPermission(
            activity, Manifest.permission.ACCESS_COARSE_LOCATION
        ) == PackageManager.PERMISSION_GRANTED

        val status = when {
            hasFine -> PermissionStatusMapper.GRANTED
            hasCoarse -> PermissionStatusMapper.GRANTED
            else -> {
                val hasAsked = hasAskedBefore(Manifest.permission.ACCESS_FINE_LOCATION)
                PermissionStatusMapper.getStatus(
                    activity,
                    Manifest.permission.ACCESS_FINE_LOCATION,
                    hasAsked
                )
            }
        }
        result.success(status)
    }

    /**
     * Checks the current status of [permissionName] and returns it as a
     * status string. Used by [PermissionStatusStreamHandler] for re-checking
     * when the app resumes.
     */
    fun checkPermissionStatus(permissionName: String): String {
        if (PermissionMapper.isUnsupported(permissionName)) {
            return PermissionStatusMapper.NOT_DETERMINED
        }
        if (PermissionMapper.isAutoGranted(permissionName)) {
            return PermissionStatusMapper.GRANTED
        }
        if (permissionName == "storage" && Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            return if (android.os.Environment.isExternalStorageManager()) {
                PermissionStatusMapper.GRANTED
            } else {
                val hasAsked = hasAskedBefore(Manifest.permission.MANAGE_EXTERNAL_STORAGE)
                if (hasAsked) PermissionStatusMapper.PERMANENTLY_DENIED
                else PermissionStatusMapper.NOT_DETERMINED
            }
        }
        val androidPermission = PermissionMapper.toPrimaryAndroidPermission(permissionName)
            ?: return PermissionStatusMapper.NOT_DETERMINED
        val hasAsked = hasAskedBefore(androidPermission)
        return PermissionStatusMapper.getStatus(activity, androidPermission, hasAsked)
    }

    /**
     * Cleans up the launchers. Called when the activity is detached.
     */
    fun dispose() {
        try {
            singlePermissionLauncher.unregister()
        } catch (_: Exception) {
            // May already be unregistered
        }
        try {
            multiplePermissionLauncher.unregister()
        } catch (_: Exception) {
            // May already be unregistered
        }
        pendingSingleResult = null
        pendingSinglePermission = null
        pendingSinglePermissionName = null
        pendingMultiResult = null
        pendingMultiPermissionNames = null
        pendingMultiAndroidToName = null
    }

    // ── Private Helpers ─────────────────────────────────────────────────

    private fun handleSingleResult(isGranted: Boolean) {
        val result = pendingSingleResult ?: return
        val androidPermission = pendingSinglePermission ?: return

        val status = PermissionStatusMapper.getStatusAfterRequest(
            activity, androidPermission, isGranted
        )
        result.success(status)

        pendingSingleResult = null
        pendingSinglePermission = null
        pendingSinglePermissionName = null
    }

    private fun handleMultiResult(results: Map<String, Boolean>) {
        val result = pendingMultiResult ?: return
        val androidToName = pendingMultiAndroidToName ?: return
        val permissionNames = pendingMultiPermissionNames ?: return

        val statusMap = mutableMapOf<String, String>()

        // First, populate auto-granted and already-resolved statuses
        for (name in permissionNames) {
            if (PermissionMapper.isUnsupported(name)) {
                statusMap[name] = PermissionStatusMapper.NOT_DETERMINED
            } else if (PermissionMapper.isAutoGranted(name)) {
                statusMap[name] = PermissionStatusMapper.GRANTED
            } else if (name == "storage" && Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                statusMap[name] = if (android.os.Environment.isExternalStorageManager()) {
                    PermissionStatusMapper.GRANTED
                } else {
                    PermissionStatusMapper.NOT_DETERMINED
                }
            }
        }

        // Process actual request results
        for ((androidPermission, isGranted) in results) {
            val name = androidToName[androidPermission] ?: continue
            val status = PermissionStatusMapper.getStatusAfterRequest(
                activity, androidPermission, isGranted
            )

            // For multi-permission groups (contacts, calendar), use the most
            // restrictive status
            val existingStatus = statusMap[name]
            if (existingStatus == null || isMoreRestrictive(status, existingStatus)) {
                statusMap[name] = status
            }
        }

        // Fill in any permissions that were already granted (not in the request)
        for (name in permissionNames) {
            if (!statusMap.containsKey(name)) {
                val androidPermissions = PermissionMapper.toAndroidPermissions(name)
                if (androidPermissions != null && androidPermissions.isNotEmpty()) {
                    val allGranted = androidPermissions.all { ap ->
                        ContextCompat.checkSelfPermission(activity, ap) ==
                            PackageManager.PERMISSION_GRANTED
                    }
                    statusMap[name] = if (allGranted) {
                        PermissionStatusMapper.GRANTED
                    } else {
                        val primaryPermission = androidPermissions.first()
                        PermissionStatusMapper.getStatus(
                            activity, primaryPermission, hasAskedBefore(primaryPermission)
                        )
                    }
                } else {
                    statusMap[name] = PermissionStatusMapper.NOT_DETERMINED
                }
            }
        }

        result.success(statusMap)

        pendingMultiResult = null
        pendingMultiPermissionNames = null
        pendingMultiAndroidToName = null
    }

    /**
     * Helper for multi-permission groups: requests multiple Android
     * permissions that correspond to a single cross_permissions permission.
     */
    private fun requestMultipleAndroidPermissions(
        permissionName: String,
        androidPermissions: List<String>,
        result: MethodChannel.Result
    ) {
        if (pendingMultiResult != null) {
            result.error(
                "CONCURRENT_REQUEST",
                "Another multi-permission request is already in progress.",
                null
            )
            return
        }

        val androidToName = mutableMapOf<String, String>()
        val toRequest = mutableListOf<String>()

        for (ap in androidPermissions) {
            if (ContextCompat.checkSelfPermission(activity, ap)
                != PackageManager.PERMISSION_GRANTED
            ) {
                toRequest.add(ap)
                androidToName[ap] = permissionName
                markAsAsked(ap)
            }
        }

        if (toRequest.isEmpty()) {
            result.success(PermissionStatusMapper.GRANTED)
            return
        }

        pendingMultiResult = object : MethodChannel.Result {
            override fun success(resultValue: Any?) {
                // Extract the status for our permission name from the map
                @Suppress("UNCHECKED_CAST")
                val statusMap = resultValue as? Map<String, String>
                val status = statusMap?.get(permissionName) ?: PermissionStatusMapper.DENIED
                result.success(status)
            }

            override fun error(errorCode: String, errorMessage: String?, errorDetails: Any?) {
                result.error(errorCode, errorMessage, errorDetails)
            }

            override fun notImplemented() {
                result.notImplemented()
            }
        }
        pendingMultiPermissionNames = listOf(permissionName)
        pendingMultiAndroidToName = androidToName

        multiplePermissionLauncher.launch(toRequest.toTypedArray())
    }

    /**
     * Compares two status strings and returns true if [newStatus] is more
     * restrictive than [existingStatus].
     *
     * Restrictiveness order (most → least):
     * permanentlyDenied > denied > notDetermined > granted
     */
    private fun isMoreRestrictive(newStatus: String, existingStatus: String): Boolean {
        val order = mapOf(
            PermissionStatusMapper.GRANTED to 0,
            PermissionStatusMapper.NOT_DETERMINED to 1,
            PermissionStatusMapper.DENIED to 2,
            PermissionStatusMapper.PERMANENTLY_DENIED to 3,
        )
        return (order[newStatus] ?: 0) > (order[existingStatus] ?: 0)
    }

    private fun hasAskedBefore(androidPermission: String): Boolean {
        return prefs.getBoolean("$KEY_PREFIX_ASKED$androidPermission", false)
    }

    private fun markAsAsked(androidPermission: String) {
        prefs.edit().putBoolean("$KEY_PREFIX_ASKED$androidPermission", true).apply()
    }
}
