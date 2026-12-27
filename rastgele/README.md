# rastgele

Petek için tohumlanabilir, belirlenimci (deterministic) rastgele sayı üreteci ve tekrarsız torba (shuffle-bag) kütüphanesi.

Park-Miller MINSTD (`a = 48271`, `m = 2^31 - 1`) algoritmasını kullanır. Ara çarpımlar 64 bit tam sayı sınırının çok altında kaldığı için yorumlayıcıda, `--hızlı` kipinde ve yerel derlemede (`petek derle`) aynı tohumla **birebir aynı diziyi** üretir.

## Hızlı Kullanım

```petek
kullan "rastgele" r olarak

u = r.Üreteç(42)
yaz(u.tam(1, 6))                           # 1..6 arası eşit olasılıklı zar
yaz(u.gerçek())                            # [0, 1) aralığında ondalık
yaz(u.karışık(["a", "b", "c", "d"]))       # yeni karışık liste
yaz(u.ağırlıklı_seç(["yaygın", "nadir"], [80, 20]))

torba = r.Torba(42, ["kırmızı", "mavi", "yeşil"])
1 .. 6 arası her i için
    yaz(torba.çek())                       # her 3 çekişte tüm öğeler birer kez çıkar
```

## API Özeti

### `tohum_karıştır(tohum)`
Verilen tam sayı tohumunu `1 .. 2147483646` aralığına karıştırarak alt tohum türetir.

### `Üreteç(tohum = 1)`
- `sonraki()` — `1 .. 2147483646` arası ham üreteç değeri.
- `gerçek()` — `[0, 1)` aralığında gerçek sayı.
- `tam(alt, üst)` — `[alt, üst]` iki ucu dahil, mod sapmasız tam sayı.
- `aralık_gerçek(alt, üst)` — `[alt, üst)` aralığında gerçek sayı.
- `olasılık(p)` — `p` olasılığıyla `doğru`, aksi halde `yanlış`.
- `seç(liste)` — boş olmayan listeden rastgele bir öğe.
- `karıştır(liste)` — listeyi yerinde Fisher-Yates ile karıştırıp döndürür.
- `karışık(liste)` — listenin karıştırılmış yeni bir kopyasını döndürür.
- `örneklem(liste, adet)` — listeden tekrarsız `adet` öğe seçer.
- `ağırlıklı_indeks(ağırlıklar)` — ağırlıklarla orantılı indeks döndürür.
- `ağırlıklı_seç(öğeler, ağırlıklar)` — ağırlıklarla orantılı öğe seçer.
- `sıfırla()` — üreteci başlangıç tohumuna döndürür.

### `MersenneÜreteci(tohum = 1)`
Mersenne Twister (MT19937): Python'un `random.Random(tohum)` nesnesiyle **bire bir aynı diziyi** verir. Python'dan Petek'e geçirilen bir programın aynı tohumla aynı sonucu üretmesi gerektiğinde kullanılır; yeni programlarda daha küçük ve hızlı olan `Üreteç` yeter. Tohum bir tam sayıdır (Python'daki gibi `-7` ile `7` aynı diziyi başlatır).

| Petek | Python |
|---|---|
| `gerçek()` | `random()` |
| `aralık_gerçek(alt, üst)` | `uniform(alt, üst)` |
| `tam(alt, üst)` | `randint(alt, üst)` |
| `seç(liste)` | `choice(liste)` |
| `karıştır(liste)` (yerinde) | `shuffle(liste)` |
| `bitler(adet)` (1 ile 53 arası) | `getrandbits(adet)` |

Ayrıca `sonraki()` (32 bitlik ham değer), `karışık(liste)` (karıştırılmış yeni kopya) ve `sıfırla()` vardır.

### `Torba(tohum, öğeler)` ve `İndeksTorbası(tohum, adet)`
Oyunlarda aynı engelin ya da kartın üst üste gelmesini önlemek için torba bitene dek her öğeyi tam bir kez döndürür, ardından kendiliğinden yeniden karıştırır:
- `çek()` — sıradaki öğeyi (veya indeksi) döndürür.
- `kalan()` — bu turda çekilmemiş öğe sayısı.
- `sıfırla()` — başlangıç tohumuna dönüp torbayı yeniden doldurur.

> **Derleme notu (`petek derle`):** Petek yerel derleyicisinde bir kalıbın alanı program boyunca tek bir tür taşır. Aynı programda hem metin hem sayı torbası gerekiyorsa `İndeksTorbası(tohum, uzunluk(liste))` kullanıp dönen indeksle ilgili listeye erişebilirsin.
