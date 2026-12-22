# durum_makinesi

Oyun döngüleri, menü/ekran akışları ve patron (boss) davranışı için sonlu durum makinesi (`DurumMakinesi`), ekran yığını (`DurumYığını`) ve geçiş grafı çözümleme yardımcıları.

## Hızlı Kullanım

```petek
kullan "durum_makinesi" dm olarak

m = dm.DurumMakinesi("menu")
m.olay_ekle("menu", "basla", "oyun")
m.olay_ekle("oyun", "uyar", "uyari")
m.olay_ekle("uyari", "toparla", "oyun")
m.olay_ekle("uyari", "bitir", "bitti")
m.olay_ekle_çoklu(["oyun", "uyari"], "duraklat", "duraklat")
m.olay_ekle("duraklat", "devam", "oyun")

m.tetikle_zorunlu("basla")
m.tetikle_zorunlu("uyar")
yaz("Durum:", m.mevcut, "Önceki:", m.önceki)   # uyari oyun
yaz("İzinli olaylar:", m.izinli_olaylar())     # ["bitir", "duraklat", "toparla"]
```

## API Özeti

### `DurumMakinesi(başlangıç, en_fazla_geçmiş = 64)`
- `izin_ekle(kaynak, hedef)` — doğrudan geçiş izni ekler.
- `olay_ekle(kaynak, olay, hedef)` / `olay_ekle_çoklu(kaynaklar, olay, hedef)` — olay tabanlı geçiş tanımlar.
- `geç(hedef)` / `geç_zorunlu(hedef)` — doğrudan durum değiştirir.
- `tetikle(olay)` / `tetikle_zorunlu(olay)` — olayla durum değiştirir.
- `geçebilir_mi(hedef)`, `olay_geçerli_mi(olay)`, `durumda_mı(ad)`, `durumlardan_biri_mi(adlar)`.
- `güncelle(dt)` — `durum_süresi`'ni ilerletir.
- `izinli_olaylar()`, `izinli_hedefler()`, `erişilebilir()`, `çıkmazlar()`, `sıfırla()`.

### `DurumYığını(başlangıç = "")`
Üst üste açılan menü ve modallar için: `aç(durum)`, `kapat()`, `değiştir(durum)`, `üst()`, `derinlik()`, `boş_mu()`, `içeriyor_mu(durum)`, `liste()`, `temizle()`.

### Graf Yardımcıları
- `erişilebilir_durumlar(başlangıç, geçişler)` — başlangıçtan ulaşılabilen tüm durumlar (BFS).
- `çıkmaz_durumlar(geçişler)` — çıkış geçişi bulunmayan son durumlar.
