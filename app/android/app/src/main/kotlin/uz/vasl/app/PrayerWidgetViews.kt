package uz.vasl.app

import android.content.Context
import android.content.res.Configuration
import android.view.View
import android.view.ViewGroup
import android.widget.FrameLayout
import android.widget.RemoteViews
import android.widget.TextView
import java.util.Locale

internal object PrayerWidgetViews {
    fun build(
        context: Context,
        kind: PrayerWidgetKind,
        payload: String?,
        nowMillis: Long,
    ): RemoteViews {
        val content = PrayerWidgetPresenter.present(context, kind, payload, nowMillis)
        val layout = when (kind) {
            PrayerWidgetKind.NEXT -> R.layout.widget_next_prayer
            PrayerWidgetKind.LIST -> R.layout.widget_prayer_list
        }
        val views = RemoteViews(context.packageName, layout)
        views.setContentDescription(R.id.widget_root, content.contentDescription)
        views.setOnClickPendingIntent(R.id.widget_root, WidgetNavigation.pendingIntent(context))
        when (kind) {
            PrayerWidgetKind.NEXT -> bindNext(views, content)
            PrayerWidgetKind.LIST -> bindList(views, content)
        }
        return views
    }

    private fun bindNext(views: RemoteViews, content: PrayerWidgetContent) {
        val current = content.state == PrayerWidgetState.CURRENT
        val hasPrayer = current && content.nextPrayerName != null && content.nextPrayerTime != null
        views.setTextViewText(R.id.widget_city, content.cityName)
        views.setViewVisibility(
            R.id.widget_city,
            if (content.cityName == null) View.GONE else View.VISIBLE,
        )
        views.setViewVisibility(R.id.widget_next_heading, if (hasPrayer) View.VISIBLE else View.GONE)
        views.setViewVisibility(R.id.widget_next_prayer, if (hasPrayer) View.VISIBLE else View.GONE)
        views.setViewVisibility(R.id.widget_next_time, if (hasPrayer) View.VISIBLE else View.GONE)
        views.setTextViewText(R.id.widget_next_prayer, content.nextPrayerName)
        views.setTextViewText(R.id.widget_next_time, content.nextPrayerTime)
        val hasStatus = content.status != null
        views.setTextViewText(R.id.widget_status, content.status)
        views.setViewVisibility(R.id.widget_status, if (hasStatus) View.VISIBLE else View.GONE)
    }

    private fun bindList(views: RemoteViews, content: PrayerWidgetContent) {
        val showRows = content.state != PrayerWidgetState.UNAVAILABLE
        views.setTextViewText(R.id.widget_city, content.cityName)
        views.setViewVisibility(
            R.id.widget_city,
            if (content.cityName == null) View.GONE else View.VISIBLE,
        )
        val hasStatus = content.status != null
        views.setTextViewText(R.id.widget_status, content.status)
        views.setViewVisibility(R.id.widget_status, if (hasStatus) View.VISIBLE else View.GONE)
        for (index in 1..6) {
            val rowId = listOf(
                R.id.widget_row_1,
                R.id.widget_row_2,
                R.id.widget_row_3,
                R.id.widget_row_4,
                R.id.widget_row_5,
                R.id.widget_row_6,
            )[index - 1]
            val nameId = listOf(
                R.id.widget_row_name_1,
                R.id.widget_row_name_2,
                R.id.widget_row_name_3,
                R.id.widget_row_name_4,
                R.id.widget_row_name_5,
                R.id.widget_row_name_6,
            )[index - 1]
            val timeId = listOf(
                R.id.widget_row_time_1,
                R.id.widget_row_time_2,
                R.id.widget_row_time_3,
                R.id.widget_row_time_4,
                R.id.widget_row_time_5,
                R.id.widget_row_time_6,
            )[index - 1]
            val row = content.rows.getOrNull(index - 1)
            if (showRows && row != null) {
                views.setTextViewText(nameId, row.name)
                views.setTextViewText(timeId, row.time)
                views.setViewVisibility(rowId, View.VISIBLE)
            } else {
                views.setViewVisibility(rowId, View.GONE)
            }
        }
    }

    fun describe(
        context: Context,
        kind: String,
        localeTag: String,
        nowMillis: Long,
    ): Map<String, Any?> {
        val widgetKind = when (kind) {
            "next" -> PrayerWidgetKind.NEXT
            "list" -> PrayerWidgetKind.LIST
            else -> throw IllegalArgumentException("Unknown widget kind: $kind")
        }
        val localized = localizedContext(context, localeTag)
        val payload = PrayerWidgetSnapshotStore.readPayload(context)
        val content = PrayerWidgetPresenter.present(localized, widgetKind, payload, nowMillis)
        val views = build(localized, widgetKind, payload, nowMillis)
        val parent = FrameLayout(localized)
        val root = views.apply(localized, parent)
        val texts = mutableListOf<String>()
        collectTexts(root, texts)
        return mapOf(
            "state" to content.state.wireName,
            "texts" to texts,
            "contentDescription" to root.contentDescription?.toString(),
            "clickable" to root.hasOnClickListeners(),
        )
    }

    fun measure(
        context: Context,
        kind: String,
        localeTag: String,
        nowMillis: Long,
        widthDp: Int,
        heightDp: Int,
        fontScale: Float = 1f,
    ): Map<String, Any?> {
        val widgetKind = when (kind) {
            "next" -> PrayerWidgetKind.NEXT
            "list" -> PrayerWidgetKind.LIST
            else -> throw IllegalArgumentException("Unknown widget kind: $kind")
        }
        val localized = localizedContext(context, localeTag, fontScale)
        val payload = PrayerWidgetSnapshotStore.readPayload(context)
        val views = build(localized, widgetKind, payload, nowMillis)
        val root = views.apply(localized, FrameLayout(localized))
        val density = localized.resources.displayMetrics.density
        val widthPx = (widthDp * density).toInt()
        val heightPx = (heightDp * density).toInt()
        root.measure(
            View.MeasureSpec.makeMeasureSpec(widthPx, View.MeasureSpec.EXACTLY),
            View.MeasureSpec.makeMeasureSpec(heightPx, View.MeasureSpec.EXACTLY),
        )
        root.layout(0, 0, widthPx, heightPx)
        var minTop = heightPx
        var maxBottom = 0
        fun walk(view: View, parentTop: Int) {
            if (view.visibility != View.VISIBLE) return
            val top = parentTop + view.top
            val bottom = parentTop + view.bottom
            if (view !is ViewGroup) {
                if (top < minTop) minTop = top
                if (bottom > maxBottom) maxBottom = bottom
            }
            if (view is ViewGroup) {
                for (index in 0 until view.childCount) {
                    walk(view.getChildAt(index), top)
                }
            }
        }
        walk(root, 0)
        return mapOf(
            "clipped" to (minTop < 0 || maxBottom > heightPx + 1),
            "minTopDp" to minTop / density,
            "maxBottomDp" to maxBottom / density,
        )
    }

    private fun localizedContext(
        context: Context,
        localeTag: String,
        fontScale: Float = 1f,
    ): Context {
        val config = Configuration(context.resources.configuration)
        config.setLocale(Locale.forLanguageTag(localeTag.replace('_', '-')))
        config.fontScale = fontScale
        return context.createConfigurationContext(config)
    }

    private fun collectTexts(view: View, output: MutableList<String>) {
        if (view.visibility != View.VISIBLE) return
        if (view is TextView) {
            val text = view.text?.toString()
            if (!text.isNullOrEmpty()) output.add(text)
        }
        if (view is ViewGroup) {
            for (index in 0 until view.childCount) {
                collectTexts(view.getChildAt(index), output)
            }
        }
    }
}
