package uz.vasl.app

import android.app.Activity
import android.app.Notification
import android.app.NotificationManager
import android.content.Context
import android.content.res.Configuration
import android.os.Build
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.Locale

internal class PrayerCountdownTestBridge(private val activity: Activity) {
    fun handle(call: MethodCall, result: MethodChannel.Result) {
        try {
            when (call.method) {
                "describe" -> {
                    val locale = requireNotNull(call.argument<String>("locale"))
                    val now = requireNotNull(call.argument<Number>("now")).toLong()
                    val config = Configuration(activity.resources.configuration)
                    config.setLocale(Locale.forLanguageTag(locale.replace('_', '-')))
                    val localized = activity.createConfigurationContext(config)
                    result.success(describe(localized, now))
                }
                "describeStored" -> {
                    val now = requireNotNull(call.argument<Number>("now")).toLong()
                    result.success(
                        describe(PrayerCountdownNotifier.localizedContext(activity), now),
                    )
                }
                "setStoredLocale" -> {
                    val tag = call.argument<String>("locale")
                    val prefs = activity.getSharedPreferences(
                        "FlutterSharedPreferences",
                        Context.MODE_PRIVATE,
                    )
                    val editor = prefs.edit()
                    if (tag == null) editor.remove("flutter.settings.localeTag")
                    else editor.putString("flutter.settings.localeTag", tag)
                    result.success(editor.commit())
                }
                "canScheduleExact" -> result.success(
                    PrayerWidgetUpdater.canSchedulePreciseExpiry(activity),
                )
                "update" -> {
                    PrayerCountdownNotifier.cancel(activity)
                    result.success(PrayerCountdownNotifier.update(activity))
                }
                "cancel" -> {
                    PrayerCountdownNotifier.cancel(activity)
                    result.success(null)
                }
                "canNotify" -> result.success(PrayerCountdownNotifier.canNotify(activity))
                "activeNotification" -> result.success(activeNotification())
                "tapDestination" -> result.success(
                    WidgetNavigation.destination(WidgetNavigation.intent(activity)),
                )
                else -> result.notImplemented()
            }
        } catch (error: RuntimeException) {
            result.error("prayer_countdown_test", error.message, null)
        }
    }

    private fun describe(context: Context, now: Long): Map<String, Any?> {
        val payload = PrayerWidgetSnapshotStore.readPayload(activity)
        val content = PrayerCountdownPresenter.present(context, payload, now)
        val remaining = content.remainingMillis
        val live = remaining != null &&
            remaining > 0 &&
            PrayerWidgetUpdater.canSchedulePreciseExpiry(activity)
        val fallback = PrayerCountdownNotifier.fallbackText(context, remaining, live)
        return mapOf(
            "state" to content.state.wireName,
            "title" to content.title,
            "text" to content.text,
            "remainingMillis" to content.remainingMillis,
            "contentDescription" to PrayerCountdownNotifier.accessibleDescription(
                context,
                content,
                remaining,
                live,
                fallback,
            ),
            "chronometerDescription" to content.chronometerDescription,
            "liveCountdown" to live,
            "fallbackText" to fallback,
        )
    }

    private fun activeNotification(): Map<String, Any?> {
        val manager = activity.getSystemService(NotificationManager::class.java)
        val active = manager.activeNotifications
            .firstOrNull { it.id == PrayerCountdownNotifier.NOTIFICATION_ID }
            ?: return mapOf("exists" to false)
        val notification = active.notification
        return mapOf(
            "exists" to true,
            "title" to notification.extras.getCharSequence(Notification.EXTRA_TITLE)?.toString(),
            "text" to notification.extras.getCharSequence(Notification.EXTRA_TEXT)?.toString(),
            "ongoing" to ((notification.flags and Notification.FLAG_ONGOING_EVENT) != 0),
            "visibility" to notification.visibility,
            "channelId" to if (Build.VERSION.SDK_INT >= 26) notification.channelId else null,
            "silent" to (notification.sound == null && notification.vibrate == null),
            "hasContentIntent" to (notification.contentIntent != null),
        )
    }
}
