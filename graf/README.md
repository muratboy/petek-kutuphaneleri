# graf

Yönlü ve yönsüz ağırlıklı graflar için `Graf` kütüphanesi: BFS/DFS gezinme, ikili yığınlı Dijkstra en kısa yol (`en_kısa_yol`, `tüm_mesafeler`), Kahn topolojik sıralama, döngü algılama ve bağlı bileşen analizi.

## Hızlı Kullanım

```petek
kullan "graf" gr olarak

g = gr.yönlü_graf()
g.kenar_ekle("İstanbul", "Ankara", 4.5)
g.kenar_ekle("İstanbul", "Eskişehir", 2.5)
g.kenar_ekle("Eskişehir", "Ankara", 1.5)

sonuc = g.en_kısa_yol("İstanbul", "Ankara")
yaz("Yol:", sonuc.yol, "Mesafe:", sonuc.mesafe)   # ["İstanbul", "Eskişehir", "Ankara"], 4.0
yaz("Topolojik:", g.topolojik_sırala())
```

## API Özeti

### `Graf(yönlü = doğru)`
- `düğüm_ekle(ad)`, `düğüm_var_mı(ad)`, `düğüm_sayısı()`, `düğümler()`.
- `kenar_ekle(kaynak, hedef, ağırlık = 1.0)`, `kenar_var_mı(kaynak, hedef)`, `kenar_ağırlığı(kaynak, hedef)`.
- `komşular(ad)`, `komşu_kenarlar(ad)`, `derece(ad)`, `giriş_derecesi(ad)`.
- `bfs(başlangıç)`, `dfs(başlangıç)`.
- `en_kısa_yol(başlangıç, hedef)` -> `YolSonucu(bulundu, mesafe, yol)` (Dijkstra, negatif olmayan ağırlıklar).
- `tüm_mesafeler(başlangıç)` -> `sözlük[metin, gerçek]`.
- `topolojik_sırala()` — Kahn algoritması (döngü varsa hata fırlatır).
- `döngü_var_mı()` — yönlü ve yönsüz graflarda döngü tespiti.
- `bağlı_bileşenler()` — yönsüz graflarda bağlı (yönlülerde zayıf bağlı) bileşen listesi.

### Yardımcı İşlevler ve Veri Yapıları
- `yönlü_graf()`, `yönsüz_graf()`, `kenarlardan_graf(kenarlar, yönlü = doğru)`.
- `Kenar(hedef, ağırlık)`, `YolSonucu(bulundu, mesafe, yol)`.
