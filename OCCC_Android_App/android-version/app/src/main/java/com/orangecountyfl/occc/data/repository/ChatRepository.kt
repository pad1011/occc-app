package com.orangecountyfl.occc.data.repository

import com.orangecountyfl.occc.data.network.DataState
import com.orangecountyfl.occc.data.network.ErrorMapper
import com.orangecountyfl.occc.data.network.OCCCApiService
import com.orangecountyfl.occc.domain.model.ChatRequest
import com.orangecountyfl.occc.domain.model.ChatResponse
import javax.inject.Inject
import javax.inject.Singleton

interface ChatRepository {
    suspend fun sendMessage(request: ChatRequest): DataState<ChatResponse>
}

@Singleton
class ChatRepositoryImpl @Inject constructor(
    private val apiService: OCCCApiService
) : ChatRepository {
    override suspend fun sendMessage(request: ChatRequest): DataState<ChatResponse> {
        return try {
            val response = apiService.sendChatMessage(request)
            DataState.Success(response)
        } catch (e: Exception) {
            DataState.Error(ErrorMapper.from(e))
        }
    }
}
