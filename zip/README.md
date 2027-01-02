# zip

Saf `.bal` ile yazılmış, dış bağımlılıksız PKWARE **ZIP** arşiv okuyucu ve yazıcısı. Sıkıştırma için [`sikistirma`](../sikistirma/README.md) (DEFLATE) ve sağlama kodu için [`sifreleme`](../sifreleme/README.md) (CRC32) kütüphanelerini kullanır.

Yorumlayıcı, `--hızlı`, `petek derle` ve `petek derle --hızlı-gerçek` kiplerinin dördünde de aynı sonucu verir.

## Hızlı Kullanım

```petek
kullan "zip" zp olarak

a = zp.ZipArşiv()
a.açıklama = "Yedek paketi"
a.ekle_metin("belgeler/not.txt", "Merhaba Petek!")
a.ekle_bayt("veri.bin", [1, 2, 3, 4], düzey: 0)
a.dosyaya_yaz("paket.zip")

okunan = zp.zip_oku("paket.zip")
yaz(okunan.listele(), okunan.oku_metin("belgeler/not.txt"))
okunan.çıkar("cikti_klasoru")
```

## API Özeti

- **`ZipArşiv`** metotları:
  - `ekle_bayt(ad, veri, düzey = 6, tarih = [2026, 1, 1, 0, 0, 0], açıklama = "")` — `düzey > 0` iken DEFLATE sıkıştırması daha küçükse DEFLATE (8), değilse STORE (0) kullanır.
  - `ekle_metin(ad, metin, ...)`, `ekle_klasör(ad, ...)`, `sil(ad)`.
  - `listele()`, `girdiler()`, `var_mı(ad)`, `bilgi_al(ad)` (`ZipGirdi`), `oku_bayt(ad, en_çok = 67108864)`, `oku_metin(ad, en_çok = 67108864)`.
  - `kodla()` (ZIP bayt listesi), `dosyaya_yaz(yol)` (atomik geçici dosya ile), `çıkar(hedef_klasör, en_çok = 67108864)`.
- **Üst Düzey Yardımcılar:** `zip_çöz(baytlar)`, `zip_oku(yol)`, `zip_oluştur(metin_dosyaları, düzey = 6)`, `zip_yaz(yol, metin_dosyaları, düzey = 6)`.

## Güvenlik ve Uyumluluk

- UTF-8 dosya adları (genel amaç biti 11), STORE (0) ve DEFLATE (8), arşiv/girdi açıklamaları, DOS tarih/saatleri ve Data Descriptor (bit 3) içeren akımlı ZIP arşivleri desteklenir.
- Okumada CRC32 ve açılmış boyut doğrulanır; `en_çok` sınırı zip-bombalarına karşı koruma sağlar.
- Ekleme ve çıkarmada `..`, mutlak `/` yolları, sürücü önekleri ve NUL karakterleri reddedilir. Şifreli girdiler desteklenmez.
