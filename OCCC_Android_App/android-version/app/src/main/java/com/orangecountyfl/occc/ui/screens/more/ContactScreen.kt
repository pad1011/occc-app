package com.orangecountyfl.occc.ui.screens.more

import android.content.Intent
import android.net.Uri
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
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.res.stringResource
import com.orangecountyfl.occc.R
import com.orangecountyfl.occc.ui.theme.OCCCColors

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun ContactScreen(
    onNavigateBack: () -> Unit
) {
    val context = LocalContext.current

    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text(stringResource(R.string.contact_title)) },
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
                .padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(24.dp)
        ) {
            // Header
            Column(
                verticalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                Text(
                    text = stringResource(R.string.contact_get_in_touch),
                    style = MaterialTheme.typography.headlineSmall,
                    fontWeight = FontWeight.Bold,
                    color = OCCCColors.Gray
                )
                Text(
                    text = stringResource(R.string.contact_description),
                    style = MaterialTheme.typography.bodyMedium,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
            }

            // Contact Action Cards
            Column(
                verticalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                ContactButton(
                    icon = Icons.Default.Phone,
                    title = stringResource(R.string.contact_main_line),
                    value = "(407) 685-9800",
                    onClick = {
                        val intent = Intent(Intent.ACTION_DIAL, Uri.parse("tel:4076859800"))
                        context.startActivity(intent)
                    }
                )

                ContactButton(
                    icon = Icons.Default.Phone,
                    title = stringResource(R.string.contact_toll_free),
                    value = "(800) 345-9845",
                    onClick = {
                        val intent = Intent(Intent.ACTION_DIAL, Uri.parse("tel:8003459845"))
                        context.startActivity(intent)
                    }
                )

                ContactButton(
                    icon = Icons.Default.Email,
                    title = stringResource(R.string.contact_general_inquiries),
                    value = "info@occc.net",
                    onClick = {
                        val intent = Intent(Intent.ACTION_SENDTO, Uri.parse("mailto:info@occc.net"))
                        context.startActivity(intent)
                    }
                )
            }

            // Facility Addresses Section
            Column(
                verticalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                Text(
                    text = stringResource(R.string.contact_facility_addresses),
                    style = MaterialTheme.typography.titleMedium,
                    fontWeight = FontWeight.Bold,
                    color = OCCCColors.Gray
                )

                BuildingAddressCard(
                    building = stringResource(R.string.building_west),
                    address = stringResource(R.string.contact_address_west),
                    onClick = {
                        val intent = Intent(Intent.ACTION_VIEW, Uri.parse("geo:0,0?q=9800+International+Drive+Orlando+FL"))
                        context.startActivity(intent)
                    }
                )

                BuildingAddressCard(
                    building = stringResource(R.string.building_north_concourse),
                    address = stringResource(R.string.contact_address_north_concourse),
                    onClick = {
                        val intent = Intent(Intent.ACTION_VIEW, Uri.parse("geo:0,0?q=9400+Universal+Boulevard+Orlando+FL"))
                        context.startActivity(intent)
                    }
                )

                BuildingAddressCard(
                    building = stringResource(R.string.building_south_concourse),
                    address = stringResource(R.string.contact_address_south_concourse),
                    onClick = {
                        val intent = Intent(Intent.ACTION_VIEW, Uri.parse("geo:0,0?q=9899+International+Drive+Orlando+FL"))
                        context.startActivity(intent)
                    }
                )
            }

            // Social Media Grid
            Column(
                verticalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                Text(
                    text = stringResource(R.string.contact_follow_occc),
                    style = MaterialTheme.typography.titleMedium,
                    fontWeight = FontWeight.Bold,
                    color = OCCCColors.Gray
                )

                Row(
                    horizontalArrangement = Arrangement.spacedBy(12.dp)
                ) {
                    SocialMediaButton(
                        name = "Facebook",
                        color = Color(0xFF1877F2),
                        onClick = {
                            val intent = Intent(Intent.ACTION_VIEW, Uri.parse("https://facebook.com/ocloridaconventioncenter"))
                            context.startActivity(intent)
                        },
                        modifier = Modifier.weight(1f)
                    )
                    SocialMediaButton(
                        name = "Instagram",
                        color = Color(0xFFE4405F),
                        onClick = {
                            val intent = Intent(Intent.ACTION_VIEW, Uri.parse("https://instagram.com/ocloridaconventioncenter"))
                            context.startActivity(intent)
                        },
                        modifier = Modifier.weight(1f)
                    )
                }

                Row(
                    horizontalArrangement = Arrangement.spacedBy(12.dp)
                ) {
                    SocialMediaButton(
                        name = "X (Twitter)",
                        color = Color.Black,
                        onClick = {
                            val intent = Intent(Intent.ACTION_VIEW, Uri.parse("https://twitter.com/ABORLANDO"))
                            context.startActivity(intent)
                        },
                        modifier = Modifier.weight(1f)
                    )
                    SocialMediaButton(
                        name = "LinkedIn",
                        color = Color(0xFF0A66C2),
                        onClick = {
                            val intent = Intent(Intent.ACTION_VIEW, Uri.parse("https://linkedin.com/company/orange-county-convention-center"))
                            context.startActivity(intent)
                        },
                        modifier = Modifier.weight(1f)
                    )
                }
            }

            Spacer(modifier = Modifier.height(80.dp))
        }
    }
}

@Composable
private fun ContactButton(
    icon: ImageVector,
    title: String,
    value: String,
    onClick: () -> Unit
) {
    Surface(
        onClick = onClick,
        modifier = Modifier.fillMaxWidth(),
        shape = RoundedCornerShape(12.dp),
        color = Color.White,
        shadowElevation = 2.dp
    ) {
        Row(
            modifier = Modifier.padding(16.dp),
            horizontalArrangement = Arrangement.spacedBy(12.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            Icon(
                imageVector = icon,
                contentDescription = null,
                tint = OCCCColors.Coral,
                modifier = Modifier.size(24.dp)
            )
            Column(modifier = Modifier.weight(1f)) {
                Text(
                    text = title,
                    style = MaterialTheme.typography.labelMedium,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
                Text(
                    text = value,
                    style = MaterialTheme.typography.bodyMedium,
                    fontWeight = FontWeight.Medium
                )
            }
            Icon(
                imageVector = Icons.Default.ChevronRight,
                contentDescription = null,
                tint = MaterialTheme.colorScheme.onSurfaceVariant
            )
        }
    }
}

@Composable
private fun BuildingAddressCard(
    building: String,
    address: String,
    onClick: () -> Unit
) {
    Surface(
        onClick = onClick,
        modifier = Modifier.fillMaxWidth(),
        shape = RoundedCornerShape(8.dp),
        color = OCCCColors.LightGray
    ) {
        Row(
            modifier = Modifier.padding(16.dp),
            horizontalArrangement = Arrangement.SpaceBetween,
            verticalAlignment = Alignment.CenterVertically
        ) {
            Column {
                Text(
                    text = building,
                    style = MaterialTheme.typography.bodyMedium,
                    fontWeight = FontWeight.Medium
                )
                Text(
                    text = address,
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
            }
            Icon(
                imageVector = Icons.Default.Map,
                contentDescription = stringResource(R.string.contact_open_maps),
                tint = OCCCColors.DarkOrange
            )
        }
    }
}

@Composable
private fun SocialMediaButton(
    name: String,
    color: Color,
    onClick: () -> Unit,
    modifier: Modifier = Modifier
) {
    Surface(
        onClick = onClick,
        modifier = modifier,
        shape = RoundedCornerShape(12.dp),
        color = Color.White,
        shadowElevation = 2.dp
    ) {
        Column(
            modifier = Modifier.padding(16.dp),
            horizontalAlignment = Alignment.CenterHorizontally,
            verticalArrangement = Arrangement.spacedBy(8.dp)
        ) {
            Icon(
                imageVector = Icons.Default.Link,
                contentDescription = null,
                tint = color,
                modifier = Modifier.size(28.dp)
            )
            Text(
                text = name,
                style = MaterialTheme.typography.labelMedium
            )
        }
    }
}
