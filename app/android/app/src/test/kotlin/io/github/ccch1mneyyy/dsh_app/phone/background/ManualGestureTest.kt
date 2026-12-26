package io.github.ccch1mneyyy.dsh_app.phone.background

import org.junit.Assert.*
import org.junit.Test

class ManualGestureTest {
    private val fit = ManualGesture.Fit(100, 200, 301, 400)
    private val finger = ManualGesture(8, 500)

    @Test fun edgesAndLetterboxAreNotClampedIntoClicks() {
        assertNull(fit.point(49.99f, 20f))
        assertNull(fit.point(250f, 20f))
        assertNull(fit.point(Float.NaN, 1f))
        assertEquals(ManualGesture.Point(0, 0), fit.point(50f, 0f))
        assertEquals(ManualGesture.Point(99, 199), fit.point(249.9f, 399.9f))
        val wide = ManualGesture.Fit(200, 100, 100, 200)
        assertNull(wide.point(0f, 74f))
        assertNull(wide.point(0f, 125f))
        assertEquals(ManualGesture.Point(100, 50), wide.point(50f, 100f))
    }

    @Test fun oneFingerOneActionWithPlatformSlopAndLongPress() {
        finger.down(fit, 100f, 50f, 10)
        assertEquals(ManualGesture.Stroke(ManualGesture.Point(25, 25)), finger.up(fit, 103f, 55f, 509))
        assertNull(finger.up(fit, 103f, 55f, 510))
        finger.down(fit, 100f, 50f, 10)
        assertTrue(finger.up(fit, 100f, 50f, 510)!!.long)
    }

    @Test fun swipePreservesDirectionAndProtocolDuration() {
        for ((ms, expected) in listOf(30L to 100, 650L to 650, 3000L to 2000)) {
            finger.down(fit, 100f, 300f, 0)
            val stroke = finger.up(fit, 150f, 100f, ms)!!
            assertEquals(ManualGesture.Point(25, 150), stroke.start)
            assertEquals(ManualGesture.Point(50, 50), stroke.end)
            assertEquals(expected, stroke.duration)
        }
    }

    @Test fun interruptedOutsideLoopOrReplacementFrameNeverTaps() {
        for (interrupt in listOf<() -> Unit>({ finger.cancel() }, { finger.move(0f, 50f) }, { finger.move(150f, 50f) })) {
            finger.down(fit, 100f, 50f, 0); interrupt()
            assertNull(finger.up(fit, 100f, 50f, 20))
        }
        finger.down(fit, 100f, 50f, 0)
        assertNull(finger.up(ManualGesture.Fit(100, 200, 301, 400), 100f, 50f, 100))
    }
}
