package uz.vasl.app

import android.Manifest
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import android.os.SystemClock
import android.view.View
import android.widget.RemoteViews

internal object PrayerCountdownNotifier {
    const val CHANNEL_ID = "vasl_prayer_countdown"
    const val NOTIFICATION_ID = 6501

    fun canNotify(context: Context): Boolean {
        if (
            Build.VERSION.SDK_INT >= 33 &&
            context.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            return false
        }
        return context.getSystemService(NotificationManager::class.java)
            .areNotificationsEnabled()
    }

    fun update(context: Context): Boolean {
        val manager = context.getSystemService(NotificationManager::class.java)
        ensureChannel(context, manager)
        if (!canNotify(context)) return false
        val content = PrayerCountdownPresenter.current(context)
        val views = RemoteViews(context.packageName, R.layout.notification_countdown)
        views.setTextViewText(R.id.countdown_title, content.title)
        views.setTextViewText(R.id.countdown_text, content.text)
        views.setContentDescription(R.id.countdown_root, content.contentDescription)
        val remaining = content.remainingMillis
        if (remaining != null && remaining > 0) {
            views.setViewVisibility(R.id.countdown_chronometer, View.VISIBLE)
            views.setContentDescription(
                R.id.countdown_chronometer,
                content.chronometerDescription,
            )
            views.setChronometerCountDown(R.id.countdown_chronometer, true)
            views.setChronometer(
                R.id.countdown_chronometer,
                SystemClock.elapsedRealtime() + remaining,
                null,
                true,
            )
        } else {
            views.setViewVisibility(R.id.countdown_chronometer, View.GONE)
        }
        val builder = if (Build.VERSION.SDK_INT >= 26) {
            Notification.Builder(context, CHANNEL_ID)
        } else {
            Notification.Builder(context)
        }
        builder
            .setSmallIcon(R.drawable.ic_stat_countdown)
            .setContentTitle(content.title)
            .setContentText(content.text)
            .setContentIntent(WidgetNavigation.pendingIntent(context))
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setShowWhen(false)
            .setVisibility(Notification.VISIBILITY_PUBLIC)
            .setCategory(Notification.CATEGORY_EVENT)
            .setCustomContentView(views)
            .setCustomBigContentView(views)
            .setDefaults(0)
            .setSound(null)
            .setVibrate(null)
        manager.notify(NOTIFICATION_ID, builder.build())
        return true
    }

    fun cancel(context: Context) {
        context.getSystemService(NotificationManager::class.java)
            .cancel(NOTIFICATION_ID)
    }

    private fun ensureChannel(
        context: Context,
        manager: NotificationManager,
    ) {
        if (Build.VERSION.SDK_INT < 26) return
        if (manager.getNotificationChannel(CHANNEL_ID) != null) return
        val channel = NotificationChannel(
            CHANNEL_ID,
            context.getString(R.string.countdown_channel_name),
            NotificationManager.IMPORTANCE_LOW,
        ).apply {
            description = context.getString(R.string.countdown_channel_description)
            setSound(null, null)
            enableVibration(false)
            setShowBadge(false)
            lockscreenVisibility = Notification.VISIBILITY_PUBLIC
        }
        manager.createNotificationChannel(channel)
    }
}
