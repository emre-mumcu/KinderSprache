# 03 · UX ve Teknik Tasarım

## 1. UX İlkeleri (çocuk arayüzü)
- **Metinsiz gezinme:** Tüm butonlar ikon/resim; uzun basınca veya ilk görünüşte Türkçe sesli açıklama.
- **Büyük hedefler:** min. 64×64 dp, butonlar arası ≥ 16 dp; tablet yatayda kartlar 180+ dp.
- **Az seçenek:** Ekranda en fazla 4 seçim; tek görev, tek odak.
- **Yumuşak palet:** Pastel arka plan, canlı vurgu renkleri; artikel renkleri (mavi/kırmızı/yeşil) yalnızca artikel için ayrılır.
- **Geri bildirim:** Doğru → konfeti + kısa melodi + "Super!"; yanlış → kart hafifçe sallanır + "Nochmal!" (asla kırmızı X).
- **Font:** Yuvarlak, okunaklı, büyük (ör. *Nunito* / *Andika* — okuma öğrenen çocuklar için uygun). İlk sürümde sistem fontu, sonra font asset'i eklenir.
- **Ebeveyn kapısı:** Ayarlar ikonu, basit bir işlem sorusu ("7 + 5 = ?") veya 3 sn basılı tutma ile açılır.

### Ekran Akışı
```
Açılış (maskot selamlar)
  └─ Ana Ekran: Seviye haritası (yol üzerinde tema adaları)
       ├─ Tema → Ders listesi (yıldızlarla)
       │     └─ Ders oynatıcı (aktivite sırası) → Ödül ekranı
       ├─ Günün tekrarı (maskot butonu)
       ├─ Çıkartma albümü
       └─ ⚙ Ebeveyn alanı (kilitli): ilerleme, seviye kilidi, ses hızı, süre, dil
```

### Ana ekran taslağı (tablet yatay)
```
┌──────────────────────────────────────────────────────────────┐
│  ⭐ 42                 Seviye 1                       ⚙(kilit) │
│                                                              │
│   (👋)───(🆘)───(🧑‍🏫)───(✏️)───(🛝)───(🎨)  ...               │
│   Merhaba Yardım Öğretmen Sınıf  Oyun  Renk                   │
│                                                              │
│  🦊 "Bugün tekrar zamanı!" [▶ Tekrar]           [📒 Albüm]    │
└──────────────────────────────────────────────────────────────┘
```

### Dinle-Seç taslağı
```
┌──────────────────────────────────────────────┐
│  ✕                ●●●○○○                  🔊  │   (ilerleme noktaları)
│                                              │
│          🦊 "Wo ist die Schere?" 🔊           │
│                                              │
│     ┌──────┐  ┌──────┐  ┌──────┐            │
│     │  ✂️  │  │  ✏️  │  │  📕  │            │
│     └──────┘  └──────┘  └──────┘            │
└──────────────────────────────────────────────┘
```

## 2. Teknoloji Seçimleri

| Konu | Seçim | Gerekçe |
|---|---|---|
| Framework | Flutter (stable), Dart 3 | Tek kod tabanı, tüm platformlar |
| Durum yönetimi | `ChangeNotifier` + `ListenableBuilder` (SDK içi) | Ek bağımlılık yok, basit uygulama için yeterli |
| Navigasyon | `Navigator` (SDK içi) | Az sayıda ekran |
| İçerik | `assets/content/<dil-çifti>/level_X.json` | Kod değişmeden içerik eklenir, yeni dil çifti = yeni klasör |
| Görseller | Faz 1–7: Emoji; Faz 8: açık lisanslı SVG/PNG | Telifsiz hızlı başlangıç |
| Ses (TTS) | `flutter_tts` 🔸 | Android/iOS/Windows/macOS/Web; cihaz motoru, çevrimdışı |
| Kayıtlı ses (ileride) | `audioplayers` 🔸 | Daha doğal ses, Linux desteği |
| Konuşma tanıma | `speech_to_text` 🔸 | Android/iOS/macOS/Web/Windows |
| Kalıcı veri | `shared_preferences` 🔸 | İlerleme JSON olarak saklanır; küçük veri |
| Görsel (SVG) | `flutter_svg` 🔸 (Faz 8) | Açık lisanslı ikon seti |

🔸 = harici paket → **eklenmeden önce kullanıcı onayı alınır** (bkz. yol haritası).

## 3. Mimari
Katmanlı, "feature-first" klasör yapısı:

```
lib/
  main.dart
  app.dart                     # MaterialApp, tema
  core/
    theme/                     # renkler, tipografi, boyutlar
    audio/                     # AudioService (arayüz) + TtsAudioService
    speech/                    # SpeechService (arayüz) + implementasyon
    storage/                   # ProgressRepository
    widgets/                   # BigButton, PictureCard, Mascot, StarBar…
  content/
    models.dart                # Level, Topic, Lesson, Item, Activity
    content_repository.dart    # JSON yükleme
  features/
    home/                      # seviye haritası
    topic/                     # ders listesi
    lesson/                    # ders oynatıcı + aktiviteler
      activities/
        flashcard_activity.dart
        listen_choose_activity.dart
        memory_activity.dart
        speak_activity.dart
        scene_activity.dart
    rewards/                   # ödül ekranı, albüm
    parent/                    # ebeveyn alanı
assets/
  content/tr_de/level_1.json
  images/ (Faz 8)
  audio/  (ileride)
```

Servisler soyut arayüzle tanımlanır (`AudioService`), böylece TTS ↔ kayıtlı ses değişimi ekranları etkilemez. Basit bir `AppScope` (InheritedWidget) servisleri ağaca dağıtır; DI paketi kullanılmaz.

## 4. Veri Modeli (içerik JSON)
```json
{
  "level": 1,
  "source": "tr",
  "target": "de",
  "topics": [
    {
      "id": "greetings",
      "icon": "👋",
      "title": { "tr": "Merhaba!", "de": "Hallo!" },
      "lessons": [
        {
          "id": "greetings_1",
          "items": [
            { "id": "hallo", "emoji": "👋", "de": "Hallo!", "tr": "Merhaba!" },
            { "id": "stift", "emoji": "✏️", "de": "der Stift", "article": "der", "tr": "kalem" }
          ],
          "activities": ["flashcard", "listen_choose", "memory", "speak"],
          "scene": null
        }
      ]
    }
  ]
}
```
- `items[].de` → TTS'e gönderilen metin; `article` varsa renk kodu.
- `prompt` (isteğe bağlı) → Dinle-Seç sorusu ("Wo ist der Stift?"); yoksa şablondan üretilir.
- `scene` → `{ "speaker": "teacher", "line": "Wie heißt du?", "answers": [...], "correct": 0 }`.
- Yeni dil çifti: `assets/content/tr_en/…`; model `source/target` alanlarından dil kodlarını alır.

## 5. İlerleme Modeli (cihazda)
```json
{
  "stars": 42,
  "lessons": { "greetings_1": 3 },
  "leitner": { "stift": { "box": 2, "due": "2026-12-18" } },
  "stickers": ["greetings"],
  "settings": { "speechRate": 0.45, "turkishHints": true, "unlockedLevel": 1 }
}
```

## 6. Konuşma Değerlendirme (esnek)
1. Tanınan metin ve hedef metin küçük harfe çevrilir, noktalama ve artikel atılır.
2. Levenshtein benzerliği hesaplanır; ≥ 0.6 → doğru, 0.4–0.6 → "Fast! Nochmal" (yine yıldız), < 0.4 → doğru telaffuz dinletilir.
3. 3 denemeden sonra her durumda övgüyle geçilir. Mikrofon izni yoksa aktivite atlanır.

## 7. Platform Notları
- **Android:** `minSdk 21+`, mikrofon izni (`RECORD_AUDIO`), TTS için Google Almanca ses paketi. Samsung'da varsayılan TTS motoru Samsung olabilir → ebeveyn ekranında "Google TTS önerilir" bilgisi.
- **Windows/macOS:** TTS sistem sesleri; Almanca ses paketinin işletim sisteminde kurulu olması gerekir.
- **Linux:** TTS/STT eklenti desteği sınırlı → kayıtlı ses fazına kadar sessiz/uyarılı mod.
- **Web:** Tarayıcı Web Speech API.

## 8. Test Stratejisi (bilinçli olarak minimal)
- Her fazda yalnızca `flutter analyze` (statik analiz).
- Birkaç birim testi: içerik JSON doğrulama (tüm id'ler benzersiz, zorunlu alanlar dolu), konuşma benzerlik fonksiyonu, Leitner mantığı.
- Widget/golden/entegrasyon testi yok; gerçek cihazda (tablet) manuel kontrol.
