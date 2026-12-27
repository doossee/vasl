package uz.vasl.app

import android.Manifest
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.content.pm.PackageManager
import android.content.res.Configuration
import android.os.Build
import android.os.SystemClock
import android.view.View
import android.widget.RemoteViews
import java.util.Locale

internal object PrayerCountdownNotifier {
    const val CHANNEL_ID = "vasl_prayer_countdown"
    const val NOTIFICATION_ID = 6501
    private const val FLUTTER_PREFS = "FlutterSharedPreferences"
    private const val LOCALE_KEY = "flutter.settings.localeTag"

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

    fun localizedContext(context: Context): Context {
        val tag = context.getSharedPreferences(FLUTTER_PREFS, Context.MODE_PRIVATE)
            .getString(LOCALE_KEY, null)
        if (tag.isNullOrEmpty()) return context
        val config = Configuration(context.resources.configuration)
        config.setLocale(Locale.forLanguageTag(tag.replace('_', '-')))
        return context.createConfigurationContext(config)
    }

    fun fallbackText(
        context: Context,
        remainingMillis: Long?,
        live: Boolean,
    ): String? {
        if (remainingMillis == null || remainingMillis <= 0 || live) return null
        return context.getString(
            R.string.countdown_text_fallback,
            formatRemaining(remainingMillis),
        )
    }

    fun accessibleDescription(
        context: Context,
        content: PrayerCountdownContent,
        remainingMillis: Long?,
        live: Boolean,
        fallback: String?,
    ): String {
        val extra = when {
            live && remainingMillis != null -> context.getString(
                R.string.countdown_remaining_spoken,
                formatRemaining(remainingMillis),
            )
            fallback != null -> fallback
            else -> null
        }
        return if (extra == null) content.contentDescription else "${content.contentDescription} $extra"
    }

    fun update(context: Context): Boolean {
        val localized = localizedContext(context)
        val manager = context.getSystemService(NotificationManager::class.java)
        ensureChannel(localized, manager)
        if (!canNotify(context)) return false
        val content = PrayerCountdownPresenter.present(
            localized,
            PrayerWidgetSnapshotStore.readPayload(context),
            PrayerWidgetUpdater.now(),
        )
        val remaining = content.remainingMillis
        val live = remaining != null &&
            remaining > 0 &&
            PrayerWidgetUpdater.canSchedulePreciseExpiry(context)
        val fallback = fallbackText(localized, remaining, live)
        val description = accessibleDescription(localized, content, remaining, live, fallback)
        val expanded = RemoteViews(context.packageName, R.layout.notification_countdown)
        bind(
            expanded,
            R.id.countdown_title,
            R.id.countdown_text,
            R.id.countdown_root,
            R.id.countdown_chronometer,
            R.id.countdown_fallback,
            content,
            description,
            live,
            remaining,
            fallback,
        )
        val compact = RemoteViews(context.packageName, R.layout.notification_countdown_compact)
        bind(
            compact,
            R.id.countdown_compact_title,
            R.id.countdown_compact_text,
            R.id.countdown_compact_root,
            R.id.countdown_compact_chronometer,
            R.id.countdown_compact_fallback,
            content,
            description,
            live,
            remaining,
            fallback,
        )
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
            .setCustomContentView(compact)
            .setCustomBigContentView(expanded)
            .setDefaults(0)
            .setSound(null)
            .setVibrate(null)
        manager.notify(NOTIFICATION_ID, builder.build())
        return true
    }

    private fun bind(
        views: RemoteViews,
        titleId: Int,
        textId: Int,
        rootId: Int,
        chronometerId: Int,
        fallbackId: Int,
        content: PrayerCountdownContent,
        description: String,
        live: Boolean,
        remaining: Long?,
        fallback: String?,
    ) {
        views.setTextViewText(titleId, content.title)
        views.setTextViewText(textId, content.text)
        views.setContentDescription(rootId, description)
        if (live && remaining != null) {
            views.setViewVisibility(chronometerId, View.VISIBLE)
            views.setChronometerCountDown(chronometerId, true)
            views.setChronometer(
                chronometerId,
                SystemClock.elapsedRealtime() + remaining,
                null,
                true,
            )
            views.setViewVisibility(fallbackId, View.GONE)
        } else {
            views.setViewVisibility(chronometerId, View.GONE)
            if (fallback != null) {
                views.setTextViewText(fallbackId, fallback)
                views.setViewVisibility(fallbackId, View.VISIBLE)
            } else {
                views.setViewVisibility(fallbackId, View.GONE)
            }
        }
    }

    private fun formatRemaining(millis: Long): String {
        val totalSeconds = (millis + 999) / 1000
        val hours = totalSeconds / 3600
        val minutes = (totalSeconds % 3600) / 60
        val seconds = totalSeconds % 60
        return if (hours > 0) {
            String.format(Locale.US, "%d:%02d:%02d", hours, minutes, seconds)
        } else {
            String.format(Locale.US, "%d:%02d", minutes, seconds)
        }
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
