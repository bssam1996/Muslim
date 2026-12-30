package com.bplusplus.muslim

import android.content.Context
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Path
import android.widget.RemoteViews
import kotlin.math.PI
import kotlin.math.cos
import kotlin.math.roundToInt
import kotlin.math.sin

internal object WidgetMoon {
    // Mean synodic month from the 2000-01-06 18:14 UTC new moon (NASA phase tables).
    // https://eclipse.gsfc.nasa.gov/phase/phases1901.html
    fun phase(epochMs: Long): Double =
        ((epochMs - 947182440000L) / (29.530588 * 86400000.0)).mod(1.0)

    fun bind(context: Context, views: RemoteViews, now: Long = System.currentTimeMillis()) {
        val fraction = phase(now)
        val names = context.resources.getStringArray(R.array.moon_phases)
        views.setContentDescription(R.id.widget_moon, names[(fraction * 8).roundToInt() % 8])
        views.setImageViewBitmap(R.id.widget_moon, image(fraction))
    }

    // Project the illuminated hemisphere onto a disc, with the lit side on
    // the right while waxing. The bright rim stays visible at new moon.
    fun image(fraction: Double): Bitmap {
        val bitmap = Bitmap.createBitmap(64, 64, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        val paint = Paint(Paint.ANTI_ALIAS_FLAG)
        canvas.translate(32f, 32f)
        paint.color = Color.rgb(30, 37, 65)
        canvas.drawCircle(0f, 0f, 30f, paint)
        if (fraction > .5) canvas.scale(-1f, 1f)
        val edge = cos(2 * PI * fraction).toFloat()
        val lit = Path().apply {
            moveTo(0f, -28f)
            for (step in 0..64) {
                val angle = step * PI / 64
                lineTo(28f * sin(angle).toFloat(), -28f * cos(angle).toFloat())
            }
            for (step in 64 downTo 0) {
                val angle = step * PI / 64
                lineTo(edge * 28f * sin(angle).toFloat(), -28f * cos(angle).toFloat())
            }
            close()
        }
        paint.color = Color.rgb(255, 222, 139)
        canvas.drawPath(lit, paint)
        paint.style = Paint.Style.STROKE
        paint.strokeWidth = 2f
        canvas.drawCircle(0f, 0f, 28f, paint)
        return bitmap
    }
}
