package com.orangecountyfl.occc.ui.theme

import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.Shapes
import androidx.compose.ui.unit.dp

val Shapes = Shapes(
    // Small - for buttons, chips
    small = RoundedCornerShape(8.dp),

    // Medium - for cards
    medium = RoundedCornerShape(12.dp),

    // Large - for bottom sheets, dialogs
    large = RoundedCornerShape(20.dp),

    // Extra Large - for modals
    extraLarge = RoundedCornerShape(24.dp)
)
