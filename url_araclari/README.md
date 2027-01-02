# url_araclari

Saf `.bal` ile yazılmış, dış bağımlılıksız RFC 3986 **URL** ayrıştırma/kurma/birleştirme, sorgu parametreleri, HTTP çerezleri ve **HTTP yol yönlendiricisi (router)**. Yüzde kodlama için [`sifreleme`](../sifreleme/README.md) kütüphanesini kullanır.

Yorumlayıcı, `--hızlı`, `petek derle` ve `petek derle --hızlı-gerçek` kiplerinin dördünde de aynı sonucu verir.

## Hızlı Kullanım

```petek
kullan "url_araclari" ua olarak

u = ua.url_ayrıştır("https://api.ornek.com:8443/v1/ara?q=t%C3%BCrk%C3%A7e+bal&sayfa=2")
yaz(u.köken(), u.yol, u.sorgu_sözlük()["q"])
yaz(ua.url_birleştir("https://ornek.com/a/b/c", "../d?x=1"))

r = ua.Yönlendirici()
r.get("/kullanicilar/:id", "kullanici_detay")
r.get("/dosyalar/*yol", "dosya_indir")
es = r.eşle("GET", "/kullanicilar/42")
yaz(es.bulundu, es.ad, es.parametreler["id"])
```

## API Özeti

- **URL (`Url`):** `url_ayrıştır(ham)`, `url_kur(...)`, `url_nokta_temizle(yol)`, `url_birleştir(taban, göreli)`. `Url` metotları: `metne()`, `köken()`, `varsayılan_kapı()`, `etkin_kapı()`, `sorgu_çöz()`, `sorgu_sözlük()`.
- **Sorgu Dizeleri:** `sorgu_çöz(sorgu, artı_boşluk = doğru)` (`SorguÇifti` listesi), `sorgu_sözlük(sorgu)`, `sorgu_tüm_değerler(sorgu)`, `sorgu_kur(değerler, sıralı = doğru, boşluk_artı = yanlış)`, `sorgu_listeden_kur(çiftler)`.
- **Çerezler:** `çerez_çöz(başlık)`, `çerez_başlığı(ad, değer, yol = "/", en_çok_yaş = -1, sadece_http = doğru, güvenli = yanlış, aynı_site = "Lax")`.
- **Yönlendirici (`Yönlendirici`):** `ekle(yöntem, desen, ad)`, `get`, `post`, `put`, `delete`, `eşle(yöntem, yol)` → `YolEşleşme` (`bulundu`, `ad`, `parametreler`, `izinli_yöntemler`). Petek'in `http_dinle` / `http_bekle` sunucusuyla doğrudan kullanılır.
