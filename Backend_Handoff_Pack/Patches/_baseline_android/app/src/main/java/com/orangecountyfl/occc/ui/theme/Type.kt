package com.orangecountyfl.occc.ui.theme

import androidx.compose.material3.Typography
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.Font
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.font.FontStyle
import androidx.compose.ui.unit.sp
import com.orangecountyfl.occc.R

// Brand font families (Verdana is bundled; Gotham requires supplied font files)
val VerdanaFontFamily = FontFamily(
    Font(R.font.verdana_regular, FontWeight.Normal),
    Font(R.font.verdana_bold, FontWeight.Bold),
    Font(R.font.verdana_italic, FontWeight.Normal, FontStyle.Italic),
    Font(R.font.verdana_bold_italic, FontWeight.Bold, FontStyle.Italic)
)

val GothamFontFamily = FontFamily.SansSerif

// Typography matching iOS app styling
val Typography = Typography(
    // Display styles
    displayLarge = TextStyle(
        fontFamily = GothamFontFamily,
        fontWeight = FontWeight.Bold,
        fontSize = 57.sp,
        lineHeight = 64.sp,
        letterSpacing = (-0.25).sp,
        color = OCCCColors.Black
    ),
    displayMedium = TextStyle(
        fontFamily = GothamFontFamily,
        fontWeight = FontWeight.Bold,
        fontSize = 45.sp,
        lineHeight = 52.sp,
        letterSpacing = 0.sp,
        color = OCCCColors.Black
    ),
    displaySmall = TextStyle(
        fontFamily = GothamFontFamily,
        fontWeight = FontWeight.Bold,
        fontSize = 36.sp,
        lineHeight = 44.sp,
        letterSpacing = 0.sp,
        color = OCCCColors.Black
    ),

    // Headline styles
    headlineLarge = TextStyle(
        fontFamily = GothamFontFamily,
        fontWeight = FontWeight.Bold,
        fontSize = 32.sp,
        lineHeight = 40.sp,
        letterSpacing = 0.sp,
        color = OCCCColors.Black
    ),
    headlineMedium = TextStyle(
        fontFamily = GothamFontFamily,
        fontWeight = FontWeight.Bold,
        fontSize = 28.sp,
        lineHeight = 36.sp,
        letterSpacing = 0.sp,
        color = OCCCColors.Black
    ),
    headlineSmall = TextStyle(
        fontFamily = GothamFontFamily,
        fontWeight = FontWeight.SemiBold,
        fontSize = 24.sp,
        lineHeight = 32.sp,
        letterSpacing = 0.sp,
        color = OCCCColors.Black
    ),

    // Title styles
    titleLarge = TextStyle(
        fontFamily = GothamFontFamily,
        fontWeight = FontWeight.Bold,
        fontSize = 22.sp,
        lineHeight = 28.sp,
        letterSpacing = 0.sp,
        color = OCCCColors.Black
    ),
    titleMedium = TextStyle(
        fontFamily = GothamFontFamily,
        fontWeight = FontWeight.SemiBold,
        fontSize = 16.sp,
        lineHeight = 24.sp,
        letterSpacing = 0.15.sp,
        color = OCCCColors.Black
    ),
    titleSmall = TextStyle(
        fontFamily = GothamFontFamily,
        fontWeight = FontWeight.Medium,
        fontSize = 14.sp,
        lineHeight = 20.sp,
        letterSpacing = 0.1.sp,
        color = OCCCColors.Black
    ),

    // Body styles
    bodyLarge = TextStyle(
        fontFamily = VerdanaFontFamily,
        fontWeight = FontWeight.Normal,
        fontSize = 16.sp,
        lineHeight = 24.sp,
        letterSpacing = 0.5.sp,
        color = OCCCColors.Gray
    ),
    bodyMedium = TextStyle(
        fontFamily = VerdanaFontFamily,
        fontWeight = FontWeight.Normal,
        fontSize = 14.sp,
        lineHeight = 20.sp,
        letterSpacing = 0.25.sp,
        color = OCCCColors.Gray
    ),
    bodySmall = TextStyle(
        fontFamily = VerdanaFontFamily,
        fontWeight = FontWeight.Normal,
        fontSize = 12.sp,
        lineHeight = 16.sp,
        letterSpacing = 0.4.sp,
        color = OCCCColors.Gray
    ),

    // Label styles
    labelLarge = TextStyle(
        fontFamily = VerdanaFontFamily,
        fontWeight = FontWeight.Medium,
        fontSize = 14.sp,
        lineHeight = 20.sp,
        letterSpacing = 0.1.sp,
        color = OCCCColors.Gray
    ),
    labelMedium = TextStyle(
        fontFamily = VerdanaFontFamily,
        fontWeight = FontWeight.Medium,
        fontSize = 12.sp,
        lineHeight = 16.sp,
        letterSpacing = 0.5.sp,
        color = OCCCColors.Gray
    ),
    labelSmall = TextStyle(
        fontFamily = VerdanaFontFamily,
        fontWeight = FontWeight.Medium,
        fontSize = 11.sp,
        lineHeight = 16.sp,
        letterSpacing = 0.5.sp,
        color = OCCCColors.Gray
    )
)
