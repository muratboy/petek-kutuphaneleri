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

# --- MersenneÜreteci (MT19937) ---
# Python'un random.Random(tohum) nesnesiyle bire bir aynı diziyi verir. 32 bitlik çarpma 16 bitlik
# yarımlarla yapılır: ara değerler 2^53'ü aşmadığından her çalışma kipinde sonuç aynıdır.

sabit _IKI16 = 65536
sabit _IKI30 = 1073741824
sabit _IKI31 = 2147483648
sabit _IKI32 = 4294967296
sabit _MT_BOY = 624
sabit _MT_ARA = 397

işlev _carp32(a, b)
    değişken üst = (a // _IKI16 * b) % _IKI16
    döndür (üst * _IKI16 + a % _IKI16 * b) % _IKI32
örnekler:
    _carp32(4294967295, 4294967295) == 1
    _carp32(65536, 65536) == 0

kalıp MersenneÜreteci:
    ilk_tohum = 1
    durum = []
    sıra = 624

    işlev kur(tohum = 1)
        eğer değil tam_mı(tohum) ise
            hata_fırlat("Tohum tam sayı olmalı.")
        bu.ilk_tohum = tohum
        bu.sıfırla()

    işlev sıfırla()
        # Python'daki gibi: tohumun mutlak değeri 32 bitlik sözcüklere bölünür (küçük uç önce)
        değişken kalan = mutlak(bu.ilk_tohum)
        değişken anahtar = [kalan % _IKI32]
        kalan = kalan // _IKI32
        kalan > 0 iken
            anahtar.ekle(kalan % _IKI32)
            kalan = kalan // _IKI32
        değişken d = [19650218]
        değişken i = 1
        i < _MT_BOY iken
            d.ekle((_carp32(bit_özel_veya(d[i - 1], d[i - 1] // _IKI30), 1812433253) + i) % _IKI32)
            i += 1
        i = 1
        değişken j = 0
        en_büyük(_MT_BOY, uzunluk(anahtar)) kez tekrarla
            değişken karma = _carp32(bit_özel_veya(d[i - 1], d[i - 1] // _IKI30), 1664525)
            d[i] = (bit_özel_veya(d[i], karma) + anahtar[j] + j) % _IKI32
            i += 1
            eğer i == _MT_BOY ise
                d[0] = d[_MT_BOY - 1]
                i = 1
            j = (j + 1) % uzunluk(anahtar)
        _MT_BOY - 1 kez tekrarla
            değişken karma2 = _carp32(bit_özel_veya(d[i - 1], d[i - 1] // _IKI30), 1566083941)
            d[i] = (bit_özel_veya(d[i], karma2) - i) % _IKI32
            i += 1
            eğer i == _MT_BOY ise
                d[0] = d[_MT_BOY - 1]
                i = 1
        d[0] = _IKI31
        bu.durum = d
        bu.sıra = _MT_BOY

    işlev _yenile()
        değişken d = bu.durum
        değişken k = 0
        k < _MT_BOY iken
            değişken y = bit_ve(d[k], _IKI31) + d[(k + 1) % _MT_BOY] % _IKI31
            değişken yeni = bit_özel_veya(d[(k + _MT_ARA) % _MT_BOY], y // 2)
            d[k] = y % 2 == 1 ise bit_özel_veya(yeni, 2567483615) yoksa yeni
            k += 1
        bu.sıra = 0

    işlev sonraki()
        eğer bu.sıra == _MT_BOY ise
            bu._yenile()
        değişken y = bu.durum[bu.sıra]
        bu.sıra += 1
        y = bit_özel_veya(y, sağa_kaydır(y, 11))
        y = bit_özel_veya(y, bit_ve(sola_kaydır(y, 7), 2636928640))
        y = bit_özel_veya(y, bit_ve(sola_kaydır(y, 15), 4022730752))
        döndür bit_özel_veya(y, sağa_kaydır(y, 18))

    işlev bitler(adet)
        eğer adet < 1 veya adet > 53 ise
            hata_fırlat("Bit sayısı 1 ile 53 arasında olmalı.")
        eğer adet <= 32 ise
            döndür sağa_kaydır(bu.sonraki(), 32 - adet)
        değişken alt = bu.sonraki()
        döndür sağa_kaydır(bu.sonraki(), 64 - adet) * _IKI32 + alt

    işlev gerçek()
        değişken a = sağa_kaydır(bu.sonraki(), 5)
        değişken b = sağa_kaydır(bu.sonraki(), 6)
        döndür (a * 67108864 + b) / 9007199254740992.0

    işlev _altında(n)
        # 0 .. n-1 arası, sapmasız: n'nin bit uzunluğu kadar bit çekilir, n'den küçük çıkana dek yinelenir
        değişken adet = 0
        değişken kalan = n
        kalan > 0 iken
            adet += 1
            kalan = kalan // 2
        değişken r = bu.bitler(adet)
        r >= n iken
            r = bu.bitler(adet)
        döndür r

    işlev tam(alt, üst)
        eğer alt > üst ise
            hata_fırlat("Alt sınır üst sınırdan büyük olamaz.")
        döndür alt + bu._altında(üst - alt + 1)

    işlev aralık_gerçek(alt, üst)
        döndür alt + (üst - alt) * bu.gerçek()

    işlev seç(liste)
        değişken n = uzunluk(liste)
        eğer n == 0 ise
            hata_fırlat("Boş listeden seçim yapılamaz.")
        döndür liste[bu._altında(n)]

    işlev karıştır(liste)
        değişken i = uzunluk(liste) - 1
        i > 0 iken
            değişken j = bu._altında(i + 1)
            değişken geçici = liste[i]
            liste[i] = liste[j]
            liste[j] = geçici
            i -= 1
        döndür liste

    işlev karışık(liste)
        değişken yeni = kopya(liste)
        döndür bu.karıştır(yeni)

işlev yeni_üreteç(tohum = 1)
    döndür Üreteç(tohum)
örnekler:
    yeni_üreteç(7).sonraki() == yeni_üreteç(7).sonraki()
    yeni_üreteç(7).sonraki() != yeni_üreteç(8).sonraki()
