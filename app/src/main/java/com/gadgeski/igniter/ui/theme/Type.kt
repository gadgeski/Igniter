package com.gadgeski.igniter.ui.theme

import androidx.compose.material3.Typography
import androidx.compose.ui.text.font.Font
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.sp
import com.gadgeski.igniter.R

private val materialDefaults = Typography()

private val jersey = FontFamily(Font(R.font.jersey15_regular))

private fun heading(size: Int, height: Int) = materialDefaults.headlineLarge.copy(
    fontFamily = jersey,
    fontWeight = FontWeight.Normal,
    fontSize = size.sp,
    lineHeight = height.sp,
    letterSpacing = (size * 0.03f).sp,
)

val Typography = Typography(
    headlineLarge = heading(42, 46),  // 選択中のテーマ名
    headlineMedium = heading(32, 36), // IGNITER
    headlineSmall = heading(28, 32),  // THEME INDEX
    titleSmall = heading(20, 24),     // 一覧のテーマ名
    // 主操作の矢印。
    titleLarge = materialDefaults.titleLarge.copy(
        fontFamily = FontFamily.Monospace,
        fontWeight = FontWeight.Bold,
        letterSpacing = 0.2.sp,
    ),
    // 主操作。
    titleMedium = materialDefaults.titleMedium.copy(
        fontFamily = FontFamily.Monospace,
        fontWeight = FontWeight.SemiBold,
        letterSpacing = 0.2.sp,
    ),
    // フィルター、補助操作。狭い横幅を考慮して字間は控えめにする。
    labelLarge = materialDefaults.labelLarge.copy(
        fontFamily = FontFamily.Monospace,
        fontWeight = FontWeight.Medium,
        fontSize = 14.sp,
        lineHeight = 20.sp,
        letterSpacing = 0.1.sp,
    ),
    // 壁紙の説明文。
    bodyMedium = materialDefaults.bodyMedium.copy(
        fontFamily = FontFamily.Default,
        fontSize = 15.sp,
        lineHeight = 22.sp,
        letterSpacing = 0.2.sp,
    ),
    bodyLarge = materialDefaults.bodyLarge.copy(
        fontFamily = FontFamily.Default,
        fontWeight = FontWeight.Normal,
        fontSize = 16.sp,
        lineHeight = 24.sp,
        letterSpacing = 0.5.sp,
    ),
)
