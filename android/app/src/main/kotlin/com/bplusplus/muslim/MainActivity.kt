package com.bplusplus.muslim

import io.flutter.embedding.android.FlutterActivity
import android.view.KeyEvent
import android.media.AudioManager
import com.bplusplus.prayer_audio.AdhanPlaybackService

class MainActivity: FlutterActivity() {
    private var handledKey: Int? = null

    override fun dispatchKeyEvent(event: KeyEvent): Boolean {
        if (event.action == KeyEvent.ACTION_UP && handledKey == event.keyCode) {
            handledKey = null
            return true
        }
        if (event.action == KeyEvent.ACTION_DOWN) {
            val handled = when (event.keyCode) {
                KeyEvent.KEYCODE_VOLUME_DOWN -> AdhanPlaybackService.handleVolumeKey(AudioManager.ADJUST_LOWER)
                KeyEvent.KEYCODE_VOLUME_UP -> AdhanPlaybackService.handleVolumeKey(AudioManager.ADJUST_RAISE)
                KeyEvent.KEYCODE_VOLUME_MUTE -> AdhanPlaybackService.stopIfPlaying()
                else -> false
            }
            if (handled || event.keyCode == handledKey) {
                handledKey = event.keyCode
                return true
            }
        }
        return super.dispatchKeyEvent(event)
    }
}
