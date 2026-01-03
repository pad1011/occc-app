package com.orangecountyfl.occc.ui.screens.favorites

import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material.icons.outlined.StarBorder
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import com.orangecountyfl.occc.ui.components.GlassCard
import com.orangecountyfl.occc.ui.theme.OCCCColors

sealed class FavoriteItem {
    data class EventFavorite(
        val id: String,
        val title: String,
        val date: String,
        val location: String
    ) : FavoriteItem()

    data class POIFavorite(
        val id: String,
        val name: String,
        val type: String,
        val building: String
    ) : FavoriteItem()
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun FavoritesScreen(
    onNavigateBack: () -> Unit,
    onNavigateToEvent: (String) -> Unit,
    onNavigateToPOI: (String) -> Unit
) {
    // Demo favorites data
    val favorites = remember {
        listOf(
            FavoriteItem.EventFavorite(
                id = "1",
                title = "Tech Conference 2025",
                date = "January 15-17, 2025",
                location = "North Concourse"
            ),
            FavoriteItem.POIFavorite(
                id = "r1",
                name = "Restroom - Level 1",
                type = "Restroom",
                building = "North Concourse"
            ),
            FavoriteItem.EventFavorite(
                id = "2",
                title = "Auto Show",
                date = "February 1-10, 2025",
                location = "West Building"
            )
        )
    }

    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text("Favorites") },
                navigationIcon = {
                    IconButton(onClick = onNavigateBack) {
                        Icon(Icons.Default.ArrowBack, contentDescription = "Back")
                    }
                }
            )
        }
    ) { paddingValues ->
        if (favorites.isEmpty()) {
            // Empty state
            Box(
                modifier = Modifier
                    .fillMaxSize()
                    .padding(paddingValues),
                contentAlignment = Alignment.Center
            ) {
                Column(
                    horizontalAlignment = Alignment.CenterHorizontally,
                    verticalArrangement = Arrangement.spacedBy(16.dp)
                ) {
                    Icon(
                        imageVector = Icons.Outlined.StarBorder,
                        contentDescription = null,
                        modifier = Modifier.size(64.dp),
                        tint = MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.5f)
                    )
                    Text(
                        text = "No Favorites Yet",
                        style = MaterialTheme.typography.titleLarge,
                        fontWeight = FontWeight.Bold
                    )
                    Text(
                        text = "Save events and locations to find them quickly here",
                        style = MaterialTheme.typography.bodyMedium,
                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                        textAlign = TextAlign.Center,
                        modifier = Modifier.padding(horizontal = 32.dp)
                    )
                }
            }
        } else {
            LazyColumn(
                modifier = Modifier
                    .fillMaxSize()
                    .padding(paddingValues)
                    .padding(16.dp),
                verticalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                items(favorites) { favorite ->
                    when (favorite) {
                        is FavoriteItem.EventFavorite -> {
                            FavoriteCard(
                                icon = Icons.Default.CalendarMonth,
                                title = favorite.title,
                                subtitle = favorite.date,
                                detail = favorite.location,
                                onClick = { onNavigateToEvent(favorite.id) },
                                onRemove = { /* Remove from favorites */ }
                            )
                        }
                        is FavoriteItem.POIFavorite -> {
                            FavoriteCard(
                                icon = Icons.Default.LocationOn,
                                title = favorite.name,
                                subtitle = favorite.type,
                                detail = favorite.building,
                                onClick = { onNavigateToPOI(favorite.id) },
                                onRemove = { /* Remove from favorites */ }
                            )
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun FavoriteCard(
    icon: ImageVector,
    title: String,
    subtitle: String,
    detail: String,
    onClick: () -> Unit,
    onRemove: () -> Unit
) {
    GlassCard(
        modifier = Modifier
            .fillMaxWidth()
            .clickable(onClick = onClick)
    ) {
        Row(
            modifier = Modifier.padding(16.dp),
            horizontalArrangement = Arrangement.spacedBy(16.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            Surface(
                shape = RoundedCornerShape(12.dp),
                color = OCCCColors.Orange.copy(alpha = 0.1f),
                modifier = Modifier.size(48.dp)
            ) {
                Box(contentAlignment = Alignment.Center) {
                    Icon(
                        imageVector = icon,
                        contentDescription = null,
                        tint = OCCCColors.Orange
                    )
                }
            }
            Column(modifier = Modifier.weight(1f)) {
                Text(
                    text = title,
                    style = MaterialTheme.typography.titleSmall,
                    fontWeight = FontWeight.Bold
                )
                Text(
                    text = subtitle,
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
                Text(
                    text = detail,
                    style = MaterialTheme.typography.bodySmall,
                    color = OCCCColors.OrangeAccessible
                )
            }
            IconButton(onClick = onRemove) {
                Icon(
                    imageVector = Icons.Filled.Star,
                    contentDescription = "Remove from favorites",
                    tint = OCCCColors.Gold
                )
            }
        }
    }
}
