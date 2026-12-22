# matris

Doğrusal cebir, 2B dönüşüm matrisleri ve sayısal çözümler için dış bağımlılıksız matris kütüphanesi: toplama, çarpma, devrik, iz, kısmi pivotlu determinant, Gauss-Jordan ters matris ve `Ax = b` doğrusal sistem çözücüsü.

## Hızlı Kullanım

```petek
kullan "matris" mt olarak

A = mt.listeden_matris([[2.0, 1.0, -1.0], [-3.0, -1.0, 2.0], [-2.0, 1.0, 2.0]])
x = mt.sistem_çöz(A, [8.0, -11.0, -3.0])
yaz("Çözüm:", x)                      # [2.0, 3.0, -1.0]
yaz("Determinant:", A.determinant())  # -1.0
yaz("A * A^-1 == I:", A.çarp(A.ters()).yakın_eşit_mi(mt.birim_matris(3)))
```

## API Özeti

### `Matris(satır, sütun, değer = 0.0)`
- `al(r, c)`, `koy(r, c, değer)`, `satır_al(r)`, `sütun_al(c)`, `kare_mi()`, `kopyala()`, `yakın_eşit_mi(diğer, tol = 0.000001)`.
- `topla(diğer)`, `çıkar(diğer)`, `ölçekle(katsayı)`, `çarp(diğer)`, `devrik()`.
- `iz()`, `determinant()`, `ters()` (kısmi pivotlu Gauss / Gauss-Jordan).
- `metne(basamak = 2)`.

### Yardımcı İşlevler
- `sıfır_matris(satır, sütun)`, `birim_matris(n)`, `köşegen_matris(değerler)`, `listeden_matris(satırlar)`.
- `vektör_çarp(m, vektör)` — $Mv$ çarpımı.
- `sistem_çöz(a_matris, b_vektör)` — $Ax = b$ doğrusal sistemini çözer.
- `döndürme_matrisi_2b(açı_derece)`, `ölçek_matrisi_2b(sx, sy)`.
