package com.orangecountyfl.occc.data.report

import android.content.Context
import dagger.hilt.android.qualifiers.ApplicationContext
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import kotlinx.serialization.Serializable
import kotlinx.serialization.encodeToString
import kotlinx.serialization.json.Json
import java.io.File
import javax.inject.Inject
import javax.inject.Singleton

@Serializable
enum class ReportQueueStatus {
    PENDING,
    CREATING,
    UPLOADING_PHOTOS,
    COMPLETED,
    FAILED
}

@Serializable
data class QueuedReportPhoto(
    val id: String,
    val filePath: String,
    val caption: String? = null,
    val idempotencyKey: String,
    val uploadedAt: String? = null
)

@Serializable
data class QueuedReport(
    val localId: String,
    val createdAt: String,
    val idempotencyKey: String,
    val request: com.orangecountyfl.occc.domain.model.ReportCreateRequest,
    val reportId: String? = null,
    val photos: List<QueuedReportPhoto> = emptyList(),
    val status: ReportQueueStatus = ReportQueueStatus.PENDING,
    val lastError: String? = null
)

@Singleton
class ReportQueueStore @Inject constructor(
    @ApplicationContext context: Context
) {
    private val mutex = Mutex()
    private val queueFile = File(context.filesDir, "report_queue.json")
    private val json = Json {
        ignoreUnknownKeys = true
        encodeDefaults = true
    }

    suspend fun load(): List<QueuedReport> = mutex.withLock {
        if (!queueFile.exists()) {
            return@withLock emptyList()
        }
        return@withLock runCatching {
            json.decodeFromString<List<QueuedReport>>(queueFile.readText())
        }.getOrElse { emptyList() }
    }

    suspend fun save(reports: List<QueuedReport>) = mutex.withLock {
        runCatching {
            queueFile.writeText(json.encodeToString(reports))
        }
    }
}
