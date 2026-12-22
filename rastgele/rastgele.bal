# rastgele — Tohumlanabilir belirlenimci (deterministic) rastgele sayı ve torba kütüphanesi
# Park-Miller MINSTD (a = 48271, m = 2^31 - 1): ara çarpım en çok ~1.04e14 olduğundan
# yorumlayıcı, --hızlı, petek derle (64 bit tam) ve tarayıcı motorunda birebir aynı diziyi üretir.

sabit _MOD = 2147483647
sabit _ARALIK = 2147483646
sabit _CARPAN = 48271

işlev tohum_karıştır(tohum)
    değişken s = ((tohum % _ARALIK) + _ARALIK) % _ARALIK + 1
    s = (s * _CARPAN) % _MOD
    s = (s * _CARPAN) % _MOD
    s = (s * _CARPAN) % _MOD
    döndür s
örnekler:
    tohum_karıştır(0) != tohum_karıştır(1)
    tohum_karıştır(42) == tohum_karıştır(42)
    1 <= tohum_karıştır(-99) <= 2147483646

kalıp Üreteç:
    durum = 1
    ilk_tohum = 1

    işlev kur(tohum = 1)
        bu.ilk_tohum = tohum
        bu.durum = tohum_karıştır(tohum)

    işlev sıfırla()
        bu.durum = tohum_karıştır(bu.ilk_tohum)

    işlev sonraki()
        bu.durum = (bu.durum * _CARPAN) % _MOD
        döndür bu.durum

    işlev gerçek()
        döndür (bu.sonraki() - 1) / 2147483646.0

    işlev tam(alt, üst)
        eğer alt > üst ise
            hata_fırlat("Alt sınır üst sınırdan büyük olamaz.")
        değişken genişlik = üst - alt + 1
        eğer genişlik == 1 ise
            döndür alt
        değişken sınır = _ARALIK - (_ARALIK % genişlik)
        değişken ham = bu.sonraki() - 1
        ham >= sınır iken
            ham = bu.sonraki() - 1
        döndür alt + (ham % genişlik)

    işlev aralık_gerçek(alt, üst)
        eğer alt > üst ise
            hata_fırlat("Alt sınır üst sınırdan büyük olamaz.")
        döndür alt + bu.gerçek() * (üst - alt)

    işlev olasılık(p)
        eğer p <= 0 ise
            döndür yanlış
        eğer p >= 1 ise
            döndür doğru
        döndür bu.gerçek() < p

    işlev seç(liste)
        değişken n = uzunluk(liste)
        eğer n == 0 ise
            hata_fırlat("Boş listeden seçim yapılamaz.")
        döndür liste[bu.tam(0, n - 1)]

    işlev karıştır(liste)
        değişken i = uzunluk(liste) - 1
        i > 0 iken
            değişken j = bu.tam(0, i)
            değişken geçici = liste[i]
            liste[i] = liste[j]
            liste[j] = geçici
            i -= 1
        döndür liste

    işlev karışık(liste)
        değişken yeni = kopya(liste)
        döndür bu.karıştır(yeni)

    işlev örneklem(liste, adet)
        değişken n = uzunluk(liste)
        eğer adet < 0 veya adet > n ise
            hata_fırlat("Örneklem adedi 0 ile liste uzunluğu arasında olmalı.")
        değişken havuz = kopya(liste)
        bu.karıştır(havuz)
        döndür havuz[:adet]

    işlev ağırlıklı_indeks(ağırlıklar)
        değişken n = uzunluk(ağırlıklar)
        eğer n == 0 ise
            hata_fırlat("Ağırlık listesi boş olamaz.")
        değişken toplam_a = 0.0
        her a içinde ağırlıklar
            eğer a < 0 ise
                hata_fırlat("Ağırlık negatif olamaz.")
            toplam_a += a
        eğer toplam_a <= 0 ise
            hata_fırlat("Ağırlıkların toplamı sıfırdan büyük olmalı.")
        değişken hedef = bu.gerçek() * toplam_a
        değişken biriken = 0.0
        değişken i = 0
        i < n iken
            biriken += ağırlıklar[i]
            eğer hedef < biriken ise
                döndür i
            i += 1
        döndür n - 1

    işlev ağırlıklı_seç(öğeler, ağırlıklar)
        eğer uzunluk(öğeler) != uzunluk(ağırlıklar) ise
            hata_fırlat("Öğe ve ağırlık listelerinin uzunlukları eşit olmalı.")
        değişken idx = bu.ağırlıklı_indeks(ağırlıklar)
        döndür öğeler[idx]

kalıp Torba:
    üreteç = Üreteç(1)
    öğeler = []
    sıra = []
    konum = 0

    işlev kur(tohum, öğeler)
        eğer uzunluk(öğeler) == 0 ise
            hata_fırlat("Torba boş listeyle kurulamaz.")
        bu.üreteç = Üreteç(tohum)
        bu.öğeler = kopya(öğeler)
        bu.sıra = []
        bu.konum = 0
        bu._doldur()

    işlev _doldur()
        değişken n = uzunluk(bu.öğeler)
        değişken indeksler = []
        değişken i = 0
        i < n iken
            indeksler.ekle(i)
            i += 1
        bu.üreteç.karıştır(indeksler)
        bu.sıra = indeksler
        bu.konum = 0

    işlev kalan()
        döndür uzunluk(bu.sıra) - bu.konum

    işlev çek()
        eğer bu.konum >= uzunluk(bu.sıra) ise
            bu._doldur()
        değişken idx = bu.sıra[bu.konum]
        bu.konum += 1
        döndür bu.öğeler[idx]

    işlev sıfırla()
        bu.üreteç.sıfırla()
        bu._doldur()

kalıp İndeksTorbası:
    üreteç = Üreteç(1)
    adet = 1
    sıra = []
    konum = 0

    işlev kur(tohum, adet)
        eğer adet <= 0 ise
            hata_fırlat("İndeksTorbası adedi sıfırdan büyük olmalı.")
        bu.üreteç = Üreteç(tohum)
        bu.adet = adet
        bu.sıra = []
        bu.konum = 0
        bu._doldur()

    işlev _doldur()
        değişken liste = []
        değişken i = 0
        i < bu.adet iken
            liste.ekle(i)
            i += 1
        bu.üreteç.karıştır(liste)
        bu.sıra = liste
        bu.konum = 0

    işlev kalan()
        döndür bu.adet - bu.konum

    işlev çek()
        eğer bu.konum >= bu.adet ise
            bu._doldur()
        değişken sonuc = bu.sıra[bu.konum]
        bu.konum += 1
        döndür sonuc

    işlev sıfırla()
        bu.üreteç.sıfırla()
        bu._doldur()

işlev yeni_üreteç(tohum = 1)
    döndür Üreteç(tohum)
örnekler:
    yeni_üreteç(7).sonraki() == yeni_üreteç(7).sonraki()
    yeni_üreteç(7).sonraki() != yeni_üreteç(8).sonraki()
