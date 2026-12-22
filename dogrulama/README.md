# dogrulama

Formlar, yapılandırma dosyaları ve oyun/CLI girdileri için Türkçe hata raporlu doğrulama kütüphanesi: `Doğrulayıcı`, `eposta_mı`, `url_mi`, `tckn_geçerli_mi` ve ISO 7064 Mod 97-10 `iban_tr_mi`.

## Hızlı Kullanım

```petek
kullan "dogrulama" dg olarak

d = dg.Doğrulayıcı()
d.zorunlu_metin("kullanıcı", "murat")
d.eposta("eposta", "ornek@petek.dev")
d.tam_aralık("seviye", 12, 1, 100)
d.seçenek("dil", "tr", ["tr", "en"])

yaz("Geçerli mi:", d.geçerli_mi())
yaz(d.özet())
```

## API Özeti

### `Doğrulayıcı()`
- `geçerli_mi()`, `hata_sayısı()`, `hata_ekle(alan, mesaj)`, `alan_hataları(alan)`, `özet()`, `temizle()`.
- `zorunlu_metin(alan, değer)`, `metin_uzunluk(alan, değer, en_az = 0, en_çok = -1)`, `seçenek(alan, değer, izinli)`.
- `eposta(alan, değer)`, `url(alan, değer)`, `tckn(alan, değer)`, `iban_tr(alan, değer)`.
- `tam_aralık(alan, değer, en_az, en_çok)`, `gerçek_aralık(alan, değer, en_az, en_çok)`, `pozitif(alan, değer)`.
- `liste_uzunluk(alan, liste, en_az = 0, en_çok = -1)`, `kural(alan, koşul, mesaj)`.

### Bağımsız Denetleyiciler
- `boş_değil_mi(değer)`, `sadece_rakam_mı(değer)`.
- `eposta_mı(değer)`, `url_mi(değer)`.
- `tckn_geçerli_mi(değer)` — 11 haneli T.C. Kimlik Numarası sağlama algoritması.
- `iban_tr_mi(değer)` — 26 karakterlik Türkiye IBAN ISO 7064 Mod 97-10 kontrolü.
