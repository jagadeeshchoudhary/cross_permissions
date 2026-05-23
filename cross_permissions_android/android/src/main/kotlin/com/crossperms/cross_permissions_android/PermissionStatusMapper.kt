package com.crossperms.cross_permissions_android

import android.app.Activity
import android.content.pm.PackageManager
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat

/**
 * Maps Android permission check results to cross_permissions
 * [PermissionStatus] strings.
 *
 * Uses [shouldShowRequestPermissionRationale] and SharedPreferences tracking
 * of whether a permission has been asked before to distinguish between:
 *
 * - `notDetermined` – Never asked, no prior interaction.
 * - `granted` – Permission is currently granted.
 * - `denied` – Denied but can be re-asked (rationale should be shown).
 * - `permanentlyDenied` – Denied with "Don't ask again" or denied twice+
 *   without rationale. User must go to settings.
 */
object PermissionStatusMapper {

    /** Status string constants matching the Dart [PermissionStatus] enum. */
    const val GRANTED = "granted"
    const val DENIED = "denied"
    const val PERMANENTLY_DENIED = "permanentlyDenied"
    const val NOT_DETERMINED = "notDetermined"

    /**
     * Determines the current status of [androidPermission] in the given
     * [activity].
     *
     * @param activity The current activity (needed for rationale checks).
     * @param androidPermission The Android manifest permission string.
     * @param hasAskedBefore Whether the plugin has previously requested this
     *   permission (tracked in SharedPreferences).
     * @return A status string matching a Dart [PermissionStatus] value.
     */
    fun getStatus(
        activity: Activity,
        androidPermission: String,
        hasAskedBefore: Boolean
    ): String {
        val isGranted = ContextCompat.checkSelfPermission(
            activity,
            androidPermission
        ) == PackageManager.PERMISSION_GRANTED

        if (isGranted) {
            return GRANTED
        }

        val shouldShowRationale = ActivityCompat.shouldShowRequestPermissionRationale(
            activity,
            androidPermission
        )

        return when {
            // System says we should show rationale → user denied once but
            // didn't check "Don't ask again"
            shouldShowRationale -> DENIED

            // We've asked before but rationale is false and not granted →
            // user checked "Don't ask again" or denied twice+ on some OEMs
            hasAskedBefore -> PERMANENTLY_DENIED

            // Never asked before
            else -> NOT_DETERMINED
        }
    }

    /**
     * Determines the status after a permission request result.
     *
     * @param activity The current activity.
     * @param androidPermission The Android manifest permission string.
     * @param isGranted Whether the request result indicated the permission
     *   was granted.
     * @return A status string matching a Dart [PermissionStatus] value.
     */
    fun getStatusAfterRequest(
        activity: Activity,
        androidPermission: String,
        isGranted: Boolean
    ): String {
        if (isGranted) {
            return GRANTED
        }

        val shouldShowRationale = ActivityCompat.shouldShowRequestPermissionRationale(
            activity,
            androidPermission
        )

        return if (shouldShowRationale) {
            // User denied but didn't check "Don't ask again"
            DENIED
        } else {
            // User denied with "Don't ask again" checked, or this is a
            // second+ denial on some OEM devices
            PERMANENTLY_DENIED
        }
    }
}
