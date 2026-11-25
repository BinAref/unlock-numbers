import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import '../game/model.dart';

class GameAudio {
  final Json assets;
  final AudioPlayer _music = AudioPlayer();
  final _voices = List.generate(4, (_) => AudioPlayer());
  int _voice = 0;
  bool _musicPlaying = false;
  Future<void> _queue = Future.value();
  GameAudio(this.assets);
  Future<void> music(bool on) {
    _queue = _queue
        .then((_) async {
          if (on == _musicPlaying) return;
          if (on) {
            await _music.setReleaseMode(ReleaseMode.loop);
            await _music.play(AssetSource(assets['music']), volume: .28);
          } else {
            await _music.pause();
          }
          _musicPlaying = on;
        })
        .catchError((Object _) {
          _musicPlaying = false;
        });
    return _queue;
  }

  void effect(String key, {required bool sound, bool haptics = false}) {
    if (haptics) unawaited(HapticFeedback.selectionClick());
    if (!sound) return;
    final voice = _voices[_voice++ % _voices.length];
    unawaited(
      voice
          .play(AssetSource(assets[key]), volume: .54)
          .catchError((Object _) {}),
    );
  }

  Future<void> dispose() async {
    await music(false);
    await Future.wait([_music, ..._voices].map((p) => p.dispose()));
  }
}
