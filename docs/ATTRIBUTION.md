# Üçüncü Taraf Varlıkları ve Lisanslar

| Varlık | Konum | Kaynak | Lisans |
|---|---|---|---|
| **OpenMoji** emoji çizimleri | `assets/images/openmoji/` | https://openmoji.org – HfG Schwäbisch Gmünd | [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/) |
| **Andika** yazı tipi | `assets/fonts/andika/` | SIL International (Google Fonts üzerinden) | [SIL Open Font License 1.1](../assets/fonts/andika/OFL.txt) |
| Ses efektleri | `assets/sfx/` | Bu projede `tool/gen_sfx.dart` ile üretildi | Projenin kendi lisansı |

> All emojis designed by OpenMoji – the open-source emoji and icon project. License: CC BY-SA 4.0

OpenMoji dosyaları değiştirilmeden kullanılır; yalnızca uygulamada geçen emojiler
`dart run tool/sync_openmoji.dart <openmoji-svg-color klasörü>` ile kopyalanır.
İndirme: https://github.com/hfg-gmuend/openmoji/releases (`openmoji-svg-color.zip`).
