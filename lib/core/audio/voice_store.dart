import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

/// Ebeveynin kendi sesiyle kaydettiği metinler. Kayıtlar yalnızca cihazda,
/// uygulamanın kendi klasöründe tutulur; hiçbir yere gönderilmez.
/// Bir metin kayıtlıysa [AudioService] onu TTS yerine bu kayıttan çalar.
class VoiceStore extends ChangeNotifier {
  VoiceStore._(this._dir, this._names);

  /// Kayıt desteklenmiyorsa (ör. web) boş, salt-okunur bir depo.
  VoiceStore.disabled() : _dir = null, _names = {};

  final Directory? _dir;
  final Set<String> _names;
  final AudioRecorder _recorder = AudioRecorder();
  AudioPlayer? _player;

  bool get supported => _dir != null;

  static Future<VoiceStore> load() async {
    if (kIsWeb) return VoiceStore.disabled();
    try {
      final base = await getApplicationSupportDirectory();
      final dir = Directory('${base.path}/voices');
      await dir.create(recursive: true);
      final names = {
        for (final f in dir.listSync().whereType<File>())
          if (f.path.endsWith('.m4a')) f.uri.pathSegments.last,
      };
      return VoiceStore._(dir, names);
    } catch (e) {
      debugPrint('Ses kayıtları açılamadı: $e');
      return VoiceStore.disabled();
    }
  }

  /// Dil + metinden kararlı dosya adı (FNV-1a 32 bit + uzunluk; birkaç yüz kayıt için yeterli).
  static String fileName(String lang, String text) {
    final bytes = utf8.encode('$lang|${text.trim()}');
    var h = 0x811c9dc5;
    for (final b in bytes) {
      h = ((h ^ b) * 0x01000193) & 0xFFFFFFFF;
    }
    return '${h.toRadixString(16).padLeft(8, '0')}_${bytes.length}.m4a';
  }

  String? _path(String lang, String text) => _dir == null ? null : '${_dir.path}/${fileName(lang, text)}';

  bool has(String lang, String text) => _names.contains(fileName(lang, text));

  int get count => _names.length;

  /// Kayıtlı sesi çalar ve bitmesini bekler. Kayıt yoksa false.
  Future<bool> play(String lang, String text) async {
    final path = _path(lang, text);
    if (path == null || !has(lang, text)) return false;
    try {
      await stopPlayback();
      final p = _player ??= AudioPlayer()..onPlayerComplete.listen((_) => _finish());
      final done = _pending = Completer<void>();
      await p.play(DeviceFileSource(path));
      // Takılırsa çocuk beklemesin: en fazla 10 sn.
      await done.future.timeout(const Duration(seconds: 10), onTimeout: () {});
      return true;
    } catch (e) {
      debugPrint('Kayıt çalınamadı: $e');
      _finish();
      return false;
    }
  }

  Completer<void>? _pending;

  /// Bekleyen çalma isteğini bitirir (TTS'teki gibi: durdurulan konuşma hemen döner).
  void _finish() {
    final c = _pending;
    _pending = null;
    if (c != null && !c.isCompleted) c.complete();
  }

  Future<void> stopPlayback() async {
    _finish();
    try {
      await _player?.stop();
    } catch (_) {}
  }

  /// Mikrofon izni ister ve kayda başlar.
  Future<bool> startRecording(String lang, String text) async {
    final path = _path(lang, text);
    if (path == null) return false;
    try {
      if (!await _recorder.hasPermission()) return false;
      await stopPlayback();
      await _recorder.start(const RecordConfig(encoder: AudioEncoder.aacLc, numChannels: 1), path: path);
      return true;
    } catch (e) {
      debugPrint('Kayıt başlatılamadı: $e');
      return false;
    }
  }

  /// Kaydı bitirir ve saklar. Çok kısa kayıtlar (yanlışlıkla dokunma) atılır.
  Future<void> stopRecording(String lang, String text, {required Duration length}) async {
    try {
      await _recorder.stop();
    } catch (e) {
      debugPrint('Kayıt durdurulamadı: $e');
    }
    final path = _path(lang, text);
    if (path == null) return;
    final f = File(path);
    if (length < const Duration(milliseconds: 400) || !f.existsSync()) {
      if (f.existsSync()) f.deleteSync();
      return;
    }
    _names.add(fileName(lang, text));
    notifyListeners();
  }

  Future<void> delete(String lang, String text) async {
    final path = _path(lang, text);
    if (path == null) return;
    final f = File(path);
    if (f.existsSync()) await f.delete();
    _names.remove(fileName(lang, text));
    notifyListeners();
  }

  @override
  void dispose() {
    _recorder.dispose();
    _player?.dispose();
    super.dispose();
  }
}
