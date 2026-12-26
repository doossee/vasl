package uz.vasl.app

import android.app.PendingIntent
import android.content.Context
import android.content.Intent

internal object WidgetNavigation {
    const val ACTION_OPEN_TIMETABLE = "uz.vasl.app.action.OPEN_PRAYER_TIMETABLE"
    const val EXTRA_DESTINATION = "uz.vasl.app.extra.DESTINATION"
    const val DESTINATION_TIMETABLE = "timetable"
    private const val REQUEST_CODE = 64

    fun intent(context: Context): Intent =
        Intent(context, MainActivity::class.java).apply {
            action = ACTION_OPEN_TIMETABLE
            putExtra(EXTRA_DESTINATION, DESTINATION_TIMETABLE)
            flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }

    fun pendingIntent(context: Context): PendingIntent =
        PendingIntent.getActivity(
            context,
            REQUEST_CODE,
            intent(context),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

    fun destination(intent: Intent?): String? {
        if (intent == null) return null
        if (intent.getStringExtra(EXTRA_DESTINATION) == DESTINATION_TIMETABLE) {
            return DESTINATION_TIMETABLE
        }
        return if (intent.action == ACTION_OPEN_TIMETABLE) DESTINATION_TIMETABLE else null
    }

    fun clear(intent: Intent?) {
        intent?.action = null
        intent?.removeExtra(EXTRA_DESTINATION)
    }
}
