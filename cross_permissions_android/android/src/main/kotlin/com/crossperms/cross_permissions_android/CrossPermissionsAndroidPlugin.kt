package com.crossperms.cross_permissions_android

import android.app.Activity
import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler

/**
 * CrossPermissionsAndroidPlugin
 *
 * Main plugin entry point that implements [FlutterPlugin], [MethodCallHandler],
 * and [ActivityAware]. Manages the [MethodChannel] and [EventChannel] lifecycle
 * and delegates permission operations to [PermissionManager].
 */
class CrossPermissionsAndroidPlugin : FlutterPlugin, MethodCallHandler, ActivityAware {

    companion object {
        private const val METHOD_CHANNEL = "com.crossperms/permissions"
        private const val EVENT_CHANNEL = "com.crossperms/permissions/status"
    }

    private lateinit var methodChannel: MethodChannel
    private lateinit var eventChannel: EventChannel
    private var permissionManager: PermissionManager? = null
    private var statusStreamHandler: PermissionStatusStreamHandler? = null

    // ── FlutterPlugin ────────────────────────────────────────────────────

    override fun onAttachedToEngine(@NonNull binding: FlutterPlugin.FlutterPluginBinding) {
        methodChannel = MethodChannel(binding.binaryMessenger, METHOD_CHANNEL)
        methodChannel.setMethodCallHandler(this)

        statusStreamHandler = PermissionStatusStreamHandler()
        eventChannel = EventChannel(binding.binaryMessenger, EVENT_CHANNEL)
        eventChannel.setStreamHandler(statusStreamHandler)
    }

    override fun onDetachedFromEngine(@NonNull binding: FlutterPlugin.FlutterPluginBinding) {
        methodChannel.setMethodCallHandler(null)
        eventChannel.setStreamHandler(null)
        statusStreamHandler = null
    }

    // ── ActivityAware ────────────────────────────────────────────────────

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        val activity = binding.activity
        validateActivity(activity)
        permissionManager = PermissionManager(activity as FlutterFragmentActivity, binding)
        statusStreamHandler?.attach(activity, permissionManager!!)
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        onAttachedToActivity(binding)
    }

    override fun onDetachedFromActivity() {
        statusStreamHandler?.detach()
        permissionManager?.dispose()
        permissionManager = null
    }

    override fun onDetachedFromActivityForConfigChanges() {
        onDetachedFromActivity()
    }

    // ── MethodCallHandler ────────────────────────────────────────────────

    override fun onMethodCall(@NonNull call: MethodCall, @NonNull result: MethodChannel.Result) {
        val manager = permissionManager
        if (manager == null) {
            result.error(
                "NO_ACTIVITY",
                "cross_permissions requires an attached Activity. " +
                    "This usually means the plugin was called before the Activity was " +
                    "attached or after it was detached. Make sure your Activity extends " +
                    "FlutterFragmentActivity.",
                null
            )
            return
        }

        when (call.method) {
            "checkPermission" -> {
                val permission = call.argument<String>("permission")
                if (permission == null) {
                    result.error("INVALID_ARGS", "Missing 'permission' argument.", null)
                    return
                }
                manager.checkPermission(permission, result)
            }

            "requestPermission" -> {
                val permission = call.argument<String>("permission")
                if (permission == null) {
                    result.error("INVALID_ARGS", "Missing 'permission' argument.", null)
                    return
                }
                manager.requestPermission(permission, result)
            }

            "requestPermissions" -> {
                val permissions = call.argument<List<String>>("permissions")
                if (permissions == null || permissions.isEmpty()) {
                    result.error(
                        "INVALID_ARGS",
                        "Missing or empty 'permissions' argument.",
                        null
                    )
                    return
                }
                manager.requestPermissions(permissions, result)
            }

            "openSettings" -> {
                manager.openSettings(result)
            }

            "shouldShowRationale" -> {
                val permission = call.argument<String>("permission")
                if (permission == null) {
                    result.error("INVALID_ARGS", "Missing 'permission' argument.", null)
                    return
                }
                manager.shouldShowRationale(permission, result)
            }

            "getLocationAccuracy" -> {
                manager.getLocationAccuracy(result)
            }

            "requestTemporaryPreciseLocation" -> {
                // Android does not support iOS-style temporary precise location.
                // Return the current location permission status.
                manager.getLocationAccuracyAsPermissionStatus(result)
            }

            else -> {
                result.notImplemented()
            }
        }
    }

    // ── Helpers ──────────────────────────────────────────────────────────

    /**
     * Validates that the host activity is a [FlutterFragmentActivity].
     *
     * This is required because [ActivityResultContracts] needs
     * [ComponentActivity] (which [FlutterFragmentActivity] extends), and the
     * older [FlutterActivity] does not provide this.
     */
    private fun validateActivity(activity: Activity) {
        if (activity !is FlutterFragmentActivity) {
            throw IllegalStateException(
                "cross_permissions_android requires your MainActivity to extend " +
                    "FlutterFragmentActivity instead of FlutterActivity.\n\n" +
                    "To fix this, update your MainActivity:\n" +
                    "  import io.flutter.embedding.android.FlutterFragmentActivity\n\n" +
                    "  class MainActivity : FlutterFragmentActivity() {\n" +
                    "  }\n\n" +
                    "Current activity class: ${activity.javaClass.name}"
            )
        }
    }
}
