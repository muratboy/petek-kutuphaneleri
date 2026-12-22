kullan "csv_araclari" csv olarak

işlev test_rfc4180_ayristir_ve_yaz()
    metin_csv = "ad,not,yorum\n\"Yılmaz, Ali\",95,\"Çok \"\"iyi\"\" sonuç\"\nEce,88,Temiz"
    satirlar = csv.csv_ayrıştır(metin_csv)
    doğrula(uzunluk(satirlar) == 3, "3 satır ayrıştırılmalı.")
    doğrula(satirlar[1][0] == "Yılmaz, Ali", "Tırnak içi virgül korunmalı.")
    doğrula(satirlar[1][2] == "Çok \"iyi\" sonuç", "Çift tırnak kaçışı çözülmeli.")

    yeniden = csv.csv_yaz(satirlar)
    doğrula(csv.csv_ayrıştır(yeniden) == satirlar, "CSV yaz -> ayrıştır gidiş-dönüşü birebir olmalı.")

    noktali = csv.csv_ayrıştır("a;b\n1;2", ";")
    doğrula(noktali == [["a", "b"], ["1", "2"]], "Özel ayraç (;) çalışmalı.")

işlev _yuksek_puan(satir)
    döndür sayı(satir["puan"]) >= 80.0

işlev test_tablo_sorgulari()
    veri = "sehir,kategori,puan\nAnkara,A,70\nİzmir,B,95\nAnkara,B,85\nBursa,A,90"
    t = csv.tablo_çöz(veri)
    doğrula(t.satır_sayısı() == 4 ve t.sütun_sayısı() == 3, "Tablo boyutları yanlış.")
    doğrula(t.al(1, "sehir") == "İzmir", "Hücre erişimi yanlış.")

    ankara = t.süz_eşit("sehir", "Ankara")
    doğrula(ankara.satır_sayısı() == 2, "Eşitlik filtresi 2 satır vermeli.")

    yuksek = t.süz(_yuksek_puan)
    doğrula(yuksek.satır_sayısı() == 3, "İşlevli süzme 3 satır vermeli.")
    doğrula(t.süz_sayı_büyük("puan", 85.0).satır_sayısı() == 2, "Sayısal büyük filtresi yanlış.")
    doğrula(t.süz_sayı_küçük("puan", 80.0).satır_sayısı() == 1, "Sayısal küçük filtresi yanlış.")

    sirali = t.sırala_sütun("puan", sayısal: doğru, ters: doğru)
    doğrula(sirali.al(0, "sehir") == "İzmir" ve sirali.al(3, "sehir") == "Ankara", "Sayısal azalan sıralama yanlış.")
    doğrula(sirali.ilk(2).satır_sayısı() == 2, "ilk(2) 2 satır vermeli.")

    sayim = t.sayım_grupla("sehir")
    toplamlar = t.toplam_grupla("sehir", "puan")
    doğrula(sayim["Ankara"] == 2 ve yakın_mı(toplamlar["Ankara"], 155.0), "Gruplama/toplama yanlış.")

    secili = t.sütun_seç(["sehir", "puan"])
    doğrula(secili.sütun_sayısı() == 2 ve secili.sayı_sütunu("puan") == [70.0, 95.0, 85.0, 90.0], "Sütun seçimi yanlış.")
