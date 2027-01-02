# yol_araclari

Saf `.bal` ile yazılmış, dış bağımlılıksız dosya yolu işleme, glob desen eşleme, sıralı özyinelemeli klasör tarama ve atomik güvenli yazma kütüphanesi.

Yorumlayıcı, `--hızlı`, `petek derle` ve `petek derle --hızlı-gerçek` kiplerinin dördünde de aynı sonucu verir.

## Hızlı Kullanım

```petek
kullan "yol_araclari" yol olarak

tam = yol.yol_birleştir(["proje", "kaynak", "../belgeler/rapor.md"])
yaz(tam, yol.dizin_adı(tam), yol.kök_ad(tam), yol.uzantı(tam))
yaz(yol.uzantı_değiştir(tam, "html"))
yaz(yol.altında_mı("/var/www/img/logo.png", "/var/www"))
yaz(yol.kalıp_eşle("kaynak/alt/ana.bal", "**/*.bal"))

dosyalar = yol.dosyaları_gez("kaynak", "*.bal")
yol.güvenli_yaz("cikti/rapor.txt", "Hazır")
```

## API Özeti

### Yol İşlemleri (metin tabanlı)
- **`normalleştir(yol)`** — `\` karakterlerini `/` yapar, çift eğik çizgileri, `.` ve `..` parçalarını sadeleştirir.
- **`yol_birleştir(parçalar)`** — Yol parçalarını birleştirir ve normalleştirir; sonraki parça mutlak ise önceki yolu sıfırlar.
- **`mutlak_mı(yol)`**, **`dizin_adı(yol)`**, **`dosya_adı(yol)`**, **`uzantı(yol)`**, **`kök_ad(yol)`**, **`uzantısız(yol)`**, **`uzantı_değiştir(yol, yeni_uzantı)`**, **`parçala(yol)`**.
- **`göreli_yol(yol, taban)`** — İki yol arasındaki göreli yolu hesaplar.
- **`altında_mı(yol, kök)`** — Yol kaçışı (`..`), önek tuzağı (`/www2` vs `/www`) ve NUL baytına karşı güvenlik denetimi yapar.
- **`kalıp_eşle(metin, desen)`** — `*`, `?`, `**` (çok katmanlı dizin), `[a-z]`, `[!0-9]` ve `\` kaçışlı glob desen eşlemesi yapar.

### Dosya Sistemi Yardımcıları (yerel / CLI)
- **`klasör_mü(yol)`** — Yolun var olan bir klasör olup olmadığını döndürür.
- **`üst_klasör_hazırla(yol)`** — Dosyanın üst klasörünü gerekiyorsa oluşturur.
- **`dosyaları_gez(kök, desen = "**", alt_klasörler = doğru)`** — Klasörü deterministik sıralı biçimde gezip desenle eşleşen dosyaları döndürür.
- **`klasörleri_gez(kök)`** — Alt klasörleri sıralı listeler.
- **`güvenli_yaz(yol, içerik)`** ve **`güvenli_bayt_yaz(yol, bayt_listesi)`** — Aynı dizinde geçici dosyaya yazıp `dosya_taşı` ile hedefe taşır; hata durumunda yarım dosya bırakmaz.
