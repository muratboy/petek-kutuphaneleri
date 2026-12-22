# komut_satiri — Komut satırı argüman/bayrak ayrıştırıcı ve otomatik Türkçe --yardım üretici

işlev _tam_cevir(deger, etiket)
    değişken m = kırp(deger)
    eğer uzunluk(m) == 0 ise
        hata_fırlat("'" + etiket + "' için tam sayı bekleniyordu, boş değer verildi.")
    değişken i = 0
    değişken isaret = 1
    eğer m[0] == "-" ise
        isaret = -1
        i = 1
    yoksa eğer m[0] == "+" ise
        i = 1
    eğer i >= uzunluk(m) ise
        hata_fırlat("'" + etiket + "' için geçersiz tam sayı: '" + deger + "'")
    değişken sonuc = 0
    iken i < uzunluk(m)
        değişken ch = m[i]
        değişken r = -1
        eğer ch == "0" ise
            r = 0
        yoksa eğer ch == "1" ise
            r = 1
        yoksa eğer ch == "2" ise
            r = 2
        yoksa eğer ch == "3" ise
            r = 3
        yoksa eğer ch == "4" ise
            r = 4
        yoksa eğer ch == "5" ise
            r = 5
        yoksa eğer ch == "6" ise
            r = 6
        yoksa eğer ch == "7" ise
            r = 7
        yoksa eğer ch == "8" ise
            r = 8
        yoksa eğer ch == "9" ise
            r = 9
        eğer r < 0 ise
            hata_fırlat("'" + etiket + "' için geçersiz tam sayı: '" + deger + "'")
        sonuc = sonuc * 10 + r
        i += 1
    döndür isaret * sonuc

kalıp _ArgTanım:
    tür = ""
    ad = ""
    kısa = ""
    varsayılan = ""
    zorunlu = yanlış
    açıklama = ""

    işlev kur(tür = "", ad = "", kısa = "", varsayılan = "", zorunlu = yanlış, açıklama = "")
        bu.tür = tür
        bu.ad = ad
        bu.kısa = kısa
        bu.varsayılan = varsayılan
        bu.zorunlu = zorunlu
        bu.açıklama = açıklama

kalıp Sonuç:
    bayraklar = {}
    seçenekler = {}
    konumsal_adlı = {}
    konumsal = []
    yardım_istendi = yanlış

    işlev kur()
        bu.bayraklar = {}
        bu.seçenekler = {}
        bu.konumsal_adlı = {}
        bu.konumsal = [""]
        bu.konumsal.çıkar()
        bu.yardım_istendi = yanlış

    işlev bayrak_mı(ad)
        eğer ad içinde bu.bayraklar ise
            döndür bu.bayraklar[ad]
        döndür yanlış

    işlev seçenek_al(ad, varsayılan = "")
        eğer ad içinde bu.seçenekler ise
            döndür bu.seçenekler[ad]
        döndür varsayılan

    işlev tam_seçenek(ad, varsayılan = 0)
        eğer değil (ad içinde bu.seçenekler) veya uzunluk(kırp(bu.seçenekler[ad])) == 0 ise
            döndür varsayılan
        döndür _tam_cevir(bu.seçenekler[ad], ad)

    işlev gerçek_seçenek(ad, varsayılan = 0.0)
        eğer değil (ad içinde bu.seçenekler) veya uzunluk(kırp(bu.seçenekler[ad])) == 0 ise
            döndür varsayılan + 0.0
        döndür sayı(bu.seçenekler[ad]) + 0.0

    işlev konumsal_al(ad, varsayılan = "")
        eğer ad içinde bu.konumsal_adlı ise
            döndür bu.konumsal_adlı[ad]
        döndür varsayılan

    işlev fazladan()
        döndür kopya(bu.konumsal)

kalıp Ayrıştırıcı:
    program = ""
    açıklama = ""
    tanımlar = []
    uzun_bayrak = {}
    kısa_bayrak = {}
    uzun_seçenek = {}
    kısa_seçenek = {}

    işlev kur(program = "uygulama", açıklama = "")
        bu.program = program
        bu.açıklama = açıklama
        bu.tanımlar = [_ArgTanım()]
        bu.tanımlar.çıkar()
        bu.uzun_bayrak = {}
        bu.kısa_bayrak = {}
        bu.uzun_seçenek = {}
        bu.kısa_seçenek = {}

    işlev bayrak_ekle(ad, kısa = "", açıklama = "")
        eğer uzunluk(ad) == 0 ise
            hata_fırlat("Bayrak adı boş olamaz.")
        bu.tanımlar.ekle(_ArgTanım("bayrak", ad, kısa, "", yanlış, açıklama))
        bu.uzun_bayrak[ad] = ad
        eğer uzunluk(kısa) > 0 ise
            bu.kısa_bayrak[kısa] = ad

    işlev seçenek_ekle(ad, kısa = "", varsayılan = "", zorunlu = yanlış, açıklama = "")
        eğer uzunluk(ad) == 0 ise
            hata_fırlat("Seçenek adı boş olamaz.")
        bu.tanımlar.ekle(_ArgTanım("secenek", ad, kısa, varsayılan, zorunlu, açıklama))
        bu.uzun_seçenek[ad] = ad
        eğer uzunluk(kısa) > 0 ise
            bu.kısa_seçenek[kısa] = ad

    işlev konumsal_ekle(ad, varsayılan = "", zorunlu = doğru, açıklama = "")
        eğer uzunluk(ad) == 0 ise
            hata_fırlat("Konumsal argüman adı boş olamaz.")
        bu.tanımlar.ekle(_ArgTanım("konumsal", ad, "", varsayılan, zorunlu, açıklama))

    işlev ayrıştır(argümanlar)
        değişken s = Sonuç()
        değişken verilen_secenek = {}
        her t içinde bu.tanımlar
            eğer t.tür == "bayrak" ise
                s.bayraklar[t.ad] = yanlış
            yoksa eğer t.tür == "secenek" ise
                s.seçenekler[t.ad] = t.varsayılan
        değişken i = 0
        değişken n = uzunluk(argümanlar)
        değişken yalniz_konumsal = yanlış
        iken i < n
            değişken a = argümanlar[i]
            eğer yalniz_konumsal ise
                s.konumsal.ekle(a)
                i += 1
                devam
            eğer a == "--" ise
                yalniz_konumsal = doğru
                i += 1
                devam
            eğer a == "--yardım" veya a == "--yardim" veya a == "-h" veya a == "--help" ise
                s.yardım_istendi = doğru
                döndür s
            eğer başlar_mı(a, "--") ve uzunluk(a) > 2 ise
                değişken govde = a[2:]
                değişken esit_parca = böl(govde, "=")
                değişken ad = esit_parca[0]
                değişken deger_var = uzunluk(esit_parca) > 1
                eğer ad içinde bu.uzun_bayrak ise
                    eğer deger_var ise
                        hata_fırlat("'--" + ad + "' bayrağı değer almaz.")
                    s.bayraklar[ad] = doğru
                    i += 1
                    devam
                eğer ad içinde bu.uzun_seçenek ise
                    eğer deger_var ise
                        değişken birlesik = birleştir(esit_parca[1:], "=")
                        s.seçenekler[ad] = birlesik
                        verilen_secenek[ad] = doğru
                        i += 1
                        devam
                    eğer i + 1 >= n ise
                        hata_fırlat("'--" + ad + "' seçeneği için değer bekleniyordu.")
                    s.seçenekler[ad] = argümanlar[i + 1]
                    verilen_secenek[ad] = doğru
                    i += 2
                    devam
                hata_fırlat("Bilinmeyen seçenek: '--" + ad + "'")
            eğer başlar_mı(a, "-") ve uzunluk(a) > 1 ise
                değişken kisa = a[1:]
                eğer kisa içinde bu.kısa_bayrak ise
                    s.bayraklar[bu.kısa_bayrak[kisa]] = doğru
                    i += 1
                    devam
                eğer kisa içinde bu.kısa_seçenek ise
                    eğer i + 1 >= n ise
                        hata_fırlat("'-" + kisa + "' seçeneği için değer bekleniyordu.")
                    değişken hedef = bu.kısa_seçenek[kisa]
                    s.seçenekler[hedef] = argümanlar[i + 1]
                    verilen_secenek[hedef] = doğru
                    i += 2
                    devam
                # Kısa bayrak grubu (ör. -vq)
                değişken hepsi_bayrak = doğru
                her ch içinde kisa
                    eğer değil (ch içinde bu.kısa_bayrak) ise
                        hepsi_bayrak = yanlış
                        kır
                eğer hepsi_bayrak ise
                    her ch içinde kisa
                        s.bayraklar[bu.kısa_bayrak[ch]] = doğru
                    i += 1
                    devam
                hata_fırlat("Bilinmeyen kısa seçenek: '-" + kisa + "'")
            s.konumsal.ekle(a)
            i += 1
        # Zorunlu seçenek ve konumsal argüman eşleme
        değişken k_idx = 0
        her t içinde bu.tanımlar
            eğer t.tür == "secenek" ise
                eğer t.zorunlu ve değil (t.ad içinde verilen_secenek) ise
                    hata_fırlat("Zorunlu seçenek eksik: '--" + t.ad + "'")
            yoksa eğer t.tür == "konumsal" ise
                eğer k_idx < uzunluk(s.konumsal) ise
                    s.konumsal_adlı[t.ad] = s.konumsal[k_idx]
                yoksa eğer t.zorunlu ise
                    hata_fırlat("Zorunlu argüman eksik: <" + t.ad + ">")
                değilse
                    s.konumsal_adlı[t.ad] = t.varsayılan
                k_idx += 1
        döndür s

    işlev yardım_metni()
        değişken sec_var = yanlış
        değişken kon_var = yanlış
        her t içinde bu.tanımlar
            eğer t.tür == "bayrak" veya t.tür == "secenek" ise
                sec_var = doğru
            yoksa eğer t.tür == "konumsal" ise
                kon_var = doğru
        değişken kullanim = "Kullanım: " + bu.program
        eğer sec_var ise
            kullanim = kullanim + " [SEÇENEKLER]"
        her t içinde bu.tanımlar
            eğer t.tür == "konumsal" ise
                eğer t.zorunlu ise
                    kullanim = kullanim + " <" + t.ad + ">"
                değilse
                    kullanim = kullanim + " [" + t.ad + "]"
        değişken satirlar = [kullanim]
        eğer uzunluk(bu.açıklama) > 0 ise
            satirlar.ekle("")
            satirlar.ekle(bu.açıklama)
        eğer kon_var ise
            satirlar.ekle("")
            satirlar.ekle("Argümanlar:")
            her t içinde bu.tanımlar
                eğer t.tür == "konumsal" ise
                    değişken ek = t.zorunlu ise "" yoksa (" (varsayılan: " + t.varsayılan + ")")
                    satirlar.ekle("  " + t.ad + "  " + t.açıklama + ek)
        satirlar.ekle("")
        satirlar.ekle("Seçenekler:")
        her t içinde bu.tanımlar
            eğer t.tür == "bayrak" ise
                değişken etiket = "--" + t.ad
                eğer uzunluk(t.kısa) > 0 ise
                    etiket = "-" + t.kısa + ", " + etiket
                satirlar.ekle("  " + etiket + "  " + t.açıklama)
        her t içinde bu.tanımlar
            eğer t.tür == "secenek" ise
                değişken etiket = "--" + t.ad + " <değer>"
                eğer uzunluk(t.kısa) > 0 ise
                    etiket = "-" + t.kısa + ", " + etiket
                değişken ek = ""
                eğer t.zorunlu ise
                    ek = " (zorunlu)"
                yoksa eğer uzunluk(t.varsayılan) > 0 ise
                    ek = " (varsayılan: " + t.varsayılan + ")"
                satirlar.ekle("  " + etiket + "  " + t.açıklama + ek)
        satirlar.ekle("  -h, --yardım  Bu yardım metnini gösterir")
        döndür birleştir(satirlar, "\n")

işlev komut_satırını_böl(komut)
    değişken parcalar = []
    değişken mevcut = ""
    değişken tirnak = ""
    değişken token_var = yanlış
    değişken i = 0
    değişken n = uzunluk(komut)
    iken i < n
        değişken ch = komut[i]
        eğer uzunluk(tirnak) > 0 ise
            eğer ch == "\\" ve i + 1 < n ise
                mevcut = mevcut + komut[i + 1]
                i += 2
                devam
            eğer ch == tirnak ise
                tirnak = ""
                i += 1
                devam
            mevcut = mevcut + ch
            i += 1
            devam
        eğer ch == " " veya ch == "\t" veya ch == "\n" ise
            eğer token_var ise
                parcalar.ekle(mevcut)
                mevcut = ""
                token_var = yanlış
            i += 1
            devam
        eğer ch == "\"" veya ch == "'" ise
            tirnak = ch
            token_var = doğru
            i += 1
            devam
        mevcut = mevcut + ch
        token_var = doğru
        i += 1
    eğer uzunluk(tirnak) > 0 ise
        hata_fırlat("Kapanmamış tırnak işareti.")
    eğer token_var ise
        parcalar.ekle(mevcut)
    döndür parcalar
örnekler:
    komut_satırını_böl("--ad \"İstanbul Raporu\" -n 5") == ["--ad", "İstanbul Raporu", "-n", "5"]
    komut_satırını_böl("a 'b c' d") == ["a", "b c", "d"]
