import 'package:audioplayers/audioplayers.dart';

/// Wraps audioplayers so message SFX play from local assets.
/// Singleton — reused across the app so players aren't re-created on rebuild.
class AudioService {
  AudioService._internal();
  static final AudioService instance = AudioService._internal();

  final AudioPlayer _receivePlayer = AudioPlayer();
  final AudioPlayer _sendPlayer = AudioPlayer();

  bool muted = false;

  Future<void> _play(AudioPlayer player, String asset, double volume) async {
    if (muted) return;
    try {
      await player.stop();
      await player.setVolume(volume);
      await player.play(AssetSource(asset));
    } catch (_) {
      // Audio failures should never crash the game.
    }
  }

  Future<void> playReceive() => _play(_receivePlayer, 'audio/receive.mp3', 0.5);

  Future<void> playSend() => _play(_sendPlayer, 'audio/send.mp3', 0.25);

  void dispose() {
    _receivePlayer.dispose();
    _sendPlayer.dispose();
  }
}
