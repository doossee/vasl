package uz.vasl.app

import android.content.Context

internal data class PrayerCountdownContent(
    val state: PrayerWidgetState,
    val title: String,
    val text: String,
    val remainingMillis: Long?,
    val contentDescription: String,
    val chronometerDescription: String?,
)

internal object PrayerCountdownPresenter {
    fun present(
        context: Context,
        payload: String?,
        nowMillis: Long,
    ): PrayerCountdownContent {
        val widget = PrayerWidgetPresenter.present(
            context,
            PrayerWidgetKind.NEXT,
            payload,
            nowMillis,
        )
        return when (widget.state) {
            PrayerWidgetState.UNAVAILABLE -> PrayerCountdownContent(
                state = widget.state,
                title = context.getString(R.string.countdown_unavailable_title),
                text = context.getString(R.string.countdown_unavailable_text),
                remainingMillis = null,
                contentDescription = context.getString(
                    R.string.widget_unavailable_description,
                ),
                chronometerDescription = null,
            )
            PrayerWidgetState.STALE -> PrayerCountdownContent(
                state = widget.state,
                title = context.getString(R.string.countdown_stale_title),
                text = context.getString(R.string.countdown_stale_text),
                remainingMillis = null,
                contentDescription = if (widget.cityName != null) {
                    context.getString(
                        R.string.widget_stale_description,
                        widget.cityName,
                    )
                } else {
                    context.getString(R.string.widget_unavailable_description)
                },
                chronometerDescription = null,
            )
            PrayerWidgetState.CURRENT -> current(context, widget, payload, nowMillis)
        }
    }

    private fun current(
        context: Context,
        widget: PrayerWidgetContent,
        payload: String?,
        nowMillis: Long,
    ): PrayerCountdownContent {
        val nextName = widget.nextPrayerName
        val nextTime = widget.nextPrayerTime
        val city = widget.cityName
        val nextAt = PrayerWidgetPresenter.nextPrayerAt(payload)
        val remaining = nextAt?.let { (it - nowMillis).coerceAtLeast(0) }
        if (
            nextName != null &&
            nextTime != null &&
            city != null &&
            remaining != null &&
            remaining > 0
        ) {
            return PrayerCountdownContent(
                state = widget.state,
                title = context.getString(R.string.countdown_title_next, nextName),
                text = context.getString(R.string.countdown_text_next, city, nextTime),
                remainingMillis = remaining,
                contentDescription = context.getString(
                    R.string.widget_next_description,
                    nextName,
                    nextTime,
                    city,
                ),
                chronometerDescription = context.getString(R.string.countdown_remaining),
            )
        }
        return PrayerCountdownContent(
            state = widget.state,
            title = context.getString(R.string.widget_no_upcoming),
            text = city ?: context.getString(R.string.countdown_unavailable_text),
            remainingMillis = null,
            contentDescription = context.getString(
                R.string.widget_no_upcoming_description,
                city ?: "",
            ),
            chronometerDescription = null,
        )
    }

    fun current(context: Context): PrayerCountdownContent = present(
        context,
        PrayerWidgetSnapshotStore.readPayload(context),
        PrayerWidgetUpdater.now(),
    )
}
