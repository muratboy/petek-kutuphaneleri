# metin_araclari

Türkçe harf (`ç, ğ, ı, İ, ö, ş, ü`) ve Unicode karakter uzunluğuna duyarlı metin hizalama, sözcük sarma, slug üretimi, `{{anahtar}}` şablon doldurma, Levenshtein benzerliği ve terminal tablo/kutu çizimi kütüphanesi.

## Hızlı Kullanım

```petek
kullan "metin_araclari" ma olarak

yaz(ma.slugla("İstanbul & İzmir 2026!"))   # istanbul-izmir-2026
yaz(ma.benzerlik("kalem", "kelam"))        # 0.6

tablo = ma.tablo_çiz(["Bölge", "Adet", "Durum"], [
    ["Ankara", "12", "Hazır"],
    ["İzmir", "18", "Hazır"],
])
yaz(tablo)
```

## API Özeti

- `tekrarla(parça, adet)` — metni `adet` kez yan yana ekler.
- `hizala_sol(m, genişlik, dolgu = " ")`, `hizala_sağ(...)`, `ortala(...)` — karakter sayısına göre hizalama.
- `kısalt(m, en_fazla, ek = "...")` — sığmayan metni kısaltır.
- `sarmala(m, genişlik)` — paragrafları koruyarak sözcük sınırından satırlara böler.
- `slugla(m, ayraç = "-")` — Türkçe harfleri ASCII'ye indirgeyip temiz dosya/URL adı üretir.
- `şablon_doldur(şablon, değerler)` — `{{anahtar}}` yer tutucularını sözlük değerleriyle değiştirir.
- `düzenleme_uzaklığı(a, b)` ve `benzerlik(a, b)` — Unicode Levenshtein uzaklığı ve `[0, 1]` benzerlik oranı.
- `tablo_çiz(başlıklar, satırlar)` ve `kutu_çiz(başlık, satırlar)` — düzgün hizalanmış Unicode çerçeveli tablo/kutu üretir.
