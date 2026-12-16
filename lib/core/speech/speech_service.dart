import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Konuşma tanıma soyutlaması. Ses kaydı saklanmaz; yalnızca tanınan metin döner.
abstract class SpeechService {
  /// Mikrofon izni ister ve motoru hazırlar. Kullanılamıyorsa false.
  Future<bool> init();

  /// Bir kez dinler; tanınan metin alternatiflerini döner (boş = hiçbir şey duyulmadı).
  Future<List<String>> listenOnce({required String lang});

  Future<void> cancel();
}

class SttSpeechService implements SpeechService {
  final SpeechToText _stt = SpeechToText();
  bool? _available;
  Completer<List<String>>? _pending;
  List<String> _last = const [];
  final Map<String, String?> _locales = {};

  @override
  Future<bool> init() async {
    if (_available != null) return _available!;
    try {
      _available = await _stt.initialize(
        onStatus: _onStatus,
        onError: (e) {
          debugPrint('STT hatası: ${e.errorMsg}');
          _finish();
        },
      );
    } catch (e) {
      debugPrint('STT kullanılamıyor: $e');
      _available = false;
    }
    return _available!;
  }

  void _onStatus(String status) {
    if (status == SpeechToText.doneStatus || status == SpeechToText.notListeningStatus) {
      // Son sonuç durum mesajından hemen sonra gelebilir; kısa bekle.
      Future<void>.delayed(const Duration(milliseconds: 400), _finish);
    }
  }

  void _finish() {
    final c = _pending;
    _pending = null;
    if (c != null && !c.isCompleted) c.complete(_last);
  }

  Future<String?> _localeFor(String lang) async {
    if (_locales.containsKey(lang)) return _locales[lang];
    String? found;
    try {
      final ids = (await _stt.locales()).map((l) => l.localeId).toList();
      bool matches(String id) => id.toLowerCase().replaceAll('-', '_').startsWith('${lang}_');
      found = ids.firstWhere(
        (id) => matches(id) && id.toUpperCase().endsWith(lang.toUpperCase()),
        orElse: () => ids.firstWhere(matches, orElse: () => ''),
      );
      if (found.isEmpty) found = null;
    } catch (_) {}
    return _locales[lang] = found;
  }

  @override
  Future<List<String>> listenOnce({required String lang}) async {
    if (!await init()) return const [];
    await cancel();
    _last = const [];
    final c = Completer<List<String>>();
    _pending = c;
    try {
      await _stt.listen(
        listenOptions: SpeechListenOptions(
          localeId: await _localeFor(lang),
          listenFor: const Duration(seconds: 7),
          pauseFor: const Duration(seconds: 3),
          partialResults: true,
          cancelOnError: true,
          listenMode: ListenMode.confirmation,
        ),
        onResult: (r) {
          _last = [
            r.recognizedWords,
            for (final a in r.alternates) a.recognizedWords,
          ].where((w) => w.trim().isNotEmpty).toList();
          if (r.finalResult) _finish();
        },
      );
    } catch (e) {
      debugPrint('STT dinleme hatası: $e');
      _finish();
    }
    return c.future.timeout(const Duration(seconds: 12), onTimeout: () => _last);
  }

  @override
  Future<void> cancel() async {
    try {
      if (_stt.isListening) await _stt.cancel();
    } catch (_) {}
    _finish();
  }
}
