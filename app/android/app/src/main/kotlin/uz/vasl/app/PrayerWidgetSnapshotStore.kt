package uz.vasl.app

import android.content.Context
import android.content.Intent
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

internal class PrayerWidgetSnapshotStore(private val context: Context) {
    private val store = context.getSharedPreferences("vasl_prayer_widget", Context.MODE_PRIVATE)

    fun handle(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "read" -> result.success(store.getString("snapshot", null))
            "publish" -> {
                val payload = call.arguments<String>()
                if (payload != store.getString("snapshot", null)) {
                    if (!store.edit().putString("snapshot", payload).commit()) {
                        result.error("prayer_widget_snapshot", "Could not store snapshot", null)
                        return
                    }
                    context.sendBroadcast(
                        Intent("uz.vasl.app.PRAYER_WIDGET_SNAPSHOT_CHANGED")
                            .setPackage(context.packageName),
                    )
                }
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }
}
