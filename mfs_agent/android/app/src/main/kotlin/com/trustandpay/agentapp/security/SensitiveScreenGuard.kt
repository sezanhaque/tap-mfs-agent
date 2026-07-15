package com.trustandpay.agentapp.security

import android.app.Activity
import android.os.Build
import android.util.Log
import android.view.MotionEvent
import android.view.WindowManager

/**
 * Per-screen overlay defense — applied to sensitive screens (login, PIN entry, transaction
 * confirm), NOT to the security gate. The gate is for *detection state*; overlay prevention is
 * a screen-level control, so it lives here and is driven from GetX routing via `ScreenGuardService`.
 *
 * Verbatim port of the Customer App's `security/overlay/SensitiveScreenGuard.kt` (Timber → Log).
 *
 * Policy: DETECT + SIGNAL, never block the user's touches. Hard-dropping obscured touches (via
 * either `filterTouchesWhenObscured` or an activity-level reject) locks out legitimate users who
 * run a full-screen blue-light / eye-comfort filter, a screen dimmer, or a floating assistive-
 * touch widget — all of which set the window-obscured flag. So we surface the event to the backend
 * (which owns risk scoring) and let the touch through, mirroring the soft-signal approach used
 * across [RiskSignalStore].
 *
 * Layered, because no single mechanism is sufficient:
 * 1. [recordObscuredTouch] — called from the activity's `dispatchTouchEvent` (so it sees every
 *    touch before any child consumes it): if the touch arrived through an obscuring window, record
 *    a soft risk signal. It does NOT drop the touch and never escalates to a gate dialog.
 * 2. [onScreenForeground]/[onScreenBackground] — API 31+ `setHideOverlayWindows`, which hides
 *    other apps' overlays entirely while a sensitive screen is foregrounded (the one mechanism
 *    that actually neutralises an overlay without penalising the user's input).
 * 3. [applyFlagSecure] — `FLAG_SECURE`. Note: this is anti-screen-capture (blocks
 *    screenshots/recording/non-secure displays), NOT an overlay defense; included because
 *    sensitive screens want both.
 *
 * Below API 31 there is no `setHideOverlayWindows`, so a determined full-overlay phishing window
 * cannot be reliably prevented client-side. We don't pretend otherwise: [onScreenForeground]
 * emits a risk signal so the server-side team owns the compensating control.
 *
 * Stateless by design: every method takes the [Activity] it needs and stores nothing, so
 * a long-lived caller can never leak a Window or Activity through this guard.
 *
 * @author Sayedul Haque Sarker Sezan, email: sezansarker@gmail.com
 */
object SensitiveScreenGuard {

    private const val TAG = "SensitiveScreenGuard"

    /**
     * Apply FLAG_SECURE to the activity window.
     *
     * IMPORTANT: FLAG_SECURE is an ANTI-SCREEN-CAPTURE control (no screenshots, no screen
     * recording, content excluded from non-secure displays). It is NOT an overlay/tapjacking
     * defense — an overlay can still be drawn on top. Overlay handling ([recordObscuredTouch] +
     * [onScreenForeground]) is separate; this is a complementary control.
     */
    fun applyFlagSecure(activity: Activity) {
        try {
            activity.window.setFlags(
                WindowManager.LayoutParams.FLAG_SECURE,
                WindowManager.LayoutParams.FLAG_SECURE
            )
        } catch (e: Exception) {
            Log.w(TAG, "applyFlagSecure failed: ${e.javaClass.simpleName}")
        }
    }

    /**
     * Clear FLAG_SECURE. Call when leaving a sensitive screen so the secure flag doesn't
     * persist for the rest of the activity's life. (Harmless to call when the flag isn't set.)
     */
    fun clearFlagSecure(activity: Activity) {
        try {
            if (!activity.isFinishing && !activity.isDestroyed) {
                activity.window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
            } else {
                Log.w(TAG, "clearFlagSecure called on a destroyed activity")
            }
        } catch (e: Exception) {
            Log.w(TAG, "clearFlagSecure failed: ${e.javaClass.simpleName}")
        }
    }

    /**
     * Overlay touch detection. Call from the sensitive activity's `dispatchTouchEvent` (the
     * activity-level entry point sees every touch *before* any child view consumes it — an
     * `OnTouchListener` on a container would miss touches the children eat).
     *
     * When the [event] arrived through an obscuring window (and, on API 29+, a partially obscuring
     * one), record a soft risk signal so the backend can weigh it. The touch is NOT dropped and
     * never pops a gate: hard-blocking would lock out legitimate users running a blue-light filter,
     * screen dimmer, or floating assistive-touch app. No-op for normal touches.
     */
    fun recordObscuredTouch(event: MotionEvent) {
        if (!isObscured(event)) return
        Log.w(TAG, "Obscured touch observed over a sensitive screen (allowed, signalled)")
        RiskSignalStore.markObscuredTouchSeen()
    }

    private fun isObscured(event: MotionEvent): Boolean {
        val obscured = (event.flags and MotionEvent.FLAG_WINDOW_IS_OBSCURED) != 0
        // FLAG_WINDOW_IS_PARTIALLY_OBSCURED only exists from API 29; guard the constant.
        val partiallyObscured = Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q &&
                (event.flags and MotionEvent.FLAG_WINDOW_IS_PARTIALLY_OBSCURED) != 0
        return obscured || partiallyObscured
    }

    /**
     * Call when a sensitive screen comes to the foreground.
     * * API 31+ : hide all other apps' overlay windows for the duration.
     * * API < 31: `setHideOverlayWindows` doesn't exist — full-overlay phishing can't be
     *   reliably blocked client-side, so emit a risk signal and let the server own the control.
     */
    fun onScreenForeground(activity: Activity) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            try {
                if (!activity.isFinishing && !activity.isDestroyed) {
                    activity.window.setHideOverlayWindows(true)
                } else {
                    Log.w(TAG, "onScreenForeground called on a destroyed activity")
                }
            } catch (e: Exception) {
                Log.w(TAG, "setHideOverlayWindows(true) failed: ${e.javaClass.simpleName}")
            }
        } else {
            RiskSignalStore.markOverlayBelowApi31()
        }
    }

    /**
     * Call when a sensitive screen leaves the foreground. Resets the API 31+ overlay hiding so
     * we don't suppress overlays for the rest of the app. No-op below API 31. Stores nothing,
     * so there is no Window reference to leak.
     */
    fun onScreenBackground(activity: Activity) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            try {
                if (!activity.isFinishing && !activity.isDestroyed) {
                    activity.window.setHideOverlayWindows(false)
                } else {
                    Log.w(TAG, "onScreenBackground called on a destroyed activity")
                }
            } catch (e: Exception) {
                Log.w(TAG, "setHideOverlayWindows(false) failed: ${e.javaClass.simpleName}")
            }
        }
    }
}
