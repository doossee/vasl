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
                "tapDestination" -> result.success(
                    WidgetNavigation.destination(WidgetNavigation.intent(activity)),
                )
                "simulateWidgetTap" -> {
                    activity.startActivity(WidgetNavigation.intent(activity))
                    result.success(null)
                }
                "updateRequests" -> result.success(PrayerWidgetUpdater.requestCount)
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
