package com.orangecountyfl.occc.ui.screens.settings

import android.os.Build
import androidx.appcompat.app.AppCompatDelegate
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.core.os.LocaleListCompat
import com.orangecountyfl.occc.R
import com.orangecountyfl.occc.ui.theme.OCCCColors

data class LanguageOption(
    val code: String,
    val name: String,
    val nativeName: String,
    val flag: String
)

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun LanguageSettingsScreen(
    onNavigateBack: () -> Unit
) {
    val context = LocalContext.current

    // Get current app locale
    val currentLocale = remember {
        val locales = AppCompatDelegate.getApplicationLocales()
        if (locales.isEmpty) {
            context.resources.configuration.locales[0]?.language ?: "en"
        } else {
            locales[0]?.language ?: "en"
        }
    }

    var selectedLanguage by remember { mutableStateOf(currentLocale) }
    var autoTranslateEnabled by remember { mutableStateOf(true) }
    var translateEvents by remember { mutableStateOf(true) }
    var translateMaps by remember { mutableStateOf(true) }
    var translateNotifications by remember { mutableStateOf(false) }

    val languages = listOf(
        LanguageOption("en", "English", "English", "🇺🇸"),
        LanguageOption("es", "Spanish", "Español", "🇪🇸"),
        LanguageOption("fr", "French", "Français", "🇫🇷"),
        LanguageOption("de", "German", "Deutsch", "🇩🇪"),
        LanguageOption("pt", "Portuguese", "Português", "🇧🇷"),
        LanguageOption("zh", "Chinese", "中文", "🇨🇳"),
        LanguageOption("ja", "Japanese", "日本語", "🇯🇵"),
        LanguageOption("ko", "Korean", "한국어", "🇰🇷"),
        LanguageOption("ar", "Arabic", "العربية", "🇸🇦"),
        LanguageOption("it", "Italian", "Italiano", "🇮🇹")
    )

    // Function to apply locale change
    fun applyLocale(languageCode: String) {
        val localeList = LocaleListCompat.forLanguageTags(languageCode)
        AppCompatDelegate.setApplicationLocales(localeList)
    }

    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text(stringResource(R.string.language_settings_title)) },
                navigationIcon = {
                    IconButton(onClick = onNavigateBack) {
                        Icon(Icons.Default.ArrowBack, contentDescription = stringResource(R.string.action_back))
                    }
                }
            )
        }
    ) { paddingValues ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(paddingValues)
                .verticalScroll(rememberScrollState())
        ) {
            // Current Language Card
            Surface(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(16.dp),
                shape = RoundedCornerShape(16.dp),
                color = OCCCColors.DarkOrange.copy(alpha = 0.1f)
            ) {
                Row(
                    modifier = Modifier.padding(16.dp),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Icon(
                        imageVector = Icons.Default.Language,
                        contentDescription = null,
                        tint = OCCCColors.DarkOrange,
                        modifier = Modifier.size(32.dp)
                    )
                    Spacer(modifier = Modifier.width(16.dp))
                    Column {
                        Text(
                            text = stringResource(R.string.language_current),
                            style = MaterialTheme.typography.bodySmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )
                        Text(
                            text = languages.find { it.code == selectedLanguage }?.name ?: "English",
                            style = MaterialTheme.typography.titleMedium,
                            fontWeight = FontWeight.Bold
                        )
                    }
                }
            }

            // Language Selection Section
            Text(
                text = stringResource(R.string.language_select),
                style = MaterialTheme.typography.labelMedium,
                color = OCCCColors.Gray.copy(alpha = 0.6f),
                modifier = Modifier.padding(horizontal = 16.dp, vertical = 8.dp)
            )

            Surface(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(horizontal = 16.dp),
                shape = RoundedCornerShape(12.dp),
                color = Color.White
            ) {
                Column {
                    languages.forEachIndexed { index, language ->
                        LanguageItem(
                            language = language,
                            isSelected = selectedLanguage == language.code,
                            onClick = {
                                selectedLanguage = language.code
                                applyLocale(language.code)
                            }
                        )
                        if (index < languages.size - 1) {
                            HorizontalDivider(
                                modifier = Modifier.padding(start = 56.dp),
                                color = OCCCColors.LightGray
                            )
                        }
                    }
                }
            }

            Spacer(modifier = Modifier.height(24.dp))

            // Translation Settings Section
            Text(
                text = stringResource(R.string.language_translation_options),
                style = MaterialTheme.typography.labelMedium,
                color = OCCCColors.Gray.copy(alpha = 0.6f),
                modifier = Modifier.padding(horizontal = 16.dp, vertical = 8.dp)
            )

            Surface(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(horizontal = 16.dp),
                shape = RoundedCornerShape(12.dp),
                color = Color.White
            ) {
                Column {
                    TranslationToggle(
                        title = stringResource(R.string.language_auto_translate),
                        description = stringResource(R.string.language_auto_translate_desc),
                        checked = autoTranslateEnabled,
                        onCheckedChange = { autoTranslateEnabled = it }
                    )
                    HorizontalDivider(
                        modifier = Modifier.padding(start = 16.dp),
                        color = OCCCColors.LightGray
                    )
                    TranslationToggle(
                        title = stringResource(R.string.language_translate_events),
                        description = stringResource(R.string.language_translate_events_desc),
                        checked = translateEvents,
                        onCheckedChange = { translateEvents = it },
                        enabled = autoTranslateEnabled
                    )
                    HorizontalDivider(
                        modifier = Modifier.padding(start = 16.dp),
                        color = OCCCColors.LightGray
                    )
                    TranslationToggle(
                        title = stringResource(R.string.language_translate_maps),
                        description = stringResource(R.string.language_translate_maps_desc),
                        checked = translateMaps,
                        onCheckedChange = { translateMaps = it },
                        enabled = autoTranslateEnabled
                    )
                    HorizontalDivider(
                        modifier = Modifier.padding(start = 16.dp),
                        color = OCCCColors.LightGray
                    )
                    TranslationToggle(
                        title = stringResource(R.string.language_translate_notifications),
                        description = stringResource(R.string.language_translate_notifications_desc),
                        checked = translateNotifications,
                        onCheckedChange = { translateNotifications = it },
                        enabled = autoTranslateEnabled
                    )
                }
            }

            // Info note
            Text(
                text = stringResource(R.string.language_translation_note),
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                modifier = Modifier.padding(16.dp)
            )

            Spacer(modifier = Modifier.height(80.dp))
        }
    }
}

@Composable
private fun LanguageItem(
    language: LanguageOption,
    isSelected: Boolean,
    onClick: () -> Unit
) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .clickable(onClick = onClick)
            .padding(16.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        Text(
            text = language.flag,
            style = MaterialTheme.typography.headlineSmall
        )
        Spacer(modifier = Modifier.width(16.dp))
        Column(modifier = Modifier.weight(1f)) {
            Text(
                text = language.name,
                style = MaterialTheme.typography.bodyMedium,
                fontWeight = FontWeight.Medium
            )
            Text(
                text = language.nativeName,
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant
            )
        }
        if (isSelected) {
            Icon(
                imageVector = Icons.Default.Check,
                contentDescription = "Selected",
                tint = OCCCColors.Orange
            )
        }
    }
}

@Composable
private fun TranslationToggle(
    title: String,
    description: String,
    checked: Boolean,
    onCheckedChange: (Boolean) -> Unit,
    enabled: Boolean = true
) {
    Row(
        modifier = Modifier
            .fillMaxWidth()
            .padding(16.dp),
        verticalAlignment = Alignment.CenterVertically
    ) {
        Column(modifier = Modifier.weight(1f)) {
            Text(
                text = title,
                style = MaterialTheme.typography.bodyMedium,
                fontWeight = FontWeight.Medium,
                color = if (enabled) Color.Unspecified
                    else MaterialTheme.colorScheme.onSurface.copy(alpha = 0.5f)
            )
            Text(
                text = description,
                style = MaterialTheme.typography.bodySmall,
                color = MaterialTheme.colorScheme.onSurfaceVariant.copy(
                    alpha = if (enabled) 1f else 0.5f
                )
            )
        }
        Switch(
            checked = checked,
            onCheckedChange = onCheckedChange,
            enabled = enabled,
            colors = SwitchDefaults.colors(
                checkedThumbColor = Color.White,
                checkedTrackColor = OCCCColors.Orange
            )
        )
    }
}
