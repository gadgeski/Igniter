package com.gadgeski.igniter

import com.gadgeski.igniter.PendingShutter.Result
import org.junit.Assert.assertEquals
import org.junit.Test

class PendingShutterTest {
    private val shutter = PendingShutter()

    @Test
    fun unlockWaitsForTransitionAndPlaysOnlyOnce() {
        assertEquals(Result.NONE, shutter.poll(0, false))
        shutter.request(100, preview = false)
        assertEquals(Result.NONE, shutter.poll(299, false))
        assertEquals(Result.READY, shutter.poll(300, false))
        assertEquals(Result.NONE, shutter.poll(316, false))
    }

    @Test
    fun delayedFirstFrameCanStillStartButStaleUnlockIsDiscarded() {
        shutter.request(0, preview = false)
        assertEquals(Result.READY, shutter.poll(2_500, false))
        shutter.request(3_000, preview = false)
        assertEquals(Result.EXPIRED, shutter.poll(5_501, false))
        assertEquals(Result.NONE, shutter.poll(5_517, false))
    }

    @Test
    fun previewStillStartsImmediatelyAndExpiresAfterOneSecond() {
        shutter.request(0, preview = true)
        assertEquals(Result.READY, shutter.poll(0, false))
        shutter.request(100, preview = true)
        assertEquals(Result.EXPIRED, shutter.poll(1_101, false))
    }

    @Test
    fun powerEffectConsumesUnlockEvenDuringTransition() {
        shutter.request(0, preview = false)
        assertEquals(Result.POWER, shutter.poll(50, true))
        assertEquals(Result.NONE, shutter.poll(1_000, false))
    }

    @Test
    fun screenOffCancelsPendingUnlock() {
        shutter.request(0, preview = false)
        shutter.cancel()
        assertEquals(Result.NONE, shutter.poll(300, false))
    }

    @Test
    fun latestRequestReplacesEarlierUnlock() {
        shutter.request(0, preview = false)
        shutter.request(150, preview = false)
        assertEquals(Result.NONE, shutter.poll(200, false))
        assertEquals(Result.READY, shutter.poll(350, false))
    }
}
