package uz.vasl.app

import android.content.Context
import org.json.JSONException
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import java.util.TimeZone

enum class PrayerWidgetKind { NEXT, LIST }

internal enum class PrayerWidgetState(val wireName: String) {
    CURRENT("current"),
    STALE("stale"),
    UNAVAILABLE("unavailable"),
}

internal data class PrayerWidgetRow(val name: String, val time: String)

internal data class PrayerWidgetContent(
    val state: PrayerWidgetState,
    val cityName: String?,
    val nextPrayerName: String?,
    val nextPrayerTime: String?,
    val rows: List<PrayerWidgetRow>,
    val status: String?,
    val contentDescription: String,
)

internal object PrayerWidgetPresenter {
    private val prayerOrder = listOf("fajr", "sunrise", "dhuhr", "asr", "maghrib", "isha")

    fun present(
        context: Context,
        kind: PrayerWidgetKind,
        payload: String?,
        nowMillis: Long,
    ): PrayerWidgetContent {
        val snapshot = parse(payload) ?: return unavailable(context)
        val stale = nowMillis >= snapshot.validUntil
        val city = snapshot.cityName
        val zone = TimeZone.getTimeZone(snapshot.timeZoneId)
        val rows = prayerOrder.mapNotNull { prayer ->
            snapshot.entries[prayer]?.let { epoch ->
                PrayerWidgetRow(name(context, prayer), time(epoch, zone))
            }
        }
        if (stale) {
            return PrayerWidgetContent(
                state = PrayerWidgetState.STALE,
                cityName = city,
                nextPrayerName = null,
                nextPrayerTime = null,
                rows = rows,
                status = context.getString(R.string.widget_stale),
                contentDescription = context.getString(R.string.widget_stale_description, city),
            )
        }
        val next = snapshot.nextPrayer
        val nextName = next?.let { name(context, it.first) }
        val nextTime = next?.let { time(it.second, zone) }
        val description = when (kind) {
            PrayerWidgetKind.NEXT -> if (nextName != null && nextTime != null) {
                context.getString(R.string.widget_next_description, nextName, nextTime, city)
            } else {
                context.getString(R.string.widget_no_upcoming_description, city)
            }
            PrayerWidgetKind.LIST -> if (nextName != null && nextTime != null) {
                context.getString(R.string.widget_list_description, city, nextName, nextTime)
            } else {
                context.getString(R.string.widget_list_no_upcoming_description, city)
            }
        }
        return PrayerWidgetContent(
            state = PrayerWidgetState.CURRENT,
            cityName = city,
            nextPrayerName = nextName,
            nextPrayerTime = nextTime,
            rows = rows,
            status = if (nextName == null) context.getString(R.string.widget_no_upcoming) else null,
            contentDescription = description,
        )
    }

    fun expiresAt(payload: String?): Long? = parse(payload)?.validUntil

    fun nextPrayerAt(payload: String?): Long? = parse(payload)?.nextPrayer?.second

    private fun unavailable(context: Context): PrayerWidgetContent =
        PrayerWidgetContent(
            state = PrayerWidgetState.UNAVAILABLE,
            cityName = null,
            nextPrayerName = null,
            nextPrayerTime = null,
            rows = emptyList(),
            status = context.getString(R.string.widget_unavailable),
            contentDescription = context.getString(R.string.widget_unavailable_description),
        )

    private fun name(context: Context, prayer: String): String = when (prayer) {
        "fajr" -> context.getString(R.string.widget_prayer_fajr)
        "sunrise" -> context.getString(R.string.widget_prayer_sunrise)
        "dhuhr" -> context.getString(R.string.widget_prayer_dhuhr)
        "asr" -> context.getString(R.string.widget_prayer_asr)
        "maghrib" -> context.getString(R.string.widget_prayer_maghrib)
        "isha" -> context.getString(R.string.widget_prayer_isha)
        else -> prayer
    }

    private fun time(epochMillis: Long, zone: TimeZone): String =
        SimpleDateFormat("HH:mm", Locale.US).apply {
            timeZone = zone
            isLenient = false
        }.format(Date(epochMillis))

    private data class Snapshot(
        val cityName: String,
        val timeZoneId: String,
        val entries: Map<String, Long>,
        val nextPrayer: Pair<String, Long>?,
        val validUntil: Long,
    )

    private fun parse(payload: String?): Snapshot? {
        if (payload.isNullOrBlank()) return null
        return try {
            val json = JSONObject(payload)
            if (json.optInt("version", -1) != 1) return null
            val cityName = json.optString("cityName").takeIf { it.isNotEmpty() } ?: return null
            val timeZoneId = json.optString("timeZoneId").takeIf { it.isNotEmpty() } ?: return null
            val validUntil = if (json.has("validUntil")) json.getLong("validUntil") else return null
            val entriesJson = json.optJSONObject("entries") ?: return null
            val entries = prayerOrder.mapNotNull { prayer ->
                if (!entriesJson.has(prayer)) return@mapNotNull null
                prayer to entriesJson.getLong(prayer)
            }.toMap()
            val nextJson = json.optJSONObject("nextPrayer")
            val next = nextJson?.let {
                val prayer = it.optString("prayer")
                if (prayer !in prayerOrder || !it.has("at")) return null
                prayer to it.getLong("at")
            }
            Snapshot(cityName, timeZoneId, entries, next, validUntil)
        } catch (_: JSONException) {
            null
        } catch (_: RuntimeException) {
            null
        }
    }
}
