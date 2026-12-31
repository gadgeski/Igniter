package com.gadgeski.igniter.settings

import androidx.annotation.DrawableRes
import androidx.annotation.RawRes
import com.gadgeski.igniter.R

enum class WallpaperTheme(
    val displayName: String,
    val description: String,
    @field:DrawableRes val backgroundDrawableRes: Int,
    @field:DrawableRes val thumbnailDrawableRes: Int,
    @field:RawRes val backgroundFragmentShaderRes: Int,
    @field:RawRes val rippleFragmentShaderRes: Int,

    // --- Motion profile ---
    val waveBoostScale: Float,
    val minVisibleWaveAmplitude: Float,
    val maxWaveAmplitude: Float,
    val waterPulseDurationSec: Float,
    val minWaveRetriggerMs: Long,
    @field:DrawableRes val maskDrawableRes: Int? = null
) {
    CYBERPUNK(
        displayName = "Cyberpunk",
        maskDrawableRes = R.drawable.cyberpunk_routes,
        description = "Amber signals crossing a smoked-glass circuit board.",
        backgroundDrawableRes = R.drawable.bg_cyberpunk,
        thumbnailDrawableRes = R.drawable.bg_cyberpunk_thumb,
        backgroundFragmentShaderRes = R.raw.bg_cyberpunk_bus_fragment_shader,
        rippleFragmentShaderRes = R.raw.ripple_cyberpunk_bus_fragment_shader,
        waveBoostScale = 0.28f,
        minVisibleWaveAmplitude = 0.14f,
        maxWaveAmplitude = 1.35f,
        waterPulseDurationSec = 1.8f,
        minWaveRetriggerMs = 380L
    ),

    SUMMER_BEACH(
        displayName = "Summer Beach",
        description = "A beach at dusk, parts of the sky already blacked out.",
        backgroundDrawableRes = R.drawable.bg_summer_beach,
        thumbnailDrawableRes = R.drawable.bg_summer_beach_thumb,
        backgroundFragmentShaderRes = R.raw.bg_beach_fragment_shader,
        rippleFragmentShaderRes = R.raw.ripple_summer_beach_fragment_shader,
        waveBoostScale = 0.33f,
        minVisibleWaveAmplitude = 0.18f,
        maxWaveAmplitude = 1.55f,
        waterPulseDurationSec = 2.4f,
        minWaveRetriggerMs = 500L
    ),

    FLOWER_STORM(
        displayName = "Flower Storm",
        description = "Petals falling through a corrupted magenta dusk.",
        backgroundDrawableRes = R.drawable.bg_flower_storm,
        thumbnailDrawableRes = R.drawable.bg_flower_storm_thumb,
        backgroundFragmentShaderRes = R.raw.bg_flower_storm_fragment_shader,
        rippleFragmentShaderRes = R.raw.ripple_petal_burst_fragment_shader,
        waveBoostScale = 0.38f,
        minVisibleWaveAmplitude = 0.22f,
        maxWaveAmplitude = 1.75f,
        waterPulseDurationSec = 2.7f,
        minWaveRetriggerMs = 520L
    ),

    SILENT_CITY(
        maskDrawableRes = R.drawable.silent_city_facades,
        displayName = "Silent City",
        description = "A shadow climbs the towers beneath a halftone violet sky.",
        backgroundDrawableRes = R.drawable.bg_silent_city,
        thumbnailDrawableRes = R.drawable.bg_silent_city_thumb,
        backgroundFragmentShaderRes = R.raw.bg_silent_city_fragment_shader,
        rippleFragmentShaderRes = R.raw.ripple_silent_city_fragment_shader,
        waveBoostScale = 0.22f,
        minVisibleWaveAmplitude = 0.10f,
        maxWaveAmplitude = 1.00f,
        waterPulseDurationSec = 1.5f,
        minWaveRetriggerMs = 650L
    ),

    SPARKLING_SKY(
        displayName = "Sparkling Sky",
        description = "Clouds breaking the light into grain.",
        backgroundDrawableRes = R.drawable.bg_sparkling_sky,
        thumbnailDrawableRes = R.drawable.bg_sparkling_sky_thumb,
        backgroundFragmentShaderRes = R.raw.bg_aurora_fragment_shader,
        rippleFragmentShaderRes = R.raw.ripple_sparkling_sky_fragment_shader,
        waveBoostScale = 0.24f,
        minVisibleWaveAmplitude = 0.12f,
        maxWaveAmplitude = 1.15f,
        waterPulseDurationSec = 2.0f,
        minWaveRetriggerMs = 600L
    ),

    SUNLIGHT_TREES(
        displayName = "Sunlight Trees",
        description = "Daylight through leaves, blown out past what the screen can hold.",
        backgroundDrawableRes = R.drawable.bg_sunlight_trees,
        thumbnailDrawableRes = R.drawable.bg_sunlight_trees_thumb,
        backgroundFragmentShaderRes = R.raw.bg_sunlight_trees_fragment_shader,
        rippleFragmentShaderRes = R.raw.ripple_sunlight_trees_fragment_shader,
        waveBoostScale = 0.26f,
        minVisibleWaveAmplitude = 0.12f,
        maxWaveAmplitude = 1.20f,
        waterPulseDurationSec = 2.2f,
        minWaveRetriggerMs = 580L
    ),

    SPLASHING_INK(
        displayName = "Splashing Ink",
        description = "Coral and violet ink arc across a dark plum canvas.",
        backgroundDrawableRes = R.drawable.bg_splashing_ink,
        thumbnailDrawableRes = R.drawable.bg_splashing_ink_thumb,
        backgroundFragmentShaderRes = R.raw.bg_ink_arc_fragment_shader,
        rippleFragmentShaderRes = R.raw.ripple_ink_arc_fragment_shader,
        waveBoostScale = 0.35f,
        minVisibleWaveAmplitude = 0.16f,
        maxWaveAmplitude = 1.45f,
        waterPulseDurationSec = 1.6f,
        minWaveRetriggerMs = 420L
    ),

    LARGE_PAINT(
        displayName = "Large Paint",
        description = "Magenta pigment surfacing through heavy dark and dropout.",
        backgroundDrawableRes = R.drawable.bg_large_paint,
        thumbnailDrawableRes = R.drawable.bg_large_paint_thumb,
        backgroundFragmentShaderRes = R.raw.bg_ink_burst_fragment_shader,
        rippleFragmentShaderRes = R.raw.ripple_ink_burst_fragment_shader,
        waveBoostScale = 0.30f,
        minVisibleWaveAmplitude = 0.14f,
        maxWaveAmplitude = 1.40f,
        waterPulseDurationSec = 2.0f,
        minWaveRetriggerMs = 480L
    ),

    VIOLET_VENT(
        displayName = "Violet Vent",
        maskDrawableRes = R.drawable.violet_vent_routes,
        description = "Violet light breaking through diagonal armor, scattered into pixels.",
        backgroundDrawableRes = R.drawable.bg_violet_vent,
        thumbnailDrawableRes = R.drawable.bg_violet_vent_thumb,
        backgroundFragmentShaderRes = R.raw.bg_violet_vent_fragment_shader,
        rippleFragmentShaderRes = R.raw.ripple_violet_vent_fragment_shader,
        waveBoostScale = 0.26f,
        minVisibleWaveAmplitude = 0.12f,
        maxWaveAmplitude = 1.20f,
        waterPulseDurationSec = 1.7f,
        minWaveRetriggerMs = 400L
    ),

    MAGENTA_CORE(
        displayName = "Magenta Core",
        maskDrawableRes = R.drawable.magenta_cells,
        description = "The exposed circuitry of a machine, glowing magenta.",
        backgroundDrawableRes = R.drawable.bg_magenta_core,
        thumbnailDrawableRes = R.drawable.bg_magenta_core_thumb,
        backgroundFragmentShaderRes = R.raw.bg_magenta_core_fragment_shader,
        rippleFragmentShaderRes = R.raw.ripple_magenta_core_fragment_shader,
        waveBoostScale = 0.30f,
        minVisibleWaveAmplitude = 0.14f,
        maxWaveAmplitude = 1.30f,
        waterPulseDurationSec = 1.5f,
        minWaveRetriggerMs = 380L
    ),

    IGNITION_LINE(
        displayName = "Ignition Line",
        maskDrawableRes = R.drawable.ignition_traces,
        description = "Cyan circuitry running vertical through dark plating.",
        backgroundDrawableRes = R.drawable.bg_ignition_line,
        thumbnailDrawableRes = R.drawable.bg_ignition_line_thumb,
        backgroundFragmentShaderRes = R.raw.bg_ignition_line_fragment_shader,
        rippleFragmentShaderRes = R.raw.ripple_ignition_line_fragment_shader,
        waveBoostScale = 0.28f,
        minVisibleWaveAmplitude = 0.13f,
        maxWaveAmplitude = 1.25f,
        waterPulseDurationSec = 1.6f,
        minWaveRetriggerMs = 390L
    ),

    EMBER_LINE(
        displayName = "Ember Line",
        description = "Amber light banked inside layered armor plating.",
        backgroundDrawableRes = R.drawable.bg_ember_line,
        thumbnailDrawableRes = R.drawable.bg_ember_line_thumb,
        backgroundFragmentShaderRes = R.raw.bg_ember_line_fragment_shader,
        rippleFragmentShaderRes = R.raw.ripple_ember_line_fragment_shader,
        waveBoostScale = 0.32f,
        minVisibleWaveAmplitude = 0.15f,
        maxWaveAmplitude = 1.40f,
        waterPulseDurationSec = 1.9f,
        minWaveRetriggerMs = 440L
    ),

    VIRIDIAN_LINE(
        displayName = "Viridian Line",
        description = "Mint light ripples through layers of emerald circuitry.",
        backgroundDrawableRes = R.drawable.bg_viridian_line,
        thumbnailDrawableRes = R.drawable.bg_viridian_line_thumb,
        backgroundFragmentShaderRes = R.raw.bg_viridian_line_fragment_shader,
        rippleFragmentShaderRes = R.raw.ripple_viridian_line_fragment_shader,
        waveBoostScale = 0.24f,
        minVisibleWaveAmplitude = 0.11f,
        maxWaveAmplitude = 1.10f,
        waterPulseDurationSec = 1.5f,
        minWaveRetriggerMs = 420L
    ),

    IRIS_CORE(
        displayName = "Iris Core",
        description = "Red and cyan dials turn around a fixed reticle.",
        backgroundDrawableRes = R.drawable.bg_iris_core,
        thumbnailDrawableRes = R.drawable.bg_iris_core_thumb,
        backgroundFragmentShaderRes = R.raw.bg_iris_core_fragment_shader,
        rippleFragmentShaderRes = R.raw.ripple_iris_core_fragment_shader,
        waveBoostScale = 0.22f,
        minVisibleWaveAmplitude = 0.10f,
        maxWaveAmplitude = 1.05f,
        waterPulseDurationSec = 1.4f,
        minWaveRetriggerMs = 450L
    ),

    AMBER_IRIS(
        displayName = "Amber Iris",
        description = "A golden reflection sweeps across concentric copper rings.",
        backgroundDrawableRes = R.drawable.bg_amber_iris,
        thumbnailDrawableRes = R.drawable.bg_amber_iris_thumb,
        backgroundFragmentShaderRes = R.raw.bg_amber_iris_fragment_shader,
        rippleFragmentShaderRes = R.raw.ripple_amber_iris_fragment_shader,
        waveBoostScale = 0.22f,
        minVisibleWaveAmplitude = 0.10f,
        maxWaveAmplitude = 1.05f,
        waterPulseDurationSec = 1.4f,
        minWaveRetriggerMs = 450L
    ),

    COBALT_CIRCUIT(
        displayName = "Cobalt Circuit",
        description = "Layered plating over dense cobalt circuitry.",
        backgroundDrawableRes = R.drawable.bg_cobalt_circuit,
        thumbnailDrawableRes = R.drawable.bg_cobalt_circuit_thumb,
        backgroundFragmentShaderRes = R.raw.bg_cobalt_circuit_fragment_shader,
        rippleFragmentShaderRes = R.raw.ripple_cobalt_circuit_fragment_shader,
        waveBoostScale = 0.28f,
        minVisibleWaveAmplitude = 0.13f,
        maxWaveAmplitude = 1.25f,
        waterPulseDurationSec = 1.6f,
        minWaveRetriggerMs = 400L
    ),

    VOID_HULL(
        displayName = "Void Hull",
        description = "Bare plating catching light from somewhere above.",
        backgroundDrawableRes = R.drawable.bg_void_hull,
        thumbnailDrawableRes = R.drawable.bg_void_hull_thumb,
        backgroundFragmentShaderRes = R.raw.bg_void_hull_fragment_shader,
        rippleFragmentShaderRes = R.raw.ripple_void_hull_fragment_shader,
        waveBoostScale = 0.20f,
        minVisibleWaveAmplitude = 0.09f,
        maxWaveAmplitude = 0.95f,
        waterPulseDurationSec = 1.3f,
        minWaveRetriggerMs = 500L
    ),

    ASH_CIRCUIT(
        displayName = "Ash Circuit",
        description = "Circuit traces drifting through smoke and ash.",
        backgroundDrawableRes = R.drawable.bg_ash_circuit,
        thumbnailDrawableRes = R.drawable.bg_ash_circuit_thumb,
        backgroundFragmentShaderRes = R.raw.bg_splashing_ink_fragment_shader,
        rippleFragmentShaderRes = R.raw.ripple_geometric_fragment_shader,
        waveBoostScale = 0.26f,
        minVisibleWaveAmplitude = 0.12f,
        maxWaveAmplitude = 1.20f,
        waterPulseDurationSec = 1.8f,
        minWaveRetriggerMs = 430L
    ),

    ABYSS_TIDE(
        displayName = "Abyss Tide",
        description = "A bioluminescent current twisting through the deep.",
        backgroundDrawableRes = R.drawable.bg_abyss_tide,
        thumbnailDrawableRes = R.drawable.bg_abyss_tide_thumb,
        backgroundFragmentShaderRes = R.raw.bg_fog_fragment_shader,
        rippleFragmentShaderRes = R.raw.ripple_splashing_ink_fragment_shader,
        waveBoostScale = 0.34f,
        minVisibleWaveAmplitude = 0.18f,
        maxWaveAmplitude = 1.50f,
        waterPulseDurationSec = 2.5f,
        minWaveRetriggerMs = 520L
    ),

    NIGHT_ASCENT(
        displayName = "Night Ascent",
        description = "A tower vanishing upward into the night haze.",
        backgroundDrawableRes = R.drawable.bg_night_ascent,
        thumbnailDrawableRes = R.drawable.bg_night_ascent_thumb,
        backgroundFragmentShaderRes = R.raw.bg_night_ascent_fragment_shader,
        rippleFragmentShaderRes = R.raw.ripple_night_ascent_fragment_shader,
        waveBoostScale = 0.20f,
        minVisibleWaveAmplitude = 0.09f,
        maxWaveAmplitude = 0.95f,
        waterPulseDurationSec = 1.4f,
        minWaveRetriggerMs = 550L
    ),

    CHARCOAL_DRIFT(
        displayName = "Charcoal Drift",
        maskDrawableRes = R.drawable.charcoal_routes,
        description = "Silver light drifts across overlapping charcoal panels.",
        backgroundDrawableRes = R.drawable.bg_charcoal_drift,
        thumbnailDrawableRes = R.drawable.bg_charcoal_drift_thumb,
        backgroundFragmentShaderRes = R.raw.bg_charcoal_drift_fragment_shader,
        rippleFragmentShaderRes = R.raw.ripple_charcoal_drift_fragment_shader,
        waveBoostScale = 0.30f,
        minVisibleWaveAmplitude = 0.15f,
        maxWaveAmplitude = 1.35f,
        waterPulseDurationSec = 2.0f,
        minWaveRetriggerMs = 460L
    ),

    JADE_CONDUIT(
        displayName = "Jade Conduit",
        description = "Light bleeding from between armored panels.",
        backgroundDrawableRes = R.drawable.bg_jade_conduit,
        thumbnailDrawableRes = R.drawable.bg_jade_conduit_thumb,
        backgroundFragmentShaderRes = R.raw.bg_jade_conduit_fragment_shader,
        rippleFragmentShaderRes = R.raw.ripple_jade_conduit_fragment_shader,
        waveBoostScale = 0.22f,
        minVisibleWaveAmplitude = 0.10f,
        maxWaveAmplitude = 1.05f,
        waterPulseDurationSec = 1.4f,
        minWaveRetriggerMs = 440L
    ),

    CRIMSON_WINDOW(
        displayName = "Crimson Window",
        description = "A room facing the last of the sun.",
        backgroundDrawableRes = R.drawable.bg_crimson_window,
        thumbnailDrawableRes = R.drawable.bg_crimson_window_thumb,
        backgroundFragmentShaderRes = R.raw.bg_crimson_window_fragment_shader,
        rippleFragmentShaderRes = R.raw.ripple_crimson_window_fragment_shader,
        waveBoostScale = 0.20f,
        minVisibleWaveAmplitude = 0.09f,
        maxWaveAmplitude = 0.95f,
        waterPulseDurationSec = 1.6f,
        minWaveRetriggerMs = 560L
    ),

    EMPTY_ARENA(
        displayName = "Empty Arena",
        maskDrawableRes = R.drawable.arena_routes,
        description = "Silver signals sweep through an indigo arena.",
        backgroundDrawableRes = R.drawable.bg_empty_arena,
        thumbnailDrawableRes = R.drawable.bg_empty_arena_thumb,
        backgroundFragmentShaderRes = R.raw.bg_empty_arena_fragment_shader,
        rippleFragmentShaderRes = R.raw.ripple_empty_arena_fragment_shader,
        waveBoostScale = 0.20f,
        minVisibleWaveAmplitude = 0.09f,
        maxWaveAmplitude = 0.95f,
        waterPulseDurationSec = 1.4f,
        minWaveRetriggerMs = 520L
    ),

    BULKHEAD_FROST(
        displayName = "Bulkhead Frost",
        maskDrawableRes = R.drawable.bulkhead_routes,
        description = "Ice-blue pulses trace the bulkhead circuits on unlock.",
        backgroundDrawableRes = R.drawable.bg_bulkhead_frost,
        thumbnailDrawableRes = R.drawable.bg_bulkhead_frost_thumb,
        backgroundFragmentShaderRes = R.raw.bg_bulkhead_fragment_shader,
        rippleFragmentShaderRes = R.raw.ripple_bulkhead_frost_fragment_shader,
        waveBoostScale = 0.22f,
        minVisibleWaveAmplitude = 0.10f,
        maxWaveAmplitude = 1.05f,
        waterPulseDurationSec = 1.4f,
        minWaveRetriggerMs = 450L
    ),

    MORNING_ROOM(
        displayName = "Morning Room",
        description = "Morning light slips across the wall, tracing the shadows of leaves.",
        backgroundDrawableRes = R.drawable.bg_morning_room,
        thumbnailDrawableRes = R.drawable.bg_morning_room_thumb,
        backgroundFragmentShaderRes = R.raw.bg_window_shadow_fragment_shader,
        rippleFragmentShaderRes = R.raw.ripple_morning_room_fragment_shader,
        waveBoostScale = 0.24f,
        minVisibleWaveAmplitude = 0.11f,
        maxWaveAmplitude = 1.10f,
        waterPulseDurationSec = 1.6f,
        minWaveRetriggerMs = 480L
    );

    companion object {
        fun fromName(name: String?): WallpaperTheme {
            return entries.firstOrNull { it.name == name } ?: CYBERPUNK
        }
    }
}