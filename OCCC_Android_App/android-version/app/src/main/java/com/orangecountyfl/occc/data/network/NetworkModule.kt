package com.orangecountyfl.occc.data.network

import android.content.Context
import android.net.Uri
import com.jakewharton.retrofit2.converter.kotlinx.serialization.asConverterFactory
import com.orangecountyfl.occc.BuildConfig
import com.orangecountyfl.occc.data.local.TokenManager
import dagger.Module
import dagger.Provides
import dagger.hilt.InstallIn
import dagger.hilt.android.qualifiers.ApplicationContext
import dagger.hilt.components.SingletonComponent
import okhttp3.Interceptor
import okhttp3.CertificatePinner
import okhttp3.MediaType.Companion.toMediaType
import okhttp3.OkHttpClient
import okhttp3.logging.HttpLoggingInterceptor
import retrofit2.Retrofit
import java.util.concurrent.TimeUnit
import javax.inject.Named
import javax.inject.Singleton

@Module
@InstallIn(SingletonComponent::class)
object NetworkModule {

    private fun hostFrom(url: String): String? = runCatching { Uri.parse(url).host }.getOrNull()

    private fun buildCertificatePinner(): CertificatePinner? {
        val pins = listOf(BuildConfig.SSL_PIN_PRIMARY, BuildConfig.SSL_PIN_BACKUP)
            .filter { it.isNotBlank() }
        if (pins.isEmpty()) return null

        val hosts = listOfNotNull(
            hostFrom(BuildConfig.API_BASE_URL),
            hostFrom(BuildConfig.EVENTS_API_BASE_URL)
        ).distinct()

        if (hosts.isEmpty()) return null

        val builder = CertificatePinner.Builder()
        for (host in hosts) {
            for (pin in pins) {
                builder.add(host, "sha256/$pin")
            }
        }
        return builder.build()
    }

    @Provides
    @Singleton
    fun provideLoggingInterceptor(): HttpLoggingInterceptor {
        return HttpLoggingInterceptor().apply {
            level = if (BuildConfig.DEBUG) {
                HttpLoggingInterceptor.Level.BODY
            } else {
                HttpLoggingInterceptor.Level.NONE
            }
            redactHeader("Authorization")
            redactHeader("Cookie")
            redactHeader("Set-Cookie")
        }
    }

    @Provides
    @Singleton
    @Named("authInterceptor")
    fun provideAuthInterceptor(tokenManager: TokenManager): Interceptor {
        return Interceptor { chain ->
            val originalRequest = chain.request()
            val token = tokenManager.getAccessToken()

            val newRequest = if (token != null) {
                originalRequest.newBuilder()
                    .header("Authorization", "Bearer $token")
                    .build()
            } else {
                originalRequest
            }

            chain.proceed(newRequest)
        }
    }

    @Provides
    @Singleton
    @Named("headersInterceptor")
    fun provideRequestHeadersInterceptor(): Interceptor {
        return RequestHeadersInterceptor()
    }

    @Provides
    @Singleton
    @Named("auth")
    fun provideAuthOkHttpClient(
        loggingInterceptor: HttpLoggingInterceptor,
        @Named("headersInterceptor") requestHeadersInterceptor: Interceptor
    ): OkHttpClient {
        val builder = OkHttpClient.Builder()
            .addInterceptor(requestHeadersInterceptor)
            .addInterceptor(ResponseLoggingInterceptor())
            .addInterceptor(loggingInterceptor)
            .connectTimeout(30, TimeUnit.SECONDS)
            .readTimeout(30, TimeUnit.SECONDS)
            .writeTimeout(30, TimeUnit.SECONDS)
        buildCertificatePinner()?.let { builder.certificatePinner(it) }
        return builder.build()
    }

    @Provides
    @Singleton
    fun provideOkHttpClient(
        loggingInterceptor: HttpLoggingInterceptor,
        @Named("authInterceptor") authInterceptor: Interceptor,
        @Named("headersInterceptor") requestHeadersInterceptor: Interceptor,
        tokenAuthenticator: TokenAuthenticator
    ): OkHttpClient {
        val builder = OkHttpClient.Builder()
            .addInterceptor(requestHeadersInterceptor)
            .addInterceptor(authInterceptor)
            .addInterceptor(ResponseLoggingInterceptor())
            .addInterceptor(loggingInterceptor)
            .authenticator(tokenAuthenticator)
            .connectTimeout(30, TimeUnit.SECONDS)
            .readTimeout(30, TimeUnit.SECONDS)
            .writeTimeout(30, TimeUnit.SECONDS)
        buildCertificatePinner()?.let { builder.certificatePinner(it) }
        return builder.build()
    }

    @Provides
    @Singleton
    @Named("events")
    fun provideEventsRetrofit(okHttpClient: OkHttpClient): Retrofit {
        return Retrofit.Builder()
            .baseUrl(BuildConfig.EVENTS_API_BASE_URL)
            .client(okHttpClient)
            .addConverterFactory(ApiJson.codec.asConverterFactory("application/json".toMediaType()))
            .build()
    }

    @Provides
    @Singleton
    @Named("api")
    fun provideApiRetrofit(okHttpClient: OkHttpClient): Retrofit {
        return Retrofit.Builder()
            .baseUrl(BuildConfig.API_BASE_URL)
            .client(okHttpClient)
            .addConverterFactory(ApiJson.codec.asConverterFactory("application/json".toMediaType()))
            .build()
    }

    @Provides
    @Singleton
    @Named("auth")
    fun provideAuthRetrofit(@Named("auth") okHttpClient: OkHttpClient): Retrofit {
        return Retrofit.Builder()
            .baseUrl(BuildConfig.API_BASE_URL)
            .client(okHttpClient)
            .addConverterFactory(ApiJson.codec.asConverterFactory("application/json".toMediaType()))
            .build()
    }

    @Provides
    @Singleton
    fun provideEventsApiService(@Named("events") retrofit: Retrofit): EventsApiService {
        return retrofit.create(EventsApiService::class.java)
    }

    @Provides
    @Singleton
    fun provideOCCCApiService(@Named("api") retrofit: Retrofit): OCCCApiService {
        return retrofit.create(OCCCApiService::class.java)
    }

    @Provides
    @Singleton
    @Named("auth")
    fun provideAuthApiService(@Named("auth") retrofit: Retrofit): OCCCApiService {
        return retrofit.create(OCCCApiService::class.java)
    }

    @Provides
    @Singleton
    fun provideNetworkMonitor(@ApplicationContext context: Context): NetworkMonitor {
        return NetworkMonitor(context)
    }
}
