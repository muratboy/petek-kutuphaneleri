# durum_makinesi — Sonlu durum makinesi (FSM), ekran yığını ve geçiş grafı analizi

işlev erişilebilir_durumlar(başlangıç, geçişler)
    değişken ziyaret = [başlangıç]
    değişken kuyruk = [başlangıç]
    değişken baş = 0
    baş < uzunluk(kuyruk) iken
        değişken u = kuyruk[baş]
        baş += 1
        eğer u geçişler içinde ise
            her v içinde geçişler[u]
                eğer değil (v ziyaret içinde) ise
                    ziyaret.ekle(v)
                    kuyruk.ekle(v)
    döndür ziyaret
örnekler:
    sırala(erişilebilir_durumlar("a", {"a": ["b"], "b": ["c"], "d": ["a"]})) == ["a", "b", "c"]
    erişilebilir_durumlar("tek", {}) == ["tek"]

işlev çıkmaz_durumlar(geçişler)
    değişken tümü = []
    her k içinde anahtarlar(geçişler)
        eğer değil (k tümü içinde) ise
            tümü.ekle(k)
        her hedef içinde geçişler[k]
            eğer değil (hedef tümü içinde) ise
                tümü.ekle(hedef)
    değişken sonuç = []
    her d içinde tümü
        eğer değil (d geçişler içinde) veya uzunluk(geçişler[d]) == 0 ise
            sonuç.ekle(d)
    döndür sırala(sonuç)
örnekler:
    çıkmaz_durumlar({"menu": ["oyun"], "oyun": ["bitis"]}) == ["bitis"]
    çıkmaz_durumlar({"a": ["b"], "b": ["a"]}) == []

kalıp DurumMakinesi:
    başlangıç = ""
    mevcut = ""
    önceki = ""
    geçişler = {}
    olaylar = {}
    geçmiş = []
    en_fazla_geçmiş = 64
    durum_süresi = 0.0
    geçiş_sayısı = 0

    işlev kur(başlangıç, en_fazla_geçmiş = 64)
        eğer uzunluk(başlangıç) == 0 ise
            hata_fırlat("Başlangıç durumu boş olamaz.")
        eğer en_fazla_geçmiş < 1 ise
            hata_fırlat("en_fazla_geçmiş en az 1 olmalı.")
        bu.başlangıç = başlangıç
        bu.mevcut = başlangıç
        bu.önceki = ""
        bu.geçişler = {}
        bu.olaylar = {}
        bu.geçmiş = [başlangıç]
        bu.en_fazla_geçmiş = en_fazla_geçmiş
        bu.durum_süresi = 0.0
        bu.geçiş_sayısı = 0

    işlev izin_ekle(kaynak, hedef)
        eğer değil (kaynak bu.geçişler içinde) ise
            bu.geçişler[kaynak] = []
        değişken liste = bu.geçişler[kaynak]
        eğer değil (hedef liste içinde) ise
            liste.ekle(hedef)

    işlev olay_ekle(kaynak, olay, hedef)
        eğer değil (kaynak bu.olaylar içinde) ise
            bu.olaylar[kaynak] = {}
        değişken tablo = bu.olaylar[kaynak]
        tablo[olay] = hedef
        bu.izin_ekle(kaynak, hedef)

    işlev olay_ekle_çoklu(kaynaklar, olay, hedef)
        her k içinde kaynaklar
            bu.olay_ekle(k, olay, hedef)

    işlev durumda_mı(ad)
        döndür bu.mevcut == ad

    işlev durumlardan_biri_mi(adlar)
        döndür bu.mevcut adlar içinde

    işlev geçebilir_mi(hedef)
        eğer değil (bu.mevcut bu.geçişler içinde) ise
            döndür yanlış
        döndür hedef bu.geçişler[bu.mevcut] içinde

    işlev olay_geçerli_mi(olay)
        eğer değil (bu.mevcut bu.olaylar içinde) ise
            döndür yanlış
        döndür olay bu.olaylar[bu.mevcut] içinde

    işlev _uygula(hedef)
        bu.önceki = bu.mevcut
        bu.mevcut = hedef
        bu.durum_süresi = 0.0
        bu.geçiş_sayısı += 1
        bu.geçmiş.ekle(hedef)
        eğer uzunluk(bu.geçmiş) > bu.en_fazla_geçmiş ise
            bu.geçmiş = bu.geçmiş[uzunluk(bu.geçmiş) - bu.en_fazla_geçmiş:]

    işlev geç(hedef)
        eğer değil bu.geçebilir_mi(hedef) ise
            döndür yanlış
        bu._uygula(hedef)
        döndür doğru

    işlev geç_zorunlu(hedef)
        eğer değil bu.geç(hedef) ise
            hata_fırlat("'{bu.mevcut}' durumundan '{hedef}' durumuna geçişe izin yok.")

    işlev tetikle(olay)
        eğer değil bu.olay_geçerli_mi(olay) ise
            döndür yanlış
        değişken hedef = bu.olaylar[bu.mevcut][olay]
        bu._uygula(hedef)
        döndür doğru

    işlev tetikle_zorunlu(olay)
        eğer değil bu.tetikle(olay) ise
            hata_fırlat("'{bu.mevcut}' durumunda '{olay}' olayı geçerli değil.")

    işlev güncelle(dt)
        eğer dt < 0 ise
            hata_fırlat("Zaman adımı (dt) negatif olamaz.")
        bu.durum_süresi += dt

    işlev izinli_olaylar()
        eğer değil (bu.mevcut bu.olaylar içinde) ise
            döndür []
        döndür sırala(anahtarlar(bu.olaylar[bu.mevcut]))

    işlev izinli_hedefler()
        eğer değil (bu.mevcut bu.geçişler içinde) ise
            döndür []
        döndür sırala(bu.geçişler[bu.mevcut])

    işlev erişilebilir()
        döndür erişilebilir_durumlar(bu.başlangıç, bu.geçişler)

    işlev çıkmazlar()
        döndür çıkmaz_durumlar(bu.geçişler)

    işlev sıfırla()
        bu.mevcut = bu.başlangıç
        bu.önceki = ""
        bu.durum_süresi = 0.0
        bu.geçiş_sayısı = 0
        bu.geçmiş = [bu.başlangıç]

kalıp DurumYığını:
    yığın = []

    işlev kur(başlangıç = "")
        bu.yığın = []
        eğer uzunluk(başlangıç) > 0 ise
            bu.yığın.ekle(başlangıç)

    işlev boş_mu()
        döndür uzunluk(bu.yığın) == 0

    işlev derinlik()
        döndür uzunluk(bu.yığın)

    işlev üst()
        eğer uzunluk(bu.yığın) == 0 ise
            döndür ""
        döndür bu.yığın[-1]

    işlev aç(durum)
        eğer uzunluk(durum) == 0 ise
            hata_fırlat("Durum adı boş olamaz.")
        bu.yığın.ekle(durum)

    işlev kapat()
        eğer uzunluk(bu.yığın) == 0 ise
            hata_fırlat("Boş durum yığınından kapatma yapılamaz.")
        döndür bu.yığın.çıkar()

    işlev değiştir(durum)
        eğer uzunluk(durum) == 0 ise
            hata_fırlat("Durum adı boş olamaz.")
        eğer uzunluk(bu.yığın) == 0 ise
            bu.yığın.ekle(durum)
        değilse
            bu.yığın[-1] = durum

    işlev içeriyor_mu(durum)
        döndür durum bu.yığın içinde

    işlev liste()
        döndür kopya(bu.yığın)

    işlev temizle()
        bu.yığın = []
