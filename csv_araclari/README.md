# csv_araclari

RFC 4180 uyumlu CSV/TSV ayrıştırıcı (`csv_ayrıştır`), yazıcı (`csv_yaz`) ve dış bağımlılıksız tablo sorgu motoru (`Tablo`): sütun seçimi, filtreleme, kararlı sıralama ve gruplama/toplama.

## Hızlı Kullanım

```petek
kullan "csv_araclari" csv olarak

veri = "sehir,kategori,tutar\nAnkara,kitap,110\nİzmir,yazilim,95\nAnkara,kitap,130"
tablo = csv.tablo_çöz(veri)

yaz("Ankara satırları:", tablo.süz_eşit("sehir", "Ankara").satır_sayısı())
yaz("Grup sayımları:", tablo.sayım_grupla("sehir"))
yaz("Grup toplamları:", tablo.toplam_grupla("sehir", "tutar"))
yaz("En yüksek tutar:", tablo.sırala_sütun("tutar", sayısal: doğru, ters: doğru).al(0, "tutar"))
```

## API Özeti

- `csv_ayrıştır(metin, ayraç = ",")` → `liste[liste[metin]]` (tırnaklı alanlar, `""` kaçışı ve satır içi virgül/yeni satır destekli).
- `csv_yaz(satırlar, ayraç = ",")` → RFC 4180 uyumlu CSV metni.
- `tablo_çöz(metin, ayraç = ",")` → `Tablo`.
- **`Tablo(başlıklar, satırlar = [])`**
  - `satır_sayısı()`, `sütun_sayısı()`, `sütun_indeksi(ad)`, `al(satır_idx, sütun_ad)`, `sütun(ad)`, `sayı_sütunu(ad)`, `satır_sözlük(idx)`.
  - `sütun_seç(adlar)`, `süz_eşit(sütun, değer)`, `süz_sayı_büyük(sütun, eşik)`, `süz_sayı_küçük(sütun, eşik)`, `süz(koşul)`.
  - `sırala_sütun(sütun, sayısal = yanlış, ters = yanlış)`, `sayım_grupla(sütun)`, `toplam_grupla(grup_sütun, değer_sütun)`, `ilk(adet)`, `csv_metne(ayraç = ",")`.
