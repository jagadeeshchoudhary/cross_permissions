package com.crossperms.cross_permissions_android

import android.app.Activity
import android.app.Application
import android.os.Bundle
import io.flutter.plugin.common.EventChannel

/**
 * [EventChannel.StreamHandler] that monitors permission status changes by
 * listening for [Activity.onResume] via [Application.ActivityLifecycleCallbacks].
 *
 * When the user navigates to system settings and changes a permission, this
 * handler detects the app resume and re-checks the monitored permission,
 * emitting the new status to the Dart side if it has changed.
 */
class PermissionStatusStreamHandler : EventChannel.StreamHandler {

    private var activity: Activity? = null
    private var permissionManager: PermissionManager? = null
    private var eventSink: EventChannel.EventSink? = null
    private var monitoredPermission: String? = null
    private var lastEmittedStatus: String? = null
    private var lifecycleCallbacks: Application.ActivityLifecycleCallbacks? = null

    /**
     * Attaches this handler to the given [activity] and [permissionManager].
     * Called when the plugin is attached to an activity.
     */
    fun attach(activity: Activity, permissionManager: PermissionManager) {
        this.activity = activity
        this.permissionManager = permissionManager
    }

    /**
     * Detaches from the current activity. Cleans up lifecycle callbacks.
     */
    fun detach() {
        unregisterLifecycleCallbacks()
        activity = null
        permissionManager = null
    }

    // ── EventChannel.StreamHandler ──────────────────────────────────────

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        eventSink = events

        // Parse the permission name from the arguments
        @Suppress("UNCHECKED_CAST")
        val args = arguments as? Map<String, Any>
        monitoredPermission = args?.get("permission") as? String

        if (monitoredPermission == null) {
            events?.error(
                "INVALID_ARGS",
                "Permission status stream requires a 'permission' argument.",
                null
            )
            return
        }

        // Emit the current status immediately
        emitCurrentStatus()

        // Register lifecycle callbacks to detect when the user returns from
        // system settings
        registerLifecycleCallbacks()
    }

    override fun onCancel(arguments: Any?) {
        unregisterLifecycleCallbacks()
        eventSink = null
        monitoredPermission = null
        lastEmittedStatus = null
    }

    // ── Private Helpers ─────────────────────────────────────────────────

    private fun emitCurrentStatus() {
        val manager = permissionManager ?: return
        val permission = monitoredPermission ?: return
        val sink = eventSink ?: return

        val status = manager.checkPermissionStatus(permission)

        // Only emit if the status has changed (or this is the first emission)
        if (status != lastEmittedStatus) {
            lastEmittedStatus = status
            sink.success(status)
        }
    }

    private fun registerLifecycleCallbacks() {
        val currentActivity = activity ?: return

        // Don't register twice
        if (lifecycleCallbacks != null) return

        lifecycleCallbacks = object : Application.ActivityLifecycleCallbacks {
            override fun onActivityResumed(resumedActivity: Activity) {
                // Only react to our activity's resume
                if (resumedActivity == currentActivity) {
                    emitCurrentStatus()
                }
            }

            // Required overrides — no-op implementations
            override fun onActivityCreated(activity: Activity, savedInstanceState: Bundle?) {}
            override fun onActivityStarted(activity: Activity) {}
            override fun onActivityPaused(activity: Activity) {}
            override fun onActivityStopped(activity: Activity) {}
            override fun onActivitySaveInstanceState(activity: Activity, outState: Bundle) {}
            override fun onActivityDestroyed(activity: Activity) {}
        }

        currentActivity.application.registerActivityLifecycleCallbacks(lifecycleCallbacks)
    }

    private fun unregisterLifecycleCallbacks() {
        val currentActivity = activity ?: return
        val callbacks = lifecycleCallbacks ?: return

        currentActivity.application.unregisterActivityLifecycleCallbacks(callbacks)
        lifecycleCallbacks = null
    }
}
