# komut_satiri

CLI araçları ve betikler için kısa/uzun bayrak (`-v`, `--ayrıntılı`, `-vq`), değer alan seçenekler (`--çıktı=a.txt`, `-o a.txt`), konumsal argümanlar, `--` ayıracı, tırnaklı `komut_satırını_böl` ve otomatik Türkçe `--yardım` metni kütüphanesi.

## Hızlı Kullanım

```petek
kullan "komut_satiri" ks olarak

ay = ks.Ayrıştırıcı("rapor", "Satış kayıtlarını özetler.")
ay.konumsal_ekle("dosya", zorunlu: doğru, açıklama: "Girdi CSV dosyası")
ay.seçenek_ekle("limit", kısa: "n", varsayılan: "10", açıklama: "Gösterilecek satır sayısı")
ay.bayrak_ekle("ayrıntılı", kısa: "v", açıklama: "Ayrıntılı çıktı")

s = ay.ayrıştır(["-v", "--limit=25", "veriler.csv"])
yaz(s.konumsal_al("dosya"), s.tam_seçenek("limit"), s.bayrak_mı("ayrıntılı"))
```

## API Özeti

- **`Ayrıştırıcı(program = "uygulama", açıklama = "")`**
  - `bayrak_ekle(ad, kısa = "", açıklama = "")`
  - `seçenek_ekle(ad, kısa = "", varsayılan = "", zorunlu = yanlış, açıklama = "")`
  - `konumsal_ekle(ad, varsayılan = "", zorunlu = doğru, açıklama = "")`
  - `ayrıştır(argümanlar)` → `Sonuç`
  - `yardım_metni()` → Türkçe kullanım ve seçenek listesi.
- **`Sonuç`** — `bayrak_mı(ad)`, `seçenek_al(ad, varsayılan = "")`, `tam_seçenek(ad, varsayılan = 0)`, `gerçek_seçenek(ad, varsayılan = 0.0)`, `konumsal_al(ad, varsayılan = "")`, `fazladan()`, `yardım_istendi`.
- **`komut_satırını_böl(komut)`** — tırnaklı ve kaçışlı komut metnini argüman listesine böler.
