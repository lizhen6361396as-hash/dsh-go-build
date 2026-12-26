package io.github.ccch1mneyyy.dsh_app.phone.background

import kotlin.math.roundToInt

/** Drawing and hit testing use the very same integer rectangle, including odd letterbox margins. */
internal class ManualGesture(private val slop: Int, private val longPressMs: Int) {
    data class Point(val x: Int, val y: Int)
    data class Stroke(val start: Point, val end: Point? = null, val long: Boolean = false, val duration: Int = 0)

    class Fit(val width: Int, val height: Int, viewWidth: Int, viewHeight: Int) {
        private val scale = minOf(viewWidth.toDouble() / width, viewHeight.toDouble() / height)
        val w = (width * scale).roundToInt()
        val h = (height * scale).roundToInt()
        val left = (viewWidth - w) / 2
        val top = (viewHeight - h) / 2

        fun point(x: Float, y: Float): Point? {
            if (!(x >= left && x < left + w && y >= top && y < top + h)) return null
            return Point(((x.toDouble() - left) * width / w).toInt(), ((y.toDouble() - top) * height / h).toInt())
        }
    }

    private var fit: Fit? = null
    private var downX = 0f
    private var downY = 0f
    private var downTime = 0L
    private var moved = false
    val tracking get() = fit != null
    fun cancel() { fit = null }

    fun down(area: Fit, x: Float, y: Float, time: Long) {
        fit = area.takeIf { it.point(x, y) != null }
        downX = x; downY = y; downTime = time; moved = false
    }

    private fun far(x: Float, y: Float): Boolean {
        val dx = x - downX; val dy = y - downY
        return dx * dx + dy * dy > slop * slop
    }

    fun move(x: Float, y: Float) {
        if (fit?.point(x, y) == null) cancel() else if (far(x, y)) moved = true
    }

    fun up(area: Fit, x: Float, y: Float, time: Long): Stroke? {
        val original = fit
        cancel()
        if (area !== original || time < downTime) return null
        val from = area.point(downX, downY) ?: return null
        val to = area.point(x, y) ?: return null
        val elapsed = time - downTime
        return when {
            far(x, y) && from != to -> Stroke(from, to, duration = elapsed.coerceIn(100L, 2000L).toInt())
            moved || far(x, y) -> null // A loop must never turn into a click.
            else -> Stroke(from, long = elapsed >= longPressMs)
        }
    }
}
