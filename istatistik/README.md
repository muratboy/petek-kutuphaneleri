# istatistik

Veri çözümleme, oyun dengeleme ve eğitim amaçlı betimsel istatistik, yüzdelikler, hareketli ortalama, Pearson korelasyonu, doğrusal regresyon ve histogram kütüphanesi.

## Hızlı Kullanım

```petek
kullan "istatistik" ist olarak

pencereler = [200, 235, 248, 287, 310, 412]
oz = ist.özet(pencereler)
yaz("Ortalama:", yuvarla(oz.ortalama, 1), "Medyan:", oz.medyan, "Sapma:", yuvarla(oz.sapma, 1))
yaz("Çeyrekler:", ist.çeyrekler(pencereler))

model = ist.doğrusal_regresyon([1, 2, 3, 4], [3, 5, 7, 9])
yaz("x=10 tahmini:", model.tahmin(10))   # 21
```

## API Özeti

- `medyan(sayılar)`, `yüzdelik(sayılar, p)`, `çeyrekler(sayılar)`
- `varyans(sayılar, örneklem = yanlış)`, `standart_sapma(sayılar, örneklem = yanlış)`, `z_puanı(değer, ort, sapma)`
- `hareketli_ortalama(sayılar, pencere)`
- `frekans_tablosu(öğeler)` ve `mod(öğeler)`
- `korelasyon(xs, ys)` ve `doğrusal_regresyon(xs, ys)` → `DoğruModeli(eğim, kesişim, r_kare)` (`.tahmin(x)`)
- `aralık_dağılımı(sayılar, kova_sayısı)` → `Kova(alt, üst, adet)` listesi
- `özet(sayılar)` → `Özet(adet, en_küçük, en_büyük, ortalama, medyan, sapma)`
