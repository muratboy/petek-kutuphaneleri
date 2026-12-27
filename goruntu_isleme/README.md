# goruntu_isleme

Saf `.bal` ile yazılmış, dış bağımlılıksız görüntü işleme kütüphanesi: düz bayt tamponları üzerinde kırpma, kanal dönüşümü, alfa maskesi, karıştırma, **yeniden boyutlandırma** (Lanczos, bikübik, doğrusal) ve beyaz zeminli çizimi saydam zemine alan **dekupe**.

Yeniden boyutlandırma, gri dönüşüm ve alfayla yapıştırma Pillow ile **bayt bayt aynı** sonucu verir; yorumlayıcı, `--hızlı`, `petek derle` ve `petek derle --hızlı-gerçek` kiplerinin dördünde de. Binlerce rastgele görüntüyle karşılaştırılarak sınanmıştır.

## Hızlı Kullanım

```petek
kullan "goruntu_isleme" gi olarak

g = gi.görüntü(2, 2, 3, [255, 0, 0, 0, 255, 0, 0, 0, 255, 255, 255, 255])
büyük = gi.yeniden_boyutla(g, 4, 4)
yaz(büyük.genişlik, büyük.yükseklik, büyük.piksel(0, 0))
yaz(gi.gri_yap(g).veri)
```

Kütüphane dosya biçimi tanımaz; ham piksel baytlarıyla çalışır. Bir PNG'yi `ffmpeg` ile çözüp beyaz zeminini kaldırmak:

```petek
kullan "goruntu_isleme" gi olarak

komut_çalıştır(["ffmpeg", "-v", "error", "-y", "-i", "cizim.png", "-f", "rawvideo", "-pix_fmt", "rgb24", "cizim.ham"])
g = gi.görüntü(1024, 1024, 3, dosya_bayt_oku("cizim.ham"))
s = gi.beyaz_zemini_kaldır(g, gölge: doğru)
dosya_bayt_yaz("saydam.ham", s.veri)
komut_çalıştır(["ffmpeg", "-v", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgba", "-s", "{s.genişlik}x{s.yükseklik}", "-i", "saydam.ham", "saydam.png"])
```

Büyük görüntülerde programı derlemen önerilir: 1024×1024 bir çizimin dekupesi `petek derle --hızlı-gerçek` ile bir saniyenin altında sürer, yorumlayıcıda dakikalar alır.

## API Özeti

- **`Görüntü`** — `genişlik`, `yükseklik`, `kanal` (1 gri/maske, 3 RGB, 4 RGBA), `veri` (satır satır, 0..255 bayt listesi) ve `piksel(x, y)`.
- **Oluşturma ve kanallar:**
  - `görüntü(genişlik, yükseklik, kanal, veri)` — Boyutu ve tampon uzunluğunu denetleyerek görüntü kurar.
  - `dolu_görüntü(genişlik, yükseklik, renk)` — Tek renkli görüntü; kanal sayısı rengin uzunluğudur.
  - `kanal_dönüştür(g, kanal)` — RGB ↔ RGBA, gri → RGB/RGBA.
  - `alfa_koy(g, maske)` — Tek kanallı maskeyi alfa kanalı yapar.
  - `gri_yap(g)` — ITU-R 601 parlaklığı.
- **Kırpma ve karıştırma:**
  - `sınır_kutusu(g)` — Boş olmayan alan `[sol, üst, sağ, alt]` (sağ ve alt hariç); görüntü boşsa `[]`. RGBA'da yalnız alfaya bakar.
  - `kes(g, sol, üst, sağ, alt)`, `boşluğu_kes(g)`
  - `üstüne_koy(zemin, g, x, y)` — `g`'yi alfasına göre RGB zemine karıştırır; **zemini yerinde değiştirir**, tuvalden taşan bölümü atlar.
- **Yeniden boyutlandırma:** `yeniden_boyutla(g, genişlik, yükseklik, süzgeç = "lanczos")` — Süzgeçler `"lanczos"`, `"bikübik"`, `"doğrusal"`. RGBA'da renkler alfayla çarpılarak süzülür, saydam piksellerin rengi kenara sızmaz.
- **Maskeler** (0 ve 1 değerli düz listeler, 4 komşuluk):
  - `kenar_dolgusu(maske, genişlik, yükseklik)` — Maskenin görüntü kenarına bağlı bölümü.
  - `genişlet(maske, genişlik, yükseklik, yarıçap = 1)`
  - `büyük_bölgeler(maske, genişlik, yükseklik, en_az)` — En az `en_az` pikselli bağlı bölgeler.
- **Dekupe:** `beyaz_zemini_kaldır(g, beyaz_en_az = 232, renk_farkı = 22, bant = 2, gölge = yanlış, delik = 0.0, kırp = doğru)` — Koyu konturlu çizimi beyaz zeminden ayırır. Yalnız kenara bağlı beyazı siler (çizimin içindeki beyaz kalır), kenara yumuşak alfa verir ve renkteki beyaz payını çıkarır.
  - `gölge: doğru` kenara bağlı açık gri yer gölgesini de siler.
  - `delik: 0.002` görüntünün binde ikisinden büyük kapalı beyaz alanları (makas sapı gibi) da deler.
