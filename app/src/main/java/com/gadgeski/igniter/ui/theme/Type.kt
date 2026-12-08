package com.gadgeski.igniter.ui.theme

import androidx.compose.material3.Typography
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.sp

private val materialDefaults = Typography()

val Typography = Typography(
    // 選択中のテーマ名。長い名前でも折り返しやすい字間にする。
    headlineLarge = materialDefaults.headlineLarge.copy(
        fontFamily = FontFamily.Monospace,
        fontWeight = FontWeight.Bold,
        fontSize = 32.sp,
        lineHeight = 40.sp,
        letterSpacing = 0.sp,
    ),
    // テーマ一覧の見出し。
    titleLarge = materialDefaults.titleLarge.copy(
        fontFamily = FontFamily.Monospace,
        fontWeight = FontWeight.Bold,
        letterSpacing = 0.2.sp,
    ),
    // アプリ名と主操作。
    titleMedium = materialDefaults.titleMedium.copy(
        fontFamily = FontFamily.Monospace,
        fontWeight = FontWeight.SemiBold,
        letterSpacing = 0.2.sp,
    ),
    // フィルター、サムネイル名、補助操作。狭い横幅を考慮して字間は控えめにする。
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
