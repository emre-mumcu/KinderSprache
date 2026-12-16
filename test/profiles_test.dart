import 'package:flutter_test/flutter_test.dart';
import 'package:kindersprache/core/storage/profiles.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('Profiller: eski ilerleme ilk profile kalır, profiller birbirinden ayrı', () async {
    SharedPreferences.setMockInitialValues({'progress_v1': '{"lessons":{"greetings_1":3}}'});
    final m = await ProfileManager.load();
    expect(m.profiles.length, 1);
    expect(m.progress.starsFor('greetings_1'), 3); // eski sürüm verisi korunur

    final p2 = await m.add(avatar: '🐯', name: 'Kardeş');
    await m.select(p2.id);
    expect(m.progress.totalStars, 0);
    await m.progress.recordLesson('needs_1', 2);

    await m.select('p1');
    expect(m.progress.totalStars, 3);

    await m.remove(p2.id);
    expect(m.profiles.length, 1);
  });

  test('Profiller: her dil çiftinin ilerlemesi ayrı, dil değişince eski ilerleme kalır', () async {
    SharedPreferences.setMockInitialValues({'progress_v1': '{"lessons":{"greetings_1":3}}'});
    final m = await ProfileManager.load();
    final p = m.activeProfile;

    await m.update(p.id, avatar: p.avatar, name: p.name, pair: 'tr_en');
    expect(m.activeProfile.pair, 'tr_en');
    expect(m.progress.totalStars, 0); // İngilizce sıfırdan başlar
    await m.progress.recordLesson('greetings_1', 2);

    await m.update(p.id, avatar: p.avatar, name: p.name, pair: 'tr_de');
    expect(m.progress.starsFor('greetings_1'), 3); // Almanca ilerleme yerinde
  });
}
