package uz.vasl.app

import android.app.Activity
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

internal class WidgetTestBridge(private val activity: Activity) {
    fun handle(call: MethodCall, result: MethodChannel.Result) {
        try {
            when (call.method) {
                "describe" -> {
                    val kind = requireNotNull(call.argument<String>("kind"))
                    val locale = requireNotNull(call.argument<String>("locale"))
                    val now = requireNotNull(call.argument<Number>("now")).toLong()
                    result.success(PrayerWidgetViews.describe(activity, kind, locale, now))
                }
                "measure" -> {
                    val kind = requireNotNull(call.argument<String>("kind"))
                    val locale = requireNotNull(call.argument<String>("locale"))
                    val now = requireNotNull(call.argument<Number>("now")).toLong()
                    val width = requireNotNull(call.argument<Number>("width")).toInt()
                    val height = requireNotNull(call.argument<Number>("height")).toInt()
                    val fontScale = call.argument<Number>("fontScale")?.toFloat() ?: 1f
                    result.success(
                        PrayerWidgetViews.measure(
                            activity, kind, locale, now, width, height, fontScale,
                        ),
                    )
                }
                "setClock" -> {
                    PrayerWidgetUpdater.setTestNow(call.argument<Number>("now")?.toLong())
                    result.success(null)
                }
                "tapDestination" -> result.success(
                    WidgetNavigation.destination(WidgetNavigation.intent(activity)),
                )
                "simulateWidgetTap" -> {
                    activity.startActivity(WidgetNavigation.intent(activity))
                    result.success(null)
                }
                "updateRequests" -> result.success(PrayerWidgetUpdater.requestCount)
                "scheduledExpiry" -> result.success(PrayerWidgetUpdater.scheduledExpiry)
                "simulateExpiry" -> {
                    PrayerWidgetExpiryReceiver().onReceive(
                        activity,
                        android.content.Intent(PrayerWidgetUpdater.ACTION_EXPIRY),
                    )
                    result.success(null)
                }
                "resetUpdateRequests" -> {
                    PrayerWidgetUpdater.resetForTesting()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        } catch (error: RuntimeException) {
            result.error("prayer_widget_test", error.message, null)
        }
    }
}
