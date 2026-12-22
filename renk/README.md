# renk

Arı Çizim, 2B oyunlar ve arayüz temaları için RGB / HSL / Hex renk dönüşümü, renk karıştırma, açıklaştırma/koyulaştırma, WCAG kontrast oranı ve geçiş paleti üretimi kütüphanesi.

## Hızlı Kullanım

```petek
kullan "renk" rn olarak

altin = rn.onaltılıktan("#FFD700")
koyu = altin.koyulaştır(0.4)
yaz("Koyu altın:", koyu.onaltılık())
yaz("Metin rengi:", rn.uyumlu_metin_rengi(altin).onaltılık())   # #000000

palet = rn.geçiş_paleti(rn.onaltılıktan("#ff6b6b"), rn.onaltılıktan("#ffd93d"), 4)
her p içinde palet
    yaz(p.onaltılık())
```

## API Özeti

### `Renk(r = 0, g = 0, b = 0, a = 255)`
- `onaltılık()` — `#rrggbb` (alfa < 255 ise `#rrggbbaa`).
- `karıştır(diğer, t)`, `açıklaştır(oran)`, `koyulaştır(oran)`, `ters_çevir()`, `gri_ton()`.
- `parlaklık()`, `kontrast(diğer)`, `okunur_mu(diğer, eşik = 4.5)` — WCAG uyumlu kontrast hesabı.
- `hsl_ye()` — `[h (0..360), s (0..1), l (0..1)]`.

### Yardımcı İşlevler
- `onaltılıktan(kod)` — `#RGB`, `#RRGGBB`, `#RRGGBBAA` biçimlerini çözer.
- `hslden(h, s, l, a = 255)` — HSL'den `Renk` üretir.
- `geçiş_paleti(renk1, renk2, adet)` — iki renk arasında `adet` adımlık palet.
- `uyumlu_metin_rengi(arka_plan)` — arka planda daha yüksek kontrast veren siyah/beyaz rengi seçer.
