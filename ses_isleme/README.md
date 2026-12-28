# ses_isleme

Saf `.bal` ile yazılmış ses işleme kütüphanesi: WAV okuma/yazma, **ses yüksekliği** (LUFS, ITU-R BS.1770-4), gerçek tepe, örnekleme hızı değiştirme, **tempo ölçümü** ve ölçü başında kesilen **dikişsiz müzik döngüsü**. Dönüşümler için [`fourier`](../fourier/README.md) kütüphanesini kullanır.

## Hızlı Kullanım

```petek
kullan "ses_isleme" si olarak

s = si.sinüs_dalgası(440, 1.5, 8000, 0.05)          # 440 Hz, 1,5 sn, 8 kHz, kısık
yaz("LUFS:", yuvarla(si.ses_yüksekliği(s), 1))
s = si.kazanç_uygula(s, si.yükseklik_kazancı(s, -16.0, -1.0))
yaz("Yeni LUFS:", yuvarla(si.ses_yüksekliği(s), 1))   # -16
si.wav_yaz("ton.wav", s)
```

Bir parçadan oyun müziği döngüsü (WAV dışı dosyaları önce `ffmpeg -i parça.flac -c:a pcm_f32le parça.wav` ile çevir):

```petek
kullan "ses_isleme" si olarak

s = si.wav_oku("parça.wav")
ç = si.çözümle(s)
d = si.döngü_bul(ç, s.hız, ölçü: 4, en_az_sn: 45.0, en_çok_sn: 90.0, ses_süresi: s.süre())
eğer d == boş ise
    yaz("Uygun döngü yok.")
değilse
    vuruş = taban(s.hız * 60 / d.vuruş_dk)
    k = si.döngü_kur(s, d.baş, d.son, vuruş, taban(s.hız * 0.006))
    yaz("Tempo:", yuvarla(d.vuruş_dk), "döngü:", yuvarla(k.ses.süre(), 1), "sn, sarma:", yuvarla(si.sarma_oranı(k.ses), 2))
    si.wav_yaz("döngü.wav", k.ses)
```

## API Özeti

- **`Ses`** — `kanallar` (kanal başına bir örnek listesi, −1.0 .. 1.0), `hız` (Hz); `kanal_sayısı()`, `örnek_sayısı()`, `süre()`. Kurmak için `ses(kanallar, hız)` ya da `sinüs_dalgası(frekans, saniye, hız = 44100, genlik = 1.0)`.
- **WAV:** `wav_oku(yol)`, `wav_yaz(yol, s, biçim = "s16")`, `wav_çöz(baytlar)`, `wav_kodla(s, biçim = "s16")`.
  - Okur: PCM 8, 16, 24, 32 bit ve 32/64 bit kayan nokta, genişletilmiş başlık, her kanal sayısı; bilinmeyen bölümleri atlar. Bozuk ya da desteklenmeyen dosyada açık hata verir.
  - Yazar: `"s16"`, `"s24"` (taşan örnek kırpılır) ve `"f32"`.
- **Temel işlemler:** `tek_kanal(s)`, `kes(s, baş, son)`, `kazanç_uygula(s, db)`, `db_oran(db)`, `oran_db(oran)`.
- **Süzme ve hız:** `süz_iir(x, b, a)`, `oranla_örnekle(x, yukarı, aşağı)`, `hızı_değiştir(s, hız)`, `döngüyü_esnet(s, n)` (döngünün uzunluğunu sarmayı bozmadan birkaç örnek değiştirir).
- **Ölçüm:**
  - `ses_yüksekliği(s)` — bütünleşik LUFS (400 ms bloklar, mutlak ve göreli eşik). Mono ve stereo için ölçüye uygundur; çok kanallı seste bütün kanallar eşit sayılır.
  - `tepe_db(s)`, `gerçek_tepe_db(s)` — örnek tepesi (dBFS) ve 4 kat sıklaştırılmış tepe (dBTP).
  - `yükseklik_kazancı(s, hedef = -16.0, tepe_sınırı = -1.0)` — hedefe götüren kazanç (dB); tepe sınırı aşılacaksa kısılır.
- **Tempo:** `çözümle(s, pencere = 2048, adım = 441, bant = 96, …)` → `Çözümleme` (mel tayfı ve başlangıç zarfı); `tempo_bul(ç, beklenen = 125.0, en_az = 70, en_çok = 200)` → `vuruş_dk`, `güven`; `vuruş_fazı`, `ölçü_başı`, `başlangıç_zarfı`, `mel`, `melden`.
- **Dikişsiz döngü:**
  - `döngü_bul(ç, hız, vuruş_dk = 0.0, ölçü = 4, ölçü_katı = 4, en_az_sn = 48.0, en_çok_sn = 96.0, …)` — başı ve sonu ölçü başında, çevreleri birbirine en çok benzeyen aralık (`baş`, `son`, `saniye`, `vuruş_dk`, `benzerlik`, `kuyruk`, `puan`); yoksa `boş`.
  - `döngü_kur(s, baş, son, geçiş, arama = 0)` — sonu baştan önceki malzemeyle harmanlar; `ses` ve hizalama `kayma`sı.
  - `sarma_oranı(s)` (1'in altı: tık duyulmaz), `dikiş_hatası(s, ms = 20)` (`[örnek sıçraması, tayf farkı]`).

## Doğruluk ve Hız

Ölçümler 234 gerçek müzik dosyasında NumPy/SciPy tabanlı başvuru hesabıyla karşılaştırıldı: LUFS farkı 10⁻¹²'nin, gerçek tepe farkı 10⁻⁵ dB'nin altında. 226 dosyada bulunan döngü örneği örneğine aynı; kalan 8'inde tek duyarlıklı başvurunun yuvarlaması ya da tam yarım kareye denk gelen bir eşitlik sonucu değiştiriyor. WAV okuma/yazma iki milyon örnekte NumPy ve ffmpeg ile bit bit aynı.

Gerçek müzik için `petek derle --hızlı-gerçek` kullan: 110 saniyelik stereo 44,1 kHz parçada okuma, LUFS, gerçek tepe, çözümleme ve döngü araması toplam 2 saniye kadar sürer ve yaklaşık 1 GB bellek ister. Yorumlayıcı kısa sesler (en çok birkaç saniye, düşük örnekleme hızı) içindir.
