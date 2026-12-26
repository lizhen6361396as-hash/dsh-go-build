package io.github.ccch1mneyyy.dsh_app.phone.a11y

import android.content.Context
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.PixelFormat
import android.graphics.Rect
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.view.Gravity
import android.view.MotionEvent
import android.view.View
import android.view.ViewConfiguration
import android.view.WindowManager
import android.widget.Button
import android.widget.LinearLayout
import android.widget.TextView
import io.github.ccch1mneyyy.dsh_app.R
import io.github.ccch1mneyyy.dsh_app.i18n.AppStrings
import io.github.ccch1mneyyy.dsh_app.pet.SafeArea
import io.github.ccch1mneyyy.dsh_app.phone.background.ManualBackground
import io.github.ccch1mneyyy.dsh_app.phone.background.ManualFrame
import io.github.ccch1mneyyy.dsh_app.phone.background.ManualGesture
import java.util.concurrent.Executors

/** The enlarged control is local only; a gesture pins one frame until it is ended or cancelled. */
internal class ManualBackgroundWindow(
    private val ctx: Context,
    private val host: ControlWindowHost,
    private val colors: OverlayPalette,
    private val session: ManualBackground,
    private val onClose: () -> Unit,
) {
    private val main = Handler(Looper.getMainLooper())
    private val worker = Executors.newSingleThreadExecutor { r -> Thread(r, "eva-background-manual").apply { isDaemon = true } }
    private var closed = false
    private var attached = false
    private var busy = false
    private var frame: ManualFrame? = null
    private var fit: ManualGesture.Fit? = null
    private val gesture = ManualGesture(ViewConfiguration.get(ctx).scaledTouchSlop, ViewConfiguration.getLongPressTimeout())
    private val paint = Paint(Paint.FILTER_BITMAP_FLAG)
    private val bounds = Rect()
    private val refresh = Runnable { read() }
    private val checkOwner = object : Runnable {
        override fun run() {
            if (closed) return
            if (!session.live() || !root.isAttachedToWindow) onClose()
            else main.postDelayed(this, 250)
        }
    }

    private fun s(id: Int) = AppStrings.get(ctx, id)

    private val viewport = object : View(ctx) {
        override fun onSizeChanged(w: Int, h: Int, oldw: Int, oldh: Int) = placeFrame()

        override fun onDraw(canvas: Canvas) {
            val image = frame?.bitmap ?: return
            val area = fit ?: return
            bounds.set(area.left, area.top, area.left + area.w, area.top + area.h)
            canvas.drawBitmap(image, null, bounds, paint)
        }

        @android.annotation.SuppressLint("ClickableViewAccessibility")
        override fun onTouchEvent(event: MotionEvent): Boolean {
            val area = fit
            val obscured = event.flags and (MotionEvent.FLAG_WINDOW_IS_OBSCURED or MotionEvent.FLAG_WINDOW_IS_PARTIALLY_OBSCURED) != 0
            if (busy || area == null || !session.available() || injectGuard.active() || obscured || event.pointerCount != 1) {
                gesture.cancel()
                return true
            }
            when (event.actionMasked) {
                MotionEvent.ACTION_DOWN -> gesture.down(area, event.x, event.y, event.eventTime)
                MotionEvent.ACTION_MOVE -> gesture.move(event.x, event.y)
                MotionEvent.ACTION_UP -> gesture.up(area, event.x, event.y, event.eventTime)?.let { send(it) }
                MotionEvent.ACTION_CANCEL -> gesture.cancel()
            }
            return true
        }
    }.apply { setBackgroundColor(colors.field); importantForAccessibility = View.IMPORTANT_FOR_ACCESSIBILITY_NO }

    private val status = TextView(ctx).apply {
        setTextColor(colors.muted); textSize = 13f; setPadding(ctx.dp(12), 0, ctx.dp(12), ctx.dp(6))
        maxLines = 2
    }

    val root = LinearLayout(ctx).apply {
        orientation = LinearLayout.VERTICAL
        setBackgroundColor(colors.field)
        addView(LinearLayout(ctx).apply {
            setBackgroundColor(colors.tonal)
            gravity = Gravity.CENTER_VERTICAL
            addView(status, LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f))
            addView(Button(ctx).apply {
                text = s(R.string.overlay_manual_shrink)
                isAllCaps = false
                filterTouchesWhenObscured = true
                setOnClickListener { if (!closed && !injectGuard.active()) onClose() }
            })
        })
        addView(viewport, LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, 0, 1f))
    }

    val params = WindowManager.LayoutParams(0, 0, WindowManager.LayoutParams.TYPE_ACCESSIBILITY_OVERLAY,
        WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN or
            WindowManager.LayoutParams.FLAG_SECURE,
        PixelFormat.OPAQUE).apply {
        gravity = Gravity.TOP or Gravity.LEFT
        title = s(R.string.overlay_manual_expand)
        if (Build.VERSION.SDK_INT >= 30) setFitInsetsTypes(0)
    }

    fun show(area: SafeArea): Boolean {
        place(area)
        attached = host.add(root, params)
        if (!attached) return false
        read()
        main.post(checkOwner)
        return true
    }

    fun place(area: SafeArea) {
        gesture.cancel()
        params.x = area.left; params.y = area.top
        params.width = (area.screenW - area.left - area.right).coerceAtLeast(1)
        params.height = (area.screenH - area.top - area.bottom).coerceAtLeast(1)
        if (attached) host.update(root, params)
    }

    fun close() {
        closed = true
        session.close() // Revoke dispatch before detaching, without interrupting an admitted stroke.
        main.removeCallbacks(refresh)
        main.removeCallbacks(checkOwner)
        if (attached) host.remove(root)
        attached = false
        frame = null; fit = null
        worker.shutdown()
    }

    private fun placeFrame() {
        gesture.cancel()
        fit = frame?.bitmap?.let { ManualGesture.Fit(it.width, it.height, viewport.width, viewport.height) }
    }

    private fun setFrame(value: ManualFrame?) {
        frame = value
        placeFrame()
        viewport.invalidate()
    }

    private fun read() {
        if (closed || busy) return
        if (!session.live()) { onClose(); return }
        if (gesture.tracking) { main.postDelayed(refresh, 300); return }
        if (!session.available()) {
            setFrame(null)
            status.text = s(R.string.overlay_preview_waiting)
            main.postDelayed(refresh, 300)
            return
        }
        busy = true
        if (frame == null && status.text.isEmpty()) status.text = s(R.string.overlay_preview_waiting)
        worker.execute {
            val reply = runCatching { session.read() }.getOrNull()
            main.post {
                if (closed) return@post
                busy = false
                if (!session.live()) { onClose(); return@post }
                setFrame(reply)
                status.text = s(if (reply == null) R.string.overlay_manual_unavailable else R.string.overlay_manual_active)
                main.postDelayed(refresh, 1_200)
            }
        }
    }

    private fun send(stroke: ManualGesture.Stroke) {
        val shown = frame ?: return
        if (closed || busy || !session.available()) return
        main.removeCallbacks(refresh)
        busy = true
        status.text = s(R.string.overlay_preview_waiting)
        worker.execute {
            val ok = runCatching { session.send(shown, stroke) }.getOrDefault(false)
            main.post {
                if (closed) return@post
                busy = false
                if (!ok) {
                    setFrame(null)
                    status.text = s(R.string.overlay_manual_unconfirmed)
                    main.postDelayed(refresh, 1_200)
                } else read()
            }
        }
    }
}
