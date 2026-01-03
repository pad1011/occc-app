package com.orangecountyfl.occc.util

import android.content.Context
import android.os.Build
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import android.view.HapticFeedbackConstants
import android.view.View
import dagger.hilt.android.qualifiers.ApplicationContext
import javax.inject.Inject
import javax.inject.Singleton

/**
 * HapticManager provides centralized haptic feedback functionality
 * throughout the OCCC app, matching iOS haptic patterns.
 */
@Singleton
class HapticManager @Inject constructor(
    @ApplicationContext private val context: Context
) {
    private val vibrator: Vibrator? by lazy {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            val vibratorManager = context.getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as? VibratorManager
            vibratorManager?.defaultVibrator
        } else {
            @Suppress("DEPRECATION")
            context.getSystemService(Context.VIBRATOR_SERVICE) as? Vibrator
        }
    }

    private var isEnabled: Boolean = true

    /**
     * Enable or disable haptic feedback globally
     */
    fun setEnabled(enabled: Boolean) {
        isEnabled = enabled
    }

    /**
     * Light impact feedback - for subtle interactions like button taps
     */
    fun lightImpact() {
        if (!isEnabled) return
        performHaptic(HapticType.LIGHT)
    }

    /**
     * Medium impact feedback - for standard interactions
     */
    fun mediumImpact() {
        if (!isEnabled) return
        performHaptic(HapticType.MEDIUM)
    }

    /**
     * Heavy impact feedback - for significant actions
     */
    fun heavyImpact() {
        if (!isEnabled) return
        performHaptic(HapticType.HEAVY)
    }

    /**
     * Selection changed feedback - for picker/toggle changes
     */
    fun selectionChanged() {
        if (!isEnabled) return
        performHaptic(HapticType.SELECTION)
    }

    /**
     * Success notification feedback
     */
    fun notificationSuccess() {
        if (!isEnabled) return
        performHaptic(HapticType.SUCCESS)
    }

    /**
     * Warning notification feedback
     */
    fun notificationWarning() {
        if (!isEnabled) return
        performHaptic(HapticType.WARNING)
    }

    /**
     * Error notification feedback
     */
    fun notificationError() {
        if (!isEnabled) return
        performHaptic(HapticType.ERROR)
    }

    /**
     * Soft impact - for very subtle feedback
     */
    fun softImpact() {
        if (!isEnabled) return
        performHaptic(HapticType.SOFT)
    }

    /**
     * Rigid impact - for firm feedback
     */
    fun rigidImpact() {
        if (!isEnabled) return
        performHaptic(HapticType.RIGID)
    }

    /**
     * Perform haptic feedback on a View using system constants
     */
    fun performViewHaptic(view: View, feedbackConstant: Int = HapticFeedbackConstants.KEYBOARD_TAP) {
        if (!isEnabled) return
        view.performHapticFeedback(feedbackConstant)
    }

    private fun performHaptic(type: HapticType) {
        vibrator?.let { vib ->
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                val effect = when (type) {
                    HapticType.LIGHT -> VibrationEffect.createPredefined(VibrationEffect.EFFECT_TICK)
                    HapticType.MEDIUM -> VibrationEffect.createPredefined(VibrationEffect.EFFECT_CLICK)
                    HapticType.HEAVY -> VibrationEffect.createPredefined(VibrationEffect.EFFECT_HEAVY_CLICK)
                    HapticType.SELECTION -> VibrationEffect.createPredefined(VibrationEffect.EFFECT_TICK)
                    HapticType.SUCCESS -> VibrationEffect.createPredefined(VibrationEffect.EFFECT_CLICK)
                    HapticType.WARNING -> VibrationEffect.createPredefined(VibrationEffect.EFFECT_DOUBLE_CLICK)
                    HapticType.ERROR -> VibrationEffect.createPredefined(VibrationEffect.EFFECT_HEAVY_CLICK)
                    HapticType.SOFT -> VibrationEffect.createPredefined(VibrationEffect.EFFECT_TICK)
                    HapticType.RIGID -> VibrationEffect.createPredefined(VibrationEffect.EFFECT_HEAVY_CLICK)
                }
                vib.vibrate(effect)
            } else {
                // Fallback for older devices
                val duration = when (type) {
                    HapticType.LIGHT, HapticType.SOFT, HapticType.SELECTION -> 10L
                    HapticType.MEDIUM, HapticType.SUCCESS -> 20L
                    HapticType.HEAVY, HapticType.RIGID, HapticType.ERROR -> 30L
                    HapticType.WARNING -> 25L
                }
                @Suppress("DEPRECATION")
                vib.vibrate(duration)
            }
        }
    }

    private enum class HapticType {
        LIGHT,
        MEDIUM,
        HEAVY,
        SELECTION,
        SUCCESS,
        WARNING,
        ERROR,
        SOFT,
        RIGID
    }

    companion object {
        /**
         * Convenience extension for Compose - perform light haptic feedback
         */
        fun Context.lightHaptic() {
            val vibrator = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                val vibratorManager = getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as? VibratorManager
                vibratorManager?.defaultVibrator
            } else {
                @Suppress("DEPRECATION")
                getSystemService(Context.VIBRATOR_SERVICE) as? Vibrator
            }

            vibrator?.let {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                    it.vibrate(VibrationEffect.createPredefined(VibrationEffect.EFFECT_TICK))
                } else {
                    @Suppress("DEPRECATION")
                    it.vibrate(10L)
                }
            }
        }
    }
}
