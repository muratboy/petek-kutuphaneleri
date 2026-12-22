# geometri2d

2B oyunlar, haritalar ve Arı Çizim uygulamaları için hesaplamalı geometri kütüphanesi: `Nokta`, `Çember`, `DoğruParçası` kesişimi/uzaklığı, çokgen alanı/çevresi/ağırlık merkezi, ışın atmalı nokta-çokgen testi ve Andrew monoton zinciriyle dışbükey zarf (`dışbükey_zarf`).

## Hızlı Kullanım

```petek
kullan "geometri2d" geo olarak

kare = [geo.Nokta(0, 0), geo.Nokta(4, 0), geo.Nokta(4, 4), geo.Nokta(0, 4)]
yaz("Alan:", geo.çokgen_alanı(kare))                                # 16
yaz("İçerde mi:", geo.nokta_çokgende_mi(geo.Nokta(2, 2), kare))     # doğru

d1 = geo.DoğruParçası(geo.Nokta(0, 0), geo.Nokta(4, 4))
d2 = geo.DoğruParçası(geo.Nokta(0, 4), geo.Nokta(4, 0))
kes = d1.kesişim_noktası(d2)
yaz("Kesişim:", kes.kesişir, kes.nokta.x, kes.nokta.y)              # doğru 2 2
```

## API Özeti

- **`Nokta(x = 0.0, y = 0.0)`** — `topla`, `çıkar`, `uzaklık`, `uzaklık_kare`, `yakın_mı`.
- **`Çember(x = 0.0, y = 0.0, yarıçap = 1.0)`** — `merkez`, `alan`, `çevre`, `nokta_içerir_mi`, `çemberle_kesişir_mi`, `kutuyla_kesişir_mi`.
- **`DoğruParçası(a, b)`** — `uzunluk`, `orta_nokta`, `nokta_uzaklığı`, `kesişir_mi`, `kesişim_noktası` → `KesişimSonucu(kesişir, nokta)`.
- **Çokgen & Zarf İşlevleri** — `yönelim`, `çokgen_alanı`, `çokgen_çevresi`, `çokgen_ağırlık_merkezi`, `nokta_çokgende_mi`, `dışbükey_zarf`, `sınır_kutusu`.
