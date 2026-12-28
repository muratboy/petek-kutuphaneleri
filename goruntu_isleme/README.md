# goruntu_isleme

Saf `.bal` ile yazılmış, dış bağımlılıksız görüntü işleme kütüphanesi: düz bayt tamponları üzerinde kırpma, kanal dönüşümü, alfa maskesi, karıştırma, çevirme ve **döndürme**, Gauss **bulanıklığı**, parlaklık ve doygunluk, **yeniden boyutlandırma** (Lanczos, bikübik, doğrusal) ve beyaz zeminli çizimi saydam zemine alan **dekupe**.

Yeniden boyutlandırma, gri dönüşüm, karıştırma, bulanıklık ve renk ayarı Pillow ile **bayt bayt aynı** sonucu verir; yorumlayıcı, `--hızlı`, `petek derle` ve `petek derle --hızlı-gerçek` kiplerinin dördünde de. Binlerce rastgele görüntüyle karşılaştırılarak sınanmıştır. Açıyla döndürmede ender olarak tek bir piksel (çoğunlukla tam dönme merkezindeki) birkaç birim ayrılabilir: 8000 rastgele küçük görüntünün 5'inde görüldü.

## Hızlı Kullanım

```petek
kullan "goruntu_isleme" gi olarak

g = gi.görüntü(2, 2, 3, [255, 0, 0, 0, 255, 0, 0, 0, 255, 255, 255, 255])
büyük = gi.yeniden_boyutla(g, 4, 4)
yaz(büyük.genişlik, büyük.yükseklik, büyük.piksel(0, 0))
yaz(gi.gri_yap(g).veri)
```

Bir görüntünün bulanık gölgesini saydam tuvale koymak:

```petek
kullan "goruntu_isleme" gi olarak

şekil = gi.dolu_görüntü(12, 8, [230, 120, 60, 255])
tuval = gi.dolu_görüntü(24, 20, [0, 0, 0, 0])
gi.yapıştır(tuval, gi.dolu_görüntü(12, 8, [0, 0, 0, 160]), 7, 8)
tuval = gi.bulanıklaştır(tuval, 1.5)
gi.üstüne_koy(tuval, şekil, 5, 5)
yaz(tuval.piksel(6, 6), tuval.piksel(0, 0))
```

Kütüphane dosya biçimi tanımaz; ham piksel baytlarıyla çalışır. Bir PNG'yi [`png`](../png/README.md) kütüphanesiyle okuyup beyaz zeminini kaldırmak ve saydam PNG olarak yazmak:

```petek
kullan "png" pg olarak
kullan "goruntu_isleme" gi olarak

g = pg.png_oku("cizim.png")
s = gi.beyaz_zemini_kaldır(g, gölge: doğru)
pg.png_yaz("saydam.png", s)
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
  - `sınır_kutusu(g, eşik = 0)` — Değeri `eşik`ten büyük alan `[sol, üst, sağ, alt]` (sağ ve alt hariç); yoksa `[]`. RGBA'da yalnız alfaya bakar.
  - `boşluğu_kes(g, eşik = 0)`
  - `kes(g, sol, üst, sağ, alt, taşabilir = yanlış)` — `taşabilir: doğru` görüntünün dışına taşan bölümü sıfırla doldurur; yoksa taşan dikdörtgen hatadır.
  - `üstüne_koy(zemin, g, x, y)` — `g`'yi alfasına göre RGB ya da RGBA zemine karıştırır; **zemini yerinde değiştirir**, tuvalden taşan bölümü atlar.
  - `yapıştır(zemin, g, x, y)` — Pikselleri alfasıyla birlikte, karıştırmadan yazar; o da zemini yerinde değiştirir.
- **Çevirme ve döndürme:**
  - `yatay_çevir(g)`, `dikey_çevir(g)`
  - `çeyrek_döndür(g, kez = 1)` — Saat yönünün tersine 90 derecelik kayıpsız dönüşler; eksi değer saat yönündedir.
  - `açıyla_döndür(g, açı, merkez_x = boş, merkez_y = boş)` — Saat yönünün tersine bikübik döndürme. Boyut değişmez, açılan köşeler sıfır (RGBA'da saydam) olur.
- **Bulanıklık ve renk:**
  - `bulanıklaştır(g, yarıçap)` — Gauss bulanıklığı. Süresi yarıçapa bağlı değildir.
  - `parlaklık_ayarla(g, oran)`, `doygunluk_ayarla(g, oran)` — `1` özgün görüntü, `0` siyah ya da gri tonlu. Alfa değişmez.
- **Yeniden boyutlandırma:** `yeniden_boyutla(g, genişlik, yükseklik, süzgeç = "lanczos")` — Süzgeçler `"lanczos"`, `"bikübik"`, `"doğrusal"`. RGBA'da renkler alfayla çarpılarak süzülür, saydam piksellerin rengi kenara sızmaz.
- **Maskeler** (0 ve 1 değerli düz listeler, 4 komşuluk):
  - `kenar_dolgusu(maske, genişlik, yükseklik)` — Maskenin görüntü kenarına bağlı bölümü.
  - `bağlı_bölge(maske, genişlik, yükseklik, x, y)` — Verilen noktayla aynı değerdeki bağlı bölge.
  - `genişlet(maske, genişlik, yükseklik, yarıçap = 1)`
  - `büyük_bölgeler(maske, genişlik, yükseklik, en_az)` — En az `en_az` pikselli bağlı bölgeler.
- **Dekupe:** `beyaz_zemini_kaldır(g, beyaz_en_az = 232, renk_farkı = 22, bant = 2, gölge = yanlış, delik = 0.0, kırp = doğru)` — Koyu konturlu çizimi beyaz zeminden ayırır. Yalnız kenara bağlı beyazı siler (çizimin içindeki beyaz kalır), kenara yumuşak alfa verir ve renkteki beyaz payını çıkarır.
  - `gölge: doğru` kenara bağlı açık gri yer gölgesini de siler.
  - `delik: 0.002` görüntünün binde ikisinden büyük kapalı beyaz alanları (makas sapı gibi) da deler.
