package com.orangecountyfl.occc.ui.screens.search

import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.focus.FocusRequester
import androidx.compose.ui.focus.focusRequester
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.hilt.navigation.compose.hiltViewModel
import com.orangecountyfl.occc.ui.components.GlassCard
import com.orangecountyfl.occc.ui.theme.OCCCColors

sealed class SearchResult {
    data class EventResult(val id: String, val title: String, val date: String, val location: String) : SearchResult()
    data class POIResult(val id: String, val name: String, val type: String, val location: String) : SearchResult()
}

data class SearchUiState(
    val query: String = "",
    val results: List<SearchResult> = emptyList(),
    val recentSearches: List<String> = emptyList(),
    val isLoading: Boolean = false
)

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun SearchScreen(
    onNavigateBack: () -> Unit,
    onNavigateToEvent: (String) -> Unit,
    onNavigateToPOI: (String) -> Unit
) {
    var query by remember { mutableStateOf("") }
    var results by remember { mutableStateOf<List<SearchResult>>(emptyList()) }
    val focusRequester = remember { FocusRequester() }

    LaunchedEffect(Unit) {
        focusRequester.requestFocus()
    }

    // Demo search results
    LaunchedEffect(query) {
        if (query.length >= 2) {
            results = generateDemoResults(query)
        } else {
            results = emptyList()
        }
    }

    Scaffold(
        topBar = {
            TopAppBar(
                navigationIcon = {
                    IconButton(onClick = onNavigateBack) {
                        Icon(Icons.Default.ArrowBack, contentDescription = "Back")
                    }
                },
                title = {
                    OutlinedTextField(
                        value = query,
                        onValueChange = { query = it },
                        modifier = Modifier
                            .fillMaxWidth()
                            .focusRequester(focusRequester),
                        placeholder = { Text("Search events, locations...") },
                        singleLine = true,
                        colors = OutlinedTextFieldDefaults.colors(
                            focusedBorderColor = Color.Transparent,
                            unfocusedBorderColor = Color.Transparent,
                            focusedContainerColor = Color.Transparent,
                            unfocusedContainerColor = Color.Transparent
                        ),
                        trailingIcon = {
                            if (query.isNotEmpty()) {
                                IconButton(onClick = { query = "" }) {
                                    Icon(Icons.Default.Clear, contentDescription = "Clear")
                                }
                            }
                        }
                    )
                }
            )
        }
    ) { paddingValues ->
        LazyColumn(
            modifier = Modifier
                .fillMaxSize()
                .padding(paddingValues)
                .padding(horizontal = 16.dp),
            verticalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            if (query.isEmpty()) {
                item {
                    Text(
                        text = "QUICK SEARCH",
                        style = MaterialTheme.typography.labelMedium,
                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                        modifier = Modifier.padding(vertical = 8.dp)
                    )
                }

                val quickSearches = listOf(
                    "Restrooms" to Icons.Default.Wc,
                    "Food" to Icons.Default.Restaurant,
                    "Parking" to Icons.Default.LocalParking,
                    "Information" to Icons.Default.Info
                )

                items(quickSearches) { (text, icon) ->
                    GlassCard(
                        modifier = Modifier
                            .fillMaxWidth()
                            .clickable { query = text }
                    ) {
                        Row(
                            modifier = Modifier.padding(16.dp),
                            horizontalArrangement = Arrangement.spacedBy(16.dp),
                            verticalAlignment = Alignment.CenterVertically
                        ) {
                            Icon(
                                imageVector = icon,
                                contentDescription = null,
                                tint = OCCCColors.Orange
                            )
                            Text(
                                text = text,
                                style = MaterialTheme.typography.bodyLarge
                            )
                        }
                    }
                }
            } else {
                if (results.isEmpty()) {
                    item {
                        Box(
                            modifier = Modifier
                                .fillMaxWidth()
                                .padding(vertical = 32.dp),
                            contentAlignment = Alignment.Center
                        ) {
                            Column(horizontalAlignment = Alignment.CenterHorizontally) {
                                Icon(
                                    imageVector = Icons.Default.SearchOff,
                                    contentDescription = null,
                                    modifier = Modifier.size(48.dp),
                                    tint = MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.5f)
                                )
                                Spacer(modifier = Modifier.height(8.dp))
                                Text(
                                    text = "No results found",
                                    style = MaterialTheme.typography.bodyLarge,
                                    color = MaterialTheme.colorScheme.onSurfaceVariant
                                )
                            }
                        }
                    }
                } else {
                    item {
                        Text(
                            text = "${results.size} RESULTS",
                            style = MaterialTheme.typography.labelMedium,
                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                            modifier = Modifier.padding(vertical = 8.dp)
                        )
                    }

                    items(results) { result ->
                        when (result) {
                            is SearchResult.EventResult -> {
                                SearchResultCard(
                                    icon = Icons.Default.CalendarMonth,
                                    title = result.title,
                                    subtitle = result.date,
                                    detail = result.location,
                                    onClick = { onNavigateToEvent(result.id) }
                                )
                            }
                            is SearchResult.POIResult -> {
                                SearchResultCard(
                                    icon = Icons.Default.LocationOn,
                                    title = result.name,
                                    subtitle = result.type,
                                    detail = result.location,
                                    onClick = { onNavigateToPOI(result.id) }
                                )
                            }
                        }
                    }
                }
            }

            item {
                Spacer(modifier = Modifier.height(16.dp))
            }
        }
    }
}

@Composable
private fun SearchResultCard(
    icon: androidx.compose.ui.graphics.vector.ImageVector,
    title: String,
    subtitle: String,
    detail: String,
    onClick: () -> Unit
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
            Icon(
                imageVector = Icons.Default.ChevronRight,
                contentDescription = null,
                tint = MaterialTheme.colorScheme.onSurfaceVariant.copy(alpha = 0.5f)
            )
        }
    }
}

private fun generateDemoResults(query: String): List<SearchResult> {
    val lowerQuery = query.lowercase()
    val results = mutableListOf<SearchResult>()

    // Demo events
    val demoEvents = listOf(
        Triple("1", "Tech Conference 2025", "North Concourse"),
        Triple("2", "Auto Show", "West Building"),
        Triple("3", "Home & Garden Expo", "South Concourse"),
        Triple("4", "Comic Convention", "North/South Halls")
    )

    demoEvents.filter { it.second.lowercase().contains(lowerQuery) }
        .forEach { (id, title, location) ->
            results.add(SearchResult.EventResult(id, title, "January 2025", location))
        }

    // Demo POIs
    val demoPOIs = listOf(
        Triple("r1", "Restroom", "North Concourse Level 1"),
        Triple("r2", "Restroom", "South Concourse Level 2"),
        Triple("f1", "Food Court", "North Concourse Level 1"),
        Triple("p1", "Parking Lot A", "North Entrance"),
        Triple("i1", "Information Desk", "Main Lobby")
    )

    demoPOIs.filter {
        it.second.lowercase().contains(lowerQuery) ||
                it.third.lowercase().contains(lowerQuery)
    }.forEach { (id, name, location) ->
        results.add(SearchResult.POIResult(id, name, "Point of Interest", location))
    }

    return results
}
