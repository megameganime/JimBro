package com.example.jim_bro

import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.StandardMethodCodec
import java.io.File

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
                "ownId" -> result.success(packageName)
                "appName" -> result.success(appName(call.arguments as String))
                else -> result.notImplemented()
            }
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "jim_bro/updates").setMethodCallHandler { call, result ->
            when (call.method) {
                "install" -> {
                    install(File(call.arguments as String))
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
        // a folder can be on a slow card or in the cloud
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        MethodChannel(messenger, "jim_bro/backups", StandardMethodCodec.INSTANCE, messenger.makeBackgroundTaskQueue())
            .setMethodCallHandler(BackupFolder(applicationContext.contentResolver))
    }

    /** Opens Android's installer, which asks the user, and also for the permission to install if it is missing. */
    private fun install(apk: File) {
        startActivity(
            Intent(Intent.ACTION_VIEW)
                .setDataAndType(FileProvider.getUriForFile(this, "$packageName.updates", apk), "application/vnd.android.package-archive")
                .addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION),
        )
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
