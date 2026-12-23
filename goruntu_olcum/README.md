# goruntu_olcum

Saf `.bal` ile yazılmış, dış bağımlılıksız görüntü kalite ölçüm kütüphanesi: düz piksel tamponları üzerinde **MSE** (ortalama kare hatası), **PSNR** (tepe sinyal-gürültü oranı, dB) ve blok tabanlı **SSIM** (yapısal benzerlik indeksi; tek kanal, RGB ve alfa ön-çarpımlı RGBA).

## Hızlı Kullanım

```petek
kullan "goruntu_olcum" go olarak

a = [100, 120, 140, 160]
b = [102, 118, 141, 159]
yaz("MSE:", go.mse_kanal(a, b))
yaz("PSNR:", yuvarla(go.psnr_kanal(a, b), 2), "dB")
yaz("SSIM:", yuvarla(go.ssim_kanal(a, b, 2, 2, blok: 2), 6))
```

## API Özeti

- **Tek Kanal:**
  - `mse_kanal(a, b)` — İki örnek dizisi arasındaki ortalama kare hatası.
  - `psnr_kanal(a, b, tavan_değer = 255.0, sonsuz_db = 999.0)` — dB cinsinden PSNR (`MSE == 0` ise `sonsuz_db`).
  - `ssim_kanal(a, b, genişlik, yükseklik, blok = 8, c1 = 6.5025, c2 = 58.5225)` — 2B tek kanal tamponda blok tabanlı SSIM (kısmi kenar blokları dahil).
- **Çok Kanallı (RGB / RGBA) Tamponlar:**
  - `mse_piksel(a, b, genişlik, yükseklik, adım_a = 4, adım_b = 4, kanal_sayısı = 3)` — Bitişik/karışık piksel tamponları (ör. 3 baytlık RGB24 ile 4 baytlık RGBA) arasında kanal ortalamalı MSE.
  - `psnr_piksel(a, b, genişlik, yükseklik, adım_a = 4, adım_b = 4, kanal_sayısı = 3, tavan_değer = 255.0, sonsuz_db = 999.0)` — Çok kanallı PSNR.
  - `ssim_piksel(a, b, genişlik, yükseklik, adım_a = 4, adım_b = 4, alfa_ön_çarpım = yanlış, blok = 8, c1 = 6.5025, c2 = 58.5225)` — RGB (3 kanal) veya alfa ön-çarpımlı RGBA (4 kanal: `R·(A/255)`, `G·(A/255)`, `B·(A/255)`, `A`) blok tabanlı SSIM.
