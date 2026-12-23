# tarih_saat

Saf tam sayı Gregoryen takvim aritmetiği, ISO tarih/saat çözme ve biçimleme, Türkçe gün/ay adları, günlük ödül serisi takibi ve okunabilir süre biçimleme kütüphanesi.

## Hızlı Kullanım

```petek
kullan "tarih_saat" ts olarak

bugun = ts.iso_çöz("2026-12-21")
yaz(bugun.uzun_türkçe())                  # 21 Aralık 2026 Pazartesi
yaz("Yarın:", bugun.gün_ekle(1).iso())    # 2026-12-22
yaz("Süre:", ts.süre_biçimle(3665))       # 1 sa 01 dk 05 sn
yaz("Yeni seri:", ts.günlük_seri_güncelle("2026-12-20", "2026-12-21", 4))  # 5
yaz("Bugün:", ts.bugün().uzun_türkçe())   # ör. 23 Aralık 2026 Çarşamba
```

## API Özeti

### `Tarih(yıl = 1970, ay = 1, gün = 1)`
- `seri()` — 1970-01-01 gününe göre tam sayı gün ofseti.
- `iso()`, `türkçe()`, `uzun_türkçe()` — `"2026-12-21"`, `"21 Aralık 2026"`, `"21 Aralık 2026 Pazartesi"`.
- `gün_ekle(adet)`, `ay_ekle(adet)`, `fark_gün(diğer)` — takvim aritmetiği (ay sonu kırpmalı).
- `haftanın_günü()` (0 = Pazartesi .. 6 = Pazar), `haftanın_günü_adı()`, `hafta_sonu_mu()`, `yılın_günü()`.
- `önce_mi(diğer)`, `sonra_mı(diğer)`.

### `Saat(saat = 0, dakika = 0, saniye = 0)`
- `toplam_saniye()`, `saniye_ekle(adet)` (24 saatlik döngü), `fark_saniye(diğer)`.
- `metne()` (`"SS:DD:SN"`), `kısa_metne()` (`"SS:DD"`).

### Yardımcı İşlevler
- `artık_yıl_mı(yıl)`, `ay_gün_sayısı(yıl, ay)`, `geçerli_tarih_mi(yıl, ay, gün)`.
- `gün_sayısına(yıl, ay, gün)`, `gün_sayısından(seri)`.
- `haftanın_günü(yıl, ay, gün)`, `gün_adı(indeks)`, `gün_kısa_adı(indeks)`, `ay_adı(ay)`, `ay_kısa_adı(ay)`.
- `iso_çöz(metin)`, `saat_çöz(metin)`.
- `bugün()` — bilgisayarın yerel saatine göre bugünün `Tarih`'i (`zaman()`'ın tarih kısmı).
- `süre_biçimle(saniye)`, `kronometre_biçimle(saniye)`.
- `ardışık_gün_mü(önceki, sonraki)`, `günlük_seri_güncelle(son_tarih_iso, bugün_iso, mevcut_seri)`.
