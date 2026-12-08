package com.gadgeski.igniter.settings

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.SystemBarStyle
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.grid.GridCells
import androidx.compose.foundation.lazy.grid.LazyVerticalGrid
import androidx.compose.foundation.lazy.grid.items
import androidx.compose.foundation.lazy.grid.rememberLazyGridState
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.selection.selectable
import androidx.compose.foundation.selection.selectableGroup
import androidx.compose.foundation.shape.CutCornerShape
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.runtime.saveable.rememberSaveable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.semantics.Role
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.core.content.edit
import com.gadgeski.igniter.ui.theme.IgniterPrimary
import com.gadgeski.igniter.ui.theme.IgniterSecondary
import com.gadgeski.igniter.ui.theme.IgniterTertiary
import com.gadgeski.igniter.ui.theme.IgniterTheme
import kotlinx.coroutines.Job
import kotlinx.coroutines.launch

private val TileShape = CutCornerShape(topStart = 10.dp, bottomEnd = 10.dp)

private enum class Tone(val label: String, val accent: Color, vararg val themes: String) {
    All("All", IgniterPrimary),
    Amber("Amber", IgniterTertiary, "Ember Line", "Amber Iris", "Morning Room", "Splashing Ink"),
    CyanBlue("Cyan / Blue", IgniterPrimary, "Ignition Line", "Cobalt Circuit", "Bulkhead Frost", "Abyss Tide"),
    Violet("Violet", IgniterSecondary, "Silent City", "Summer Beach", "Large Paint",
        "Violet Vent", "Magenta Core", "Flower Storm", "Empty Arena"),
    Green("Green", Color(0xFF8CE9AE), "Sunlight Trees", "Viridian Line", "Jade Conduit"),
    Mono("Mono", Color(0xFFCFD7D9), "Sparkling Sky", "Iris Core", "Void Hull",
        "Ash Circuit", "Night Ascent", "Charcoal Drift"),
    Rose("Rose", Color(0xFFFFABB5), "Cyberpunk", "Crimson Window");

    fun includes(theme: WallpaperTheme): Boolean =
        this == All || themes.any { it.equals(theme.displayName, ignoreCase = true) }
}

class SettingsActivity : ComponentActivity() {
    companion object {
        private const val PREFS_NAME = "igniter_prefs"
        private const val KEY_SELECTED_THEME = "selected_theme"
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val darkBar = SystemBarStyle.dark(android.graphics.Color.TRANSPARENT)
        enableEdgeToEdge(statusBarStyle = darkBar, navigationBarStyle = darkBar)
        val prefs = getSharedPreferences(PREFS_NAME, MODE_PRIVATE)
        val initialTheme = WallpaperTheme.fromName(
            prefs.getString(KEY_SELECTED_THEME, WallpaperTheme.CYBERPUNK.name)
        )
        setContent {
            IgniterTheme(darkTheme = true, dynamicColor = false) {
                SettingsScreen(
                    initialTheme = initialTheme,
                    onThemeSelected = { theme ->
                        prefs.edit { putString(KEY_SELECTED_THEME, theme.name) }
                    },
                    onClose = { finish() }
                )
            }
        }
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun SettingsScreen(
    initialTheme: WallpaperTheme,
    onThemeSelected: (WallpaperTheme) -> Unit,
    onClose: () -> Unit
) {
    val colors = MaterialTheme.colorScheme
    var selected by remember { mutableStateOf(initialTheme) }
    var tone by rememberSaveable { mutableStateOf(Tone.All) }
    val themes = remember(tone) { WallpaperTheme.entries.filter(tone::includes) }
    val tones = remember { Tone.entries.filter { group -> WallpaperTheme.entries.any(group::includes) } }
    val snackbar = remember { SnackbarHostState() }
    val scope = rememberCoroutineScope()
    var feedback by remember { mutableStateOf<Job?>(null) }

    Scaffold(
        containerColor = colors.background,
        topBar = {
            TopAppBar(
                title = {
                    Text("THEME INDEX", color = colors.onBackground, fontFamily = FontFamily.Monospace,
                        fontWeight = FontWeight.Bold)
                },
                actions = {
                    TextButton(onClick = onClose) {
                        Text("DONE", color = colors.primary, fontFamily = FontFamily.Monospace)
                    }
                },
                colors = TopAppBarDefaults.topAppBarColors(containerColor = colors.background)
            )
        },
        snackbarHost = { SnackbarHost(snackbar) }
    ) { insets ->
        Column(Modifier.fillMaxSize().padding(insets)) {
            Row(
                Modifier.fillMaxWidth().horizontalScroll(rememberScrollState())
                    .selectableGroup().padding(horizontal = 12.dp),
                horizontalArrangement = Arrangement.spacedBy(6.dp)
            ) {
                tones.forEach { option ->
                    val active = tone == option
                    Box(
                        modifier = Modifier.heightIn(min = 48.dp).widthIn(min = 48.dp)
                            .selectable(selected = active, role = Role.RadioButton) { tone = option }
                            .padding(vertical = 5.dp)
                            .border(1.dp, if (active) option.accent else colors.outline, TileShape)
                            .background(if (active) colors.surface else colors.background, TileShape)
                            .padding(horizontal = 12.dp, vertical = 4.dp),
                        contentAlignment = Alignment.Center
                    ) {
                        Text(option.label, color = if (active) option.accent else colors.onBackground,
                            style = MaterialTheme.typography.labelLarge, fontFamily = FontFamily.Monospace)
                    }
                }
            }
            key(tone) {
                LazyVerticalGrid(
                    columns = GridCells.Fixed(2),
                    state = rememberLazyGridState(),
                    modifier = Modifier.fillMaxSize().selectableGroup(),
                    contentPadding = PaddingValues(12.dp),
                    horizontalArrangement = Arrangement.spacedBy(8.dp),
                    verticalArrangement = Arrangement.spacedBy(10.dp)
                ) {
                    items(themes, key = { it.name }) { theme ->
                        ThemeTile(theme, selected == theme) {
                            if (selected != theme) {
                                onThemeSelected(theme)
                                selected = theme
                                feedback?.cancel()
                                feedback = scope.launch {
                                    snackbar.showSnackbar("${theme.displayName} applied")
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

@Composable
private fun ThemeTile(theme: WallpaperTheme, selected: Boolean, onClick: () -> Unit) {
    val colors = MaterialTheme.colorScheme
    Column(
        modifier = Modifier.fillMaxWidth().clip(TileShape).background(colors.surface)
            .border(if (selected) 2.dp else 1.dp, if (selected) colors.primary else colors.outline, TileShape)
            .selectable(selected = selected, role = Role.RadioButton, onClick = onClick)
            .padding(2.dp)
    ) {
        Box {
            Image(
                painter = painterResource(theme.thumbnailDrawableRes),
                contentDescription = null,
                contentScale = ContentScale.Crop,
                modifier = Modifier.fillMaxWidth().aspectRatio(1f)
            )
            if (selected) {
                Text("✓", color = colors.onPrimary, fontWeight = FontWeight.Bold,
                    modifier = Modifier.align(Alignment.TopEnd).padding(6.dp)
                        .background(colors.primary, CutCornerShape(3.dp)).padding(horizontal = 6.dp)
                        .clearAndSetSemantics { })
            }
        }
        Text(theme.displayName, color = colors.onSurface, fontFamily = FontFamily.Monospace,
            style = MaterialTheme.typography.labelLarge,
            modifier = Modifier.padding(horizontal = 9.dp, vertical = 8.dp))
    }
}
