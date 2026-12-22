# olay_veriyolu

Modüller ve oyun alt sistemleri arasında gevşek bağlı (decoupled) iletişim için yayınla/abone-ol (`OlayVeriyolu`), tek seferlik dinleyici (`bir_kez`), joker (`"*"`) abonelik ve ertelenmiş olay kuyruğu kütüphanesi.

## Hızlı Kullanım

```petek
kullan "olay_veriyolu" ov olarak

hat = ov.OlayVeriyolu()

işlev puan_bildir(veri)
    yaz("Yeni puan:", veri)

id = hat.abone_ol("puan", puan_bildir)
hat.yayınla("puan", "150")           # Yeni puan: 150
hat.abonelik_iptal(id)
```

## API Özeti

### `OlayVeriyolu(en_fazla_geçmiş = 64)`
- `abone_ol(olay, dinleyici)` — `olay` (veya tüm olaylar için `"*"`) adına abone ekler, abonelik kimliğini (`tam`) döndürür.
- `bir_kez(olay, dinleyici)` — yalnızca ilk tetiklemede çalışan abone ekler.
- `abonelik_iptal(abonelik_id)` — verilen aboneliği kaldırır (`doğru`/`yanlış`).
- `yayınla(olay, veri = "")` — eşleşen dinleyicileri çağırır ve çağrılan dinleyici sayısını döndürür.
- `kuyruğa_al(olay, veri = "")`, `bekleyen_sayısı()`, `kuyruğu_işle()` — olayları biriktirip kare sonunda sırayla işler.
- `dinleyici_sayısı(olay)`, `olay_temizle(olay)`, `tümünü_temizle()`.
- Alanlar: `geçmiş` (`[[olay, veri], ...]`), `yayın_sayısı`.

### `olay_biçimle(olay, veri = "")`
Olay ve veri çiftini günlük/ekran metnine dönüştürür.
