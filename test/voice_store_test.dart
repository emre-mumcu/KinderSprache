import 'package:flutter_test/flutter_test.dart';
import 'package:kindersprache/core/audio/voice_store.dart';

void main() {
  test('Ses kaydı dosya adı: kararlı, dile ve metne göre ayrı', () {
    final a = VoiceStore.fileName('de', 'M wie Maus');
    expect(VoiceStore.fileName('de', ' M wie Maus '), a); // boşluklar önemsiz
    expect(VoiceStore.fileName('tr', 'M wie Maus'), isNot(a));
    expect(VoiceStore.fileName('de', 'M wie Mond'), isNot(a));
    expect(a, matches(RegExp(r'^[0-9a-f]{8}_\d+\.m4a$')));
  });
}
