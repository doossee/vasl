package uz.vasl.app

import android.content.Context
import android.content.Intent
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

internal class PrayerWidgetSnapshotStore(private val context: Context) {
    private val store = context.getSharedPreferences(STORE_NAME, Context.MODE_PRIVATE)

    fun payload(): String? = store.getString(SNAPSHOT_KEY, null)

    fun handle(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "read" -> result.success(payload())
            "publish" -> {
                val value = call.arguments<String>()
                if (value != payload()) {
                    if (!store.edit().putString(SNAPSHOT_KEY, value).commit()) {
                        result.error("prayer_widget_snapshot", "Could not store snapshot", null)
                        return
                    }
                    context.sendBroadcast(
                        Intent(ACTION_CHANGED).setPackage(context.packageName),
                    )
                    PrayerWidgetUpdater.updateAll(context)
                }
                PrayerWidgetUpdater.scheduleExpiry(
                    context,
                    value,
                    PrayerWidgetUpdater.now(),
                )
                PrayerCountdownNotifier.update(context)
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    companion object {
        const val STORE_NAME = "vasl_prayer_widget"
        const val SNAPSHOT_KEY = "snapshot"
        const val ACTION_CHANGED = "uz.vasl.app.PRAYER_WIDGET_SNAPSHOT_CHANGED"

        fun readPayload(context: Context): String? =
            context.getSharedPreferences(STORE_NAME, Context.MODE_PRIVATE)
                .getString(SNAPSHOT_KEY, null)
    }
}
