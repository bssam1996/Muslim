package com.bplusplus.muslim

import android.content.Context
import android.content.SharedPreferences
import android.content.res.Configuration
import android.graphics.Color
import android.os.Build
import android.widget.RemoteViews
import android.view.View
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

// Keys match Celebration.name in Flutter. Explicit resources also survive shrinking.
private enum class WidgetCelebration(
    val key: String, val ink: String, val marker: Int, val landscape: Int,
    val light: Int, val dark: Int, val system: Int
) {
    RAMADAN("ramadan", "#222657",
        R.drawable.festival_ramadan_marker, R.drawable.festival_ramadan_landscape,
        R.drawable.widget_ramadan_light, R.drawable.widget_ramadan_dark, R.drawable.widget_ramadan),
    FITR("fitr", "#06453A",
        R.drawable.festival_fitr_marker, R.drawable.festival_fitr_landscape,
        R.drawable.widget_fitr_light, R.drawable.widget_fitr_dark, R.drawable.widget_fitr),
    ADHA("adha", "#174838",
        R.drawable.festival_adha_marker, R.drawable.festival_adha_landscape,
        R.drawable.widget_adha_light, R.drawable.widget_adha_dark, R.drawable.widget_adha),
    ISRA("isra", "#302052",
        R.drawable.festival_isra_marker, R.drawable.festival_isra_landscape,
        R.drawable.widget_isra_light, R.drawable.widget_isra_dark, R.drawable.widget_isra),
    ARAFAH("arafah", "#5F3025",
        R.drawable.festival_arafah_marker, R.drawable.festival_arafah_landscape,
        R.drawable.widget_arafah_light, R.drawable.widget_arafah_dark, R.drawable.widget_arafah),
    HIJRI("hijri", "#143C52",
        R.drawable.festival_hijri_marker, R.drawable.festival_hijri_landscape,
        R.drawable.widget_hijri_light, R.drawable.widget_hijri_dark, R.drawable.widget_hijri),
    ASHURA("ashura", "#123552",
        R.drawable.festival_ashura_marker, R.drawable.festival_ashura_landscape,
        R.drawable.widget_ashura_light, R.drawable.widget_ashura_dark, R.drawable.widget_ashura),
    MAWLID("mawlid", "#154635",
        R.drawable.festival_mawlid_marker, R.drawable.festival_mawlid_landscape,
        R.drawable.widget_mawlid_light, R.drawable.widget_mawlid_dark, R.drawable.widget_mawlid)
}

/** Independent from the Flutter app theme; missing/unknown preferences follow the device. */
internal class WidgetAppearance(private val context: Context, data: SharedPreferences) {
    private val mode = data.getString("widget_theme_mode", "system")
        .takeIf { it == "light" || it == "dark" } ?: "system"
    private val dark = when (mode) {
        "light" -> false
        "dark" -> true
        else -> context.resources.configuration.uiMode and Configuration.UI_MODE_NIGHT_MASK ==
            Configuration.UI_MODE_NIGHT_YES
    }

    private val celebration = data.getString("widget_celebration", "")?.let { key ->
        WidgetCelebration.entries.firstOrNull { it.key == key }
    }?.takeIf {
        data.getString("widget_calculated_date", "") == SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date()) &&
            context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
                .getBoolean("flutter.automatic_celebrations", true)
    }

    fun marker(views: RemoteViews, fits: Boolean): Boolean =
        illustration(views, R.id.festival_marker, fits, celebration?.marker)

    fun landscape(views: RemoteViews, fits: Boolean): Boolean =
        illustration(views, R.id.festival_landscape, fits, celebration?.landscape)

    private fun illustration(views: RemoteViews, id: Int, fits: Boolean, image: Int?): Boolean {
        if (fits && image != null) {
            views.setImageViewResource(id, image)
            views.setViewVisibility(id, View.VISIBLE)
            return true
        }
        views.setViewVisibility(id, View.GONE)
        return false
    }

    fun background(views: RemoteViews, id: Int, light: Int, dark: Int, system: Int) {
        if (celebration != null) {
            val drawable = when (light) {
                R.drawable.home_widget_bg_root_light, R.drawable.widget_modern_background_light -> {
                    when (mode) {
                        "light" -> celebration.light
                        "dark" -> celebration.dark
                        else -> celebration.system
                    }
                }
                R.drawable.home_widget_bg_prayer_card_highlight_light,
                R.drawable.home_widget_bg_prayer_label_highlight_light,
                R.drawable.home_widget_bg_prayer_time_highlight_light,
                R.drawable.widget_modern_highlight_light -> R.drawable.widget_celebration_highlight
                else -> android.R.color.transparent
            }
            views.setInt(id, "setBackgroundResource", drawable)
            return
        }
        views.setInt(id, "setBackgroundResource", when (mode) {
            "light" -> light
            "dark" -> dark
            else -> system
        })
    }

    fun text(views: RemoteViews, id: Int, light: String, night: String, highlighted: Boolean = false) {
        val dayColor = Color.parseColor(celebration?.ink ?: light)
        val nightColor = Color.parseColor(when {
            celebration == null -> night
            highlighted -> celebration.ink
            else -> "#FFF8EB"
        })
        if (mode == "system" && Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            // Resolve at the launcher when applied, including after a system theme change.
            views.setColorInt(id, "setTextColor", dayColor, nightColor)
        } else {
            views.setTextColor(id, if (dark) nightColor else dayColor)
        }
    }

    fun classic(views: RemoteViews, next: String, wide: Boolean) {
        WidgetMoon.bind(context, views)
        if (!wide) marker(views, fits = true)
        background(views, R.id.layout_root, R.drawable.home_widget_bg_root_light,
            R.drawable.home_widget_bg_root, R.drawable.home_widget_bg_root_system)
        background(views, R.id.widget_header, R.drawable.home_widget_bg_header_light,
            R.drawable.home_widget_bg_header, R.drawable.home_widget_bg_header_system)
        text(views, R.id.gregorianDate_text, "#284A6B", "#E5F2FF")
        text(views, R.id.hijriDate_text, "#284A6B", "#E5F2FF")
        val prayers = listOf(
            Triple("fajr", R.id.fajr_label, R.id.fajr_text),
            Triple("sunrise", R.id.sunrise_label, R.id.sunrise_text),
            Triple("dhuhr", R.id.dhuhr_label, R.id.dhuhr_text),
            Triple("asr", R.id.asr_label, R.id.asr_text),
            Triple("maghrib", R.id.maghrib_label, R.id.maghrib_text),
            Triple("isha", R.id.isha_label, R.id.isha_text)
        )
        val cards = listOf(R.id.fajr_card, R.id.sunrise_card, R.id.dhuhr_card,
            R.id.asr_card, R.id.maghrib_card, R.id.isha_card)
        prayers.forEachIndexed { index, (key, label, time) ->
            val highlighted = key == next
            if (wide) {
                if (highlighted) background(views, cards[index],
                    R.drawable.home_widget_bg_prayer_card_highlight_light,
                    R.drawable.home_widget_bg_prayer_card_highlight,
                    R.drawable.home_widget_bg_prayer_card_highlight_system)
                else background(views, cards[index], R.drawable.home_widget_bg_prayer_card_light,
                    R.drawable.home_widget_bg_prayer_card, R.drawable.home_widget_bg_prayer_card_system)
            } else if (highlighted) {
                background(views, label, R.drawable.home_widget_bg_prayer_label_highlight_light,
                    R.drawable.home_widget_bg_prayer_label_highlight,
                    R.drawable.home_widget_bg_prayer_label_highlight_system)
                background(views, time, R.drawable.home_widget_bg_prayer_time_highlight_light,
                    R.drawable.home_widget_bg_prayer_time_highlight,
                    R.drawable.home_widget_bg_prayer_time_highlight_system)
            } else {
                background(views, label, R.drawable.home_widget_bg_prayer_label_light,
                    R.drawable.home_widget_bg_prayer_label, R.drawable.home_widget_bg_prayer_label_system)
                background(views, time, R.drawable.home_widget_bg_prayer_time_light,
                    R.drawable.home_widget_bg_prayer_time, R.drawable.home_widget_bg_prayer_time_system)
            }
            text(views, label, if (highlighted) "#674400" else if (wide) "#365675" else "#244769",
                if (highlighted) "#FFF4D4" else if (wide) "#D8EDFF" else "#E8F6FF", highlighted)
            text(views, time, if (highlighted) "#123957" else "#122F4B",
                if (highlighted) "#FFFFFF" else "#E4F2FD", highlighted)
        }
    }
}
