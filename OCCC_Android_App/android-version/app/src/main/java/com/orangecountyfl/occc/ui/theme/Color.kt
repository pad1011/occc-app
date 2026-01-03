package com.orangecountyfl.occc.ui.theme

import androidx.compose.ui.graphics.Color

// OCCC Brand Colors (matching iOS Color+Brand.swift)
object OCCCColors {
    // Primary Orange - Pantone 021 C
    val Orange = Color(0xFFF47920)

    // Dark Orange - Pantone 173 C
    val DarkOrange = Color(0xFFBD5828)

    // Red/Orange (Coral) - Pantone 166 C
    val RedOrange = Color(0xFFF15922)
    val Coral = RedOrange

    // Gold - Pantone 137 C
    val Gold = Color(0xFFFCAF17)

    // Yellow - Pantone 121 C
    val Yellow = Color(0xFFF4D35E)

    // Gray - Pantone Cool Gray 11 C (for text)
    val Gray = Color(0xFF58595B)

    // Black - Pantone Process Black C
    val Black = Color(0xFF231F20)

    val White = Color(0xFFFFFFFF)

    // Accessible Orange (darker for small text WCAG AA compliance)
    val OrangeAccessible = Color(0xFFD96A1D)

    // Brand tints for backgrounds
    val OrangeTint = Color(0xFFFFF0E6)
    val GoldTint = Color(0xFFFFF8E6)
    val RedTint = Color(0xFFFFEDE6)
    val YellowTint = Color(0xFFFFF5CC)

    // Neutral background
    val LightGray = Color(0xFFF2F2F2)

    // Map Background
    val MapBackground = Color(0xFFF0EBE3)

    // Semantic accents within brand palette
    val Success = Gold
    val Warning = RedOrange
    val Info = Orange
    val Error = RedOrange
}

// Material 3 Light Theme Colors
val md_theme_light_primary = OCCCColors.Orange
val md_theme_light_onPrimary = OCCCColors.White
val md_theme_light_primaryContainer = OCCCColors.OrangeTint
val md_theme_light_onPrimaryContainer = OCCCColors.DarkOrange
val md_theme_light_secondary = OCCCColors.RedOrange
val md_theme_light_onSecondary = OCCCColors.White
val md_theme_light_secondaryContainer = OCCCColors.RedTint
val md_theme_light_onSecondaryContainer = OCCCColors.DarkOrange
val md_theme_light_tertiary = OCCCColors.Gold
val md_theme_light_onTertiary = OCCCColors.Black
val md_theme_light_tertiaryContainer = OCCCColors.GoldTint
val md_theme_light_onTertiaryContainer = OCCCColors.Black
val md_theme_light_error = OCCCColors.Error
val md_theme_light_errorContainer = OCCCColors.RedTint
val md_theme_light_onError = OCCCColors.White
val md_theme_light_onErrorContainer = OCCCColors.Black
val md_theme_light_background = OCCCColors.White
val md_theme_light_onBackground = OCCCColors.Black
val md_theme_light_surface = OCCCColors.White
val md_theme_light_onSurface = OCCCColors.Gray
val md_theme_light_surfaceVariant = OCCCColors.LightGray
val md_theme_light_onSurfaceVariant = OCCCColors.Gray
val md_theme_light_outline = Color(0xFFE0E0E0)
val md_theme_light_inverseOnSurface = OCCCColors.White
val md_theme_light_inverseSurface = OCCCColors.Black
val md_theme_light_inversePrimary = OCCCColors.Orange
val md_theme_light_surfaceTint = OCCCColors.Orange
val md_theme_light_outlineVariant = OCCCColors.LightGray
val md_theme_light_scrim = OCCCColors.Black

// Material 3 Dark Theme Colors
val md_theme_dark_primary = OCCCColors.Orange
val md_theme_dark_onPrimary = OCCCColors.White
val md_theme_dark_primaryContainer = OCCCColors.DarkOrange
val md_theme_dark_onPrimaryContainer = OCCCColors.White
val md_theme_dark_secondary = OCCCColors.Gold
val md_theme_dark_onSecondary = OCCCColors.Black
val md_theme_dark_secondaryContainer = OCCCColors.RedOrange
val md_theme_dark_onSecondaryContainer = OCCCColors.White
val md_theme_dark_tertiary = OCCCColors.Yellow
val md_theme_dark_onTertiary = OCCCColors.Black
val md_theme_dark_tertiaryContainer = OCCCColors.Gold
val md_theme_dark_onTertiaryContainer = OCCCColors.Black
val md_theme_dark_error = OCCCColors.Error
val md_theme_dark_errorContainer = OCCCColors.RedOrange
val md_theme_dark_onError = OCCCColors.White
val md_theme_dark_onErrorContainer = OCCCColors.White
val md_theme_dark_background = OCCCColors.Black
val md_theme_dark_onBackground = OCCCColors.White
val md_theme_dark_surface = OCCCColors.Black
val md_theme_dark_onSurface = OCCCColors.White
val md_theme_dark_surfaceVariant = OCCCColors.Gray
val md_theme_dark_onSurfaceVariant = OCCCColors.White
val md_theme_dark_outline = OCCCColors.Gray
val md_theme_dark_inverseOnSurface = OCCCColors.Black
val md_theme_dark_inverseSurface = OCCCColors.White
val md_theme_dark_inversePrimary = OCCCColors.Orange
val md_theme_dark_surfaceTint = OCCCColors.Orange
val md_theme_dark_outlineVariant = OCCCColors.Gray
val md_theme_dark_scrim = OCCCColors.Black
