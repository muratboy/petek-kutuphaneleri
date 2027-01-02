kullan "metin_farki" mf olarak

işlev _hata_verir_mi(is)
    dene
        is()
    yakala h
        doğrula(değil içerir_mi(h, "Beklenmeyen iç hata"), "İç hata olmamalı: " + h)
        döndür doğru
    döndür yanlış

işlev test_liste_satir_ve_sozcuk_farki()
    adimlar = mf.liste_farkı(["a", "b", "c", "d"], ["a", "x", "c", "d", "e"])
    oz = mf.fark_özeti(adimlar)
    doğrula(oz.eşit == 3 ve oz.silinen == 1 ve oz.eklenen == 2 ve oz.değişti_mi, "Fark özeti doğru saymalı.")

    sf = mf.sözcük_farkı("hızlı kahverengi tilki", "hızlı kızıl tilki")
    soz = mf.fark_özeti(sf)
    doğrula(soz.eşit == 2 ve soz.silinen == 1 ve soz.eklenen == 1, "Sözcük farkı doğru olmalı.")

    doğrula(mf.benzerlik_oranı("a\nb\n", "a\nb\n") == 1.0, "Aynı metinler 1.0 olmalı.")
    doğrula(mf.benzerlik_oranı("a\nb\n", "a\nc\n") == 0.5, "Yarı eşleşen metin 0.5 olmalı.")
    doğrula(mf.benzerlik_oranı("", "") == 1.0, "İki boş metin 1.0 olmalı.")

işlev test_birlesik_fark_ve_yama_uygula()
    eski = "satir 1\nsatir 2\nsatir 3\nsatir 4\nsatir 5\nsatir 6\nsatir 7\nsatir 8\nsatir 9\nsatir 10\n"
    yeni = "satir 1\nsatir 2 degisti\nsatir 3\nsatir 4\nsatir 5\nsatir 6\nsatir 7\nsatir 8\nsatir 9\neklendi\nsatir 10\n"

    # Özdeş metinlerde fark boş olmalı
    doğrula(mf.birleşik_fark(eski, eski) == "", "Özdeş metinlerde birleşik fark boş olmalı.")

    yama = mf.birleşik_fark(eski, yeni, eski_ad: "eski.txt", yeni_ad: "yeni.txt", bağlam: 2)
    doğrula(içerir_mi(yama, "--- eski.txt") ve içerir_mi(yama, "+++ yeni.txt"), "Dosya başlıkları bulunmalı.")
    doğrula(içerir_mi(yama, "-satir 2") ve içerir_mi(yama, "+satir 2 degisti") ve içerir_mi(yama, "+eklendi"), "Değişiklik satırları bulunmalı.")

    uygulanan = mf.yama_uygula(eski, yama)
    doğrula(uygulanan == yeni, "Çok bloklu yama yeni metni birebir üretmeli.")

işlev test_uc_durumlar_ve_yama_hatalari()
    # Boştan doluya ve doludan boşa yama
    y1 = mf.birleşik_fark("", "bir\niki\n")
    doğrula(mf.yama_uygula("", y1) == "bir\niki\n", "Boş dosyaya ekleme yaması çalışmalı.")

    y2 = mf.birleşik_fark("bir\niki\n", "")
    doğrula(mf.yama_uygula("bir\niki\n", y2) == "", "Tüm satırları silme yaması çalışmalı.")

    # Bağlam uyuşmazlığı reddedilmeli
    y3 = mf.birleşik_fark("a\nb\nc\n", "a\nB\nc\n", bağlam: 1)
    doğrula(_hata_verir_mi(() => mf.yama_uygula("a\nX\nc\n", y3)), "Uyuşmayan silme satırı hata vermeli.")
    doğrula(_hata_verir_mi(() => mf.yama_uygula("Z\nb\nc\n", y3)), "Uyuşmayan bağlam satırı hata vermeli.")
    doğrula(_hata_verir_mi(() => mf.birleşik_fark("a\n", "b\n", bağlam: -1)), "Negatif bağlam reddedilmeli.")
