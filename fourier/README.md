# fourier

Saf `.bal` ile yazılmış, dış bağımlılıksız hızlı Fourier dönüşümü (FFT): **her uzunlukta** çalışır (2'nin kuvvetlerinde kelebek, öteki uzunluklarda Bluestein yöntemi), yanında pencere, evrişim ve bant sınırlı yeniden örnekleme işlevleri.

## Hızlı Kullanım

```petek
kullan "fourier" fr olarak

# 5 periyotluk bir dalganın frekansını bul
x = []
0 .. 31 arası her i için
    x.ekle(3 * kosinüs(360 * 5 * i / 32))
g = fr.genlikler(x)
yaz("En güçlü kutu:", g.bul(en_büyük(g)))                    # 5
yaz(eşle(fr.evrişim([1, 2, 3], [0, 1, 4]), v => yuvarla(v, 6)))   # [0, 1, 6, 11, 12]
```

## API Özeti

- **Tek seferlik dönüşümler** (girdi listeleri değişmez):
  - `fourier(re, im)` — `X[k] = Σ x[t]·e^(-2πikt/n)`; `[gerçek kısımlar, sanal kısımlar]` döndürür.
  - `ters_fourier(re, im)` — `1/n` ölçekli ters dönüşüm.
  - `gerçek_fourier(x)` — gerçek sinyalin `0 .. n/2` kutuları (`n // 2 + 1` öğe).
  - `genlikler(x)` — aynı kutuların genlikleri `|X[k]|`; `k`. kutunun frekansı `k * örnekleme_hızı / n`.
- **`Fourier(n)`** — aynı uzunlukta çok dönüşüm yapacaksan tabloları bir kez kurar: `ileri(re, im)` ve `ters(re, im)` listeleri **yerinde** değiştirir. Listeler gerçek sayı tutmalı (`gerçek_liste(x)` tam sayı listesini çevirir).
- **Pencere ve evrişim:**
  - `hann_penceresi(n, periyodik = yanlış)` — simetrik ya da periyodik Hann penceresi.
  - `evrişim(a, b)` — doğrusal evrişim, `uzunluk(a) + uzunluk(b) − 1` öğe.
- **Yeniden örnekleme** (sinyal periyodik sayılır):
  - `yeniden_örnekle(x, m)` — sinyali `m` örneğe taşır; `scipy.signal.resample` ile aynı kural.
  - `ikili_yeniden_örnekle(a, b, m)` — iki sinyali (ör. stereo) tek dönüşümle, yarı sürede taşır.
- **Yardımcılar:** `gerçek_liste(x)`, `sıfırlar(n)`.

## Doğruluk ve Hız

Sonuçlar 1–97 arası uzunluklarda NumPy ve SciPy ile karşılaştırıldı; en büyük fark 10⁻¹⁴'ün altında. Büyük veride `petek derle --hızlı-gerçek` kullan: 2048 uzunluklu 5500 dönüşüm yaklaşık 0,25 saniye sürer. Yorumlayıcıda birkaç bin öğeye kadar rahattır.
