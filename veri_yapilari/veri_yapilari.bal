# veri_yapilari — Yığın, O(1) Kuyruk, HalkaTampon, ÖncelikKuyruğu ve Türkçe ÖnekAğacı (Trie)

kalıp Yığın:
    öğeler = []

    işlev kur()
        bu.öğeler = []

    işlev koy(değer)
        bu.öğeler.ekle(değer)

    işlev al()
        eğer uzunluk(bu.öğeler) == 0 ise
            hata_fırlat("Boş yığından öğe alınamaz.")
        döndür bu.öğeler.çıkar()

    işlev bak()
        eğer uzunluk(bu.öğeler) == 0 ise
            hata_fırlat("Boş yığına bakılamaz.")
        döndür bu.öğeler[-1]

    işlev boyut()
        döndür uzunluk(bu.öğeler)

    işlev boş_mu()
        döndür uzunluk(bu.öğeler) == 0

    işlev temizle()
        bu.öğeler = []

    işlev liste()
        döndür kopya(bu.öğeler)

kalıp Kuyruk:
    tampon = []
    baş = 0

    işlev kur()
        bu.tampon = []
        bu.baş = 0

    işlev ekle(değer)
        bu.tampon.ekle(değer)

    işlev boyut()
        döndür uzunluk(bu.tampon) - bu.baş

    işlev boş_mu()
        döndür bu.boyut() == 0

    işlev bak()
        eğer bu.boş_mu() ise
            hata_fırlat("Boş kuyruğa bakılamaz.")
        döndür bu.tampon[bu.baş]

    işlev al()
        eğer bu.boş_mu() ise
            hata_fırlat("Boş kuyruktan öğe alınamaz.")
        değişken deger = bu.tampon[bu.baş]
        bu.baş += 1
        eğer bu.baş >= 32 ve bu.baş * 2 >= uzunluk(bu.tampon) ise
            bu.tampon = bu.tampon[bu.baş:]
            bu.baş = 0
        döndür deger

    işlev temizle()
        bu.tampon = []
        bu.baş = 0

    işlev liste()
        döndür bu.tampon[bu.baş:]

kalıp HalkaTampon:
    kapasite = 1
    veriler = []
    yaz_konum = 0
    dolu = yanlış

    işlev kur(kapasite)
        eğer kapasite <= 0 ise
            hata_fırlat("HalkaTampon kapasitesi sıfırdan büyük olmalı.")
        bu.kapasite = kapasite
        bu.veriler = []
        bu.yaz_konum = 0
        bu.dolu = yanlış

    işlev ekle(değer)
        eğer uzunluk(bu.veriler) < bu.kapasite ise
            bu.veriler.ekle(değer)
            eğer uzunluk(bu.veriler) == bu.kapasite ise
                bu.dolu = doğru
                bu.yaz_konum = 0
        değilse
            bu.veriler[bu.yaz_konum] = değer
            bu.yaz_konum = (bu.yaz_konum + 1) % bu.kapasite

    işlev boyut()
        döndür uzunluk(bu.veriler)

    işlev dolu_mu()
        döndür bu.dolu

    işlev boş_mu()
        döndür uzunluk(bu.veriler) == 0

    işlev en_eski()
        eğer uzunluk(bu.veriler) == 0 ise
            hata_fırlat("Boş halka tampondan öğe okunamaz.")
        eğer değil bu.dolu ise
            döndür bu.veriler[0]
        döndür bu.veriler[bu.yaz_konum]

    işlev en_yeni()
        eğer uzunluk(bu.veriler) == 0 ise
            hata_fırlat("Boş halka tampondan öğe okunamaz.")
        eğer değil bu.dolu ise
            döndür bu.veriler[-1]
        değişken idx = (bu.yaz_konum - 1 + bu.kapasite) % bu.kapasite
        döndür bu.veriler[idx]

    işlev liste()
        eğer değil bu.dolu ise
            döndür kopya(bu.veriler)
        döndür bu.veriler[bu.yaz_konum:] + bu.veriler[:bu.yaz_konum]

    işlev temizle()
        bu.veriler = []
        bu.yaz_konum = 0
        bu.dolu = yanlış

kalıp _ÖncelikÖğesi:
    öncelik = 0.0
    sıra = 0
    veri = ""

kalıp ÖncelikKuyruğu:
    yığın = []
    sayaç = 0

    işlev kur()
        bu.yığın = []
        bu.sayaç = 0

    işlev _kucuk_mu(a, b)
        eğer a.öncelik != b.öncelik ise
            döndür a.öncelik < b.öncelik
        döndür a.sıra < b.sıra

    işlev ekle(öncelik, veri)
        değişken oge = _ÖncelikÖğesi(öncelik + 0.0, bu.sayaç, veri)
        bu.sayaç += 1
        bu.yığın.ekle(oge)
        değişken i = uzunluk(bu.yığın) - 1
        i > 0 iken
            değişken p = (i - 1) // 2
            eğer bu._kucuk_mu(bu.yığın[i], bu.yığın[p]) ise
                değişken gecici = bu.yığın[i]
                bu.yığın[i] = bu.yığın[p]
                bu.yığın[p] = gecici
                i = p
            değilse
                kır

    işlev boyut()
        döndür uzunluk(bu.yığın)

    işlev boş_mu()
        döndür uzunluk(bu.yığın) == 0

    işlev bak()
        eğer uzunluk(bu.yığın) == 0 ise
            hata_fırlat("Boş öncelik kuyruğuna bakılamaz.")
        döndür bu.yığın[0].veri

    işlev en_küçük_öncelik()
        eğer uzunluk(bu.yığın) == 0 ise
            hata_fırlat("Boş öncelik kuyruğunun önceliği yok.")
        döndür bu.yığın[0].öncelik

    işlev al()
        değişken n = uzunluk(bu.yığın)
        eğer n == 0 ise
            hata_fırlat("Boş öncelik kuyruğundan öğe alınamaz.")
        değişken en_iyi = bu.yığın[0].veri
        değişken son = bu.yığın.çıkar()
        eğer n > 1 ise
            bu.yığın[0] = son
            değişken i = 0
            değişken sinir = n - 1
            sürekli tekrarla
                değişken sol = 2 * i + 1
                değişken sag = 2 * i + 2
                değişken kucuk = i
                eğer sol < sinir ve bu._kucuk_mu(bu.yığın[sol], bu.yığın[kucuk]) ise
                    kucuk = sol
                eğer sag < sinir ve bu._kucuk_mu(bu.yığın[sag], bu.yığın[kucuk]) ise
                    kucuk = sag
                eğer kucuk == i ise
                    kır
                değişken gecici = bu.yığın[i]
                bu.yığın[i] = bu.yığın[kucuk]
                bu.yığın[kucuk] = gecici
                i = kucuk
        döndür en_iyi

    işlev temizle()
        bu.yığın = []
        bu.sayaç = 0

kalıp _ÖnekDüğümü:
    çocuklar = {}
    kelime_sonu = yanlış

    işlev kur()
        bu.çocuklar = {}
        bu.kelime_sonu = yanlış

kalıp ÖnekAğacı:
    kök = _ÖnekDüğümü()
    adet = 0

    işlev kur()
        bu.kök = _ÖnekDüğümü()
        bu.adet = 0

    işlev ekle(kelime)
        değişken dugum = bu.kök
        her ch içinde karakterler(kelime)
            eğer değil (ch dugum.çocuklar içinde) ise
                dugum.çocuklar[ch] = _ÖnekDüğümü()
            dugum = dugum.çocuklar[ch]
        eğer değil dugum.kelime_sonu ise
            dugum.kelime_sonu = doğru
            bu.adet += 1

    işlev _dugum_bul(önek)
        değişken dugum = bu.kök
        her ch içinde karakterler(önek)
            eğer değil (ch dugum.çocuklar içinde) ise
                döndür boş
            dugum = dugum.çocuklar[ch]
        döndür dugum

    işlev var_mı(kelime)
        değişken d = bu._dugum_bul(kelime)
        eğer d == boş ise
            döndür yanlış
        döndür d.kelime_sonu

    işlev önek_var_mı(önek)
        döndür bu._dugum_bul(önek) != boş

    işlev kelime_sayısı()
        döndür bu.adet

    işlev _topla(dugum, parcalar, sonuc, en_fazla)
        eğer uzunluk(sonuc) >= en_fazla ise
            döndür
        eğer dugum.kelime_sonu ise
            sonuc.ekle(birleştir(parcalar))
        her ch içinde sırala(anahtarlar(dugum.çocuklar))
            eğer uzunluk(sonuc) >= en_fazla ise
                kır
            parcalar.ekle(ch)
            bu._topla(dugum.çocuklar[ch], parcalar, sonuc, en_fazla)
            parcalar.çıkar()

    işlev önekle_başlayanlar(önek, en_fazla = 50)
        değişken bas = bu._dugum_bul(önek)
        eğer bas == boş veya en_fazla <= 0 ise
            döndür []
        değişken sonuc = []
        değişken parcalar = karakterler(önek)
        bu._topla(bas, parcalar, sonuc, en_fazla)
        döndür sonuc

işlev ikili_ara(sıralı_liste, hedef)
    değişken sol = 0
    değişken sag = uzunluk(sıralı_liste) - 1
    sol <= sag iken
        değişken orta = (sol + sag) // 2
        değişken deger = sıralı_liste[orta]
        eğer deger == hedef ise
            döndür orta
        eğer deger < hedef ise
            sol = orta + 1
        değilse
            sag = orta - 1
    döndür -1
örnekler:
    ikili_ara([10, 20, 30, 40, 50], 30) == 2
    ikili_ara([10, 20, 30], 25) == -1
