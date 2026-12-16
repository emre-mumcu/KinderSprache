# 04 · Aşamalı Geliştirme Planı

Her faz küçük, bağımsız ve tek bir commit (veya birkaç küçük commit) ile kapanır. Fazlar arasında durulup kullanıcı onayı alınabilir; özellikle **harici paket gerektiren fazlardan önce onay istenir**.

| Faz | Kapsam | Harici paket | Çıktı |
|---|---|---|---|
| **0** ✅ | Analiz, pedagoji, tasarım, yol haritası dokümanları; `.gitignore`; README | – | `docs/` |
| **1** ✅ | Flutter proje iskeleti (tüm platformlar), tema, klasör yapısı, ana ekran (seviye haritası, sahte veri), ortak widget'lar (BigButton, PictureCard, Mascot) | – | Açılan, gezilebilen uygulama |
| **2** ✅ | İçerik modeli + JSON yükleyici; Seviye 1'in ilk 3 teması (Merhaba, Acil ihtiyaçlar, Öğretmen diyor ki); Kartlar aktivitesi; sesli okuma | `flutter_tts` | Kartlarla sesli kelime öğrenme |
| **3** ✅ | Ders oynatıcı, Dinle-Seç ve Doğru mu? aktiviteleri, ödül ekranı, yıldızlar, ilerleme kaydı | `shared_preferences` | Oynanabilir ilk dersler |
| **4** ✅ | Söyle aktivitesi (konuşma tanıma, esnek değerlendirme), mikrofon izinleri | `speech_to_text` | Sesli cevap verme |
| **5** ✅ | Hafıza ve Sahne (diyalog) aktiviteleri; Seviye 1 içeriğinin tamamlanması (15 tema) | – | Seviye 1 tamam |
| **6** ✅ | Ebeveyn alanı, ayarlar (Söyle aktivitesini aç/kapat dahil), Leitner tekrar ("Günün tekrarı"), çıkartma albümü | – | Tekrar ve ebeveyn kontrolü |
| **7** ✅ | Seviye 2 içeriği (12 tema: Günüm, Günler ve saat, Dersler, Okulumuz, Alışveriş, Şehirde, Doktorda, Hobiler, Kutlamalar, Arkadaşlık, Mevsimler, Soru sormak); Artikel, Cümle kur, Farklı olan aktiviteleri | – | Seviye 2 tamam |
| **8** ✅ | Açık lisanslı görsel seti, font, ses efektleri, (isteğe bağlı) kayıtlı ses; Android release APK ve tablete kurulum | `flutter_svg`, `audioplayers` | Kurulabilir sürüm |
| **9** ✅ | Seviye 2 "Fiiller" teması; çoklu çocuk profili (Kim oynuyor? ekranı, ebeveyn alanında profil yönetimi) | – | Kardeşler aynı cihazda |
| **10** ✅ | Seviye 3 (Perfekt, sıfatlar, dativ kalıpları, Mülltrennung, görüş bildirme) + Hikâye aktivitesi | – | Seviye 3 |
| **11** ✅ | Seviye 4 (görev fiilleri, weil/dass/wenn/obwohl/ob, Präteritum masalları, medya güvenliği) ve Seviye 5 (sunum, du/Sie ve resmî e-posta, tartışma, staj) + Boşluk doldurma aktivitesi | – | Seviye 4–5 |
| **12** ✅ | Dil çifti altyapısı (profil başına dil, dil başına ayrı ilerleme, hedef dilde övgüler) + tr_en Seviye 1 (15 tema, 30 ders) | – | İngilizce Seviye 1 |
| **13** ✅ | İngilizce kapatıldı (altyapı duruyor). Harfler bölümü (okula hazırlık): 20 harf, harf kartı, Anlaut (ne ile başlıyor?), hece sayma (mavi/kırmızı heceler), parmakla harf çizme | – | Harfler |
| **14** ✅ | Ebeveynin kendi sesiyle kayıt (record): kayıtlı metinlerde TTS yerine kayıt çalar | record, path_provider | Kendi sesimiz |
| **15** ✅ | Kişisel kelimeler: kelime + fotoğraf/emoji + ses, "Benim kelimelerim" teması | image_picker | Kişisel içerik |

## Token/limit dostu çalışma kuralları
- Her fazda yalnızca o fazın dosyaları yazılır; mevcut dosyalar gerektiğinde kısmi okunur.
- İçerik JSON'ları tema tema eklenir (bir seferde tüm seviye değil).
- Testler minimal (bkz. teknik tasarım §8); her faz sonunda `flutter analyze`.
- Faz sonunda commit; kişisel bilgi içeren dosyalar (ör. `Prompt.md`, `*.local.*`) commit edilmez.

## Kurulum notu (Samsung tablet)
1. Tablette *Ayarlar → Genel yönetim → Dil ve giriş → Metin okuma (TTS)*: Google Metin Okuma motorunu seç, Almanca ve Türkçe ses verilerini indir.
2. APK üretimi: `flutter build apk --release` → `build/app/outputs/flutter-apk/app-release.apk`.
   Sadece tablet için daha küçük dosya: `flutter build apk --release --split-per-abi` (arm64-v8a dosyasını kullanın).
3. Yükleme: tablet USB ile bağlıyken `flutter install`, ya da APK dosyasını tablete kopyalayıp açın
   (ilk seferde "Bilinmeyen kaynaklardan yükleme" izni istenir).
4. Not: Sürüm şimdilik geliştirici (debug) anahtarıyla imzalı; kişisel kullanım için yeterli, Play Store için ayrı imza gerekir.
5. Windows notu: `android/gradle.properties` içinde `kotlin.incremental=false` (proje ile pub önbelleği farklı sürücülerdeyken gerekli).
