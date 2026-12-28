# png

Saf `.bal` ile yazılmış, dış bağımlılıksız PNG okuyucu, yazıcı, çözücü, kodlayıcı ve üstveri okuyucu. Görüntü kalıbı olarak [`goruntu_isleme`](../goruntu_isleme/README.md) kütüphanesindeki `Görüntü` yapısını, sıkıştırma ve CRC32 için [`sikistirma`](../sikistirma/README.md) ile [`sifreleme`](../sifreleme/README.md) kütüphanelerini kullanır.

Yorumlayıcı, `--hızlı`, `petek derle` ve `petek derle --hızlı-gerçek` kiplerinin dördünde de aynı sonucu verir.

## Hızlı Kullanım

```petek
kullan "png" pg olarak
kullan "goruntu_isleme" gi olarak

g = pg.png_oku("cizim.png")
s = gi.beyaz_zemini_kaldır(g, gölge: doğru)
pg.png_yaz("saydam.png", s, düzey: 6, metinler: {"Araç": "Petek"})

bilgi = pg.png_bilgi(dosya_bayt_oku("saydam.png"))
yaz(bilgi.genişlik, bilgi.yükseklik, bilgi.bit_derinliği, bilgi.renk_türü, bilgi.metinler)
```

## API Özeti

- **`png_oku(yol)`** — PNG dosyasını diskten okuyup `Görüntü` döndürür.
- **`png_yaz(yol, g, düzey = 6, metinler = {})`** — `Görüntü`'yü PNG olarak kodlar ve önce aynı klasördeki geçici bir dosyaya yazıp `dosya_taşı` ile hedefe taşır; hata durumunda var olan dosyanın üzerine yarım dosya bırakmaz.
- **`png_çöz(baytlar)`** — PNG bayt listesini `Görüntü` nesnesine çözer.
- **`png_kodla(g, düzey = 6, metinler = {})`** — 3 kanallı (RGB) ya da 4 kanallı (RGBA) 8 bit `Görüntü`'yü satır başına en küçük mutlak toplam süzgecini (0..4) seçerek PNG bayt listesine kodlar. ASCII metin alanları `tEXt`, UTF-8 metin alanları `iTXt` parçası olarak yazılır.
- **`png_bilgi(baytlar, piksel_denetle = doğru)`** — Piksel verisini açmadan `PngBilgi` döndürür. `piksel_denetle: yanlış` piksel verisinin CRC32 denetimini de atlar; çok sayıda büyük dosyanın yalnız üst verisini okurken belirgin biçimde hızlıdır:
  - `genişlik`, `yükseklik`, `bit_derinliği`, `renk_türü`, `geçişli` (`doğru`/`yanlış`), `metinler` (`tEXt`, `zTXt` ve `iTXt` alanları sözlüğü).

## Çözme Kuralları

- **Desteklenen biçimler:** Bütün PNG renk türleri (`0` gri, `2` RGB, `3` palet, `4` gri+alfa, `6` RGBA), `1`, `2`, `4`, `8`, `16` bit derinlikleri, `PLTE`, `tRNS`, Adam7 geçişli görüntüler ve beş PNG süzgecinin tamamı (None, Sub, Up, Average, Paeth).
- **Kanal sayısı:** Saydamlık yoksa (alfa kanalı ve `tRNS` yoksa) **3 kanallı (RGB)**, saydamlık varsa (renk türü 4/6 ya da `tRNS` varsa) **4 kanallı (RGBA)** `Görüntü` döner.
- **16 bit → 8 bit dönüşümü:** 16 bitlik örnekler, Pillow'un 16 bit renkli PNG çözücüsüyle aynı biçimde üst baytı alınarak (`değer // 256`) 8 bite indirgenir. `1`, `2` ve `4` bitlik gri tonlamalar tam bit çoğaltmayla (`× 255`, `× 85`, `× 17`) 8 bite ölçeklenir.
- **Parça denetimi:** Her parçanın CRC32 değeri doğrulanır (`png_bilgi(..., piksel_denetle: yanlış)` yalnız `IDAT` parçalarını atlar). Bilinmeyen ek parçalar (küçük harfle başlayanlar) atlanır; bilinmeyen zorunlu parçalar (büyük harfle başlayanlar) açık bir Türkçe hatayla reddedilir.
- **Uygulanmayan ek parçalar:** `gAMA`, `iCCP`, `sRGB` renk profilleri, yön (`eXIf`) ve APNG kareleri (`acTL`, `fcTL`, `fdAT`) uygulanmaz, atlanır ve yeniden yazılan dosyada yer almaz.

> **Derleme notu (`petek derle`):** Petek'te her `kullan` çağrısı kovanı kendi örneğiyle yükler. Hem `png` hem `goruntu_isleme` kullanan bir programda `png_oku`'dan dönen `Görüntü` nesnesini `goruntu_isleme` işlevlerine doğrudan geçebilirsin; ancak ikisinden dönen sonuçları aynı değişkene art arda atamak yerine ayrı değişken adları kullan (`ham = pg.png_oku(...)`, `sonuc = gi.yeniden_boyutla(ham, ...)`).
