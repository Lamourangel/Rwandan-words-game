import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

class AudioPlayerService {
  final AudioPlayer _player = AudioPlayer();

  Future<void> playClap() async {
    try {
      await _player.play(AssetSource('audio/clap.mp4'));
    } catch (e) {
      // Silently fail on web if audio is not available
      debugPrint('Audio playback error: $e');
    }
  }

  Future<void> playAttachedAudio() async {
    try {
      await _player.play(AssetSource('audio/attached_audio.mp4'));
    } catch (e) {
      // Silently fail on web if audio is not available
      debugPrint('Audio playback error: $e');
    }
  }

  Future<void> stop() async {
    try {
      await _player.stop();
    } catch (e) {
      debugPrint('Audio stop error: $e');
    }
  }

  Future<void> dispose() async {
    try {
      await _player.dispose();
    } catch (e) {
      debugPrint('Audio dispose error: $e');
    }
  }
}
