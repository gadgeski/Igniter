@file:Suppress("ktlint:standard:function-naming")

package com.gadgeski.igniter

import android.app.WallpaperManager
import android.content.ComponentName
import android.content.Intent
import android.os.Bundle
import android.widget.Toast
import androidx.activity.ComponentActivity
import androidx.activity.SystemBarStyle
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CutCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.*
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.res.painterResource
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.tooling.preview.Preview
import androidx.compose.ui.unit.dp
import com.gadgeski.igniter.settings.SettingsActivity
import com.gadgeski.igniter.settings.WallpaperTheme
import com.gadgeski.igniter.ui.theme.IgniterTheme

private val FrameShape = CutCornerShape(topStart = 14.dp, bottomEnd = 14.dp)

class MainActivity : ComponentActivity() {
    companion object {
        private const val PREFS_NAME = "igniter_prefs"
        private const val KEY_SELECTED_THEME = "selected_theme"
    }

    private var currentTheme by mutableStateOf(WallpaperTheme.CYBERPUNK)

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val darkBar = SystemBarStyle.dark(android.graphics.Color.TRANSPARENT)
        enableEdgeToEdge(statusBarStyle = darkBar, navigationBarStyle = darkBar)
        loadSelectedTheme()
        setContent {
            IgniterTheme(darkTheme = true, dynamicColor = false) {
                Scaffold(containerColor = MaterialTheme.colorScheme.background) { insets ->
                    MainScreen(
                        currentTheme = currentTheme,
                        modifier = Modifier.padding(insets),
                        onSetWallpaper = ::setWallpaper,
                        onOpenSettings = { startActivity(Intent(this, SettingsActivity::class.java)) },
                    )
                }
            }
        }
    }

    override fun onResume() {
        super.onResume()
        loadSelectedTheme()
    }

    private fun loadSelectedTheme() {
        val prefs = getSharedPreferences(PREFS_NAME, MODE_PRIVATE)
        currentTheme = WallpaperTheme.fromName(
            prefs.getString(KEY_SELECTED_THEME, WallpaperTheme.CYBERPUNK.name)
        )
    }

    private fun setWallpaper() {
        try {
            val intent = Intent(WallpaperManager.ACTION_CHANGE_LIVE_WALLPAPER).apply {
                putExtra(
                    WallpaperManager.EXTRA_LIVE_WALLPAPER_COMPONENT,
                    ComponentName(this@MainActivity, IgniterWallpaperService::class.java),
                )
            }
            startActivity(intent)
        } catch (_: Exception) {
            try {
                startActivity(Intent(WallpaperManager.ACTION_LIVE_WALLPAPER_CHOOSER))
            } catch (_: Exception) {
                Toast.makeText(this, "Failed to open wallpaper picker", Toast.LENGTH_SHORT).show()
            }
        }
    }
}

@Composable
fun MainScreen(
    currentTheme: WallpaperTheme,
    modifier: Modifier = Modifier,
    onSetWallpaper: () -> Unit,
    onOpenSettings: () -> Unit,
) {
    val colors = MaterialTheme.colorScheme
    val type = MaterialTheme.typography
    Column(
        modifier.fillMaxSize().background(colors.background).padding(horizontal = 18.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
    ) {
        Column(
            Modifier.weight(1f).widthIn(max = 520.dp).fillMaxWidth()
                .verticalScroll(rememberScrollState()).padding(vertical = 18.dp),
        ) {
            Row(
                Modifier.fillMaxWidth(),
                horizontalArrangement = Arrangement.spacedBy(8.dp),
                verticalAlignment = Alignment.CenterVertically,
            ) {
                Text(
                    "IGNITER", Modifier.weight(1f), color = colors.onBackground,
                    style = type.titleMedium, fontFamily = FontFamily.Monospace,
                    fontWeight = FontWeight.Bold,
                )
                OutlinedButton(
                    onClick = onOpenSettings,
                    shape = FrameShape,
                    border = BorderStroke(1.dp, colors.primary),
                    contentPadding = PaddingValues(horizontal = 12.dp, vertical = 8.dp),
                ) {
                    Canvas(Modifier.size(14.dp)) {
                        val unit = size.minDimension / 5f
                        for (row in 0..1) {
                            for (col in 0..1) {
                                drawRect(colors.primary, Offset(col * 3 * unit, row * 3 * unit),
                                    Size(2 * unit, 2 * unit))
                            }
                        }
                    }
                    Spacer(Modifier.width(8.dp))
                    Text("Choose theme", color = colors.onSurface, fontFamily = FontFamily.Monospace)
                }
            }
            Spacer(Modifier.height(26.dp))
            Text("CURRENT THEME", color = colors.onSurfaceVariant,
                style = type.labelLarge, fontFamily = FontFamily.Monospace)
            Spacer(Modifier.height(6.dp))
            Spacer(Modifier.width(44.dp).height(3.dp).background(colors.primary))
            Spacer(Modifier.height(10.dp))
            Text(currentTheme.displayName, color = colors.onBackground,
                style = type.headlineLarge, fontWeight = FontWeight.Bold, fontFamily = FontFamily.Monospace)
            Spacer(Modifier.height(22.dp))
            ThemePreview(currentTheme)
            Spacer(Modifier.height(16.dp))
            Text(currentTheme.description, color = colors.onSurfaceVariant, style = type.bodyMedium)
        }
        OutlinedButton(
            onClick = onSetWallpaper,
            modifier = Modifier.padding(vertical = 12.dp).widthIn(max = 520.dp).fillMaxWidth(),
            shape = FrameShape,
            border = BorderStroke(1.dp, colors.primary),
            contentPadding = PaddingValues(0.dp),
        ) {
            Text("Set wallpaper", Modifier.weight(1f).padding(horizontal = 16.dp, vertical = 12.dp),
                color = colors.onSurface, style = type.titleMedium, fontFamily = FontFamily.Monospace)
            Box(
                Modifier.background(colors.primary).width(48.dp).heightIn(min = 52.dp)
                    .clearAndSetSemantics { },
                contentAlignment = Alignment.Center,
            ) {
                Text("→", style = type.titleLarge, color = colors.onPrimary)
            }
        }
    }
}

@Composable
private fun ThemePreview(theme: WallpaperTheme) {
    val accent = MaterialTheme.colorScheme.primary
    Box(
        Modifier.fillMaxWidth().aspectRatio(1f).drawBehind {
            val length = 12.dp.toPx()
            val stroke = 1.5.dp.toPx()
            val inset = stroke / 2f
            for (dx in listOf(1f, -1f)) {
                for (dy in listOf(1f, -1f)) {
                    val x = if (dx > 0f) inset else size.width - inset
                    val y = if (dy > 0f) inset else size.height - inset
                    drawLine(accent, Offset(x, y), Offset(x + length * dx, y), stroke)
                    drawLine(accent, Offset(x, y), Offset(x, y + length * dy), stroke)
                }
            }
        }.padding(6.dp),
    ) {
        Image(
            painter = painterResource(theme.thumbnailDrawableRes),
            contentDescription = "${theme.displayName} preview",
            contentScale = ContentScale.Crop,
            modifier = Modifier.fillMaxSize().clip(FrameShape).border(1.dp, accent, FrameShape),
        )
    }
}

@Preview(showBackground = true, widthDp = 390, heightDp = 844)
@Composable
fun MainScreenPreview() {
    IgniterTheme(darkTheme = true, dynamicColor = false) {
        MainScreen(WallpaperTheme.CYBERPUNK, onSetWallpaper = {}, onOpenSettings = {})
    }
}
