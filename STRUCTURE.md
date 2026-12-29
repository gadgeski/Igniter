```
Igniter/
├── AGENTS.md
├── Readme.md
├── STRUCTURE.md
├── app
│   ├── build.gradle.kts
│   ├── proguard-rules.pro
│   └── src
│       ├── androidTest
│       │   └── java
│       │       └── com
│       │           └── gadgeski
│       │               └── igniter
│       │                   └── ExampleInstrumentedTest.kt
│       ├── main
│       │   ├── AndroidManifest.xml
│       │   ├── assets
│       │   │   └── licenses
│       │   │       └── jersey15
│       │   │           └── OFL.txt
│       │   ├── ic_launcher-playstore.png
│       │   ├── java
│       │   │   └── com
│       │   │       └── gadgeski
│       │   │           └── igniter
│       │   │               ├── IgniterApp.kt
│       │   │               ├── IgniterWallpaperService.kt
│       │   │               ├── MainActivity.kt
│       │   │               ├── opengl
│       │   │               │   ├── EglHelper.kt
│       │   │               │   ├── ShaderHelper.kt
│       │   │               │   └── TextureHelper.kt
│       │   │               ├── renderer
│       │   │               │   └── IgniterRenderer.kt
│       │   │               ├── settings
│       │   │               │   ├── SettingsActivity.kt
│       │   │               │   └── WallpaperTheme.kt
│       │   │               └── ui
│       │   │                   └── theme
│       │   │                       ├── Color.kt
│       │   │                       ├── Theme.kt
│       │   │                       └── Type.kt
│       │   └── res
│       │       ├── drawable
│       │       │   ├── arena_routes.png
│       │       │   ├── bg_abyss_tide.webp
│       │       │   ├── bg_abyss_tide_thumb.webp
│       │       │   ├── bg_amber_iris.webp
│       │       │   ├── bg_amber_iris_thumb.webp
│       │       │   ├── bg_ash_circuit.webp
│       │       │   ├── bg_ash_circuit_thumb.webp
│       │       │   ├── bg_bulkhead_frost.webp
│       │       │   ├── bg_bulkhead_frost_thumb.webp
│       │       │   ├── bg_charcoal_drift.webp
│       │       │   ├── bg_charcoal_drift_thumb.webp
│       │       │   ├── bg_cobalt_circuit.webp
│       │       │   ├── bg_cobalt_circuit_thumb.webp
│       │       │   ├── bg_crimson_window.webp
│       │       │   ├── bg_crimson_window_thumb.webp
│       │       │   ├── bg_cyberpunk.webp
│       │       │   ├── bg_cyberpunk_thumb.webp
│       │       │   ├── bg_ember_line.webp
│       │       │   ├── bg_ember_line_thumb.webp
│       │       │   ├── bg_empty_arena.webp
│       │       │   ├── bg_empty_arena_thumb.webp
│       │       │   ├── bg_flower_storm.webp
│       │       │   ├── bg_flower_storm_thumb.webp
│       │       │   ├── bg_ignition_line.webp
│       │       │   ├── bg_ignition_line_thumb.webp
│       │       │   ├── bg_iris_core.webp
│       │       │   ├── bg_iris_core_thumb.webp
│       │       │   ├── bg_jade_conduit.webp
│       │       │   ├── bg_jade_conduit_thumb.webp
│       │       │   ├── bg_large_paint.webp
│       │       │   ├── bg_large_paint_thumb.webp
│       │       │   ├── bg_magenta_core.webp
│       │       │   ├── bg_magenta_core_thumb.webp
│       │       │   ├── bg_morning_room.webp
│       │       │   ├── bg_morning_room_thumb.webp
│       │       │   ├── bg_night_ascent.webp
│       │       │   ├── bg_night_ascent_thumb.webp
│       │       │   ├── bg_silent_city.webp
│       │       │   ├── bg_silent_city_thumb.webp
│       │       │   ├── bg_sparkling_sky.webp
│       │       │   ├── bg_sparkling_sky_thumb.webp
│       │       │   ├── bg_splashing_ink.webp
│       │       │   ├── bg_splashing_ink_thumb.webp
│       │       │   ├── bg_summer_beach.webp
│       │       │   ├── bg_summer_beach_thumb.webp
│       │       │   ├── bg_sunlight_trees.webp
│       │       │   ├── bg_sunlight_trees_thumb.webp
│       │       │   ├── bg_violet_vent.webp
│       │       │   ├── bg_violet_vent_thumb.webp
│       │       │   ├── bg_viridian_line.webp
│       │       │   ├── bg_viridian_line_thumb.webp
│       │       │   ├── bg_void_hull.webp
│       │       │   ├── bg_void_hull_thumb.webp
│       │       │   ├── bulkhead_routes.png
│       │       │   ├── charcoal_routes.png
│       │       │   ├── cyberpunk_routes.png
│       │       │   ├── ic_launcher_background.xml
│       │       │   ├── ic_launcher_foreground.xml
│       │       │   ├── ignition_traces.png
│       │       │   ├── magenta_cells.png
│       │       │   └── violet_vent_routes.png
│       │       ├── drawable-nodpi
│       │       │   └── ic_launcher_glitch_background.webp
│       │       ├── font
│       │       │   └── jersey15_regular.ttf
│       │       ├── mipmap-anydpi
│       │       ├── mipmap-anydpi-v26
│       │       │   ├── ic_launcher.xml
│       │       │   └── ic_launcher_round.xml
│       │       ├── mipmap-hdpi
│       │       │   ├── ic_launcher.webp
│       │       │   ├── ic_launcher_foreground.webp
│       │       │   ├── ic_launcher_monochrome.webp
│       │       │   └── ic_launcher_round.webp
│       │       ├── mipmap-mdpi
│       │       │   ├── ic_launcher.webp
│       │       │   ├── ic_launcher_foreground.webp
│       │       │   ├── ic_launcher_monochrome.webp
│       │       │   └── ic_launcher_round.webp
│       │       ├── mipmap-xhdpi
│       │       │   ├── ic_launcher.webp
│       │       │   ├── ic_launcher_foreground.webp
│       │       │   ├── ic_launcher_monochrome.webp
│       │       │   └── ic_launcher_round.webp
│       │       ├── mipmap-xxhdpi
│       │       │   ├── ic_launcher.webp
│       │       │   ├── ic_launcher_foreground.webp
│       │       │   ├── ic_launcher_monochrome.webp
│       │       │   └── ic_launcher_round.webp
│       │       ├── mipmap-xxxhdpi
│       │       │   ├── ic_launcher.webp
│       │       │   ├── ic_launcher_foreground.webp
│       │       │   ├── ic_launcher_monochrome.webp
│       │       │   └── ic_launcher_round.webp
│       │       ├── raw
│       │       │   ├── background_vertex_shader.glsl
│       │       │   ├── bg_amber_iris_fragment_shader.glsl
│       │       │   ├── bg_aurora_fragment_shader.glsl
│       │       │   ├── bg_beach_fragment_shader.glsl
│       │       │   ├── bg_bulkhead_fragment_shader.glsl
│       │       │   ├── bg_charcoal_drift_fragment_shader.glsl
│       │       │   ├── bg_cobalt_circuit_fragment_shader.glsl
│       │       │   ├── bg_crimson_window_fragment_shader.glsl
│       │       │   ├── bg_cyberpunk_bus_fragment_shader.glsl
│       │       │   ├── bg_cyberpunk_fragment_shader.glsl
│       │       │   ├── bg_ember_line_fragment_shader.glsl
│       │       │   ├── bg_empty_arena_fragment_shader.glsl
│       │       │   ├── bg_flower_storm_fragment_shader.glsl
│       │       │   ├── bg_fog_fragment_shader.glsl
│       │       │   ├── bg_ignition_line_fragment_shader.glsl
│       │       │   ├── bg_ink_arc_fragment_shader.glsl
│       │       │   ├── bg_ink_burst_fragment_shader.glsl
│       │       │   ├── bg_iris_core_fragment_shader.glsl
│       │       │   ├── bg_jade_conduit_fragment_shader.glsl
│       │       │   ├── bg_magenta_core_fragment_shader.glsl
│       │       │   ├── bg_night_ascent_fragment_shader.glsl
│       │       │   ├── bg_splashing_ink_fragment_shader.glsl
│       │       │   ├── bg_sunlight_trees_fragment_shader.glsl
│       │       │   ├── bg_violet_vent_fragment_shader.glsl
│       │       │   ├── bg_viridian_line_fragment_shader.glsl
│       │       │   ├── bg_void_hull_fragment_shader.glsl
│       │       │   ├── bg_window_shadow_fragment_shader.glsl
│       │       │   ├── ripple_amber_iris_fragment_shader.glsl
│       │       │   ├── ripple_bulkhead_fragment_shader.glsl
│       │       │   ├── ripple_bulkhead_frost_fragment_shader.glsl
│       │       │   ├── ripple_charcoal_drift_fragment_shader.glsl
│       │       │   ├── ripple_cobalt_circuit_fragment_shader.glsl
│       │       │   ├── ripple_crimson_window_fragment_shader.glsl
│       │       │   ├── ripple_cyberpunk_bus_fragment_shader.glsl
│       │       │   ├── ripple_ember_line_fragment_shader.glsl
│       │       │   ├── ripple_empty_arena_fragment_shader.glsl
│       │       │   ├── ripple_flower_storm_fragment_shader.glsl
│       │       │   ├── ripple_geometric_fragment_shader.glsl
│       │       │   ├── ripple_ignition_line_fragment_shader.glsl
│       │       │   ├── ripple_ink_arc_fragment_shader.glsl
│       │       │   ├── ripple_ink_burst_fragment_shader.glsl
│       │       │   ├── ripple_iris_core_fragment_shader.glsl
│       │       │   ├── ripple_jade_conduit_fragment_shader.glsl
│       │       │   ├── ripple_magenta_core_fragment_shader.glsl
│       │       │   ├── ripple_night_ascent_fragment_shader.glsl
│       │       │   ├── ripple_petal_burst_fragment_shader.glsl
│       │       │   ├── ripple_sparkling_sky_fragment_shader.glsl
│       │       │   ├── ripple_splashing_ink_fragment_shader.glsl
│       │       │   ├── ripple_summer_beach_fragment_shader.glsl
│       │       │   ├── ripple_sunlight_trees_fragment_shader.glsl
│       │       │   ├── ripple_tactical_fragment_shader.glsl
│       │       │   ├── ripple_vertex_shader.glsl
│       │       │   ├── ripple_violet_vent_fragment_shader.glsl
│       │       │   ├── ripple_viridian_line_fragment_shader.glsl
│       │       │   └── ripple_void_hull_fragment_shader.glsl
│       │       ├── values
│       │       │   ├── colors.xml
│       │       │   ├── strings.xml
│       │       │   └── themes.xml
│       │       └── xml
│       │           ├── backup_rules.xml
│       │           ├── data_extraction_rules.xml
│       │           └── wallpaper.xml
│       └── test
│           └── java
│               └── com
│                   └── gadgeski
│                       └── igniter
│                           └── ExampleUnitTest.kt
├── build.gradle.kts
├── gradle
│   ├── libs.versions.toml
│   └── wrapper
│       ├── gradle-wrapper.jar
│       └── gradle-wrapper.properties
├── gradle.properties
├── gradlew
├── gradlew.bat
├── local.properties
└── settings.gradle.kts

42 directories, 177 files
```
