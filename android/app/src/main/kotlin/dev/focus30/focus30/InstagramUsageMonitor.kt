package dev.focus30.focus30

import android.Manifest
import android.app.AppOpsManager
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Process
import android.os.UserManager
import androidx.core.app.NotificationCompat
import androidx.core.content.ContextCompat
import androidx.work.ExistingPeriodicWorkPolicy
import androidx.work.ExistingWorkPolicy
import androidx.work.OneTimeWorkRequestBuilder
import androidx.work.PeriodicWorkRequestBuilder
import androidx.work.Worker
import androidx.work.WorkerParameters
import androidx.work.WorkManager
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale
import java.util.concurrent.TimeUnit
import org.json.JSONArray
import org.json.JSONObject

internal object InstagramUsageMonitor {
    private const val preferencesName = "focus360_instagram_alerts"
    private const val workName = "focus360_instagram_check"
    private const val immediateWorkName = "focus360_instagram_check_now"
    private const val channelId = "distraction_time_v2"
    private const val notificationId = 36010
    private const val instagramPackage = "com.instagram.android"

    fun installedApps(context: Context): List<Map<String, String>> {
        val intent = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER)
        return context.packageManager.queryIntentActivities(intent, 0)
            .filter { it.activityInfo.packageName != context.packageName }
            .map { mapOf("package" to it.activityInfo.packageName,
                "name" to it.loadLabel(context.packageManager).toString()) }
            .distinctBy { it["package"] }
            .sortedBy { it["name"]?.lowercase(Locale.getDefault()) }
    }

    fun hasAccess(context: Context): Boolean {
        val appOps = context.getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
        return appOps.checkOpNoThrow(
            AppOpsManager.OPSTR_GET_USAGE_STATS,
            Process.myUid(),
            context.packageName,
        ) == AppOpsManager.MODE_ALLOWED
    }

    private fun selectedApps(context: Context): List<Pair<String, String>> {
        val preferences = context.getSharedPreferences(preferencesName, Context.MODE_PRIVATE)
        val stored = preferences.getString("apps", null)
        if (stored == null) return listOf(Pair(
            preferences.getString("package_name", instagramPackage) ?: instagramPackage,
            preferences.getString("app_name", "Instagram") ?: "Instagram"))
        val array = JSONArray(stored)
        return (0 until array.length()).map { i ->
            val item = array.getJSONObject(i)
            Pair(item.getString("package"), item.getString("name"))
        }
    }

    fun configure(context: Context, enabled: Boolean, limitMinutes: Int, apps: List<Map<String, String>>) {
        val preferences = context.getSharedPreferences(preferencesName, Context.MODE_PRIVATE)
        val installed = installedApps(context).mapNotNull { it["package"] }.toSet()
        require(apps.size <= 30 && apps.map { it["package"] }.distinct().size == apps.size &&
            apps.all { it["package"] in installed && !it["name"].isNullOrBlank() }) {
            "Choose installed apps."
        }
        val json = JSONArray()
        apps.forEach { app -> json.put(JSONObject().put("package", app["package"])
            .put("name", app["name"]!!.take(80))) }
        val stored = json.toString()
        val changed = preferences.getBoolean("enabled", false) != enabled ||
            preferences.getInt("limit_minutes", 60) != limitMinutes ||
            preferences.getString("apps", null) != stored
        preferences.edit()
            .putBoolean("enabled", enabled)
            .putInt("limit_minutes", limitMinutes)
            .putString("apps", stored)
            .apply()
        if (changed) {
            preferences.all.keys.filter { it.startsWith("last_alert_") }.forEach {
                preferences.edit().remove(it).apply()
            }
        }
        val manager = WorkManager.getInstance(context)
        if (enabled) {
            val work = PeriodicWorkRequestBuilder<InstagramUsageWorker>(15, TimeUnit.MINUTES).build()
            manager.enqueueUniquePeriodicWork(workName, ExistingPeriodicWorkPolicy.KEEP, work)
            if (changed) checkNow(context)
        } else {
            manager.cancelUniqueWork(workName)
            manager.cancelUniqueWork(immediateWorkName)
            val notifications = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            apps.forEach { notifications.cancel(notificationIdFor(it["package"]!!)) }
            preferences.edit().remove("last_alert_day").apply()
        }
    }

    fun checkNow(context: Context) {
        val work = OneTimeWorkRequestBuilder<InstagramUsageWorker>().build()
        WorkManager.getInstance(context)
            .enqueueUniqueWork(immediateWorkName, ExistingWorkPolicy.REPLACE, work)
    }

    fun minutesToday(context: Context, packageName: String = instagramPackage): Int {
        if (!hasAccess(context)) return 0
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R &&
            !(context.getSystemService(Context.USER_SERVICE) as UserManager).isUserUnlocked
        ) return 0
        val now = System.currentTimeMillis()
        val calendar = Calendar.getInstance().apply {
            set(Calendar.HOUR_OF_DAY, 0)
            set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
        }
        val midnight = calendar.timeInMillis
        // Include yesterday so a session crossing midnight is counted from midnight.
        val events = (context.getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager)
            .queryEvents(midnight - TimeUnit.DAYS.toMillis(1), now) ?: return 0
        val event = UsageEvents.Event()
        var activeSince: Long? = null
        var totalMillis = 0L
        while (events.hasNextEvent()) {
            events.getNextEvent(event)
            when (event.eventType) {
                UsageEvents.Event.MOVE_TO_FOREGROUND -> {
                    if (event.packageName == packageName) {
                        if (activeSince == null) activeSince = event.timeStamp
                    } else if (activeSince != null) {
                        totalMillis += (event.timeStamp - maxOf(activeSince, midnight)).coerceAtLeast(0)
                        activeSince = null
                    }
                }
                UsageEvents.Event.MOVE_TO_BACKGROUND -> {
                    if (event.packageName == packageName && activeSince != null) {
                        totalMillis += (event.timeStamp - maxOf(activeSince, midnight)).coerceAtLeast(0)
                        activeSince = null
                    }
                }
            }
        }
        if (activeSince != null) totalMillis += (now - maxOf(activeSince, midnight)).coerceAtLeast(0)
        return (totalMillis / TimeUnit.MINUTES.toMillis(1)).toInt()
    }

    private fun notificationIdFor(packageName: String): Int =
        notificationId + (packageName.hashCode() and 0x3fffffff)

    fun alertIfNeeded(context: Context) {
        val preferences = context.getSharedPreferences(preferencesName, Context.MODE_PRIVATE)
        if (!preferences.getBoolean("enabled", false) || !hasAccess(context)) return
        if (Build.VERSION.SDK_INT >= 33 &&
            ContextCompat.checkSelfPermission(context, Manifest.permission.POST_NOTIFICATIONS) !=
            PackageManager.PERMISSION_GRANTED
        ) return
        val notifications = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        if (!notifications.areNotificationsEnabled()) return
        val limit = preferences.getInt("limit_minutes", 60)
        val day = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            notifications.createNotificationChannel(
                NotificationChannel(channelId, "Distraction app alerts", NotificationManager.IMPORTANCE_HIGH)
                    .apply { enableVibration(true) }
            )
        }
        val launch = context.packageManager.getLaunchIntentForPackage(context.packageName)
            ?: Intent(context, MainActivity::class.java)
        val pending = PendingIntent.getActivity(
            context, 0, launch, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        val label = if (limit == 30) "30 minutes" else "1 hour"
        selectedApps(context).forEach { (packageName, appName) ->
            val alertKey = "last_alert_$packageName"
            if (preferences.getString(alertKey, null) == day || minutesToday(context, packageName) < limit) return@forEach
            val notification = NotificationCompat.Builder(context, channelId)
                .setSmallIcon(R.drawable.ic_notification)
                .setPriority(NotificationCompat.PRIORITY_HIGH)
                .setContentTitle("$appName time check")
                .setContentText("You have used $appName for at least $label today.")
                .setContentIntent(pending)
                .setAutoCancel(true)
                .setVisibility(NotificationCompat.VISIBILITY_PRIVATE)
                .build()
            notifications.notify(notificationIdFor(packageName), notification)
            preferences.edit().putString(alertKey, day).apply()
        }
    }
}

class InstagramUsageWorker(context: Context, parameters: WorkerParameters) : Worker(context, parameters) {
    override fun doWork(): Result {
        return try {
            InstagramUsageMonitor.alertIfNeeded(applicationContext)
            Result.success()
        } catch (_: Exception) {
            Result.retry()
        }
    }
}
