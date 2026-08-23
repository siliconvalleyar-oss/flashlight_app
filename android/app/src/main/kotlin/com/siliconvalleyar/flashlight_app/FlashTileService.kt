package com.siliconvalleyar.flashlight_app

import android.content.Context
import android.content.SharedPreferences
import android.hardware.camera2.CameraCharacteristics
import android.hardware.camera2.CameraManager
import android.service.quicksettings.Tile
import android.service.quicksettings.TileService

/**
 * Quick Settings tile for the flashlight.
 *
 * Synchronization strategy (kept in sync with the Flutter side):
 *
 *  - The Dart app persists the torch state under the key `flutter.flash_on`
 *    inside `FlutterSharedPreferences` (that is how `shared_preferences`
 *    stores its data natively).
 *  - While this service is listening, a [CameraManager.TorchCallback] keeps
 *    that preference and the tile updated, even if the torch is toggled from
 *    outside this app.
 *  - The Flutter UI re-reads the preference on startup/resume
 *    (`FlashController.syncFromStore`), so both surfaces converge to the same
 *    state.
 *
 * PWM note: Android 15+ exposes `CameraManager.setTorchModeStrengthLevel()`
 * when the flash unit reports `FLASH_INFO_STRENGTH_MAXIMUM_LEVEL > 1`. That
 * would be the place to add variable intensity support in the future; for now
 * the tile only does binary ON/OFF.
 */
class FlashTileService : TileService() {

    private val prefs: SharedPreferences by lazy {
        // Must match the file used by the `shared_preferences` plugin.
        getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
    }

    private val cameraManager: CameraManager by lazy {
        getSystemService(Context.CAMERA_SERVICE) as CameraManager
    }

    /** Hardware truth: fires immediately with the current torch state. */
    private val torchCallback = object : CameraManager.TorchCallback() {
        override fun onTorchModeChanged(id: String, enabled: Boolean) {
            persist(enabled)
            refreshTile(enabled)
        }
    }

    override fun onStartListening() {
        super.onStartListening()
        // Registering delivers an immediate callback for any torch that is
        // currently ON, which self-corrects the tile after process restarts.
        cameraManager.registerTorchCallback(torchCallback, null)
        refreshTile(readPersisted())
    }

    override fun onStopListening() {
        cameraManager.unregisterTorchCallback(torchCallback)
        super.onStopListening()
    }

    override fun onClick() {
        super.onClick()
        val newState = !isTorchOn()
        try {
            val flashId = findFlashCameraId() ?: return
            // setTorchMode does NOT require the CAMERA runtime permission,
            // so the tile can work without prompting the user.
            cameraManager.setTorchMode(flashId, newState)
            persist(newState)
            refreshTile(newState)
        } catch (_: Exception) {
            // Camera busy / unavailable: leave state untouched, the torch
            // callback will repaint the tile with the real hardware state.
        }
    }

    private fun findFlashCameraId(): String? =
        cameraManager.cameraIdList.firstOrNull { id ->
            cameraManager.getCameraCharacteristics(id).get(
                CameraCharacteristics.FLASH_INFO_AVAILABLE
            ) == true
        }

    private fun isTorchOn(): Boolean =
        qsTile?.state == Tile.STATE_ACTIVE || readPersisted()

    private fun readPersisted(): Boolean = prefs.getBoolean(PREF_KEY, false)

    private fun persist(value: Boolean) {
        prefs.edit().putBoolean(PREF_KEY, value).apply()
    }

    private fun refreshTile(active: Boolean) {
        qsTile?.let { tile ->
            tile.state = if (active) Tile.STATE_ACTIVE else Tile.STATE_INACTIVE
            tile.updateTile()
        }
    }

    private companion object {
        // `shared_preferences` prefixes every key with "flutter.".
        const val PREF_KEY = "flutter.flash_on"
    }
}
