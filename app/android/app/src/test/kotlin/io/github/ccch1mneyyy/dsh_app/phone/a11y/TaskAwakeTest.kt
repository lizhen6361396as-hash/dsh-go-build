package io.github.ccch1mneyyy.dsh_app.phone.a11y

import io.github.ccch1mneyyy.dsh_app.phone.PhoneTasks
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class TaskAwakeTest {
    @Test fun holdsForExactlyTheActiveTask() {
        val a = TaskAwake()
        assertFalse(a.holding)
        assertEquals(true, a.task(true))
        assertTrue(a.holding)
        assertNull("no window churn on repeated active snapshots", a.task(true))
        assertEquals(false, a.task(false))
        assertFalse(a.holding)
        assertNull(a.release())
    }

    @Test fun anInactiveOrFailedCleanupTaskNeverHoldsTheScreen() {
        val a = TaskAwake()
        a.task(false)
        assertFalse(a.holding)
        a.task(true)
        assertEquals(false, a.task(false)) // ended, stopped, timed out or cleanup failed
        assertFalse(a.holding)
    }

    @Test fun thePreferenceControlsAnAlreadyActiveTask() {
        val a = TaskAwake()
        a.task(true)
        assertEquals(false, a.allow(false))
        assertFalse(a.holding)
        assertEquals(true, a.allow(true))
        assertTrue(a.holding)
        assertNull(a.allow(true))
    }

    @Test fun turningThePreferenceOffBeforeTheTaskMeansNoHoldAtAll() {
        val a = TaskAwake()
        assertNull(a.allow(false))
        assertNull(a.task(true))
        assertFalse(a.holding)
        assertEquals(true, a.allow(true))
    }

    @Test fun releaseDropsTheHoldEvenWhileTheTaskIsStillActive() {
        val a = TaskAwake()
        a.task(true)
        assertEquals(false, a.release())
        assertFalse(a.holding)
        assertNull(a.task(false))
    }

    @Test fun backgroundSwitchDoesNotControlTheMainOverlay() {
        val a = TaskAwake()
        a.task(true)
        a.allow(false)
        assertFalse(a.wantsWindow(mainOverlay = false)) // Background capsule, ball and island are not main controls.
        assertTrue(a.wantsWindow(mainOverlay = true))
        a.allow(true)
        assertTrue(a.wantsWindow(mainOverlay = false))
        a.task(false)
        assertFalse(a.wantsWindow(mainOverlay = false))
        assertTrue(a.wantsWindow(mainOverlay = true))
    }

    @Test fun anyUnpausedTaskWithAnUnsealedBackgroundOwnerCounts() {
        var id = 0L
        fun start() = PhoneTasks(clock = { 1_000L }, idSource = { ++id }).apply {
            callStarted()
            val go = begin() as PhoneTasks.Begin.Go
            callEnded(go.owner)
        }
        val main = start()
        val first = start()
        val second = start()
        val owned = mutableSetOf(first.snapshot().id, second.snapshot().id)
        fun running() = listOf(main, first, second).hasRunningBackgroundTask { it.taskId in owned }
        assertTrue(running())
        first.setPaused(true)
        assertTrue(running())
        second.setPaused(true)
        assertFalse(running())
        first.setPaused(false)
        assertTrue(running())
        owned.remove(first.snapshot().id) // The lease was sealed for handoff/release.
        assertFalse(running())
        second.setPaused(false)
        assertTrue(running())
        assertTrue(second.finish())
        assertFalse(running()) // A retained cleanup slot alone cannot hold the screen.
    }
}
