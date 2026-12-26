package io.github.ccch1mneyyy.dsh_app.phone.a11y

import android.content.Context
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.PixelFormat
import android.graphics.Rect
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import android.view.Gravity
import android.view.MotionEvent
import android.view.View
import android.view.ViewConfiguration
import android.view.WindowManager
import android.widget.FrameLayout
import android.widget.LinearLayout
import android.widget.TextView
import io.github.ccch1mneyyy.dsh_app.R
import io.github.ccch1mneyyy.dsh_app.i18n.AppStrings
import io.github.ccch1mneyyy.dsh_app.pet.SafeArea
import io.github.ccch1mneyyy.dsh_app.phone.background.ManualBackground
import io.github.ccch1mneyyy.dsh_app.phone.background.ManualFrame
import io.github.ccch1mneyyy.dsh_app.phone.background.ManualGesture
import java.util.concurrent.Executors
import kotlin.math.abs
import kotlin.math.roundToInt

/**
 * Full-screen interactive background view with a compact draggable control pill.
 * The enlarged control is local only; a gesture pins one frame until it is ended or cancelled.
 */
internal class ManualBackgroundWindow(
    private val ctx: Context,
    private val host: ControlWindowHost,
    private val colors: OverlayPalette,
    private val session: ManualBackground,
    private val onClose: () -> Unit,
    private val onResume: (() -> Unit)? = null,
) {
    private val main = Handler(Looper.getMainLooper())
    private val worker = Executors.newSingleThreadExecutor { r -> Thread(r, "eva-background-manual").apply { isDaemon = true } }
    private val touchSlop = ViewConfiguration.get(ctx).scaledTouchSlop
    private var closed = false
    private var attached = false
    private var busy = false
    private var frame: ManualFrame? = null
    private var cleared = false
    private var fit: ManualGesture.Fit? = null
    val frameCleared: Boolean get() = cleared
    private var safeArea: SafeArea = SafeArea(0, 0, 0, 0, 1, 1)
    private var pillMoved = false
    private val gesture = ManualGesture(touchSlop, ViewConfiguration.getLongPressTimeout())
    private val paint = Paint(Paint.FILTER_BITMAP_FLAG)
    private val bounds = Rect()

    // Brief visual ripple where the person tapped/swiped so input feels responsive without layout jumps.
    private var feedbackX = -1f
    private var feedbackY = -1f
    private var feedbackAt = 0L
    private val feedbackPaint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.STROKE
        strokeWidth = ctx.dpf(2.5f)
        color = colors.accent
    }
    private val feedbackFill = Paint(Paint.ANTI_ALIAS_FLAG).apply {
        style = Paint.Style.FILL
        color = colors.accent
    }

    private val refresh = Runnable { read() }
    private val hideToast = Runnable { toastLabel.visibility = View.GONE }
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
            val image = frame?.bitmap
            val area = fit
            if (image != null && area != null) {
                bounds.set(area.left, area.top, area.left + area.w, area.top + area.h)
                canvas.drawBitmap(image, null, bounds, paint)
            }
            if (feedbackAt > 0L) {
                val elapsed = SystemClock.uptimeMillis() - feedbackAt
                if (elapsed in 0..FEEDBACK_MS) {
                    val p = elapsed.toFloat() / FEEDBACK_MS
                    val radius = ctx.dpf(10f + 16f * p)
                    feedbackPaint.alpha = ((1f - p) * 220f).roundToInt().coerceIn(0, 255)
                    feedbackFill.alpha = ((1f - p) * 70f).roundToInt().coerceIn(0, 255)
                    canvas.drawCircle(feedbackX, feedbackY, radius, feedbackFill)
                    canvas.drawCircle(feedbackX, feedbackY, radius, feedbackPaint)
                    postInvalidateOnAnimation()
                } else {
                    feedbackAt = 0L
                }
            }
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
                MotionEvent.ACTION_UP -> gesture.up(area, event.x, event.y, event.eventTime)?.let {
                    showTapFeedback(event.x, event.y)
                    send(it)
                }
                MotionEvent.ACTION_CANCEL -> gesture.cancel()
            }
            return true
        }
    }.apply {
        setBackgroundColor(colors.surfaceBottom)
        importantForAccessibility = View.IMPORTANT_FOR_ACCESSIBILITY_NO
    }

    private val dotDrawable = GradientDrawable().apply {
        shape = GradientDrawable.OVAL
        setColor(DOT_SYNCING)
    }
    private val statusDot = View(ctx).apply { background = dotDrawable }

    private fun makeChip(label: String, bgColor: Int, textColor: Int, onClick: () -> Unit): TextView =
        TextView(ctx).apply {
            text = label
            textSize = 12.5f
            setTextColor(textColor)
            typeface = Typeface.create("sans-serif-medium", Typeface.NORMAL)
            gravity = Gravity.CENTER
            includeFontPadding = false
            setPadding(ctx.dp(12), ctx.dp(6), ctx.dp(12), ctx.dp(6))
            background = GradientDrawable().apply {
                cornerRadius = ctx.dpf(14f)
                setColor(bgColor)
            }
            isClickable = true
            isFocusable = true
            filterTouchesWhenObscured = true
            setOnClickListener { if (!closed && !injectGuard.active()) onClick() }
        }

    /** Compact, draggable dark-glass control pill so it never shrinks the viewport or permanently blocks content. */
    private val controlPill: LinearLayout = object : LinearLayout(ctx) {
        private var downRawX = 0f
        private var downRawY = 0f
        private var startTx = 0f
        private var startTy = 0f
        private var dragging = false

        override fun onInterceptTouchEvent(ev: MotionEvent): Boolean {
            when (ev.actionMasked) {
                MotionEvent.ACTION_DOWN -> {
                    downRawX = ev.rawX; downRawY = ev.rawY
                    startTx = translationX; startTy = translationY
                    dragging = false
                }
                MotionEvent.ACTION_MOVE -> {
                    if (abs(ev.rawX - downRawX) > touchSlop || abs(ev.rawY - downRawY) > touchSlop) {
                        dragging = true
                        return true
                    }
                }
                MotionEvent.ACTION_UP, MotionEvent.ACTION_CANCEL -> dragging = false
            }
            return false
        }

        @android.annotation.SuppressLint("ClickableViewAccessibility")
        override fun onTouchEvent(ev: MotionEvent): Boolean {
            when (ev.actionMasked) {
                MotionEvent.ACTION_DOWN -> {
                    downRawX = ev.rawX; downRawY = ev.rawY
                    startTx = translationX; startTy = translationY
                    return true
                }
                MotionEvent.ACTION_MOVE -> {
                    val dx = ev.rawX - downRawX
                    val dy = ev.rawY - downRawY
                    if (!dragging && (abs(dx) > touchSlop || abs(dy) > touchSlop)) dragging = true
                    if (dragging) {
                        pillMoved = true
                        clampPillTranslation(startTx + dx, startTy + dy)
                    }
                    return true
                }
                MotionEvent.ACTION_UP, MotionEvent.ACTION_CANCEL -> {
                    dragging = false
                    return true
                }
            }
            return super.onTouchEvent(ev)
        }
    }.apply {
        orientation = LinearLayout.HORIZONTAL
        gravity = Gravity.CENTER_VERTICAL
        setPadding(ctx.dp(10), ctx.dp(5), ctx.dp(6), ctx.dp(5))
        background = GradientDrawable().apply {
            cornerRadius = ctx.dpf(20f)
            setColor(PILL_BG)
            setStroke(ctx.dp(1), PILL_BORDER)
        }
        elevation = ctx.dpf(6f)
        val dotSize = ctx.dp(8)
        addView(statusDot, LinearLayout.LayoutParams(dotSize, dotSize).apply { marginEnd = ctx.dp(8) })
        addView(makeChip(s(R.string.overlay_manual_shrink), CHIP_TONAL, Color.WHITE) { onClose() })
        if (onResume != null) {
            addView(
                makeChip(s(R.string.overlay_manual_resume), colors.accent, colors.onAccent) { onResume.invoke() },
                LinearLayout.LayoutParams(LinearLayout.LayoutParams.WRAP_CONTENT, LinearLayout.LayoutParams.WRAP_CONTENT).apply {
                    marginStart = ctx.dp(6)
                },
            )
        }
    }

    /** Centered placeholder shown ONLY while no frame is available; completely gone once a frame renders. */
    private val emptyState = TextView(ctx).apply {
        text = s(R.string.overlay_preview_waiting)
        textSize = 13f
        setTextColor(colors.ink)
        gravity = Gravity.CENTER
        setPadding(ctx.dp(16), ctx.dp(10), ctx.dp(16), ctx.dp(10))
        background = GradientDrawable().apply {
            cornerRadius = ctx.dpf(14f)
            setColor(PILL_BG)
            setStroke(ctx.dp(1), PILL_BORDER)
        }
    }

    /** Brief non-blocking notice at the bottom when an action wasn't confirmed. */
    private val toastLabel = TextView(ctx).apply {
        textSize = 12.5f
        setTextColor(Color.WHITE)
        gravity = Gravity.CENTER
        visibility = View.GONE
        setPadding(ctx.dp(14), ctx.dp(8), ctx.dp(14), ctx.dp(8))
        background = GradientDrawable().apply {
            cornerRadius = ctx.dpf(14f)
            setColor(PILL_BG)
            setStroke(ctx.dp(1), PILL_BORDER)
        }
    }

    val root = FrameLayout(ctx).apply {
        setBackgroundColor(colors.surfaceBottom)
        addView(viewport, FrameLayout.LayoutParams(FrameLayout.LayoutParams.MATCH_PARENT, FrameLayout.LayoutParams.MATCH_PARENT))
        addView(emptyState, FrameLayout.LayoutParams(FrameLayout.LayoutParams.WRAP_CONTENT, FrameLayout.LayoutParams.WRAP_CONTENT, Gravity.CENTER).apply {
            leftMargin = ctx.dp(24); rightMargin = ctx.dp(24)
        })
        addView(controlPill, FrameLayout.LayoutParams(FrameLayout.LayoutParams.WRAP_CONTENT, FrameLayout.LayoutParams.WRAP_CONTENT, Gravity.TOP or Gravity.CENTER_HORIZONTAL))
        addView(toastLabel, FrameLayout.LayoutParams(FrameLayout.LayoutParams.WRAP_CONTENT, FrameLayout.LayoutParams.WRAP_CONTENT, Gravity.BOTTOM or Gravity.CENTER_HORIZONTAL).apply {
            leftMargin = ctx.dp(24); rightMargin = ctx.dp(24)
        })
    }

    val params = WindowManager.LayoutParams(
        0, 0,
        WindowManager.LayoutParams.TYPE_ACCESSIBILITY_OVERLAY,
        WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN or
            WindowManager.LayoutParams.FLAG_SECURE,
        PixelFormat.OPAQUE,
    ).apply {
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
        safeArea = area
        // Edge-to-edge full screen so the background app renders naturally without a boxed frame.
        params.x = 0
        params.y = 0
        params.width = area.screenW.coerceAtLeast(1)
        params.height = area.screenH.coerceAtLeast(1)
        (controlPill.layoutParams as? FrameLayout.LayoutParams)?.let { lp ->
            lp.topMargin = area.top + ctx.dp(8)
            controlPill.layoutParams = lp
        }
        (toastLabel.layoutParams as? FrameLayout.LayoutParams)?.let { lp ->
            lp.bottomMargin = area.bottom + ctx.dp(20)
            toastLabel.layoutParams = lp
        }
        if (pillMoved) clampPillTranslation(controlPill.translationX, controlPill.translationY)
        if (attached) host.update(root, params)
    }

    /** Returns a scaled preview copy of the last verified frame so shrinking back never shows a blank/unavailable card. */
    fun capturePreviewBitmap(): Bitmap? {
        if (closed || !session.live()) return null
        val src = frame?.bitmap ?: return null
        if (src.isRecycled || src.width <= 0 || src.height <= 0) return null
        return runCatching {
            val scale = minOf(1f, 360f / minOf(src.width, src.height), 800f / maxOf(src.width, src.height))
            val w = (src.width * scale).roundToInt().coerceAtLeast(1)
            val h = (src.height * scale).roundToInt().coerceAtLeast(1)
            Bitmap.createScaledBitmap(src, w, h, true)
        }.getOrNull()
    }

    fun close() {
        closed = true
        session.close() // Revoke dispatch before detaching, without interrupting an admitted stroke.
        main.removeCallbacks(refresh)
        main.removeCallbacks(checkOwner)
        main.removeCallbacks(hideToast)
        if (attached) host.remove(root)
        attached = false
        frame = null; fit = null
        worker.shutdown()
    }

    private fun clampPillTranslation(tx: Float, ty: Float) {
        val margin = ctx.dp(8)
        val pillW = controlPill.width.coerceAtLeast(1)
        val pillH = controlPill.height.coerceAtLeast(1)
        val baseLeft = (safeArea.screenW - pillW) / 2f
        val baseTop = (safeArea.top + margin).toFloat()
        val minTx = safeArea.left + margin - baseLeft
        val maxTx = (safeArea.screenW - safeArea.right - margin - pillW) - baseLeft
        val minTy = safeArea.top + margin - baseTop
        val maxTy = (safeArea.screenH - safeArea.bottom - margin - pillH) - baseTop
        controlPill.translationX = tx.coerceIn(minOf(minTx, maxTx), maxOf(minTx, maxTx))
        controlPill.translationY = ty.coerceIn(minOf(minTy, maxTy), maxOf(minTy, maxTy))
    }

    private fun showTapFeedback(x: Float, y: Float) {
        feedbackX = x
        feedbackY = y
        feedbackAt = SystemClock.uptimeMillis()
        viewport.invalidate()
    }

    private fun setDot(color: Int) {
        dotDrawable.setColor(color)
    }

    private fun showNotice(text: String) {
        toastLabel.text = text
        toastLabel.visibility = View.VISIBLE
        main.removeCallbacks(hideToast)
        main.postDelayed(hideToast, TOAST_MS)
    }

    private fun placeFrame() {
        gesture.cancel()
        fit = frame?.bitmap?.let { ManualGesture.Fit(it.width, it.height, viewport.width, viewport.height) }
    }

    private fun setFrame(value: ManualFrame?) {
        frame = value
        placeFrame()
        emptyState.visibility = if (value == null) View.VISIBLE else View.GONE
        viewport.invalidate()
    }

    private fun read() {
        if (closed || busy) return
        if (!session.live()) { onClose(); return }
        if (gesture.tracking) { main.postDelayed(refresh, 250); return }
        if (!session.available()) {
            setFrame(null)
            emptyState.text = s(R.string.overlay_preview_waiting)
            setDot(DOT_SYNCING)
            main.postDelayed(refresh, 250)
            return
        }
        busy = true
        setDot(DOT_SYNCING)
        if (frame == null) emptyState.text = s(R.string.overlay_preview_waiting)
        worker.execute {
            val reply = runCatching { session.read() }.getOrNull()
            main.post {
                if (closed) return@post
                busy = false
                if (!session.live()) { onClose(); return@post }
                setFrame(reply)
                if (reply == null) {
                    cleared = true
                    emptyState.text = s(R.string.overlay_manual_unavailable)
                    setDot(colors.danger)
                } else {
                    cleared = false
                    setDot(DOT_READY)
                }
                main.postDelayed(refresh, REFRESH_MS)
            }
        }
    }

    private fun send(stroke: ManualGesture.Stroke) {
        val shown = frame ?: return
        if (closed || busy || !session.available()) return
        main.removeCallbacks(refresh)
        busy = true
        setDot(DOT_SYNCING)
        worker.execute {
            val ok = runCatching { session.send(shown, stroke) }.getOrDefault(false)
            main.post {
                if (closed) return@post
                busy = false
                if (!ok) {
                    cleared = true
                    setFrame(null)
                    emptyState.text = s(R.string.overlay_manual_unconfirmed)
                    setDot(colors.danger)
                    showNotice(s(R.string.overlay_manual_unconfirmed))
                    main.postDelayed(refresh, REFRESH_MS)
                } else {
                    // Brief settle delay lets the target app paint its click/scroll result before we grab the next frame.
                    main.postDelayed(refresh, POST_INPUT_SETTLE_MS)
                }
            }
        }
    }

    private companion object {
        const val REFRESH_MS = 650L
        const val POST_INPUT_SETTLE_MS = 160L
        const val FEEDBACK_MS = 260L
        const val TOAST_MS = 1_800L
        const val PILL_BG = 0xD914161B.toInt()
        const val PILL_BORDER = 0x33FFFFFF
        const val CHIP_TONAL = 0x26FFFFFF
        const val DOT_SYNCING = 0xFFF5B74F.toInt()
        const val DOT_READY = 0xFF4ADE80.toInt()
    }
}
