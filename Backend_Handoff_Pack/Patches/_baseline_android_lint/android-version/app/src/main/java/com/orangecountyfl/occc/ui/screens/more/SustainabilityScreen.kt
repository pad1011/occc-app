package com.orangecountyfl.occc.ui.screens.more

import android.content.Intent
import android.net.Uri
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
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
import androidx.compose.ui.res.stringResource
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import com.orangecountyfl.occc.R
import com.orangecountyfl.occc.ui.theme.OCCCColors

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun SustainabilityScreen(
    onNavigateBack: () -> Unit
) {
    val context = LocalContext.current

    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text(stringResource(R.string.sustainability_title)) },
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
                Row(
                    horizontalArrangement = Arrangement.spacedBy(12.dp),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Icon(
                        imageVector = Icons.Default.Eco,
                        contentDescription = null,
                        tint = OCCCColors.Gold,
                        modifier = Modifier.size(32.dp)
                    )
                    Text(
                        text = stringResource(R.string.sustainability_header),
                        style = MaterialTheme.typography.headlineSmall,
                        fontWeight = FontWeight.Bold,
                        color = OCCCColors.Gray
                    )
                }
                Text(
                    text = stringResource(R.string.sustainability_tagline),
                    style = MaterialTheme.typography.bodyMedium,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
            }

            // Certifications Section
            Column(
                verticalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                Text(
                    text = stringResource(R.string.sustainability_certifications),
                    style = MaterialTheme.typography.labelMedium,
                    fontWeight = FontWeight.Black,
                    color = OCCCColors.DarkOrange
                )

                SustainabilityBadge(
                    icon = Icons.Default.VerifiedUser,
                    title = stringResource(R.string.sustainability_leed_gold),
                    subtitle = stringResource(R.string.sustainability_leed_desc)
                )

                SustainabilityBadge(
                    icon = Icons.Default.Public,
                    title = stringResource(R.string.sustainability_iso),
                    subtitle = stringResource(R.string.sustainability_iso_desc)
                )
            }

            // Green Initiatives Section
            Column(
                verticalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                Text(
                    text = stringResource(R.string.sustainability_initiatives),
                    style = MaterialTheme.typography.labelMedium,
                    fontWeight = FontWeight.Black,
                    color = OCCCColors.DarkOrange
                )

                SustainabilityRow(
                    icon = Icons.Default.WbSunny,
                    title = stringResource(R.string.sustainability_solar),
                    description = stringResource(R.string.sustainability_solar_desc),
                    color = OCCCColors.Gold
                )

                SustainabilityRow(
                    icon = Icons.Default.ElectricCar,
                    title = stringResource(R.string.sustainability_ev),
                    description = stringResource(R.string.sustainability_ev_desc),
                    color = OCCCColors.Orange
                )

                SustainabilityRow(
                    icon = Icons.Default.WaterDrop,
                    title = stringResource(R.string.sustainability_water),
                    description = stringResource(R.string.sustainability_water_desc),
                    color = OCCCColors.Yellow
                )

                SustainabilityRow(
                    icon = Icons.Default.Grass,
                    title = stringResource(R.string.sustainability_gardens),
                    description = stringResource(R.string.sustainability_gardens_desc),
                    color = OCCCColors.Gold
                )

                SustainabilityRow(
                    icon = Icons.Default.Recycling,
                    title = stringResource(R.string.sustainability_recycling),
                    description = stringResource(R.string.sustainability_recycling_desc),
                    color = OCCCColors.Orange
                )

                SustainabilityRow(
                    icon = Icons.Default.DirectionsWalk,
                    title = stringResource(R.string.sustainability_walkability),
                    description = stringResource(R.string.sustainability_walkability_desc),
                    color = OCCCColors.DarkOrange
                )
            }

            // Learn More Button
            Button(
                onClick = {
                    val intent = Intent(Intent.ACTION_VIEW, Uri.parse("https://www.occc.net/About-Us/Sustainability"))
                    context.startActivity(intent)
                },
                modifier = Modifier.fillMaxWidth(),
                colors = ButtonDefaults.buttonColors(containerColor = OCCCColors.Orange),
                shape = RoundedCornerShape(12.dp)
            ) {
                Icon(
                    imageVector = Icons.Default.OpenInNew,
                    contentDescription = null,
                    modifier = Modifier.size(18.dp)
                )
                Spacer(modifier = Modifier.width(8.dp))
                Text(
                    text = stringResource(R.string.sustainability_learn_more),
                    fontWeight = FontWeight.SemiBold
                )
            }

            // Contact
            Column(
                verticalArrangement = Arrangement.spacedBy(4.dp)
            ) {
                Text(
                    text = stringResource(R.string.sustainability_team_label),
                    style = MaterialTheme.typography.labelMedium,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
                TextButton(
                    onClick = {
                        val intent = Intent(Intent.ACTION_SENDTO, Uri.parse("mailto:occc-sustainability@ocfl.net"))
                        context.startActivity(intent)
                    },
                    contentPadding = PaddingValues(0.dp)
                ) {
                    Text(
                        text = "occc-sustainability@ocfl.net",
                        color = OCCCColors.DarkOrange
                    )
                }
            }

            Spacer(modifier = Modifier.height(80.dp))
        }
    }
}

@Composable
private fun SustainabilityBadge(
    icon: ImageVector,
    title: String,
    subtitle: String
) {
    Surface(
        modifier = Modifier.fillMaxWidth(),
        shape = RoundedCornerShape(12.dp),
        color = Color.White,
        shadowElevation = 2.dp
    ) {
        Row(
            modifier = Modifier.padding(16.dp),
            horizontalArrangement = Arrangement.spacedBy(16.dp),
            verticalAlignment = Alignment.CenterVertically
        ) {
            Icon(
                imageVector = icon,
                contentDescription = null,
                tint = OCCCColors.Gold,
                modifier = Modifier.size(28.dp)
            )
            Column {
                Text(
                    text = title,
                    style = MaterialTheme.typography.titleSmall,
                    fontWeight = FontWeight.SemiBold
                )
                Text(
                    text = subtitle,
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
            }
        }
    }
}

@Composable
private fun SustainabilityRow(
    icon: ImageVector,
    title: String,
    description: String,
    color: Color
) {
    Surface(
        modifier = Modifier.fillMaxWidth(),
        shape = RoundedCornerShape(12.dp),
        color = Color.White,
        shadowElevation = 2.dp
    ) {
        Row(
            modifier = Modifier.padding(16.dp),
            horizontalArrangement = Arrangement.spacedBy(14.dp),
            verticalAlignment = Alignment.Top
        ) {
            Surface(
                shape = CircleShape,
                color = color.copy(alpha = 0.15f),
                modifier = Modifier.size(36.dp)
            ) {
                Box(contentAlignment = Alignment.Center) {
                    Icon(
                        imageVector = icon,
                        contentDescription = null,
                        tint = color,
                        modifier = Modifier.size(20.dp)
                    )
                }
            }
            Column {
                Text(
                    text = title,
                    style = MaterialTheme.typography.titleSmall,
                    fontWeight = FontWeight.Medium
                )
                Text(
                    text = description,
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
            }
        }
    }
}
