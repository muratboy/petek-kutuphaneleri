# izgara2d

2B karo tabanlı oyunlar, labirentler ve harita çözümlemeleri için düzleştirilmiş ızgara (`Izgara`), ikili yığın destekli **A\* en kısa yol bulma**, bağlı bölge bulma (flood fill) ve Bresenham görüş hattı kütüphanesi.

## Hızlı Kullanım

```petek
kullan "izgara2d" iz olarak

harita = iz.haritadan_izgara([
    ".....",
    ".###.",
    "...#.",
    ".#...",
])

yol = harita.en_kısa_yol(0, 0, 4, 3)
yaz("Adım sayısı:", uzunluk(yol))
yaz(harita.metne_çiz(1, yol))
```

## API Özeti

### Mesafe ve Çizgi Yardımcıları
- `manhattan(x1, y1, x2, y2)`, `chebyshev(x1, y1, x2, y2)`, `oklid(x1, y1, x2, y2)`
- `çizgi_noktaları(x0, y0, x1, y1)` — Bresenham tam sayı çizgi algoritması.
- `haritadan_izgara(satırlar)` — `#` (duvar=1) ve `.` (açık=0) satırlarından `Izgara` kurar.

### `Izgara(genişlik, yükseklik, varsayılan = 0)`
- `sınırda_mı(x, y)`, `al(x, y)`, `koy(x, y, değer)`, `doldur(değer)`, `dikdörtgen_doldur(x0, y0, x1, y1, değer)`
- `geçilebilir_mi(x, y, duvar_değeri = 1)`, `komşular(x, y, duvar_değeri = 1, çapraz = yanlış)`
- `en_kısa_yol(bas_x, bas_y, hedef_x, hedef_y, duvar_değeri = 1, çapraz = yanlış)` — A\* araması (ulaşılamazsa `[]`).
- `bölge_bul(bas_x, bas_y)` — aynı değere sahip 4-yönlü bağlı hücre kümesi.
- `görüş_açık_mı(x0, y0, x1, y1, duvar_değeri = 1)` — iki nokta arasında engel olup olmadığını sınar.
- `metne_çiz(duvar_değeri = 1, yol = [])` — haritayı ve isteğe bağlı yolu metin olarak çizer.
