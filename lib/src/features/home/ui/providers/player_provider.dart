import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:audioplayers/audioplayers.dart';

final playerProvider = NotifierProvider<PlayerNotifier, bool>(
  PlayerNotifier.new,
);

class PlayerNotifier extends Notifier<bool> {
  late final AudioPlayer _player;

  @override
  bool build() {
    _player = AudioPlayer();
    return false; // not playing
  }

  Future<void> play(String filePath) async {
    if (state) {
      await _player.stop();
      state = false;
    } else {
      await _player.play(DeviceFileSource(filePath));
      state = true;
    }
  }
}
