import 'package:flutter/widgets.dart';

import '../content/content_repository.dart';
import 'audio/audio_service.dart';

/// Servisleri widget ağacına dağıtır (DI paketi kullanmadan).
class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.content,
    required this.audio,
    required super.child,
  });

  final ContentRepository content;
  final AudioService audio;

  static AppScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope bulunamadı');
    return scope!;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) =>
      content != oldWidget.content || audio != oldWidget.audio;
}
