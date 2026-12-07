package uz.vasl.app

import android.app.Activity
import android.app.ActivityManager
import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.ActivityNotFoundException
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.media.AudioManager
import android.media.RingtoneManager
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import org.json.JSONObject

internal const val reminderRequestCode = 52
private const val fajrWakeUpId = "vasl.prayer.wake-up.fajr"

internal class PrayerReminderAlarms(private val activity: Activity) {
    private val alarms = activity.getSystemService(AlarmManager::class.java)
    private val notifications = activity.getSystemService(NotificationManager::class.java)
    private val preferences = scheduledReminders(activity)

    private val exactAllowed: Boolean
        get() = Build.VERSION.SDK_INT < 31 || alarms.canScheduleExactAlarms()

    fun status(): Map<String, Boolean> {
        val power = activity.getSystemService(PowerManager::class.java)
        val app = activity.getSystemService(ActivityManager::class.java)
        return mapOf(
            "notificationsAllowed" to notifications.areNotificationsEnabled(),
            "exactAlarmsAllowed" to exactAllowed,
            "batteryRestricted" to (
                !power.isIgnoringBatteryOptimizations(activity.packageName) ||
                    (Build.VERSION.SDK_INT >= 28 && app.isBackgroundRestricted)
            ),
        )
    }

    fun pending(): Map<String, Map<String, Any>> {
        val visible = mutableMapOf<String, Map<String, Any>>()
        for ((id, value) in preferences.all) {
            if (alarmIntent(id, PendingIntent.FLAG_NO_CREATE) == null) {
                preferences.edit().remove(id).apply()
                continue
            }
            val reminder = JSONObject(value as String)
            visible[id] = mapOf("at" to reminder.getLong("at"), "mode" to reminder.getString("mode"))
        }
        return visible
    }

    fun schedule(id: String, at: Long, mode: String, title: String, channel: String) {
        require(id.startsWith("vasl.prayer."))
        val wakeUp = id == fajrWakeUpId
        require(if (wakeUp) mode == "wakeUp" else mode in setOf("vibration", "shortAdhan", "fullAdhan"))
        check(exactAllowed) { "Exact alarm access was revoked" }
        if (Build.VERSION.SDK_INT >= 26) {
            val silent = mode == "vibration"
            notifications.createNotificationChannel(
                NotificationChannel(reminderChannelId(mode), channel, NotificationManager.IMPORTANCE_HIGH).apply {
                    enableVibration(silent)
                    if (silent) setSound(null, null)
                    if (wakeUp) {
                        setSound(
                            RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM),
                            AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_ALARM).build(),
                        )
                    }
                },
            )
        }
        val reminder = JSONObject()
            .put("at", at)
            .put("mode", mode)
            .put("title", title)
        check(preferences.edit().putString(id, reminder.toString()).commit())
        val intent = checkNotNull(alarmIntent(id, PendingIntent.FLAG_CANCEL_CURRENT))
        try {
            if (wakeUp) {
                val show = PendingIntent.getActivity(
                    activity, 0, Intent(activity, MainActivity::class.java), PendingIntent.FLAG_IMMUTABLE,
                )
                alarms.setAlarmClock(AlarmManager.AlarmClockInfo(at, show), intent)
            } else {
                alarms.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, intent)
            }
        } catch (error: RuntimeException) {
            intent.cancel()
            preferences.edit().remove(id).apply()
            throw error
        }
    }

    fun cancel(id: String) {
        alarmIntent(id, PendingIntent.FLAG_NO_CREATE)?.let {
            alarms.cancel(it)
            it.cancel()
        }
        preferences.edit().remove(id).apply()
    }

    fun openSettings(recovery: String) {
        val packageUri = Uri.fromParts("package", activity.packageName, null)
        val intent = when (recovery) {
            "notifications" -> {
                val permission = android.Manifest.permission.POST_NOTIFICATIONS
                val history = activity.getPreferences(Context.MODE_PRIVATE)
                val asked = history.getBoolean("askedForReminderNotifications", false)
                if (Build.VERSION.SDK_INT >= 33 && !notifications.areNotificationsEnabled() &&
                    (!asked || activity.shouldShowRequestPermissionRationale(permission))
                ) {
                    history.edit().putBoolean("askedForReminderNotifications", true).apply()
                    activity.requestPermissions(arrayOf(permission), reminderRequestCode)
                    return
                }
                if (Build.VERSION.SDK_INT >= 26) {
                    Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
                        .putExtra(Settings.EXTRA_APP_PACKAGE, activity.packageName)
                } else {
                    Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, packageUri)
                }
            }
            "exactAlarms" -> {
                if (Build.VERSION.SDK_INT < 31) return
                Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM, packageUri)
            }
            "battery" -> Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS)
            else -> throw IllegalArgumentException("Unknown reminder settings action")
        }
        try {
            activity.startActivity(intent)
        } catch (_: ActivityNotFoundException) {
            activity.startActivity(Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, packageUri))
        }
    }

    private fun alarmIntent(id: String, flag: Int): PendingIntent? = PendingIntent.getBroadcast(
        activity,
        0,
        Intent(activity, PrayerReminderReceiver::class.java)
            .setData(Uri.Builder().scheme("vasl-prayer").authority("alarm").appendPath(id).build()),
        flag or PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_ONE_SHOT,
    )
}

private fun scheduledReminders(context: Context) =
    context.getSharedPreferences("vasl.prayer.alarms", Context.MODE_PRIVATE)

private fun reminderChannelId(mode: String) = when (mode) {
    "vibration" -> "vasl.prayer.vibration"
    "wakeUp" -> "vasl.prayer.wake-up"
    else -> "vasl.prayer.sound"
}

class PrayerReminderReceiver : BroadcastReceiver() {
    companion object {
        internal var onFajrAlarmDelivered: (() -> Unit)? = null
    }

    @Suppress("DEPRECATION")
    override fun onReceive(context: Context, intent: Intent) {
        val id = intent.data?.lastPathSegment ?: return
        val preferences = scheduledReminders(context)
        val stored = preferences.getString(id, null) ?: return
        val reminder = JSONObject(stored)
        // An alarm broadcast queued just before replacement must not post the replacement early.
        if (reminder.getLong("at") > System.currentTimeMillis()) return
        preferences.edit().remove(id).apply()
        val manager = context.getSystemService(NotificationManager::class.java)
        if (!manager.areNotificationsEnabled()) return

        val open = PendingIntent.getActivity(
            context, 0, Intent(context, MainActivity::class.java), PendingIntent.FLAG_IMMUTABLE,
        )
        val mode = reminder.getString("mode")
        val builder = if (Build.VERSION.SDK_INT >= 26) {
            Notification.Builder(context, reminderChannelId(mode))
        } else {
            Notification.Builder(context).setDefaults(
                if (mode == "vibration") Notification.DEFAULT_VIBRATE else Notification.DEFAULT_SOUND,
            )
        }
        if (id == fajrWakeUpId) {
            builder.setCategory(Notification.CATEGORY_ALARM)
            if (Build.VERSION.SDK_INT < 26) {
                builder.setDefaults(0).setSound(
                    RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM),
                    AudioManager.STREAM_ALARM,
                )
            }
        }

        val notification = builder
            .setSmallIcon(android.R.drawable.ic_lock_idle_alarm)
            .setContentTitle(reminder.getString("title"))
            .setContentIntent(open)
            .setAutoCancel(true)
            .build()
        manager.notify(id, 0, notification)
        if (id == fajrWakeUpId) onFajrAlarmDelivered?.invoke()
    }
}
