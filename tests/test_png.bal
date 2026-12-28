kullan "png" pg olarak
kullan "goruntu_isleme" gi olarak

işlev _hata_verir_mi(is)
    dene
        is()
    yakala h
        doğrula(değil içerir_mi(h, "Beklenmeyen iç hata"), "İç hata olmamalı: " + h)
        döndür doğru
    döndür yanlış

# Python/Pillow ile doğrulanmış sabit PNG vektörleri
sabit _P_G2 = [137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 13, 73, 72, 68, 82, 0, 0, 0, 4, 0, 0, 0, 1, 2, 0, 0, 0, 0, 150, 231, 72, 176, 0, 0, 0, 2, 116, 69, 83, 116, 104, 105, 162, 104, 97, 222, 0, 0, 0, 10, 73, 68, 65, 84, 120, 156, 99, 144, 6, 0, 0, 29, 0, 28, 142, 244, 245, 33, 0, 0, 0, 0, 73, 69, 78, 68, 174, 66, 96, 130]
sabit _P_G16 = [137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 13, 73, 72, 68, 82, 0, 0, 0, 2, 0, 0, 0, 1, 16, 0, 0, 0, 0, 129, 217, 252, 21, 0, 0, 0, 13, 73, 68, 65, 84, 120, 156, 99, 96, 100, 250, 247, 31, 0, 3, 10, 2, 1, 181, 106, 206, 216, 0, 0, 0, 0, 73, 69, 78, 68, 174, 66, 96, 130]
sabit _P_RGBA16 = [137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 13, 73, 72, 68, 82, 0, 0, 0, 2, 0, 0, 0, 1, 16, 6, 0, 0, 0, 164, 178, 163, 201, 0, 0, 0, 25, 73, 68, 65, 84, 120, 156, 99, 224, 74, 22, 137, 144, 243, 213, 112, 50, 98, 180, 97, 114, 99, 14, 96, 1, 0, 25, 117, 2, 189, 209, 100, 149, 105, 0, 0, 0, 0, 73, 69, 78, 68, 174, 66, 96, 130]
sabit _P_PAL4 = [137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 13, 73, 72, 68, 82, 0, 0, 0, 3, 0, 0, 0, 1, 4, 3, 0, 0, 0, 233, 206, 9, 135, 0, 0, 0, 9, 80, 76, 84, 69, 255, 0, 0, 0, 255, 0, 0, 0, 255, 45, 74, 205, 138, 0, 0, 0, 2, 116, 82, 78, 83, 0, 128, 155, 43, 78, 24, 0, 0, 0, 11, 73, 68, 65, 84, 120, 156, 99, 96, 84, 0, 0, 0, 37, 0, 34, 122, 38, 240, 2, 0, 0, 0, 0, 73, 69, 78, 68, 174, 66, 96, 130]
sabit _P_GT = [137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 13, 73, 72, 68, 82, 0, 0, 0, 2, 0, 0, 0, 1, 8, 0, 0, 0, 0, 209, 73, 32, 86, 0, 0, 0, 2, 116, 82, 78, 83, 0, 50, 190, 68, 156, 184, 0, 0, 0, 11, 73, 68, 65, 84, 120, 156, 99, 48, 58, 1, 0, 1, 47, 0, 251, 117, 241, 111, 26, 0, 0, 0, 0, 73, 69, 78, 68, 174, 66, 96, 130]
sabit _P_GA = [137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 13, 73, 72, 68, 82, 0, 0, 0, 2, 0, 0, 0, 1, 8, 4, 0, 0, 0, 94, 43, 183, 1, 0, 0, 0, 13, 73, 68, 65, 84, 120, 156, 99, 224, 58, 33, 167, 1, 0, 2, 233, 1, 25, 131, 216, 127, 34, 0, 0, 0, 0, 73, 69, 78, 68, 174, 66, 96, 130]
sabit _P_A7 = [137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 13, 73, 72, 68, 82, 0, 0, 0, 3, 0, 0, 0, 3, 8, 6, 0, 0, 1, 33, 47, 133, 41, 0, 0, 0, 50, 73, 68, 65, 84, 120, 156, 99, 96, 96, 96, 224, 103, 50, 10, 168, 240, 102, 152, 246, 33, 227, 240, 9, 135, 7, 255, 25, 37, 53, 108, 116, 153, 128, 188, 45, 12, 222, 21, 91, 50, 83, 22, 124, 104, 175, 61, 161, 179, 20, 0, 38, 29, 16, 175, 18, 99, 210, 188, 0, 0, 0, 0, 73, 69, 78, 68, 174, 66, 96, 130]
sabit _P_A7_BEKLENEN = [0, 0, 0, 15, 25, 40, 60, 45, 50, 80, 120, 75, 75, 120, 180, 105, 100, 160, 240, 135, 125, 200, 44, 165, 150, 240, 104, 195, 175, 24, 164, 225, 200, 64, 224, 255]
sabit _P_META = [137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 13, 73, 72, 68, 82, 0, 0, 0, 1, 0, 0, 0, 1, 8, 2, 0, 0, 0, 144, 119, 83, 222, 0, 0, 0, 5, 116, 69, 88, 116, 65, 0, 98, 105, 114, 142, 70, 12, 176, 0, 0, 0, 14, 122, 84, 88, 116, 90, 0, 0, 120, 156, 203, 204, 206, 4, 0, 2, 125, 1, 62, 230, 187, 17, 176, 0, 0, 0, 20, 105, 84, 88, 116, 73, 0, 1, 0, 116, 114, 0, 0, 120, 156, 59, 188, 231, 240, 114, 0, 7, 113, 2, 234, 149, 214, 192, 79, 0, 0, 0, 12, 73, 68, 65, 84, 120, 156, 99, 96, 231, 224, 4, 0, 0, 50, 0, 25, 143, 228, 29, 6, 0, 0, 0, 0, 73, 69, 78, 68, 174, 66, 96, 130]
sabit _P_CRIT = [137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 13, 73, 72, 68, 82, 0, 0, 0, 1, 0, 0, 0, 1, 8, 2, 0, 0, 0, 144, 119, 83, 222, 0, 0, 0, 1, 65, 98, 67, 100, 120, 31, 13, 221, 88, 0, 0, 0, 12, 73, 68, 65, 84, 120, 156, 99, 96, 100, 98, 6, 0, 0, 14, 0, 7, 215, 111, 228, 120, 0, 0, 0, 0, 73, 69, 78, 68, 174, 66, 96, 130]
sabit _P_FAZLA_IDAT = [137, 80, 78, 71, 13, 10, 26, 10, 0, 0, 0, 13, 73, 72, 68, 82, 0, 0, 0, 2, 0, 0, 0, 2, 8, 2, 0, 0, 0, 253, 212, 154, 115, 0, 0, 0, 11, 73, 68, 65, 84, 120, 156, 99, 96, 192, 4, 0, 0, 20, 0, 1, 125, 254, 30, 238, 0, 0, 0, 0, 73, 69, 78, 68, 174, 66, 96, 130]

işlev _hata_metni(is)
    dene
        is()
    yakala h
        doğrula(değil içerir_mi(h, "Beklenmeyen iç hata"), "İç hata olmamalı: " + h)
        döndür h
    doğrula(yanlış, "Hata bekleniyordu ama atılmadı.")
    döndür ""

işlev test_kodla_coz_gidis_donus()
    rgb = gi.görüntü(4, 3, 3, [
        10, 20, 30, 40, 50, 60, 70, 80, 90, 100, 110, 120,
        15, 25, 35, 45, 55, 65, 75, 85, 95, 105, 115, 125,
        255, 0, 128, 12, 34, 56, 78, 90, 11, 220, 230, 240
    ])
    kod = pg.png_kodla(rgb, 6, {"Kaynak": "test", "Aciklama": "Türkçe başlık"})
    geri = pg.png_çöz(kod)
    doğrula(geri.genişlik == 4 ve geri.yükseklik == 3 ve geri.kanal == 3, "RGB boyut ve kanal korunmalı.")
    doğrula(geri.veri == rgb.veri, "RGB pikselleri birebir dönmeli.")

    bilgi = pg.png_bilgi(kod)
    doğrula(bilgi.genişlik == 4 ve bilgi.yükseklik == 3 ve bilgi.bit_derinliği == 8 ve bilgi.renk_türü == 2 ve değil bilgi.geçişli, "RGB IHDR bilgisi doğru olmalı.")
    doğrula(bilgi.metinler["Kaynak"] == "test" ve bilgi.metinler["Aciklama"] == "Türkçe başlık", "tEXt ve iTXt metinleri okunmalı.")

    rgba = gi.görüntü(3, 2, 4, [
        255, 0, 0, 0, 0, 255, 0, 128, 0, 0, 255, 255,
        10, 20, 30, 40, 50, 60, 70, 80, 90, 100, 110, 120
    ])
    kod_a = pg.png_kodla(rgba, 6)
    geri_a = pg.png_çöz(kod_a)
    doğrula(geri_a.kanal == 4 ve geri_a.veri == rgba.veri, "RGBA gidiş-dönüş tutmalı.")

işlev test_renk_turleri_derinlikler_ve_adam7()
    # 2-bit gri + bilinmeyen ek parça (tESt) atlama
    g2 = pg.png_çöz(_P_G2)
    doğrula(g2.kanal == 3 ve g2.veri == [0, 0, 0, 85, 85, 85, 170, 170, 170, 255, 255, 255], "2-bit gri doğru ölçeklenmeli.")

    # 16-bit gri ve 16-bit RGBA (üst bayt kuralı)
    g16 = pg.png_çöz(_P_G16)
    doğrula(g16.kanal == 3 ve g16.veri == [1, 1, 1, 254, 254, 254], "16-bit gri üst baytla 8 bite inmeli.")
    rgba16 = pg.png_çöz(_P_RGBA16)
    doğrula(rgba16.kanal == 4 ve rgba16.veri == [10, 20, 30, 40, 50, 60, 70, 80], "16-bit RGBA üst baytla 8 bite inmeli.")

    # 4-bit palet + tRNS
    pal = pg.png_çöz(_P_PAL4)
    doğrula(pal.kanal == 4 ve pal.veri == [255, 0, 0, 0, 0, 255, 0, 128, 0, 0, 255, 255], "Palet + tRNS RGBA olmalı.")

    # 8-bit gri + tRNS ve gri+alfa (renk türü 4)
    gt = pg.png_çöz(_P_GT)
    doğrula(gt.kanal == 4 ve gt.veri == [50, 50, 50, 0, 200, 200, 200, 255], "Gri + tRNS saydamlığı uygulamalı.")
    ga = pg.png_çöz(_P_GA)
    doğrula(ga.kanal == 4 ve ga.veri == [10, 10, 10, 200, 30, 30, 30, 40], "Gri + alfa (tür 4) RGBA olmalı.")

    # Adam7 geçişli 3x3 RGBA
    a7 = pg.png_çöz(_P_A7)
    b7 = pg.png_bilgi(_P_A7)
    doğrula(b7.geçişli ve a7.genişlik == 3 ve a7.yükseklik == 3 ve a7.veri == _P_A7_BEKLENEN, "Adam7 geçişli PNG doğru çözülmeli.")

    # tEXt + zTXt + sıkıştırılmış iTXt
    bm = pg.png_bilgi(_P_META)
    doğrula(bm.metinler["A"] == "bir" ve bm.metinler["Z"] == "iki" ve bm.metinler["I"] == "üç", "tEXt/zTXt/iTXt okunmalı.")

işlev test_bilgi_piksel_denetimi_atlanabilir()
    kod = pg.png_kodla(gi.görüntü(2, 1, 3, [1, 2, 3, 4, 5, 6]), 6, {"not": "bal"})
    hizli = pg.png_bilgi(kod, piksel_denetle: yanlış)
    doğrula(hizli.genişlik == 2 ve hizli.yükseklik == 1 ve hizli.metinler["not"] == "bal", "Üst veri aynı okunmalı.")

    # Sondan: IEND 12 bayt, ondan önce IDAT'ın 4 baytlık CRC'si
    piksel_bozuk = kod[:]
    piksel_bozuk[uzunluk(kod) - 14] = bit_özel_veya(piksel_bozuk[uzunluk(kod) - 14], 1)
    doğrula(_hata_verir_mi(() => pg.png_bilgi(piksel_bozuk)), "Varsayılan, bozuk IDAT'ı reddetmeli.")
    doğrula(pg.png_bilgi(piksel_bozuk, yanlış).metinler["not"] == "bal", "Atlanan IDAT denetlenmemeli.")

    ust_bozuk = kod[:]
    ust_bozuk[30] = bit_özel_veya(ust_bozuk[30], 1)
    doğrula(_hata_verir_mi(() => pg.png_bilgi(ust_bozuk, yanlış)), "Öteki parçaların CRC'si her zaman denetlenmeli.")
    doğrula(_hata_verir_mi(() => pg.png_bilgi(kod[0 : uzunluk(kod) - 12], yanlış)), "Yarım dosya reddedilmeli.")

işlev test_hatalar_ve_dosya_yazma()
    doğrula(_hata_verir_mi(() => pg.png_çöz([0, 1, 2, 3])), "Kısa/bozuk imza reddedilmeli.")
    doğrula(_hata_verir_mi(() => pg.png_çöz(_P_CRIT)), "Bilinmeyen zorunlu parça reddedilmeli.")

    bozuk_crc = _P_G2[:]
    bozuk_crc[20] = bit_özel_veya(bozuk_crc[20], 1)
    doğrula(_hata_verir_mi(() => pg.png_çöz(bozuk_crc)), "Bozuk CRC reddedilmeli.")
    doğrula(_hata_verir_mi(() => pg.png_çöz(_P_G2[0 : 40])), "Yarım kesilmiş PNG reddedilmeli.")
    doğrula(_hata_verir_mi(() => pg.png_kodla(gi.görüntü(1, 1, 1, [128]))), "Tek kanallı görüntü png_kodla'da reddedilmeli.")

    # png_yaz ve png_oku dosya gidiş-dönüşü + üstüne güvenli yazma
    yol = "_test_petek_png_gecici.png"
    g1 = gi.görüntü(2, 1, 3, [1, 2, 3, 4, 5, 6])
    g2 = gi.görüntü(2, 1, 4, [9, 8, 7, 6, 5, 4, 3, 2])
    dene
        pg.png_yaz(yol, g1, 6, {"not": "ilk"})
        o1 = pg.png_oku(yol)
        doğrula(o1.veri == g1.veri, "png_yaz -> png_oku tutmalı.")
        pg.png_yaz(yol, g2, 6, {"not": "ikinci"})
        o2 = pg.png_oku(yol)
        doğrula(o2.kanal == 4 ve o2.veri == g2.veri, "Üstüne yazma temiz tamamlanmalı.")
    yakala h
        eğer dosya_var_mı(yol) ise
            dosya_sil(yol)
        hata_fırlat(h)
    eğer dosya_var_mı(yol) ise
        dosya_sil(yol)

işlev test_metin_anahtari_latin1_ve_fazla_idat()
    g = gi.görüntü(1, 1, 3, [10, 20, 30])

    # Geçerli Latin-1 anahtarları (ç, ö, ü, tek iç boşluk, 79 karakter sınırı) + tEXt ve iTXt değerleri
    değişken uz79 = ""
    değişken i = 0
    iken i < 79
        uz79 += "a"
        i += 1
    kod = pg.png_kodla(g, 6, {
        "Araç": "Petek",
        "Ölçü": "Türkçe değer",
        "Üst Bilgi": "ASCII",
        uz79: "tam"
    })
    bilgi = pg.png_bilgi(kod)
    doğrula(bilgi.metinler["Araç"] == "Petek", "Latin-1 anahtar (Araç) + ASCII değer tEXt olarak okunmalı.")
    doğrula(bilgi.metinler["Ölçü"] == "Türkçe değer", "Latin-1 anahtar (Ölçü) + UTF-8 değer iTXt olarak okunmalı.")
    doğrula(bilgi.metinler["Üst Bilgi"] == "ASCII", "Tek iç boşluklu Latin-1 anahtar korunmalı.")
    doğrula(bilgi.metinler[uz79] == "tam", "79 karakterlik anahtar kabul edilmeli.")

    # Latin-1 dışındaki Türkçe harfler (ş, ğ, ı, İ, Ş, Ğ): hangi harfin neden kullanılamadığı açıkça belirtilmeli
    değişken disi = [["Başlık", "ş"], ["Dağ", "ğ"], ["Sıra", "ı"], ["İstanbul", "İ"], ["Şehir", "Ş"], ["Ğa", "Ğ"]]
    değişken k = 0
    iken k < uzunluk(disi)
        değişken anahtar = disi[k][0]
        değişken harf = disi[k][1]
        değişken ileti = _hata_metni(() => pg.png_kodla(g, 6, {anahtar: "x"}))
        doğrula(içerir_mi(ileti, harf) ve içerir_mi(ileti, "Latin-1"), "Hata '{harf}' harfini ve Latin-1 kuralını söylemeli: " + ileti)
        k += 1

    # Boş, 80 karakter, başta/sonda/art arda boşluk, denetim ve U+00A0 reddedilmeli
    doğrula(_hata_verir_mi(() => pg.png_kodla(g, 6, {"": "x"})), "Boş anahtar reddedilmeli.")
    doğrula(_hata_verir_mi(() => pg.png_kodla(g, 6, {uz79 + "a": "x"})), "80 karakterlik anahtar reddedilmeli.")
    doğrula(_hata_verir_mi(() => pg.png_kodla(g, 6, {" Araç": "x"})), "Başta boşluk reddedilmeli.")
    doğrula(_hata_verir_mi(() => pg.png_kodla(g, 6, {"Araç ": "x"})), "Sonda boşluk reddedilmeli.")
    doğrula(_hata_verir_mi(() => pg.png_kodla(g, 6, {"A  B": "x"})), "Art arda boşluk reddedilmeli.")
    doğrula(_hata_verir_mi(() => pg.png_kodla(g, 6, {"A\nB": "x"})), "Denetim karakteri reddedilmeli.")
    doğrula(_hata_verir_mi(() => pg.png_kodla(g, 6, {bayttan_metin([65, 194, 160, 66]): "x"})), "U+00A0 reddedilmeli.")

    # Fazla piksel verisi içeren IDAT: PNG'ye özgü ileti, beklenen bayt (14) ve en_çok sızmamalı
    değişken fazla_ileti = _hata_metni(() => pg.png_çöz(_P_FAZLA_IDAT))
    doğrula(içerir_mi(fazla_ileti, "PNG") ve içerir_mi(fazla_ileti, "14"), "Fazla IDAT iletisi PNG'ye özgü ve beklenen bayt sayılı olmalı: " + fazla_ileti)
    doğrula(değil içerir_mi(fazla_ileti, "en_çok"), "Fazla IDAT iletisinde iç 'en_çok' adı geçmemeli: " + fazla_ileti)
