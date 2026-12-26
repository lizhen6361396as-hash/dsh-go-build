package io.github.ccch1mneyyy.dsh_app.phone.background

import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.os.Bundle
import io.github.ccch1mneyyy.dsh_app.phone.PhoneAppIdentity
import java.util.concurrent.atomic.AtomicBoolean

/** A fixed driver and peer for one visible overlay. Never retarget on display selection changes. */
internal class ManualBackground(
    private val target: BackgroundPreviewTarget,
    private val current: () -> Boolean,
    private val ready: () -> Boolean,
) {
    @Volatile private var closed = false
    fun close() { closed = true }
    fun live() = !closed && current()
    fun available() = live() && ready()
    fun read() = target.driver.manualFrame(target.channel, ::available)
    fun send(frame: ManualFrame, stroke: ManualGesture.Stroke) = target.driver.manualInput(target.channel, frame, stroke, ::available)
}

/** The full-resolution image and its one-use authority never enter the preview or model pipeline. */
internal class ManualFrame private constructor(
    val app: PhoneAppIdentity, val receipt: BackgroundCoordinateImage.Receipt, val bitmap: Bitmap,
) {
    private val used = AtomicBoolean()

    fun consume(stroke: ManualGesture.Stroke): Bundle? {
        if (!used.compareAndSet(false, true)) return null
        val end = stroke.end
        val kind = if (end != null) "swipe" else if (stroke.long) "long" else "tap"
        val input = BackgroundCoordinateRequest(receipt.nonce, kind, stroke.start.x, stroke.start.y, end?.x, end?.y, stroke.duration)
        if (!input.fits(receipt.width, receipt.height)) return null
        return Bundle().apply {
            putString(Proto.OP, Proto.OP_COORDINATE)
            putInt(Proto.BACKGROUND_COORDINATES, 1)
            putString(Proto.COORDINATE_OBSERVATION, receipt.nonce)
            putString(Proto.GESTURE, kind)
            putInt(Proto.X, input.x); putInt(Proto.Y, input.y)
            if (end != null) {
                putInt(Proto.X2, end.x); putInt(Proto.Y2, end.y)
                putInt(Proto.DURATION_MS, stroke.duration)
            }
        }
    }

    companion object {
        fun decode(reply: Bundle): ManualFrame? {
            if (reply.get(Proto.OK) != true || reply.get(Proto.SECURE) != false ||
                reply.get(Proto.COORDINATE_SCOPE_VERSION) != 1 || reply.get(Proto.COORDINATE_SCOPE_KNOWN) != true ||
                !TargetIdentity.supported(reply.get(Proto.TARGET_IDENTITY_VERSION)) ||
                reply.getString("imageMime") != "image/jpeg") return null
            val app = TargetIdentity.shown(reply.get(Proto.PKG), reply.get(Proto.TARGET_UID)) ?: return null
            val receipt = BackgroundCoordinateImage.Receipt.parse(reply.get(Proto.BACKGROUND_COORDINATES),
                reply.get(Proto.COORDINATE_OBSERVATION), reply.get(Proto.COORDINATE_WIDTH), reply.get(Proto.COORDINATE_HEIGHT)) ?: return null
            val bytes = reply.getByteArray("imageBytes") ?: return null
            val bitmap = BitmapFactory.decodeByteArray(bytes, 0, bytes.size) ?: return null
            if (bitmap.width != receipt.width || bitmap.height != receipt.height) return null
            return ManualFrame(app, receipt, bitmap)
        }
    }
}
