package com.orangecountyfl.occc.ui.screens.auth

import android.app.Activity
import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.orangecountyfl.occc.data.network.DataState
import com.orangecountyfl.occc.data.repository.AuthRepository
import dagger.hilt.android.lifecycle.HiltViewModel
import kotlinx.coroutines.flow.*
import kotlinx.coroutines.launch
import javax.inject.Inject

@HiltViewModel
class AccountViewModel @Inject constructor(
    private val authRepository: AuthRepository
) : ViewModel() {

    private val _uiState = MutableStateFlow(AccountUiState())
    val uiState: StateFlow<AccountUiState> = _uiState.asStateFlow()

    init {
        observeAuthState()
    }

    private fun observeAuthState() {
        viewModelScope.launch {
            combine(
                authRepository.isAuthenticated,
                authRepository.currentUser
            ) { isAuth, user ->
                AccountUiState(
                    isLoggedIn = isAuth,
                    userName = user?.name,
                    userEmail = user?.email
                )
            }.collect { state ->
                _uiState.update { it.copy(
                    isLoggedIn = state.isLoggedIn,
                    userName = state.userName,
                    userEmail = state.userEmail
                ) }
            }
        }
    }

    fun signInWithGoogle(activity: Activity) {
        viewModelScope.launch {
            _uiState.update { it.copy(isLoading = true, error = null) }

            when (val result = authRepository.signInWithGoogle(activity)) {
                is DataState.Success -> {
                    _uiState.update {
                        it.copy(
                            isLoading = false,
                            isLoggedIn = true,
                            userName = result.data.name,
                            userEmail = result.data.email
                        )
                    }
                }
                is DataState.Error -> {
                    _uiState.update {
                        it.copy(
                            isLoading = false,
                            error = result.error.message
                        )
                    }
                }
                else -> {}
            }
        }
    }

    fun logout() {
        viewModelScope.launch {
            _uiState.update { it.copy(isLoading = true) }
            authRepository.logout()
            _uiState.update {
                it.copy(
                    isLoading = false,
                    isLoggedIn = false,
                    userName = null,
                    userEmail = null
                )
            }
        }
    }
}
