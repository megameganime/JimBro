package com.example.jim_bro

import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// Health Connect can only ask for permission from a fragment activity
class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "jim_bro/health").setMethodCallHandler { call, result ->
            when (call.method) {
                "openSettings" -> {
                    startActivity(Intent(healthConnectSettings))
                    result.success(null)
                }
                "appName" -> result.success(appName(call.arguments as String))
                else -> result.notImplemented()
            }
        }
    }

    // part of Android since version 14, before that an app
    private val healthConnectSettings =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            "android.health.connect.action.HEALTH_HOME_SETTINGS"
        } else {
            "androidx.health.ACTION_HEALTH_CONNECT_SETTINGS"
        }

    /** The name the user knows an app by, or null when it isn't installed any more. */
    private fun appName(id: String): String? =
        try {
            packageManager.getApplicationLabel(packageManager.getApplicationInfo(id, 0)).toString()
        } catch (_: PackageManager.NameNotFoundException) {
            null
        }
}
