package com.orangecountyfl.occc.ui.screens.events

import androidx.compose.foundation.background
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
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.hilt.navigation.compose.hiltViewModel
import coil.compose.AsyncImage
import com.orangecountyfl.occc.domain.model.Event
import com.orangecountyfl.occc.util.CalendarManager
import com.orangecountyfl.occc.ui.theme.OCCCColors
import com.orangecountyfl.occc.R
import android.content.Intent
import android.net.Uri
import kotlinx.coroutines.launch
import java.time.ZoneId

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun EventDetailScreen(
    eventId: String,
    viewModel: EventsViewModel = hiltViewModel(),
    onNavigateBack: () -> Unit,
    onNavigateToMap: (String) -> Unit
) {
    val uiState by viewModel.uiState.collectAsState()
    val event = uiState.events.find { it.id == eventId }
    var isScheduled by remember { mutableStateOf(false) }
    val coroutineScope = rememberCoroutineScope()
    val context = LocalContext.current
    val calendarManager = remember { CalendarManager(context.applicationContext) }

    LaunchedEffect(eventId) {
        isScheduled = viewModel.isEventScheduled(eventId)
    }

    Scaffold(
        topBar = {
            TopAppBar(
                title = { },
                navigationIcon = {
                    IconButton(onClick = onNavigateBack) {
                        Icon(
                            imageVector = Icons.Default.Close,
                            contentDescription = stringResource(R.string.action_close)
                        )
                    }
                },
                actions = {
                    IconButton(onClick = {
                        event?.let { shareEvent ->
                            val calendarEvent = shareEvent.toCalendarEvent()
                            val intent = calendarManager.shareEventIntent(calendarEvent)
                            context.startActivity(intent)
                        }
                    }) {
                        Icon(
                            imageVector = Icons.Default.Share,
                            contentDescription = stringResource(R.string.event_detail_share)
                        )
                    }
                    IconButton(onClick = {
                        event?.let { ev ->
                            coroutineScope.launch {
                                isScheduled = viewModel.toggleScheduled(ev)
                            }
                        }
                    }) {
                        Icon(
                            imageVector = if (isScheduled) Icons.Filled.Star else Icons.Default.StarBorder,
                            contentDescription = if (isScheduled) {
                                stringResource(R.string.event_detail_remove_schedule)
                            } else {
                                stringResource(R.string.event_detail_add_schedule)
                            },
                            tint = if (isScheduled) OCCCColors.Gold else MaterialTheme.colorScheme.onSurface
                        )
                    }
                },
                colors = TopAppBarDefaults.topAppBarColors(
                    containerColor = Color.Transparent
                )
            )
        }
    ) { paddingValues ->
        if (event == null) {
            Box(
                modifier = Modifier
                    .fillMaxSize()
                    .padding(paddingValues),
                contentAlignment = Alignment.Center
            ) {
                CircularProgressIndicator(color = OCCCColors.Orange)
            }
        } else {
            Column(
                modifier = Modifier
                    .fillMaxSize()
                    .verticalScroll(rememberScrollState())
            ) {
                // Hero Image
                Box(
                    modifier = Modifier
                        .fillMaxWidth()
                        .height(280.dp)
                ) {
                    if (event.imageUrl != null) {
                        AsyncImage(
                            model = event.imageUrl,
                            contentDescription = event.title,
                            modifier = Modifier.fillMaxSize(),
                            contentScale = ContentScale.Crop
                        )
                    } else {
                        Box(
                            modifier = Modifier
                                .fillMaxSize()
                                .background(OCCCColors.Orange.copy(alpha = 0.1f)),
                            contentAlignment = Alignment.Center
                        ) {
                            Icon(
                                imageVector = Icons.Default.CalendarMonth,
                                contentDescription = null,
                                modifier = Modifier.size(80.dp),
                                tint = OCCCColors.Orange.copy(alpha = 0.3f)
                            )
                        }
                    }

                    // Gradient overlay
                    Box(
                        modifier = Modifier
                            .fillMaxWidth()
                            .height(120.dp)
                            .align(Alignment.BottomCenter)
                            .background(
                                Brush.verticalGradient(
                                    colors = listOf(Color.Transparent, Color.White)
                                )
                            )
                    )
                }

                // Content
                Column(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(24.dp),
                    verticalArrangement = Arrangement.spacedBy(16.dp)
                ) {
                    // Title
                    Text(
                        text = event.title,
                        style = MaterialTheme.typography.headlineMedium,
                        fontWeight = FontWeight.Bold
                    )

                    // Date & Time
                    Row(
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(8.dp)
                    ) {
                        Icon(
                            imageVector = Icons.Default.CalendarMonth,
                            contentDescription = null,
                            tint = OCCCColors.Coral
                        )
                        Text(
                            text = event.dateRange,
                            style = MaterialTheme.typography.bodyLarge
                        )
                    }

                    Row(
                        verticalAlignment = Alignment.CenterVertically,
                        horizontalArrangement = Arrangement.spacedBy(8.dp)
                    ) {
                        Icon(
                            imageVector = Icons.Default.Schedule,
                            contentDescription = null,
                            tint = OCCCColors.Coral
                        )
                        Text(
                            text = event.timeRange,
                            style = MaterialTheme.typography.bodyLarge
                        )
                    }

                    HorizontalDivider()

                    // Location
                    Row(
                        modifier = Modifier.fillMaxWidth(),
                        verticalAlignment = Alignment.CenterVertically
                    ) {
                        Row(
                            modifier = Modifier.weight(1f),
                            verticalAlignment = Alignment.CenterVertically,
                            horizontalArrangement = Arrangement.spacedBy(8.dp)
                        ) {
                            Icon(
                                imageVector = Icons.Default.LocationOn,
                                contentDescription = null,
                                tint = OCCCColors.Coral
                            )
                            Column {
                                Text(
                                    text = event.location.displayName,
                                    style = MaterialTheme.typography.bodyLarge,
                                    fontWeight = FontWeight.Medium
                                )
                                event.location.roomCode?.let { roomCode ->
                                    Text(
                                        text = stringResource(R.string.event_detail_room, roomCode),
                                        style = MaterialTheme.typography.bodyMedium,
                                        color = MaterialTheme.colorScheme.onSurfaceVariant
                                    )
                                }
                            }
                        }

                        FilledTonalButton(
                            onClick = {
                                val query = Uri.encode(event.location.displayName)
                                val intent = Intent(Intent.ACTION_VIEW, Uri.parse("geo:0,0?q=$query"))
                                context.startActivity(intent)
                            },
                            colors = ButtonDefaults.filledTonalButtonColors(
                                containerColor = OCCCColors.Orange,
                                contentColor = Color.White
                            )
                        ) {
                            Text(stringResource(R.string.event_detail_directions))
                        }
                    }

                    HorizontalDivider()

                    // Description
                    event.description?.let { description ->
                        Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                            Text(
                                text = stringResource(R.string.event_detail_about_title),
                                style = MaterialTheme.typography.titleMedium,
                                fontWeight = FontWeight.Bold
                            )
                            Text(
                                text = description,
                                style = MaterialTheme.typography.bodyMedium,
                                color = MaterialTheme.colorScheme.onSurfaceVariant
                            )
                        }
                    }

                    // Website Link
                    event.websiteUrl?.let { url ->
                        TextButton(
                            onClick = {
                                val intent = Intent(Intent.ACTION_VIEW, Uri.parse(url))
                                context.startActivity(intent)
                            }
                        ) {
                            Icon(
                                imageVector = Icons.Default.Language,
                                contentDescription = null,
                                modifier = Modifier.size(18.dp)
                            )
                            Spacer(modifier = Modifier.width(8.dp))
                            Text(stringResource(R.string.event_detail_website))
                        }
                    }

                    HorizontalDivider()

                    // Add to Calendar section
                    Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                        Text(
                            text = stringResource(R.string.event_detail_add_calendar),
                            style = MaterialTheme.typography.labelMedium,
                            color = MaterialTheme.colorScheme.onSurfaceVariant
                        )

                        Row(
                            modifier = Modifier.fillMaxWidth(),
                            horizontalArrangement = Arrangement.spacedBy(12.dp)
                        ) {
                            CalendarButton(
                                title = stringResource(R.string.calendar_google),
                                icon = Icons.Default.CalendarMonth,
                                onClick = {
                                    val calendarEvent = event.toCalendarEvent()
                                    val url = calendarManager.generateGoogleCalendarUrl(calendarEvent)
                                    val intent = Intent(Intent.ACTION_VIEW, Uri.parse(url))
                                    context.startActivity(intent)
                                },
                                modifier = Modifier.weight(1f)
                            )
                            CalendarButton(
                                title = stringResource(R.string.calendar_outlook),
                                icon = Icons.Default.Email,
                                onClick = {
                                    val calendarEvent = event.toCalendarEvent()
                                    val url = calendarManager.generateOutlookCalendarUrl(calendarEvent)
                                    val intent = Intent(Intent.ACTION_VIEW, Uri.parse(url))
                                    context.startActivity(intent)
                                },
                                modifier = Modifier.weight(1f)
                            )
                            CalendarButton(
                                title = stringResource(R.string.calendar_other),
                                icon = Icons.Default.CalendarToday,
                                onClick = {
                                    val calendarEvent = event.toCalendarEvent()
                                    val intent = calendarManager.addEventWithIntent(calendarEvent)
                                    context.startActivity(intent)
                                },
                                modifier = Modifier.weight(1f)
                            )
                        }
                    }

                    Spacer(modifier = Modifier.height(32.dp))
                }
            }
        }
    }
}

@Composable
private fun CalendarButton(
    title: String,
    icon: androidx.compose.ui.graphics.vector.ImageVector,
    onClick: () -> Unit,
    modifier: Modifier = Modifier
) {
    Surface(
        onClick = onClick,
        modifier = modifier,
        shape = RoundedCornerShape(16.dp),
        color = MaterialTheme.colorScheme.surfaceVariant
    ) {
        Column(
            modifier = Modifier.padding(16.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            Icon(
                imageVector = icon,
                contentDescription = null,
                tint = OCCCColors.Gray
            )
            Text(
                text = title,
                style = MaterialTheme.typography.labelMedium,
                color = OCCCColors.Gray
            )
        }
    }
}

private fun Event.toCalendarEvent(): CalendarManager.CalendarEvent {
    val zoneId = ZoneId.systemDefault()
    return CalendarManager.CalendarEvent(
        title = title,
        description = description ?: "",
        location = formatLocation(),
        startTime = startDate.atZone(zoneId).toInstant().toEpochMilli(),
        endTime = endDate.atZone(zoneId).toInstant().toEpochMilli()
    )
}

private fun Event.formatLocation(): String {
    val parts = mutableListOf(location.displayName)
    location.roomCode?.let { parts.add("Room $it") }
    parts.add("Orange County Convention Center, Orlando, FL")
    return parts.joinToString(", ")
}
