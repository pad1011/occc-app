package com.orangecountyfl.occc.data.report

import android.net.Uri
import android.os.Build
import com.orangecountyfl.occc.BuildConfig
import com.orangecountyfl.occc.data.local.PreferencesManager
import com.orangecountyfl.occc.data.network.DataError
import com.orangecountyfl.occc.data.network.DataState
import com.orangecountyfl.occc.data.network.ErrorMapper
import com.orangecountyfl.occc.data.network.NetworkMonitor
import com.orangecountyfl.occc.data.network.OCCCApiService
import com.orangecountyfl.occc.domain.model.ReportCreateRequest
import com.orangecountyfl.occc.domain.model.ReportMetadata
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import okhttp3.MediaType.Companion.toMediaType
import okhttp3.MultipartBody
import okhttp3.RequestBody.Companion.asRequestBody
import okhttp3.RequestBody.Companion.toRequestBody
import java.time.Instant
import java.util.UUID
import javax.inject.Inject
import javax.inject.Singleton

@Singleton
class ReportQueueManager @Inject constructor(
    private val apiService: OCCCApiService,
    private val networkMonitor: NetworkMonitor,
    private val store: ReportQueueStore,
    private val photoProcessor: ReportPhotoProcessor,
    private val preferencesManager: PreferencesManager
) {
    data class ReportDraft(
        val categoryId: String,
        val title: String,
        val description: String,
        val photoUris: List<Uri>
    )

    private val mutex = Mutex()

    suspend fun enqueue(draft: ReportDraft): DataState<Unit> {
        if (!BuildConfig.REPORTS_ENABLED || preferencesManager.isDemoMode.first()) {
            return DataState.Error(DataError.Unknown(IllegalStateException("Reports are disabled")))
        }

        val processedPhotos = draft.photoUris.mapNotNull { uri ->
            photoProcessor.process(uri)
        }

        val report = QueuedReport(
            localId = UUID.randomUUID().toString(),
            createdAt = Instant.now().toString(),
            idempotencyKey = UUID.randomUUID().toString(),
            request = ReportCreateRequest(
                categoryId = draft.categoryId,
                title = draft.title,
                description = draft.description,
                metadata = ReportMetadata(
                    deviceModel = Build.MODEL ?: "unknown",
                    osVersion = Build.VERSION.RELEASE ?: "unknown",
                    appVersion = BuildConfig.VERSION_NAME
                )
            ),
            photos = processedPhotos.map { processed ->
                QueuedReportPhoto(
                    id = UUID.randomUUID().toString(),
                    filePath = processed.file.absolutePath,
                    caption = null,
                    idempotencyKey = UUID.randomUUID().toString(),
                    uploadedAt = null
                )
            }
        )

        mutex.withLock {
            val queue = store.load().toMutableList()
            queue.add(report)
            store.save(queue)
        }

        processQueueIfPossible()
        return DataState.Success(Unit)
    }

    suspend fun processQueueIfPossible() {
        if (!BuildConfig.REPORTS_ENABLED || preferencesManager.isDemoMode.first()) {
            return
        }

        if (!networkMonitor.isCurrentlyOnline()) {
            return
        }

        mutex.withLock {
            val queue = store.load().toMutableList()
            val updatedQueue = mutableListOf<QueuedReport>()

            for (report in queue) {
                var updated = report

                if (updated.reportId == null) {
                    updated = updated.copy(status = ReportQueueStatus.CREATING, lastError = null)
                    val createResult = runCatching {
                        apiService.createReport(updated.request, updated.idempotencyKey)
                    }

                    if (createResult.isFailure) {
                        val error = ErrorMapper.from(createResult.exceptionOrNull()!!)
                        updatedQueue.add(updated.copy(status = ReportQueueStatus.FAILED, lastError = error.message))
                        continue
                    }

                    updated = updated.copy(reportId = createResult.getOrThrow().id)
                }

                if (updated.reportId != null && updated.photos.isNotEmpty()) {
                    updated = updated.copy(status = ReportQueueStatus.UPLOADING_PHOTOS, lastError = null)
                }

                val reportId = updated.reportId
                val uploadedPhotos = updated.photos.map { photo ->
                    if (photo.uploadedAt != null || reportId == null) {
                        return@map photo
                    }

                    val file = java.io.File(photo.filePath)
                    if (!file.exists()) {
                        return@map photo.copy(uploadedAt = photo.uploadedAt)
                    }

                    val requestBody = file.asRequestBody("image/jpeg".toMediaType())
                    val multipart = MultipartBody.Part.createFormData("file", file.name, requestBody)
                    val caption = photo.caption?.toRequestBody("text/plain".toMediaType())

                    val uploadResult = runCatching {
                        apiService.uploadReportPhoto(reportId, multipart, caption, photo.idempotencyKey)
                    }

                    if (uploadResult.isFailure) {
                        updated = updated.copy(status = ReportQueueStatus.FAILED, lastError = uploadResult.exceptionOrNull()?.message)
                        return@map photo
                    }

                    photoProcessor.deletePhoto(photo.filePath)
                    photo.copy(uploadedAt = Instant.now().toString())
                }

                val allUploaded = uploadedPhotos.all { it.uploadedAt != null }
                if (updated.reportId != null && allUploaded) {
                    updated = updated.copy(status = ReportQueueStatus.COMPLETED, photos = uploadedPhotos)
                } else {
                    updated = updated.copy(photos = uploadedPhotos)
                }

                if (updated.status != ReportQueueStatus.COMPLETED) {
                    updatedQueue.add(updated)
                }
            }

            store.save(updatedQueue)
        }
    }
}
