import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../i18n/phrases.dart';
import 'sfx.dart';
import 'voice_store.dart';

export 'sfx.dart' show Sfx;

/// Ses çıkışı soyutlaması. İleride kayıtlı ses dosyaları için ikinci bir
/// implementasyon eklenebilir; ekranlar yalnızca bu arayüzü bilir.
abstract class AudioService {
  /// [lang]: "de", "tr" gibi dil kodu.
  Future<void> speak(String text, {required String lang});
  Future<void> stop();

  /// Kısa ses efekti (doğru, yanlış…).
  Future<void> effect(Sfx s, {bool wait = true});

  /// Öğrenilen dilin kodu ("de", "en"); etkin profilin dil çiftinden gelir.
  String targetLang = 'de';

  /// Metni öğrenilen dilde okur.
  Future<void> speakTarget(String text) => speak(text, lang: targetLang);

  /// Öğrenilen dildeki kalıp sözler (övgü, "bir daha"…).
  Phrases get phrases => Phrases.of(targetLang);
}

/// Cihazın metin okuma (TTS) motorunu kullanır; çevrimdışı çalışır.
class TtsAudioService extends AudioService {
  TtsAudioService({this.speechRate = 0.45, this.voices});

  /// Ebeveyn kayıtları: kayıtlı metin TTS yerine kayıttan çalınır.
  final VoiceStore? voices;

  /// 0.0–1.0; çocuklar için yavaş tutulur.
  double speechRate;

  final FlutterTts _tts = FlutterTts();
  final SfxPlayer _sfx = SfxPlayer();

  set effectsEnabled(bool v) => _sfx.enabled = v;
  String? _currentLang;
  bool _ready = false;
  bool _unsupported = false;

  static const _locales = {'de': 'de-DE', 'tr': 'tr-TR', 'en': 'en-GB'};

  Future<void> _init() async {
    if (_ready || _unsupported) return;
    try {
      await _tts.awaitSpeakCompletion(true);
      await _tts.setSpeechRate(speechRate);
      await _tts.setPitch(1.05);
      _ready = true;
    } catch (e) {
      // Ör. Linux: eklenti desteği yok → sessiz mod.
      _unsupported = true;
      debugPrint('TTS kullanılamıyor: $e');
    }
  }

  Future<void> setRate(double rate) async {
    speechRate = rate;
    if (!_ready) return;
    try {
      await _tts.setSpeechRate(rate);
    } catch (_) {}
  }

  @override
  Future<void> speak(String text, {required String lang}) async {
    if (voices != null) {
      await stop();
      if (await voices!.play(lang, text)) return;
    }
    await _init();
    if (_unsupported) return;
    try {
      if (_currentLang != lang) {
        await _tts.setLanguage(_locales[lang] ?? lang);
        _currentLang = lang;
      }
      await _tts.stop();
      await _tts.speak(text);
    } catch (e) {
      debugPrint('TTS hatası: $e');
    }
  }

  @override
  Future<void> effect(Sfx s, {bool wait = true}) => _sfx.play(s, wait: wait);

  @override
  Future<void> stop() async {
    await voices?.stopPlayback();
    if (!_ready) return;
    try {
      await _tts.stop();
    } catch (_) {}
  }
}
