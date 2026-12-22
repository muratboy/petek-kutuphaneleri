# fizik2d

Petek için 2B vektör (`Vektör`), eksene hizalı çarpışma kutusu (`Kutu` / AABB) ve sonsuz koşu fiziği benzetimi (`KoşucuFizik`) kütüphanesi.

## Hızlı Kullanım

```petek
kullan "fizik2d" f olarak

v1 = f.Vektör(3, 4)
yaz("Uzunluk:", v1.uzunluk())              # 5

oyuncu = f.Kutu(100, 200, 160, 320)
engel = f.Kutu(150, 250, 220, 320)
yaz("Çarpıştı mı:", oyuncu.kesişir_mi(engel))
yaz("Kesişim alanı:", oyuncu.kesişim_alanı(engel))

fizik = f.KoşucuFizik()
kutu = fizik.engel_kutusu(1000.0, 120.0, 110.0, 0.18, 0.82, 0.12, 1.0)
yaz("Zıplama penceresi (ms):", fizik.zıplama_penceresi_ms(kutu, 660.0))
```

## API Özeti

### Matematik Yardımcıları
- `sınırla(değer, alt, üst)` — değeri `[alt, üst]` aralığında tutar.
- `geçiş(a, b, t)` — doğrusal geçiş (lerp).
- `ters_geçiş(a, b, değer)` — değerin `[a, b]` içindeki göreli konumu.
- `yeniden_eşle(değer, a1, b1, a2, b2)` — bir aralıktaki değeri başka aralığa eşler.
- `yaklaş(mevcut, hedef, en_fazla)` — hedefe en çok `en_fazla` adım yaklaşır.

### `Vektör(x = 0.0, y = 0.0)`
`topla`, `çıkar`, `ölçekle`, `nokta`, `çapraz`, `uzunluk_kare`, `uzunluk`, `mesafe`, `birim`, `geçiş`, `döndür_açı` (derece cinsinden).

### `Kutu(x0 = 0.0, y0 = 0.0, x1 = 0.0, y1 = 0.0)`
`genişlik`, `yükseklik`, `alan`, `merkez_x`, `merkez_y`, `merkez`, `kesişir_mi`, `içerir_nokta_mı`, `taşı`, `genişlet`, `kesişim_alanı`, `birleşim`, `kıl_payı_mı`.

### `KoşucuFizik`
Özelleştirilebilir yerçekimi, zıplama/çift zıplama hızları ve ayakta/kayma çarpışma kutularıyla:
- `ayakta_kutu(x, y = 0.0)` ve `kayma_kutu(x, y = 0.0)`
- `tepe_yüksekliği()` ve `havada_süre()`
- `engel_kutusu(cx, w, h, a, b, c, e, asılı_mı = yanlış, uç_y = 690.0, yükselme = 0.0)`
- `zıplayarak_geçer_mi(engel, hız, mesafe, çift = yanlış, adım = 480)`
- `zıplama_penceresi_ms(engel, hız, çift = yanlış, en_fazla_mesafe = 900)`
- `kayarak_geçer_mi(engel)` ve `ayakta_çarpar_mı(engel)`
