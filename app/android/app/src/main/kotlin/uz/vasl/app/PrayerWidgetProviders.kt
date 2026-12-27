package uz.vasl.app

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Build

abstract class PrayerWidgetProvider : AppWidgetProvider() {
    protected abstract val kind: PrayerWidgetKind

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        val payload = PrayerWidgetSnapshotStore.readPayload(context)
        val now = PrayerWidgetUpdater.now()
        PrayerWidgetUpdater.scheduleExpiry(context, payload, now)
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
    const val ACTION_EXPIRY = "uz.vasl.app.action.PRAYER_WIDGET_EXPIRY"
    private const val EXPIRY_REQUEST_CODE = 641

    @Volatile
    var requestCount: Long = 0
        private set

    @Volatile
    var scheduledExpiry: Long? = null
        private set

    @Volatile
    private var testNow: Long? = null

    fun now(): Long = testNow ?: System.currentTimeMillis()

    fun setTestNow(nowMillis: Long?) {
        testNow = nowMillis
    }

    fun resetForTesting() {
        requestCount = 0
    }

    fun updateAll(context: Context) {
        requestCount++
        scheduleExpiry(
            context,
            PrayerWidgetSnapshotStore.readPayload(context),
            now(),
        )
        PrayerCountdownNotifier.update(context)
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

    fun canSchedulePreciseExpiry(context: Context): Boolean {
        if (Build.VERSION.SDK_INT < 31) return true
        return context.getSystemService(AlarmManager::class.java).canScheduleExactAlarms()
    }

    fun scheduleExpiry(context: Context, payload: String?, nowMillis: Long) {
        val alarms = context.getSystemService(AlarmManager::class.java)
        val pending = expiryIntent(context)
        alarms.cancel(pending)
        scheduledExpiry = null
        val validUntil = PrayerWidgetPresenter.expiresAt(payload) ?: return
        if (validUntil <= nowMillis) return
        scheduledExpiry = validUntil
        try {
            if (canSchedulePreciseExpiry(context)) {
                alarms.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, validUntil, pending)
            } else {
                alarms.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, validUntil, pending)
            }
        } catch (_: SecurityException) {
            alarms.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, validUntil, pending)
        }
    }

    private fun expiryIntent(context: Context): PendingIntent =
        PendingIntent.getBroadcast(
            context,
            EXPIRY_REQUEST_CODE,
            Intent(context, PrayerWidgetExpiryReceiver::class.java).setAction(ACTION_EXPIRY),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
}

class PrayerWidgetExpiryReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == PrayerWidgetUpdater.ACTION_EXPIRY) {
            PrayerWidgetUpdater.updateAll(context)
        }
    }
}
