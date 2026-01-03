package com.orangecountyfl.occc.ui.screens.common

import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ArrowBack
import androidx.compose.material.icons.filled.Lock
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TopAppBar
import androidx.compose.runtime.Composable
import androidx.compose.foundation.layout.padding
import androidx.compose.ui.Modifier
import com.orangecountyfl.occc.ui.components.EmptyStateView

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun FeatureUnavailableScreen(
    title: String,
    message: String,
    onNavigateBack: () -> Unit,
    modifier: Modifier = Modifier
) {
    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text(title) },
                navigationIcon = {
                    IconButton(onClick = onNavigateBack) {
                        Icon(
                            imageVector = Icons.Default.ArrowBack,
                            contentDescription = "Back"
                        )
                    }
                }
            )
        }
    ) { paddingValues ->
        EmptyStateView(
            icon = Icons.Default.Lock,
            title = title,
            message = message,
            modifier = modifier.padding(paddingValues),
            actionTitle = "Back",
            onAction = onNavigateBack
        )
    }
}
