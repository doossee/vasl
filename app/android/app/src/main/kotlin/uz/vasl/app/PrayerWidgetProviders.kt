package uz.vasl.app

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent

abstract class PrayerWidgetProvider : AppWidgetProvider() {
    protected abstract val kind: PrayerWidgetKind

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        val payload = PrayerWidgetSnapshotStore.readPayload(context)
        val now = System.currentTimeMillis()
        val views = PrayerWidgetViews.build(context, kind, payload, now)
        for (id in appWidgetIds) appWidgetManager.updateAppWidget(id, views)
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        if (intent.action == PrayerWidgetSnapshotStore.ACTION_CHANGED) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, javaClass))
            if (ids.isNotEmpty()) onUpdate(context, manager, ids)
        }
    }
}

class PrayerWidgetNextProvider : PrayerWidgetProvider() {
    override val kind = PrayerWidgetKind.NEXT
}

class PrayerWidgetListProvider : PrayerWidgetProvider() {
    override val kind = PrayerWidgetKind.LIST
}

internal object PrayerWidgetUpdater {
    @Volatile
    var requestCount: Long = 0
        private set

    fun resetForTesting() {
        requestCount = 0
    }

    fun updateAll(context: Context) {
        requestCount++
        val manager = AppWidgetManager.getInstance(context)
        for (provider in listOf(
            PrayerWidgetNextProvider::class.java,
            PrayerWidgetListProvider::class.java,
        )) {
            val ids = manager.getAppWidgetIds(ComponentName(context, provider))
            if (ids.isEmpty()) continue
            val intent = Intent(context, provider).apply {
                action = AppWidgetManager.ACTION_APPWIDGET_UPDATE
                putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids)
            }
            context.sendBroadcast(intent)
        }
    }
}
