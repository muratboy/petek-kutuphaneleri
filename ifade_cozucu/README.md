# ifade_cozucu

Matematiksel ifadeleri sözdizimsel olarak ayrıştıran, ters Polonya gösterimine (RPN) derleyen ve değişken bağlamlarıyla hızlıca hesaplayan saf `.bal` ifade çözücü kütüphanesi.

## Hızlı Kullanım

```petek
kullan "ifade_cozucu" ic olarak

yaz(ic.hesapla("2 + 3 * 4 ^ 2"))                                      # 50
formul = ic.derle("sınırla(taban + sure * 2.5, 0, 100)")
yaz("Değişkenler:", formul.değişkenler())                             # ["taban", "sure"]
yaz("t=10:", formul.hesapla({"taban": 20.0, "sure": 10.0}))           # 45
yaz("t=60:", formul.hesapla({"taban": 20.0, "sure": 60.0}))           # 100
```

## Desteklenen Öğeler

- **İşleçler:** `+`, `-`, `*`, `/`, `//`, `%`, `^` (ve `**`, sağdan birleşmeli), tekli `+` / `-`, parantez `(...)`.
- **Sabitler:** `pi`, `e` ve Türkçe harfli özel değişken adları (`hız`, `süre`, `çarpan`).
- **İşlevler:** `mutlak(x)`, `karekök(x)`, `taban(x)`, `tavan(x)`, `yuvarla(x)`, `işaret(x)`, `sinüs(d)`, `kosinüs(d)`, `tanjant(d)`, `en_küçük(a, b)`, `en_büyük(a, b)`, `kuvvet(a, b)`, `sınırla(x, alt, üst)`.

## API Özeti

- `derle(metin)` → `İfade` (`ifade.hesapla(bağlam = {})`, `ifade.değişkenler()`).
- `hesapla(metin, bağlam = {})` — tek adımda ayrıştırıp hesaplar.
- `değişkenleri_bul(metin)` — ifadede geçen benzersiz değişken adlarını sırayla döndürür.
- `geçerli_mi(metin)` — sözdizimi geçerliliğini denetler.
