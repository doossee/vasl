package uz.vasl.app

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

class PrayerCountdownClockReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            Intent.ACTION_TIME_CHANGED,
            Intent.ACTION_TIMEZONE_CHANGED,
            Intent.ACTION_DATE_CHANGED,
            -> PrayerWidgetUpdater.updateAll(context)
        }
    }
}
