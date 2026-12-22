# zamanlayici

Oyunlar ve etkileşimli uygulamalar için geri sayım (`GeriSayım`), bekleme süresi (`BeklemeSüresi` / cooldown), giriş tamponu ve coyote zamanı (`TamponSüre`) ile yumuşatma eğrili ara değer (`AraDeğer` / tween) kütüphanesi.

## Hızlı Kullanım

```petek
kullan "zamanlayici" z olarak

# Tekrarlı dalga zamanlayıcısı
dalga = z.GeriSayım(2.0, tekrarlı: doğru)
yaz("Tetik:", dalga.güncelle(4.5))   # 2

# Dokunulmazlık / yetenek bekleme süresi
kalkan = z.BeklemeSüresi(1.5)
yaz("Kullanıldı:", kalkan.tüket())  # doğru
yaz("Tekrar:", kalkan.tüket())      # yanlış

# Zıplama giriş tamponu (0.13 sn)
tampon = z.TamponSüre(0.13)
tampon.işaretle()
tampon.güncelle(0.05)
yaz("Zıpla:", tampon.tüket())        # doğru

# Yumuşak animasyon geçişi
geçiş = z.AraDeğer(0.0, 100.0, 1.0, "yumuşak_bitir")
yaz("Yarıda:", geçiş.güncelle(0.5))  # 75
```

## API Özeti

### Yumuşatma Eğrileri
`doğrusal(t)`, `yumuşak_başla(t)`, `yumuşak_bitir(t)`, `yumuşak_geçiş(t)`, `yay_çıkış(t)`, `sekme_çıkış(t)`, `eğri_uygula(ad, t)`.

### `GeriSayım(süre, tekrarlı = yanlış, hemen_başla = doğru)`
`güncelle(dt)` (tetiklenme sayısını döndürür), `bitti_mi()`, `oran()`, `kalan_oran()`, `durdur()`, `devam_et()`, `sıfırla()`.

### `BeklemeSüresi(süre)`
`hazır_mı()`, `tüket()`, `tetikle()`, `güncelle(dt)`, `kalan_süre()`, `oran()`, `sıfırla()`.

### `TamponSüre(pencere)`
Coyote time ve erken basılan tuş tamponu için: `işaretle()`, `etkin_mi()`, `tüket()`, `güncelle(dt)`, `temizle()`.

### `AraDeğer(başlangıç, hedef, süre, eğri = "yumuşak_geçiş")`
`güncelle(dt)`, `değer()`, `oran()`, `bitti_mi()`, `ters_çevir()`, `sıfırla()`.
