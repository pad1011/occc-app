package com.orangecountyfl.occc.ui.screens.more

import android.content.Intent
import android.net.Uri
import androidx.annotation.StringRes
import androidx.compose.animation.AnimatedVisibility
import androidx.compose.animation.expandVertically
import androidx.compose.animation.shrinkVertically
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
import com.orangecountyfl.occc.R
import com.orangecountyfl.occc.ui.theme.OCCCColors

data class FAQItem(
    @StringRes val questionRes: Int,
    @StringRes val answerRes: Int
)

data class FAQCategory(
    @StringRes val nameRes: Int,
    val questions: List<FAQItem>
)

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun FAQScreen(
    onNavigateBack: () -> Unit
) {
    val context = LocalContext.current
    var expandedQuestion by remember { mutableStateOf<Int?>(null) }

    val faqCategories = listOf(
        FAQCategory(
            nameRes = R.string.faq_category_parking,
            questions = listOf(
                FAQItem(
                    questionRes = R.string.faq_q_parking_cost,
                    answerRes = R.string.faq_a_parking_cost
                ),
                FAQItem(
                    questionRes = R.string.faq_q_ev_charging,
                    answerRes = R.string.faq_a_ev_charging
                ),
                FAQItem(
                    questionRes = R.string.faq_q_rideshare_pickup,
                    answerRes = R.string.faq_a_rideshare_pickup
                ),
                FAQItem(
                    questionRes = R.string.faq_q_public_transit,
                    answerRes = R.string.faq_a_public_transit
                ),
                FAQItem(
                    questionRes = R.string.faq_q_airport_distance,
                    answerRes = R.string.faq_a_airport_distance
                )
            )
        ),
        FAQCategory(
            nameRes = R.string.faq_category_dining,
            questions = listOf(
                FAQItem(
                    questionRes = R.string.faq_q_food_options,
                    answerRes = R.string.faq_a_food_options
                ),
                FAQItem(
                    questionRes = R.string.faq_q_cashless,
                    answerRes = R.string.faq_a_cashless
                ),
                FAQItem(
                    questionRes = R.string.faq_q_atm,
                    answerRes = R.string.faq_a_atm
                ),
                FAQItem(
                    questionRes = R.string.faq_q_wifi,
                    answerRes = R.string.faq_a_wifi
                )
            )
        ),
        FAQCategory(
            nameRes = R.string.faq_category_safety,
            questions = listOf(
                FAQItem(
                    questionRes = R.string.faq_q_first_aid,
                    answerRes = R.string.faq_a_first_aid
                ),
                FAQItem(
                    questionRes = R.string.faq_q_lost_found,
                    answerRes = R.string.faq_a_lost_found
                ),
                FAQItem(
                    questionRes = R.string.faq_q_medical_care,
                    answerRes = R.string.faq_a_medical_care
                ),
                FAQItem(
                    questionRes = R.string.faq_q_security_contact,
                    answerRes = R.string.faq_a_security_contact
                )
            )
        ),
        FAQCategory(
            nameRes = R.string.faq_category_accessibility,
            questions = listOf(
                FAQItem(
                    questionRes = R.string.faq_q_scooters,
                    answerRes = R.string.faq_a_scooters
                ),
                FAQItem(
                    questionRes = R.string.faq_q_wellness_rooms,
                    answerRes = R.string.faq_a_wellness_rooms
                )
            )
        ),
        FAQCategory(
            nameRes = R.string.faq_category_facility,
            questions = listOf(
                FAQItem(
                    questionRes = R.string.faq_q_facility_size,
                    answerRes = R.string.faq_a_facility_size
                ),
                FAQItem(
                    questionRes = R.string.faq_q_building_addresses,
                    answerRes = R.string.faq_a_building_addresses
                )
            )
        )
    )

    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text(stringResource(R.string.faq_title)) },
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
                    text = stringResource(R.string.faq_header_title),
                    style = MaterialTheme.typography.headlineSmall,
                    fontWeight = FontWeight.Bold,
                    color = OCCCColors.Gray
                )
                Text(
                    text = stringResource(R.string.faq_header_subtitle),
                    style = MaterialTheme.typography.bodyMedium,
                    color = MaterialTheme.colorScheme.onSurfaceVariant
                )
            }

            // FAQ Categories
            faqCategories.forEach { category ->
                Column(
                    verticalArrangement = Arrangement.spacedBy(12.dp)
                ) {
                    Text(
                        text = stringResource(category.nameRes).uppercase(),
                        style = MaterialTheme.typography.labelMedium,
                        fontWeight = FontWeight.Black,
                        color = OCCCColors.Orange
                    )

                    category.questions.forEach { item ->
                        FAQItemCard(
                            item = item,
                            isExpanded = expandedQuestion == item.questionRes,
                            onToggle = {
                                expandedQuestion = if (expandedQuestion == item.questionRes) null else item.questionRes
                            }
                        )
                    }
                }
            }

            // Contact Banner
            Surface(
                onClick = {
                    val intent = Intent(Intent.ACTION_DIAL, Uri.parse("tel:4076859800"))
                    context.startActivity(intent)
                },
                modifier = Modifier.fillMaxWidth(),
                shape = RoundedCornerShape(24.dp),
                color = OCCCColors.DarkOrange
            ) {
                Row(
                    modifier = Modifier.padding(20.dp),
                    horizontalArrangement = Arrangement.spacedBy(16.dp),
                    verticalAlignment = Alignment.CenterVertically
                ) {
                    Icon(
                        imageVector = Icons.Default.QuestionMark,
                        contentDescription = null,
                        tint = Color.White,
                        modifier = Modifier.size(32.dp)
                    )
                    Column(modifier = Modifier.weight(1f)) {
                        Text(
                            text = stringResource(R.string.faq_contact_title),
                            style = MaterialTheme.typography.titleSmall,
                            fontWeight = FontWeight.Bold,
                            color = Color.White
                        )
                        Text(
                            text = stringResource(R.string.faq_contact_subtitle),
                            style = MaterialTheme.typography.bodySmall,
                            color = Color.White.copy(alpha = 0.8f)
                        )
                    }
                    Icon(
                        imageVector = Icons.Default.Phone,
                        contentDescription = null,
                        tint = Color.White
                    )
                }
            }

            Spacer(modifier = Modifier.height(80.dp))
        }
    }
}

@Composable
private fun FAQItemCard(
    item: FAQItem,
    isExpanded: Boolean,
    onToggle: () -> Unit
) {
    Surface(
        modifier = Modifier.fillMaxWidth(),
        shape = RoundedCornerShape(12.dp),
        color = Color.White,
        shadowElevation = 2.dp
    ) {
        Column {
            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .clickable(onClick = onToggle)
                    .padding(16.dp),
                horizontalArrangement = Arrangement.SpaceBetween,
                verticalAlignment = Alignment.CenterVertically
            ) {
                Text(
                    text = stringResource(item.questionRes),
                    style = MaterialTheme.typography.bodyMedium,
                    fontWeight = FontWeight.Medium,
                    modifier = Modifier.weight(1f)
                )
                Icon(
                    imageVector = if (isExpanded) Icons.Default.ExpandLess else Icons.Default.ExpandMore,
                    contentDescription = null,
                    tint = MaterialTheme.colorScheme.onSurfaceVariant
                )
            }

            AnimatedVisibility(
                visible = isExpanded,
                enter = expandVertically(),
                exit = shrinkVertically()
            ) {
                Column(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(start = 16.dp, end = 16.dp, bottom = 16.dp),
                    verticalArrangement = Arrangement.spacedBy(12.dp)
                ) {
                    val answer = stringResource(item.answerRes)
                    Text(
                        text = answer,
                        style = MaterialTheme.typography.bodySmall,
                        color = MaterialTheme.colorScheme.onSurfaceVariant
                    )

                    // Check for phone number and show button if found
                    val phoneNumber = remember(answer) {
                        val regex = """(\d-?\d{3}-?\d{3}-?\d{4})|(\(\d{3}\)\s\d{3}-?\d{4})""".toRegex()
                        regex.find(answer)?.value
                    }

                    if (phoneNumber != null) {
                        val context = LocalContext.current
                        Button(
                            onClick = {
                                val cleanNumber = phoneNumber.replace(Regex("[^0-9]"), "")
                                val intent = Intent(Intent.ACTION_DIAL, Uri.parse("tel:$cleanNumber"))
                                context.startActivity(intent)
                            },
                            modifier = Modifier
                                .fillMaxWidth()
                                .height(44.dp),
                            colors = ButtonDefaults.buttonColors(
                                containerColor = OCCCColors.Orange
                            ),
                            shape = RoundedCornerShape(8.dp)
                        ) {
                            Row(
                                verticalAlignment = Alignment.CenterVertically,
                                horizontalArrangement = Arrangement.spacedBy(8.dp)
                            ) {
                                Icon(
                                    imageVector = Icons.Default.Phone,
                                    contentDescription = null,
                                    modifier = Modifier.size(16.dp)
                                )
                                Text(
                                    text = stringResource(R.string.faq_call_number, phoneNumber),
                                    style = MaterialTheme.typography.labelLarge,
                                    fontWeight = FontWeight.Bold
                                )
                            }
                        }
                    }
                }
            }
        }
    }
}
