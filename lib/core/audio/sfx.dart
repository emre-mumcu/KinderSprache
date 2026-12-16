import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// Kısa ses efektleri (tool/gen_sfx.dart ile üretilir). [ms]: yaklaşık süre.
enum Sfx {
  correct(300),
  wrong(260),
  success(700),
  flip(60);

  const Sfx(this.ms);
  final int ms;
}

class SfxPlayer {
  final Map<Sfx, AudioPlayer> _players = {};
  bool enabled = true;
  bool _configured = false;

  Future<void> _configure() async {
    if (_configured) return;
    _configured = true;
    try {
      // Konuşma (TTS) ile çakışmasın: ses odağı istemeden karıştır.
      await AudioPlayer.global.setAudioContext(
        AudioContextConfig(focus: AudioContextConfigFocus.mixWithOthers).build(),
      );
    } catch (e) {
      debugPrint('Ses bağlamı ayarlanamadı: $e');
    }
  }

  /// Efekti çalar; [wait] ise efekt bitene kadar bekler (ardından gelen konuşma üst üste binmesin).
  Future<void> play(Sfx s, {bool wait = true}) async {
    if (!enabled) return;
    await _configure();
    try {
      final p = _players.putIfAbsent(s, AudioPlayer.new);
      await p.stop();
      await p.play(AssetSource('sfx/${s.name}.wav'), volume: 0.6, mode: PlayerMode.lowLatency);
    } catch (e) {
      debugPrint('Efekt çalınamadı: $e');
      return;
    }
    if (wait) await Future<void>.delayed(Duration(milliseconds: s.ms));
  }
}
