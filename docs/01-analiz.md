# 01 · Gereksinim Analizi

## 1. Amaç
Türkçe konuşan ve Almanya'da yaşayan çocukların Almancayı **oyun oynar gibi**, **sesli ve görsel** yolla öğrenmesini sağlayan çok platformlu (Flutter) bir uygulama.
Öncelik: okulda ve günlük hayatta (öğretmen, arkadaş, çevre) **anlama ve konuşma**.

Uzun vadede başka dil çiftleri eklenebilecek (ör. Türkçe→İngilizce, Arapça→Almanca), bu yüzden içerik yapısı dilden bağımsız tasarlanır.

## 2. Hedef Kullanıcılar

| Persona | Açıklama | İhtiyaç |
|---|---|---|
| **Çocuk (6–8)** — birincil | Okuma-yazma bilmiyor veya yeni öğreniyor. Tablette oyun oynamayı seviyor. | Metinsiz arayüz, büyük butonlar, her şey sesli, hata cezası yok, kısa oturumlar. |
| **Çocuk (8–12)** | Okumaya başlamış, okulda daha karmaşık dil ihtiyacı. | Kısa yazılar + ses, cümle kurma, artikel (der/die/das). |
| **Genç (12+)** | Okur-yazar, akademik dil ihtiyacı. | Dilbilgisi, okuma-anlama, diyalog. |
| **Ebeveyn** | Çocuğun ilerlemesini görmek, seviye/ayarları yönetmek. | Basit ilerleme özeti, ebeveyn kilidi, ses/süre ayarları. |

## 3. Seviyeler
Uygulamada **yaş gösterilmez**, yalnızca seviye (1–5) görünür. Yaş aralıkları yalnızca içerik tasarımında rehberdir.

| Seviye | Tasarım yaşı | Odak |
|---|---|---|
| 1 | 6–8 | Hayatta kalma kelimeleri, okul ve ev, temel kalıp cümleler (tamamen sesli/görsel) |
| 2 | 8–10 | Günlük rutin, zaman, okul dersleri, basit cümleler, artikel renk sistemi |
| 3 | 10–12 | Geçmiş zaman (Perfekt), anlatma, okuma metinleri |
| 4 | 12–14 | Akademik/okul dili, yazma, dilbilgisi |
| 5 | 14+ | Bağımsız iletişim, metin anlama, sunum dili |

> Seviye 1 ve 2 ayrıntılı tasarlanır ve ilk sürümde yer alır. 3–5 iskelet olarak planlanır.

## 4. Fonksiyonel Gereksinimler

| ID | Gereksinim | Öncelik |
|---|---|---|
| F1 | Seviye → Tema → Ders → Aktivite hiyerarşisi | Zorunlu |
| F2 | Her kelime/cümle Almanca **sesli** okunur (TTS, ileride kayıtlı ses) | Zorunlu |
| F3 | Yönergeler Türkçe **sesli** verilir (okuma bilmeyen çocuk için) | Zorunlu |
| F4 | Resimli kart (flashcard): ön yüz resim, dokununca Almanca ses + yazı | Zorunlu |
| F5 | Dinle-Seç: sesli soru, 2–4 resim kartından doğru olanı seçme | Zorunlu |
| F6 | Tekrarla/Konuş: çocuk sesli cevap verir, konuşma tanıma ile esnek değerlendirme | Zorunlu |
| F7 | Hafıza (Memory) eşleştirme oyunu | Önemli |
| F8 | Diyalog sahneleri: "Öğretmen soruyor → doğru cevabı seç/söyle" | Önemli |
| F9 | Ödül sistemi: yıldız, çıkartma albümü; ceza yok | Zorunlu |
| F10 | İlerleme kaydı (cihazda, çevrimdışı) | Zorunlu |
| F11 | Akıllı tekrar (Leitner kutuları) — yanlış bilinen kelimeler daha sık gelir | Önemli |
| F12 | Ebeveyn alanı (kilitli): ilerleme, seviye açma, ayarlar | Önemli |
| F13 | Artikel oyunu (der/die/das renk kutuları) | Seviye 2 |
| F14 | Birden fazla çocuk profili | İleride |
| F15 | Yeni dil çifti ekleme (içerik paketleri) | İleride |

## 5. Fonksiyonel Olmayan Gereksinimler
- **Platformlar:** Android (öncelik: Samsung tablet), iOS, Windows, macOS, Linux, Web.
- **Çevrimdışı çalışma:** İnternet gerekmez (TTS cihaz motoru; Android'de Almanca ses paketi indirilmiş olmalı).
- **Gizlilik (DSGVO/KVKK, çocuk verisi):** Hesap yok, reklam yok, analitik/izleme yok, veri cihazdan çıkmaz. Mikrofon yalnızca "Söyle" aktivitesinde ve izinle kullanılır; ses kaydı saklanmaz. **Not:** Konuşma tanıma işletim sisteminin servisiyle yapılır (Android'de Google, iOS/macOS'ta Apple). Cihazda çevrimdışı dil paketi yoksa bu servis sesi kendi sunucularında işleyebilir. Tamamen çevrimdışı kullanım için tablete Almanca çevrimdışı konuşma tanıma paketi indirilmelidir; ileride ebeveyn ayarına "Söyle aktivitesini kapat" seçeneği eklenecek (Faz 6).
- **Erişilebilirlik:** Dokunma alanı ≥ 64 dp, yüksek kontrast, metne bağımlı olmayan ikonlar.
- **Performans:** Düşük/orta segment tablette akıcı (60 fps), uygulama boyutu < 50 MB (ilk sürüm).
- **Yatay/dikey:** Tablet yatay öncelikli, telefon dikey desteklenir.

## 6. Kısıtlar ve Riskler

| Risk | Etki | Önlem |
|---|---|---|
| Çocuk sesini konuşma tanıma motorlarının iyi tanımaması | Çocuk hayal kırıklığı | Esnek eşleşme (benzerlik ≥ %60 kabul), 3 denemeden sonra yine de övgü + doğru telaffuzu dinlet; "Konuş" aktivitesi zorunlu değil. |
| TTS sesinin cihaza göre değişmesi / Almanca sesin yüklü olmaması | Ses yok/kalitesiz | İlk açılışta kontrol + ebeveyne yönlendirme; ileride kayıtlı ses dosyaları. |
| Linux'ta TTS/STT eklenti desteğinin zayıf olması | Linux'ta ses yok | Linux için kayıtlı ses dosyası yolu (Faz 8). |
| Görsel telif hakları | Hukuki | Başlangıçta sistem emojileri; sonra açık lisanslı set (ör. OpenMoji, CC BY-SA) + atıf. |
| Ekran süresi | Pedagojik | Ebeveyn ayarlı günlük süre önerisi, oturum sonu "mola" ekranı. |
