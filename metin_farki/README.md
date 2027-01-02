# metin_farki

Saf `.bal` ile yazılmış, dış bağımlılıksız LCS tabanlı **satır/sözcük/liste farkı (diff)**, standart **birleşik fark (unified diff)** üretici ve bağlam doğrulamalı **yama (patch)** uygulayıcı.

Yorumlayıcı, `--hızlı`, `petek derle` ve `petek derle --hızlı-gerçek` kiplerinin dördünde de aynı sonucu verir.

## Hızlı Kullanım

```petek
kullan "metin_farki" mf olarak

eski = "bir\niki\nüç\n"
yeni = "bir\nİKİ\nüç\ndört\n"

yama = mf.birleşik_fark(eski, yeni, eski_ad: "eski.txt", yeni_ad: "yeni.txt")
yaz(yama)
yaz(mf.yama_uygula(eski, yama) == yeni)
yaz(mf.benzerlik_oranı(eski, yeni))
```

## API Özeti

- **`liste_farkı(eski, yeni)`**, **`satır_farkı(eski_metin, yeni_metin)`**, **`sözcük_farkı(eski_metin, yeni_metin)`** — `FarkAdımı` (`tür`: `"eşit"` | `"sil"` | `"ekle"`, `değer`, `eski_konum`, `yeni_konum`) listesi döndürür.
- **`fark_özeti(adımlar)`** — `FarkÖzeti` (`eşit`, `eklenen`, `silinen`, `değişti_mi`).
- **`benzerlik_oranı(eski_metin, yeni_metin)`** — `0.0` ile `1.0` arasında satır benzerlik oranı.
- **`birleşik_fark(eski_metin, yeni_metin, eski_ad = "a", yeni_ad = "b", bağlam = 3)`** — Standart `---`/`+++`/`@@` birleşik fark metni üretir; metinler özdeşse `""` döner.
- **`yama_uygula(metin, yama)`** — Birleşik fark yamasını bağlam ve silinecek satırları doğrulayarak uygular; uyuşmazlıkta açık Türkçe hata fırlatır.
