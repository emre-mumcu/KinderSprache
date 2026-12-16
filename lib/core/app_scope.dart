import 'package:flutter/widgets.dart';

import '../content/content_repository.dart';
import 'audio/audio_service.dart';
import 'audio/voice_store.dart';
import 'speech/speech_service.dart';
import 'storage/custom_words.dart';
import 'storage/profiles.dart';
import 'storage/progress_store.dart';

/// Servisleri widget ağacına dağıtır (DI paketi kullanmadan).
class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.content,
    required this.audio,
    required this.progress,
    required this.speech,
    required this.profiles,
    required this.voices,
    required this.words,
    required super.child,
  });

  final ContentRepository content;
  final AudioService audio;
  final ProgressStore progress;
  final SpeechService speech;
  final ProfileManager profiles;

  /// Ebeveynin kendi sesiyle kayıtları.
  final VoiceStore voices;

  /// Ebeveynin eklediği kişisel kelimeler.
  final CustomWordStore words;

  static AppScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope bulunamadı');
    return scope!;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) =>
      content != oldWidget.content ||
      audio != oldWidget.audio ||
      progress != oldWidget.progress ||
      speech != oldWidget.speech ||
      profiles != oldWidget.profiles ||
      voices != oldWidget.voices ||
      words != oldWidget.words;
}
