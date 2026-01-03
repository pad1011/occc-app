package com.orangecountyfl.occc.util

import com.orangecountyfl.occc.BuildConfig

object FeatureFlags {
    fun isChatEnabled(isDemoMode: Boolean): Boolean = BuildConfig.DEMO_MODE && isDemoMode

    fun isWeatherEnabled(isDemoMode: Boolean): Boolean = BuildConfig.DEMO_MODE && isDemoMode

    fun isFloorPlansEnabled(isDemoMode: Boolean): Boolean = BuildConfig.DEMO_MODE && isDemoMode
}
