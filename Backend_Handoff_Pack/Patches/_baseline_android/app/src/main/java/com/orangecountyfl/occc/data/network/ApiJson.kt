package com.orangecountyfl.occc.data.network

import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonNamingStrategy

object ApiJson {
    val codec: Json = Json {
        ignoreUnknownKeys = true
        coerceInputValues = true
        encodeDefaults = true
        isLenient = true
        explicitNulls = false
        namingStrategy = JsonNamingStrategy.SnakeCase
    }
}
