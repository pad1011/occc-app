package com.orangecountyfl.occc.data.network

import java.net.ConnectException
import java.net.UnknownHostException
import kotlinx.serialization.SerializationException
import retrofit2.HttpException

object ErrorMapper {
    fun from(exception: Throwable): DataError {
        return when (exception) {
            is UnknownHostException, is ConnectException -> DataError.Network(exception)
            is HttpException -> ApiErrorParser.from(exception)
            is SerializationException -> DataError.Decoding(exception)
            else -> DataError.Unknown(exception)
        }
    }
}
