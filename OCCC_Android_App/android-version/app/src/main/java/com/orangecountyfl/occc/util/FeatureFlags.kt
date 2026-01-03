package com.orangecountyfl.occc.util

import com.orangecountyfl.occc.BuildConfig

object FeatureFlags {
    fun isChatEnabled(isDemoMode: Boolean): Boolean =
        (BuildConfig.DEMO_MODE && isDemoMode) || BuildConfig.LIVE_DATA_ENABLED

    fun isWeatherEnabled(isDemoMode: Boolean): Boolean =
        (BuildConfig.DEMO_MODE && isDemoMode) || BuildConfig.LIVE_DATA_ENABLED

    fun isFloorPlansEnabled(isDemoMode: Boolean): Boolean =
        (BuildConfig.DEMO_MODE && isDemoMode) || BuildConfig.LIVE_DATA_ENABLED

    fun isReportsEnabled(isDemoMode: Boolean): Boolean =
        BuildConfig.REPORTS_ENABLED && !isDemoMode
}
