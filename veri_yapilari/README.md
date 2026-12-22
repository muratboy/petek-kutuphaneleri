# veri_yapilari

Temel ve oyun/uygulama geliştirmede sık kullanılan veri yapıları: `Yığın` (LIFO), `Kuyruk` (O(1) amortize FIFO), `HalkaTampon` (sabit kapasiteli halka tampon), `ÖncelikKuyruğu` (ikili min-yığın, kararlı sıra), `ÖnekAğacı` (Türkçe önek arama / otomatik tamamlama Trie) ve `ikili_ara`.

## Hızlı Kullanım

```petek
kullan "veri_yapilari" vy olarak

# Önek araması (Trie)
agac = vy.ÖnekAğacı()
her ad içinde ["kedi", "kedicik", "kelebek", "köpek"]
    agac.ekle(ad)
yaz("ked ile başlayanlar:", agac.önekle_başlayanlar("ked"))

# Öncelik kuyruğu (en küçük öncelik önce çıkar)
pk = vy.ÖncelikKuyruğu()
pk.ekle(3.0, "düşük")
pk.ekle(1.0, "acil")
pk.ekle(2.0, "normal")
yaz("İlk:", pk.al(), "Sonra:", pk.al())   # acil normal

# Sabit boyutlu halka tampon (ör. son 3 kare süresi)
h = vy.HalkaTampon(3)
her x içinde [16, 17, 15, 18]
    h.ekle(x)
yaz("Son 3:", h.liste())                  # [17, 15, 18]
```

## API Özeti

- **`Yığın()`**: `koy(değer)`, `al()`, `bak()`, `boyut()`, `boş_mu()`, `temizle()`, `liste()`.
- **`Kuyruk()`**: `ekle(değer)`, `al()`, `bak()`, `boyut()`, `boş_mu()`, `temizle()`, `liste()`.
- **`HalkaTampon(kapasite)`**: `ekle(değer)`, `boyut()`, `dolu_mu()`, `boş_mu()`, `en_eski()`, `en_yeni()`, `liste()`, `temizle()`.
- **`ÖncelikKuyruğu()`**: `ekle(öncelik, veri)`, `al()`, `bak()`, `en_küçük_öncelik()`, `boyut()`, `boş_mu()`, `temizle()`.
- **`ÖnekAğacı()`**: `ekle(kelime)`, `var_mı(kelime)`, `önek_var_mı(önek)`, `önekle_başlayanlar(önek, en_fazla = 50)`, `kelime_sayısı()`.
- **`ikili_ara(sıralı_liste, hedef)`**: sıralı listede indeks (yoksa `-1`).
