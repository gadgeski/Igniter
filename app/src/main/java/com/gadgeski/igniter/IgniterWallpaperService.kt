package com.gadgeski.igniter

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.SharedPreferences
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.os.SystemClock
import android.service.wallpaper.WallpaperService
import android.util.Log
import android.view.MotionEvent
import android.view.SurfaceHolder
import com.gadgeski.igniter.opengl.EglHelper
import com.gadgeski.igniter.renderer.IgniterRenderer
import com.gadgeski.igniter.settings.WallpaperTheme
import dagger.hilt.android.AndroidEntryPoint
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Job
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.asCoroutineDispatcher
import kotlinx.coroutines.cancel
import kotlinx.coroutines.delay
import kotlinx.coroutines.isActive
import kotlinx.coroutines.launch
import kotlinx.coroutines.runBlocking
import java.util.concurrent.Executors
import kotlin.math.abs
import kotlin.math.hypot
import kotlin.time.Duration.Companion.milliseconds

@AndroidEntryPoint
class IgniterWallpaperService : WallpaperService() {

    companion object {
        private const val TAG = "IgniterWallpaperService"

        // 高負荷が必要な直後
        private const val ACTIVE_FRAME_MS = 16L      // 約60fps

        // 少し落ち着いた状態
        private const val IDLE_FRAME_MS = 33L        // 約30fps

        // しばらく静止している状態
        private const val DEEP_IDLE_FRAME_MS = 66L   // 約15fps

        // タッチ・大きな動きの直後は高fpsを維持
        private const val ACTIVE_MODE_KEEP_MS = 2_200L

        // そこからさらに静かな状態が続いたら deep idle へ
        private const val IDLE_MODE_KEEP_MS = 8_000L

        // 傾きのローパスフィルタ係数
        private const val ALPHA = 0.1f

        // 波の勢いを足す最低しきい値
        private const val WAVE_TRIGGER_THRESHOLD = 0.5f

        // フレーム間で溜め込む勢いの上限
        private const val MAX_PENDING_WAVE_MOMENTUM = 6.0f

        // センサー由来の波トリガーを連打しすぎないためのクールダウン
        private const val SENSOR_WAVE_COOLDOWN_MS = 650L

        private const val POWER_REQUEST_TTL_MS = 1_000L

        // 静止テーマで描画を止めている間に、入力を確認しに行く間隔
        private const val STATIC_HOLD_POLL_MS = DEEP_IDLE_FRAME_MS

        // 静止テーマで描き直すほどの傾きの変化（ローパス後の加速度, m/s^2）。
        // パララックス係数から換算すると 1px 未満の移動で、手ブレ程度では描き直さない
        private const val TILT_REDRAW_EPSILON = 0.1f

        // ログ用: 描画を止めて最後の絵を保持している状態
        private const val STATIC_HOLD_MODE_KEY = 0L
    }

    override fun onCreate() {
        super.onCreate()
        Log.d(TAG, "onCreate: Service created")
    }

    override fun onDestroy() {
        super.onDestroy()
        Log.d(TAG, "onDestroy: Service destroyed")
    }

    override fun onCreateEngine(): Engine {
        Log.d(TAG, "onCreateEngine: Creating new engine")
        return IgniterEngine()
    }

    inner class IgniterEngine : Engine(), SensorEventListener {

        private val renderer = IgniterRenderer(applicationContext)
        private val eglHelper = EglHelper()

        // OpenGL専用単一スレッド
        private val glExecutor = Executors.newSingleThreadExecutor()
        private val glDispatcher = glExecutor.asCoroutineDispatcher()
        private val scope = CoroutineScope(SupervisorJob() + glDispatcher)

        private var drawJob: Job? = null

        @Volatile
        private var surfaceReady = false

        @Volatile
        private var engineVisible = false

        // センサー関連
        private var sensorManager: SensorManager? = null
        private var accelerometer: Sensor? = null

        // ローパスフィルタ済み傾き
        private var smoothedTiltX = 0f
        private var smoothedTiltY = 0f

        // 前回センサー値
        private var lastAccelX = 0f
        private var lastAccelY = 0f
        private var isFirstSensorEvent = true

        // センサー波トリガーのクールダウン管理
        @Volatile
        private var lastWaveEmissionMs = 0L

        // Renderer 反映待ち状態
        @Volatile
        private var pendingTiltX = 0f

        @Volatile
        private var pendingTiltY = 0f

        private val pendingStateLock = Any()
        private var pendingTouchX = 0f
        private var pendingTouchY = 0f
        private var hasPendingTouch = false
        private var pendingWaveMomentum = 0f
        private val pendingShutter = PendingShutter()

        private var pendingPowerMs = -1L
        private var pendingConnected = false

        private val eventReceiver = object : BroadcastReceiver() {
            override fun onReceive(context: Context?, intent: Intent?) {
                when (val action = intent?.action) {
                    Intent.ACTION_USER_PRESENT -> requestShutter()
                    Intent.ACTION_SCREEN_OFF -> cancelPendingShutter("screen off")
                    Intent.ACTION_POWER_CONNECTED, Intent.ACTION_POWER_DISCONNECTED -> {
                        synchronized(pendingStateLock) {
                            pendingPowerMs = SystemClock.elapsedRealtime()
                            pendingConnected = action == Intent.ACTION_POWER_CONNECTED
                        }
                    }
                }
            }
        }

        @Volatile
        private var lastInteractionMs = 0L

        // テーマ切り替えやサーフェスの作り直しなど、入力がなくても1回は描き直すべき時に立てる
        @Volatile
        private var redrawRequested = true

        // Renderer に最後に渡した傾きと、最後に実際に描画したときの傾き（GLスレッド専用）
        private var lastAppliedTiltX = 0f
        private var lastAppliedTiltY = 0f
        private var lastDrawnTiltX = 0f
        private var lastDrawnTiltY = 0f

        // 検証用: fpsモード切り替えログ
        private var lastLoggedFrameMs = -1L

        // テーマ監視
        private lateinit var prefs: SharedPreferences
        private val prefsListener =
            SharedPreferences.OnSharedPreferenceChangeListener { sharedPreferences, key ->
                if (key == "selected_theme") {
                    val themeName = sharedPreferences.getString(
                        "selected_theme",
                        WallpaperTheme.CYBERPUNK.name
                    )
                    val theme = WallpaperTheme.fromName(themeName)

                    Log.d(TAG, "Theme changed to $theme, scheduling reload on GL thread")
                    scope.launch {
                        if (surfaceReady && eglHelper.isReady) {
                            renderer.setTheme(theme)
                            redrawRequested = true
                            lastInteractionMs = SystemClock.elapsedRealtime()
                        }
                    }
                }
            }

        override fun onCreate(surfaceHolder: SurfaceHolder?) {
            super.onCreate(surfaceHolder)
            setTouchEventsEnabled(true)
            Log.d(TAG, "Engine.onCreate")

            prefs = applicationContext.getSharedPreferences("igniter_prefs", MODE_PRIVATE)
            prefs.registerOnSharedPreferenceChangeListener(prefsListener)

            sensorManager = getSystemService(SENSOR_SERVICE) as? SensorManager
            accelerometer = sensorManager?.getDefaultSensor(Sensor.TYPE_ACCELEROMETER)

            // Preview can react to power changes too, but simulates unlock on visibility.
            val events = IntentFilter().apply {
                if (!isPreview) {
                    addAction(Intent.ACTION_USER_PRESENT)
                    addAction(Intent.ACTION_SCREEN_OFF)
                }
                addAction(Intent.ACTION_POWER_CONNECTED)
                addAction(Intent.ACTION_POWER_DISCONNECTED)
            }
            // OS 専用の保護された通知だけを登録する。送信元を同一 UID に限定しない。
            applicationContext.registerReceiver(eventReceiver, events)
        }

        override fun onSurfaceCreated(holder: SurfaceHolder?) {
            super.onSurfaceCreated(holder)
            Log.d(TAG, "Engine.onSurfaceCreated")

            scope.launch {
                if (holder == null) return@launch

                val success = eglHelper.init(holder)
                if (!success) {
                    Log.e(TAG, "EGL initialization failed")
                    return@launch
                }

                renderer.onSurfaceCreated(null, null)

                val themeName = prefs.getString(
                    "selected_theme",
                    WallpaperTheme.CYBERPUNK.name
                )
                val initialTheme = WallpaperTheme.fromName(themeName)

                renderer.setTheme(initialTheme)

                val size = holder.surfaceFrame
                renderer.onSurfaceChanged(null, size.width(), size.height())

                surfaceReady = true
                redrawRequested = true
                lastInteractionMs = SystemClock.elapsedRealtime()
                lastLoggedFrameMs = -1L
                Log.d(TAG, "GL surface ready")

                if (engineVisible) {
                    startDrawingLoop()
                }
            }
        }

        override fun onSurfaceChanged(
            holder: SurfaceHolder?,
            format: Int,
            width: Int,
            height: Int
        ) {
            super.onSurfaceChanged(holder, format, width, height)
            Log.d(TAG, "Engine.onSurfaceChanged: $width x $height")

            scope.launch {
                if (surfaceReady && eglHelper.isReady) {
                    renderer.onSurfaceChanged(null, width, height)
                    redrawRequested = true
                    lastInteractionMs = SystemClock.elapsedRealtime()
                }
            }
        }

        // 構成の変化などでシステムが描き直しを求めたとき。静止テーマで描画を止めていても応じる
        override fun onSurfaceRedrawNeeded(holder: SurfaceHolder?) {
            super.onSurfaceRedrawNeeded(holder)
            redrawRequested = true
        }

        override fun onSurfaceDestroyed(holder: SurfaceHolder?) {
            super.onSurfaceDestroyed(holder)
            Log.d(TAG, "Engine.onSurfaceDestroyed")

            surfaceReady = false
            stopDrawingLoop()
            // 同じ Engine で Surface を作り直す間も、未再生の解錠要求は期限まで保持する。
            clearSurfaceInputs()

            runBlocking(glDispatcher) {
                renderer.release()
                eglHelper.destroySurface()
            }
        }

        override fun onVisibilityChanged(visible: Boolean) {
            super.onVisibilityChanged(visible)
            engineVisible = visible
            Log.d(TAG, "Engine.onVisibilityChanged: visible=$visible")

            if (visible) {
                resetSensorTracking()
                sensorManager?.registerListener(
                    this,
                    accelerometer,
                    SensorManager.SENSOR_DELAY_GAME
                )
                lastInteractionMs = SystemClock.elapsedRealtime()
                lastWaveEmissionMs = 0L
                lastLoggedFrameMs = -1L
                redrawRequested = true

                if (isPreview) {
                    requestShutter()
                }

                if (surfaceReady && eglHelper.isReady) {
                    startDrawingLoop()
                }
            } else {
                sensorManager?.unregisterListener(this)
                stopDrawingLoop()
            }
        }

        override fun onDestroy() {
            super.onDestroy()
            Log.d(TAG, "Engine.onDestroy")

            prefs.unregisterOnSharedPreferenceChangeListener(prefsListener)
            sensorManager?.unregisterListener(this)

            applicationContext.unregisterReceiver(eventReceiver)

            stopDrawingLoop()
            surfaceReady = false
            clearSurfaceInputs()
            cancelPendingShutter("engine destroyed")

            runBlocking(glDispatcher) {
                renderer.release()
                eglHelper.release()
            }

            scope.cancel()
            glExecutor.shutdown()
        }

        override fun onTouchEvent(event: MotionEvent?) {
            super.onTouchEvent(event)

            event ?: return

            when (event.actionMasked) {
                MotionEvent.ACTION_DOWN,
                MotionEvent.ACTION_MOVE -> {
                    synchronized(pendingStateLock) {
                        pendingTouchX = event.x
                        pendingTouchY = event.y
                        hasPendingTouch = true
                    }
                    lastInteractionMs = SystemClock.elapsedRealtime()
                }
            }
        }

        override fun onSensorChanged(event: SensorEvent?) {
            if (event?.sensor?.type != Sensor.TYPE_ACCELEROMETER) return

            val x = event.values[0]
            val y = event.values[1]

            // 1. 傾き（パララックス用）のローパスフィルタ
            smoothedTiltX = ALPHA * x + (1f - ALPHA) * smoothedTiltX
            smoothedTiltY = ALPHA * y + (1f - ALPHA) * smoothedTiltY

            pendingTiltX = smoothedTiltX
            pendingTiltY = smoothedTiltY

            // 2. 動きの大きさ（波のうねり用）
            if (isFirstSensorEvent) {
                lastAccelX = x
                lastAccelY = y
                isFirstSensorEvent = false
                return
            }

            val deltaX = x - lastAccelX
            val deltaY = y - lastAccelY
            val movement = hypot(deltaX, deltaY)

            lastAccelX = x
            lastAccelY = y

            val nowMs = SystemClock.elapsedRealtime()

            if (movement > WAVE_TRIGGER_THRESHOLD &&
                nowMs - lastWaveEmissionMs >= SENSOR_WAVE_COOLDOWN_MS
            ) {
                synchronized(pendingStateLock) {
                    pendingWaveMomentum =
                        (pendingWaveMomentum + movement).coerceAtMost(MAX_PENDING_WAVE_MOMENTUM)
                }
                lastWaveEmissionMs = nowMs
                lastInteractionMs = nowMs
            }
        }

        override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {
            // 必要になったら使う
        }

        private fun startDrawingLoop() {
            if (drawJob?.isActive == true) return

            Log.d(TAG, "Draw loop started")
            redrawRequested = true

            drawJob = scope.launch {
                while (isActive) {
                    val frameStartMs = SystemClock.elapsedRealtime()

                    var drew = false
                    if (engineVisible && surfaceReady && eglHelper.isReady) {
                        val inputChanged = applyPendingRendererUpdates()
                        // 静止テーマで何も変わっていない間は、描き直さずに最後の絵を保持する
                        if (redrawRequested || inputChanged || renderer.needsContinuousFrames()) {
                            redrawRequested = false
                            drawFrame()
                            lastDrawnTiltX = lastAppliedTiltX
                            lastDrawnTiltY = lastAppliedTiltY
                            drew = true
                        }
                    }

                    val targetFrameMs =
                        if (drew) currentTargetFrameMs(frameStartMs) else STATIC_HOLD_POLL_MS
                    logFrameModeIfNeeded(
                        if (drew) targetFrameMs else STATIC_HOLD_MODE_KEY,
                        frameStartMs
                    )

                    val frameElapsedMs = SystemClock.elapsedRealtime() - frameStartMs
                    val sleepMs = (targetFrameMs - frameElapsedMs).coerceAtLeast(0L)
                    delay(sleepMs.milliseconds)
                }
            }
        }

        private fun stopDrawingLoop() {
            drawJob?.cancel()
            drawJob = null
            lastLoggedFrameMs = -1L
            Log.d(TAG, "Draw loop stopped")
        }

        private fun currentTargetFrameMs(nowMs: Long): Long {
            val quietMs = nowMs - lastInteractionMs

            return when {
                renderer.isPowerEffectActive || quietMs <= ACTIVE_MODE_KEEP_MS -> ACTIVE_FRAME_MS
                quietMs <= IDLE_MODE_KEEP_MS -> IDLE_FRAME_MS
                else -> DEEP_IDLE_FRAME_MS
            }
        }

        private fun logFrameModeIfNeeded(targetFrameMs: Long, nowMs: Long) {
            if (targetFrameMs == lastLoggedFrameMs) return

            lastLoggedFrameMs = targetFrameMs

            val mode = when (targetFrameMs) {
                STATIC_HOLD_MODE_KEY -> "STATIC_HOLD"
                ACTIVE_FRAME_MS -> "ACTIVE_60FPS"
                IDLE_FRAME_MS -> "IDLE_30FPS"
                DEEP_IDLE_FRAME_MS -> "DEEP_IDLE_15FPS"
                else -> "UNKNOWN"
            }

            val quietMs = nowMs - lastInteractionMs
            Log.d(
                TAG,
                "Frame mode changed: $mode (target=${targetFrameMs}ms, quietMs=${quietMs}ms)"
            )
        }

        /** 新しい入力があったか（静止テーマでも描き直すべきか）を返す。 */
        private fun applyPendingRendererUpdates(): Boolean {
            // センサースレッドが書き換えても食い違わないよう、一度ローカルに取ってから使う
            val tiltX = pendingTiltX
            val tiltY = pendingTiltY
            renderer.updateTilt(tiltX, tiltY)
            lastAppliedTiltX = tiltX
            lastAppliedTiltY = tiltY
            val tiltChanged =
                abs(tiltX - lastDrawnTiltX) > TILT_REDRAW_EPSILON ||
                        abs(tiltY - lastDrawnTiltY) > TILT_REDRAW_EPSILON

            var localHasTouch = false
            var localTouchX = 0f
            var localTouchY = 0f
            var localWaveMomentum = 0f
            val powerMs: Long
            val connected: Boolean

            synchronized(pendingStateLock) {
                powerMs = pendingPowerMs
                connected = pendingConnected
                pendingPowerMs = -1L

                if (hasPendingTouch) {
                    localHasTouch = true
                    localTouchX = pendingTouchX
                    localTouchY = pendingTouchY
                    hasPendingTouch = false
                }

                if (pendingWaveMomentum > 0f) {
                    localWaveMomentum = pendingWaveMomentum
                    pendingWaveMomentum = 0f
                }
            }

            if (localHasTouch) {
                renderer.updateTouch(localTouchX, localTouchY)
            }

            if (localWaveMomentum > 0f) {
                renderer.addWaveMomentum(localWaveMomentum)
            }

            val now = SystemClock.elapsedRealtime()
            if (powerMs >= 0L && now - powerMs <= POWER_REQUEST_TTL_MS &&
                renderer.startPowerEffect(connected)
            ) {
                lastInteractionMs = now
            }

            val shutter = synchronized(pendingStateLock) {
                pendingShutter.poll(now, renderer.isPowerEffectActive)
            }
            when (shutter) {
                PendingShutter.Result.READY -> {
                    if (renderer.startShutter()) {
                        // 起点は受信時刻ではなく、実際に描画を始められるフレーム。
                        lastInteractionMs = now
                        Log.d(TAG, "Shutter started")
                    } else {
                        Log.d(TAG, "Shutter skipped: unsupported theme")
                    }
                }
                PendingShutter.Result.EXPIRED -> Log.d(TAG, "Shutter expired before drawing")
                PendingShutter.Result.POWER -> Log.d(TAG, "Shutter skipped: power effect")
                PendingShutter.Result.NONE -> Unit
            }

            return tiltChanged || localHasTouch || localWaveMomentum > 0f
        }

        private fun requestShutter() {
            val preview = isPreview
            Log.d(TAG, "Shutter requested: preview=$preview visible=$engineVisible surface=$surfaceReady")
            synchronized(pendingStateLock) {
                pendingShutter.request(SystemClock.elapsedRealtime(), preview)
            }
        }

        private fun cancelPendingShutter(reason: String) {
            if (synchronized(pendingStateLock) { pendingShutter.cancel() }) {
                Log.d(TAG, "Shutter cancelled: $reason")
            }
        }

        private fun drawFrame() {
            try {
                renderer.onDrawFrame(null)
                eglHelper.swapBuffers()
            } catch (e: Exception) {
                Log.e(TAG, "Error in drawFrame", e)
            }
        }

        private fun resetSensorTracking() {
            smoothedTiltX = 0f
            smoothedTiltY = 0f
            lastAccelX = 0f
            lastAccelY = 0f
            isFirstSensorEvent = true
            lastWaveEmissionMs = 0L
        }

        private fun clearSurfaceInputs() {
            pendingTiltX = 0f
            pendingTiltY = 0f

            synchronized(pendingStateLock) {
                pendingTouchX = 0f
                pendingTouchY = 0f
                hasPendingTouch = false
                pendingWaveMomentum = 0f
                pendingPowerMs = -1L
            }
        }
    }
}

/** Engine ごとに最新の1件を保持し、描画可能なフレームで一度だけ取り出す。 */
internal class PendingShutter {
    enum class Result { NONE, READY, EXPIRED, POWER }

    private companion object {
        // ロック画面の退場中に演出の冒頭が隠れないよう、実際の解錠だけ少し待つ。
        const val UNLOCK_DELAY_MS = 200L
        const val UNLOCK_TTL_MS = 2_500L
        const val PREVIEW_TTL_MS = 1_000L
    }

    private var requestedAt = -1L
    private var preview = false

    fun request(now: Long, preview: Boolean) {
        requestedAt = now
        this.preview = preview
    }

    fun cancel(): Boolean {
        val hadRequest = requestedAt >= 0L
        requestedAt = -1L
        return hadRequest
    }

    fun poll(now: Long, powerActive: Boolean): Result {
        if (requestedAt < 0L) return Result.NONE
        val age = now - requestedAt
        val ttl = if (preview) PREVIEW_TTL_MS else UNLOCK_TTL_MS
        val result = when {
            age > ttl -> Result.EXPIRED
            powerActive -> Result.POWER
            !preview && age < UNLOCK_DELAY_MS -> return Result.NONE
            else -> Result.READY
        }
        cancel()
        return result
    }
}
