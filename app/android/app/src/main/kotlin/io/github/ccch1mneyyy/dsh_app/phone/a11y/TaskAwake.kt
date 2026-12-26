package io.github.ccch1mneyyy.dsh_app.phone.a11y

import io.github.ccch1mneyyy.dsh_app.phone.PhoneTasks

/**
 * The background hold needs an active, unpaused background task and the user's permission.
 * The window itself belongs to ControlOverlay; this
 * class decides the wanted state so end, stop, force cleanup and preference changes stay
 * testable without Android views.
 *
 * Each call returns the new hold state when it changed (null when nothing changed), so the
 * caller adds or removes its single keep-screen-on window once per transition.
 */
internal class TaskAwake {
    private var active = false
    private var allowed = true
    private var held = false

    /** The core reports whether any background task can still run. */
    @Synchronized fun task(active: Boolean): Boolean? {
        this.active = active
        return settle()
    }

    /** 「后台任务运行时保持屏幕常亮」 does not control the main-screen overlay. */
    @Synchronized fun allow(allowed: Boolean): Boolean? {
        this.allowed = allowed
        return settle()
    }

    /** The overlay is going away: no hold may outlive it. */
    @Synchronized fun release(): Boolean? {
        active = false
        return settle()
    }

    val holding: Boolean get() = synchronized(this) { held }

    fun wantsWindow(mainOverlay: Boolean): Boolean = mainOverlay || holding

    private fun settle(): Boolean? {
        val want = active && allowed
        if (want == held) return null
        held = want
        return want
    }
}

/** Capture each owner and its pause state together; consult background ownership outside the task lock. */
internal fun Iterable<PhoneTasks>.hasRunningBackgroundTask(owns: (PhoneTasks.Owner) -> Boolean): Boolean = any { task ->
    val state = task.snapshot()
    state.active && !state.paused && !state.stopped && owns(PhoneTasks.Owner(state.id, state.lifecycle, true))
}
