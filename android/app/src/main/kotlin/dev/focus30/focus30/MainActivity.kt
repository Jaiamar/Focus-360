package dev.focus30.focus30

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import android.content.Intent
import android.provider.Settings

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "focus360/instagram_usage")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "hasUsageAccess" -> result.success(InstagramUsageMonitor.hasAccess(this))
                    "installedApps" -> result.success(InstagramUsageMonitor.installedApps(this))
                    "openUsageSettings" -> {
                        try {
                            startActivity(Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS))
                            result.success(null)
                        } catch (error: Exception) {
                            result.error("settings_unavailable", "Usage Access settings could not be opened.", null)
                        }
                    }
                    "configure" -> {
                        val enabled = call.argument<Boolean>("enabled") ?: false
                        val limit = call.argument<Int>("limitMinutes") ?: 60
                        val packageName = call.argument<String>("packageName") ?: "com.instagram.android"
                        val appName = call.argument<String>("appName") ?: "Instagram"
                        if (limit != 30 && limit != 60) {
                            result.error("invalid_limit", "Choose 30 or 60 minutes.", null)
                        } else {
                            InstagramUsageMonitor.configure(this, enabled, limit, packageName, appName)
                            result.success(null)
                        }
                    }
                    "minutesToday" -> {
                        Thread {
                            val packageName = call.argument<String>("packageName") ?: "com.instagram.android"
                            val minutes = InstagramUsageMonitor.minutesToday(this, packageName)
                            runOnUiThread { result.success(minutes) }
                        }.start()
                    }
                    "checkNow" -> {
                        InstagramUsageMonitor.checkNow(this)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
