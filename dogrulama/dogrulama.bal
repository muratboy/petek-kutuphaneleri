# dogrulama — Yapılandırılmış girdi/şema doğrulama, Türkçe hata raporları, e-posta, URL, TCKN ve TR IBAN denetimi

_RAKAMLAR = "0123456789"
_YEREL_KARAKTERLER = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789._+-"
_ALAN_KARAKTERLER = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789.-"
_BOSLUKLAR = " \t\n\r"

işlev _rakam_degeri(ch)
    eğer ch == "0" ise
        döndür 0
    eğer ch == "1" ise
        döndür 1
    eğer ch == "2" ise
        döndür 2
    eğer ch == "3" ise
        döndür 3
    eğer ch == "4" ise
        döndür 4
    eğer ch == "5" ise
        döndür 5
    eğer ch == "6" ise
        döndür 6
    eğer ch == "7" ise
        döndür 7
    eğer ch == "8" ise
        döndür 8
    eğer ch == "9" ise
        döndür 9
    döndür -1

işlev boş_değil_mi(değer)
    döndür uzunluk(kırp(değer)) > 0
örnekler:
    boş_değil_mi("petek") == doğru
    boş_değil_mi("   ") == yanlış

işlev sadece_rakam_mı(değer)
    eğer uzunluk(değer) == 0 ise
        döndür yanlış
    her ch içinde değer
        eğer değil içerir_mi(_RAKAMLAR, ch) ise
            döndür yanlış
    döndür doğru
örnekler:
    sadece_rakam_mı("2026") == doğru
    sadece_rakam_mı("20a6") == yanlış
    sadece_rakam_mı("") == yanlış

işlev eposta_mı(değer)
    değişken m = kırp(değer)
    eğer uzunluk(m) < 5 veya uzunluk(m) > 254 ise
        döndür yanlış
    her ch içinde m
        eğer içerir_mi(_BOSLUKLAR, ch) ise
            döndür yanlış
    değişken parcalar = böl(m, "@")
    eğer uzunluk(parcalar) != 2 ise
        döndür yanlış
    değişken yerel = parcalar[0]
    değişken alan = parcalar[1]
    eğer uzunluk(yerel) == 0 veya uzunluk(yerel) > 64 ise
        döndür yanlış
    eğer yerel[0] == "." veya yerel[-1] == "." veya içerir_mi(yerel, "..") ise
        döndür yanlış
    her ch içinde yerel
        eğer değil içerir_mi(_YEREL_KARAKTERLER, ch) ise
            döndür yanlış
    eğer uzunluk(alan) < 3 veya alan[0] == "." veya alan[-1] == "." veya içerir_mi(alan, "..") ise
        döndür yanlış
    her ch içinde alan
        eğer değil içerir_mi(_ALAN_KARAKTERLER, ch) ise
            döndür yanlış
    değişken etiketler = böl(alan, ".")
    eğer uzunluk(etiketler) < 2 ise
        döndür yanlış
    her et içinde etiketler
        eğer uzunluk(et) == 0 veya et[0] == "-" veya et[-1] == "-" ise
            döndür yanlış
    döndür uzunluk(etiketler[-1]) >= 2
örnekler:
    eposta_mı("ornek@petek.dev") == doğru
    eposta_mı("hatali@@petek.dev") == yanlış
    eposta_mı("bosluk lu@petek.dev") == yanlış

işlev url_mi(değer)
    değişken m = kırp(değer)
    değişken govde = ""
    eğer başlar_mı(m, "https://") ise
        govde = m[8:]
    yoksa eğer başlar_mı(m, "http://") ise
        govde = m[7:]
    değilse
        döndür yanlış
    eğer uzunluk(govde) == 0 ise
        döndür yanlış
    her ch içinde m
        eğer içerir_mi(_BOSLUKLAR, ch) ise
            döndür yanlış
    değişken yol_parca = böl(govde, "/")
    değişken sunucu_port = yol_parca[0]
    eğer uzunluk(sunucu_port) == 0 ise
        döndür yanlış
    değişken sp = böl(sunucu_port, ":")
    eğer uzunluk(sp) > 2 ise
        döndür yanlış
    değişken sunucu = sp[0]
    eğer uzunluk(sp) == 2 ise
        eğer değil sadece_rakam_mı(sp[1]) ise
            döndür yanlış
    eğer sunucu == "localhost" ise
        döndür doğru
    eğer uzunluk(sunucu) < 3 veya sunucu[0] == "." veya sunucu[-1] == "." veya içerir_mi(sunucu, "..") ise
        döndür yanlış
    her ch içinde sunucu
        eğer değil içerir_mi(_ALAN_KARAKTERLER, ch) ise
            döndür yanlış
    değişken etiketler = böl(sunucu, ".")
    eğer uzunluk(etiketler) < 2 veya uzunluk(etiketler[-1]) < 2 ise
        döndür yanlış
    her et içinde etiketler
        eğer uzunluk(et) == 0 veya et[0] == "-" veya et[-1] == "-" ise
            döndür yanlış
    döndür doğru
örnekler:
    url_mi("https://petek.dev/belgeler") == doğru
    url_mi("http://localhost:8080") == doğru
    url_mi("ftp://ornek.com") == yanlış

işlev tckn_geçerli_mi(değer)
    değişken m = kırp(değer)
    eğer uzunluk(m) != 11 veya değil sadece_rakam_mı(m) ise
        döndür yanlış
    değişken d = []
    her ch içinde m
        d.ekle(_rakam_degeri(ch))
    eğer d[0] == 0 ise
        döndür yanlış
    değişken tek = d[0] + d[2] + d[4] + d[6] + d[8]
    değişken cift = d[1] + d[3] + d[5] + d[7]
    değişken hane10 = ((tek * 7 - cift) % 10 + 10) % 10
    eğer hane10 != d[9] ise
        döndür yanlış
    değişken ilk10 = 0
    değişken i = 0
    iken i < 10
        ilk10 += d[i]
        i += 1
    döndür ilk10 % 10 == d[10]
örnekler:
    tckn_geçerli_mi("10000000146") == doğru
    tckn_geçerli_mi("10000000147") == yanlış
    tckn_geçerli_mi("00000000146") == yanlış

işlev iban_tr_mi(değer)
    değişken temiz = büyük_harf(değiştir(kırp(değer), " ", ""))
    eğer uzunluk(temiz) != 26 ise
        döndür yanlış
    eğer değil başlar_mı(temiz, "TR") ise
        döndür yanlış
    değişken rakam_kismi = temiz[2:]
    eğer değil sadece_rakam_mı(rakam_kismi) ise
        döndür yanlış
    # ISO 7064 Mod 97-10: 'T'=29, 'R'=27 -> son 22 hane + "2927" + 2 kontrol hanesi
    değişken duzenli = temiz[4:] + "2927" + temiz[2:4]
    değişken kalan = 0
    her ch içinde duzenli
        kalan = (kalan * 10 + _rakam_degeri(ch)) % 97
    döndür kalan == 1
örnekler:
    iban_tr_mi("TR33 0006 1005 1978 6457 8413 26") == doğru
    iban_tr_mi("TR33 0006 1005 1978 6457 8413 27") == yanlış

kalıp AlanHatası:
    alan = ""
    mesaj = ""

    işlev kur(alan = "", mesaj = "")
        bu.alan = alan
        bu.mesaj = mesaj

kalıp Doğrulayıcı:
    hatalar = []

    işlev kur()
        bu.hatalar = []

    işlev geçerli_mi()
        döndür uzunluk(bu.hatalar) == 0

    işlev hata_sayısı()
        döndür uzunluk(bu.hatalar)

    işlev hata_ekle(alan, mesaj)
        bu.hatalar.ekle(AlanHatası(alan, mesaj))

    işlev temizle()
        bu.hatalar = []

    işlev alan_hataları(alan)
        değişken sonuc = []
        her h içinde bu.hatalar
            eğer h.alan == alan ise
                sonuc.ekle(h.mesaj)
        döndür sonuc

    işlev özet()
        eğer uzunluk(bu.hatalar) == 0 ise
            döndür "Doğrulama başarılı (hata yok)."
        değişken satirlar = []
        her h içinde bu.hatalar
            satirlar.ekle("- " + h.alan + ": " + h.mesaj)
        döndür birleştir(satirlar, "\n")

    işlev zorunlu_metin(alan, değer)
        eğer değil boş_değil_mi(değer) ise
            bu.hata_ekle(alan, "Bu alan boş bırakılamaz.")
            döndür yanlış
        döndür doğru

    işlev metin_uzunluk(alan, değer, en_az = 0, en_çok = -1)
        değişken n = uzunluk(değer)
        eğer n < en_az ise
            bu.hata_ekle(alan, "En az " + metin(en_az) + " karakter olmalı.")
            döndür yanlış
        eğer en_çok >= 0 ve n > en_çok ise
            bu.hata_ekle(alan, "En çok " + metin(en_çok) + " karakter olmalı.")
            döndür yanlış
        döndür doğru

    işlev seçenek(alan, değer, izinli)
        eğer değil (değer içinde izinli) ise
            bu.hata_ekle(alan, "Geçersiz seçenek: '" + değer + "'.")
            döndür yanlış
        döndür doğru

    işlev eposta(alan, değer)
        eğer değil eposta_mı(değer) ise
            bu.hata_ekle(alan, "Geçerli bir e-posta adresi olmalı.")
            döndür yanlış
        döndür doğru

    işlev url(alan, değer)
        eğer değil url_mi(değer) ise
            bu.hata_ekle(alan, "Geçerli bir http/https adresi olmalı.")
            döndür yanlış
        döndür doğru

    işlev tckn(alan, değer)
        eğer değil tckn_geçerli_mi(değer) ise
            bu.hata_ekle(alan, "Geçerli bir 11 haneli T.C. Kimlik Numarası olmalı.")
            döndür yanlış
        döndür doğru

    işlev iban_tr(alan, değer)
        eğer değil iban_tr_mi(değer) ise
            bu.hata_ekle(alan, "Geçerli bir Türkiye IBAN numarası olmalı.")
            döndür yanlış
        döndür doğru

    işlev tam_aralık(alan, değer, en_az, en_çok)
        eğer değer < en_az veya değer > en_çok ise
            bu.hata_ekle(alan, metin(en_az) + " ile " + metin(en_çok) + " arasında tam sayı olmalı.")
            döndür yanlış
        döndür doğru

    işlev gerçek_aralık(alan, değer, en_az, en_çok)
        değişken v = değer + 0.0
        eğer v < en_az + 0.0 veya v > en_çok + 0.0 ise
            bu.hata_ekle(alan, metin(en_az) + " ile " + metin(en_çok) + " arasında olmalı.")
            döndür yanlış
        döndür doğru

    işlev pozitif(alan, değer)
        eğer değer + 0.0 <= 0.0 ise
            bu.hata_ekle(alan, "Sıfırdan büyük olmalı.")
            döndür yanlış
        döndür doğru

    işlev liste_uzunluk(alan, liste_deger, en_az = 0, en_çok = -1)
        değişken n = uzunluk(liste_deger)
        eğer n < en_az ise
            bu.hata_ekle(alan, "En az " + metin(en_az) + " öğe içermeli.")
            döndür yanlış
        eğer en_çok >= 0 ve n > en_çok ise
            bu.hata_ekle(alan, "En çok " + metin(en_çok) + " öğe içermeli.")
            döndür yanlış
        döndür doğru

    işlev kural(alan, koşul, mesaj)
        eğer değil koşul ise
            bu.hata_ekle(alan, mesaj)
            döndür yanlış
        döndür doğru
