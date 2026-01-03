package com.orangecountyfl.occc.util

import android.content.Context
import android.content.res.Configuration
import android.os.Build
import android.os.LocaleList
import androidx.appcompat.app.AppCompatDelegate
import androidx.core.os.LocaleListCompat
import com.orangecountyfl.occc.data.local.PreferencesManager
import dagger.hilt.android.qualifiers.ApplicationContext
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.map
import java.util.Locale
import javax.inject.Inject
import javax.inject.Singleton

/**
 * LocaleManager handles app-wide language/locale changes.
 * Supports runtime language switching without requiring app restart on Android 13+.
 */
@Singleton
class LocaleManager @Inject constructor(
    @ApplicationContext private val context: Context,
    private val preferencesManager: PreferencesManager
) {
    companion object {
        // Supported language codes
        const val ENGLISH = "en"
        const val SPANISH = "es"
        const val FRENCH = "fr"
        const val GERMAN = "de"
        const val PORTUGUESE = "pt"
        const val CHINESE = "zh"
        const val JAPANESE = "ja"
        const val KOREAN = "ko"
        const val ARABIC = "ar"
        const val HINDI = "hi"
        const val ITALIAN = "it"
        const val DUTCH = "nl"

        val SUPPORTED_LANGUAGES = listOf(
            ENGLISH, SPANISH, FRENCH, GERMAN, PORTUGUESE,
            CHINESE, JAPANESE, KOREAN, ARABIC, HINDI, ITALIAN, DUTCH
        )

        fun getLanguageName(code: String): String = when (code) {
            ENGLISH -> "English"
            SPANISH -> "Spanish"
            FRENCH -> "French"
            GERMAN -> "German"
            PORTUGUESE -> "Portuguese"
            CHINESE -> "Chinese"
            JAPANESE -> "Japanese"
            KOREAN -> "Korean"
            ARABIC -> "Arabic"
            HINDI -> "Hindi"
            ITALIAN -> "Italian"
            DUTCH -> "Dutch"
            else -> "English"
        }

        fun getNativeName(code: String): String = when (code) {
            ENGLISH -> "English"
            SPANISH -> "Español"
            FRENCH -> "Français"
            GERMAN -> "Deutsch"
            PORTUGUESE -> "Português"
            CHINESE -> "中文"
            JAPANESE -> "日本語"
            KOREAN -> "한국어"
            ARABIC -> "العربية"
            HINDI -> "हिन्दी"
            ITALIAN -> "Italiano"
            DUTCH -> "Nederlands"
            else -> "English"
        }

        fun getFlag(code: String): String = when (code) {
            ENGLISH -> "🇺🇸"
            SPANISH -> "🇪🇸"
            FRENCH -> "🇫🇷"
            GERMAN -> "🇩🇪"
            PORTUGUESE -> "🇧🇷"
            CHINESE -> "🇨🇳"
            JAPANESE -> "🇯🇵"
            KOREAN -> "🇰🇷"
            ARABIC -> "🇸🇦"
            HINDI -> "🇮🇳"
            ITALIAN -> "🇮🇹"
            DUTCH -> "🇳🇱"
            else -> "🇺🇸"
        }
    }

    /**
     * Get the current language code as a Flow
     */
    val currentLanguage: Flow<String> = preferencesManager.selectedLanguage

    /**
     * Set the app language
     * Uses per-app language API on Android 13+ for seamless switching
     */
    suspend fun setLanguage(languageCode: String) {
        // Save preference
        preferencesManager.setSelectedLanguage(languageCode)

        // Apply locale change
        applyLocale(languageCode)
    }

    /**
     * Apply the locale to the app
     */
    private fun applyLocale(languageCode: String) {
        val locale = Locale(languageCode)

        // Use per-app language API on Android 13+
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            val localeList = LocaleListCompat.forLanguageTags(languageCode)
            AppCompatDelegate.setApplicationLocales(localeList)
        } else {
            // For older versions, we need to update configuration
            Locale.setDefault(locale)
            val config = Configuration(context.resources.configuration)
            config.setLocale(locale)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                config.setLocales(LocaleList(locale))
            }
            @Suppress("DEPRECATION")
            context.resources.updateConfiguration(config, context.resources.displayMetrics)
        }
    }

    /**
     * Get localized context with the selected language
     */
    fun getLocalizedContext(baseContext: Context, languageCode: String): Context {
        val locale = Locale(languageCode)
        Locale.setDefault(locale)

        val config = Configuration(baseContext.resources.configuration)
        config.setLocale(locale)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            config.setLocales(LocaleList(locale))
        }

        return baseContext.createConfigurationContext(config)
    }

    /**
     * Initialize locale from saved preferences
     * Should be called in Application.onCreate()
     */
    suspend fun initializeLocale() {
        preferencesManager.selectedLanguage.collect { languageCode ->
            applyLocale(languageCode)
        }
    }

    /**
     * Get the current locale
     */
    fun getCurrentLocale(): Locale {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            context.resources.configuration.locales[0]
        } else {
            @Suppress("DEPRECATION")
            context.resources.configuration.locale
        }
    }

    /**
     * Check if current layout direction is RTL (for Arabic, etc.)
     */
    fun isRtl(): Boolean {
        return context.resources.configuration.layoutDirection == Configuration.SCREENLAYOUT_LAYOUTDIR_RTL
    }

    /**
     * Check if the language is RTL
     */
    fun isRtlLanguage(languageCode: String): Boolean {
        return languageCode == ARABIC
    }
}
