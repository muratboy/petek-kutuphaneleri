# olay_veriyolu — Yayınla/abone-ol (pub/sub) olay veriyolu ve ertelenmiş olay kuyruğu

işlev _bos_dinleyici(veri)
    boş

kalıp _Abonelik:
    id = 0
    olay = ""
    dinleyici = _bos_dinleyici
    tek_sefer = yanlış
    etkin = doğru

kalıp _KuyrukOlayı:
    olay = ""
    veri = ""

kalıp OlayVeriyolu:
    abonelikler = []
    kuyruk = []
    geçmiş = []
    en_fazla_geçmiş = 64
    sonraki_id = 1
    yayın_sayısı = 0

    işlev kur(en_fazla_geçmiş = 64)
        eğer en_fazla_geçmiş < 0 ise
            hata_fırlat("en_fazla_geçmiş negatif olamaz.")
        bu.abonelikler = []
        bu.kuyruk = []
        bu.geçmiş = []
        bu.en_fazla_geçmiş = en_fazla_geçmiş
        bu.sonraki_id = 1
        bu.yayın_sayısı = 0

    işlev _ekle(olay, dinleyici, tek_sefer)
        eğer uzunluk(olay) == 0 ise
            hata_fırlat("Olay adı boş olamaz.")
        değişken id = bu.sonraki_id
        bu.sonraki_id += 1
        değişken ab = _Abonelik(id, olay, dinleyici, tek_sefer, doğru)
        bu.abonelikler.ekle(ab)
        döndür id

    işlev abone_ol(olay, dinleyici)
        döndür bu._ekle(olay, dinleyici, yanlış)

    işlev bir_kez(olay, dinleyici)
        döndür bu._ekle(olay, dinleyici, doğru)

    işlev abonelik_iptal(abonelik_id)
        değişken bulundu = yanlış
        her ab içinde bu.abonelikler
            eğer ab.id == abonelik_id ve ab.etkin ise
                ab.etkin = yanlış
                bulundu = doğru
        eğer bulundu ise
            bu._temizle_pasif()
        döndür bulundu

    işlev _temizle_pasif()
        değişken yeni = []
        her ab içinde bu.abonelikler
            eğer ab.etkin ise
                yeni.ekle(ab)
        bu.abonelikler = yeni

    işlev olay_temizle(olay)
        değişken kalan = []
        her ab içinde bu.abonelikler
            eğer ab.olay != olay ise
                kalan.ekle(ab)
        bu.abonelikler = kalan

    işlev tümünü_temizle()
        bu.abonelikler = []
        bu.kuyruk = []

    işlev dinleyici_sayısı(olay)
        değişken adet = 0
        her ab içinde bu.abonelikler
            eğer ab.etkin ve (ab.olay == olay veya ab.olay == "*") ise
                adet += 1
        döndür adet

    işlev yayınla(olay, veri = "")
        eğer uzunluk(olay) == 0 ise
            hata_fırlat("Olay adı boş olamaz.")
        bu.yayın_sayısı += 1
        eğer bu.en_fazla_geçmiş > 0 ise
            bu.geçmiş.ekle([olay, veri])
            eğer uzunluk(bu.geçmiş) > bu.en_fazla_geçmiş ise
                bu.geçmiş = bu.geçmiş[uzunluk(bu.geçmiş) - bu.en_fazla_geçmiş:]

        # Anlık görüntü üzerinde gez: dinleyici yeni abonelik ekler/silerse güvenli kalır
        değişken hedefler = []
        her ab içinde bu.abonelikler
            eğer ab.etkin ve (ab.olay == olay veya ab.olay == "*") ise
                hedefler.ekle(ab)

        değişken cagrildi = 0
        değişken pasif_var = yanlış
        her ab içinde hedefler
            eğer değil ab.etkin ise
                devam
            eğer ab.tek_sefer ise
                ab.etkin = yanlış
                pasif_var = doğru
            değişken fn = ab.dinleyici
            fn(veri)
            cagrildi += 1

        eğer pasif_var ise
            bu._temizle_pasif()
        döndür cagrildi

    işlev kuyruğa_al(olay, veri = "")
        eğer uzunluk(olay) == 0 ise
            hata_fırlat("Olay adı boş olamaz.")
        bu.kuyruk.ekle(_KuyrukOlayı(olay, veri))

    işlev bekleyen_sayısı()
        döndür uzunluk(bu.kuyruk)

    işlev kuyruğu_işle()
        değişken islenen = 0
        uzunluk(bu.kuyruk) > 0 iken
            değişken parti = bu.kuyruk
            bu.kuyruk = []
            her o içinde parti
                bu.yayınla(o.olay, o.veri)
                islenen += 1
        döndür islenen

işlev olay_biçimle(olay, veri = "")
    eğer uzunluk(veri) == 0 ise
        döndür olay
    döndür "{olay}: {veri}"
örnekler:
    olay_biçimle("puan", "100") == "puan: 100"
    olay_biçimle("basla") == "basla"
