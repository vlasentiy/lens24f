package com.vlasentiy.lens24f

import java.io.File
import kotlin.test.Test
import kotlin.test.assertFalse
import kotlin.test.assertTrue

class CardImageSweepTest {
    @Test
    fun sweepDeletesStaleCardImageFiles() {
        val cacheDir = createTempDir(prefix = "lens24f_cache_")
        val lens24Dir = File(cacheDir, "lens24")
        assertTrue(lens24Dir.mkdirs())

        val stale = File(lens24Dir, "card_image_1234567890.jpg")
        stale.writeBytes(byteArrayOf(1, 2, 3))
        File(lens24Dir, "other_file.txt").writeText("keep")

        Lens24fPlugin.sweepStaleCardImages(cacheDir)

        assertFalse(stale.exists())
        assertTrue(File(lens24Dir, "other_file.txt").exists())
    }

    @Test
    fun sweepNoOpWhenLens24DirMissing() {
        val cacheDir = createTempDir(prefix = "lens24f_cache_empty_")
        Lens24fPlugin.sweepStaleCardImages(cacheDir)
        assertTrue(cacheDir.exists())
    }
}
