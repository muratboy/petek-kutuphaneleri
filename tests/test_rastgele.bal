kullan "rastgele" r olarak

işlev test_belirlenimci_dizi()
    u1 = r.Üreteç(42)
    u2 = r.Üreteç(42)
    u3 = r.Üreteç(43)
    değişken a = []
    değişken b = []
    1 .. 20 arası her i için
        a.ekle(u1.sonraki())
        b.ekle(u2.sonraki())
    doğrula(a == b, "Aynı tohum birebir aynı diziyi üretmeli.")
    doğrula(a[0] != u3.sonraki(), "Farklı tohumlar farklı başlangıç üretmeli.")
    u1.sıfırla()
    doğrula(u1.sonraki() == a[0], "sıfırla() diziyi baştan başlatmalı.")

işlev test_tam_ve_gercek_sinirlari()
    u = r.Üreteç(12345)
    1 .. 200 arası her i için
        değişken z = u.tam(1, 6)
        doğrula(1 <= z <= 6, "tam(1, 6) aralık dışında çıktı.")
        değişken g = u.gerçek()
        doğrula(0.0 <= g ve g < 1.0, "gerçek() [0, 1) aralığında olmalı.")
        değişken ar = u.aralık_gerçek(-5.0, 5.0)
        doğrula(-5.0 <= ar ve ar < 5.0, "aralık_gerçek() aralık dışında çıktı.")
    doğrula(u.tam(7, 7) == 7, "Tek noktalı tam() o sayıyı döndürmeli.")
    doğrula(u.olasılık(0.0) == yanlış, "olasılık(0) her zaman yanlış olmalı.")
    doğrula(u.olasılık(1.0) == doğru, "olasılık(1) her zaman doğru olmalı.")

işlev test_karistir_ve_orneklem()
    u = r.Üreteç(99)
    kaynak = [1, 2, 3, 4, 5, 6, 7, 8]
    k = u.karışık(kaynak)
    doğrula(kaynak == [1, 2, 3, 4, 5, 6, 7, 8], "karışık() özgün listeyi değiştirmemeli.")
    doğrula(sırala(k) == kaynak, "karışık() tüm öğeleri korumalı.")
    doğrula(k != kaynak, "karışık() listeyi gerçekten karıştırmalı.")

    ornek = u.örneklem(kaynak, 4)
    doğrula(uzunluk(ornek) == 4, "örneklem uzunluğu 4 olmalı.")
    doğrula(uzunluk(tekil(ornek)) == 4, "örneklem tekrarsız olmalı.")

işlev test_agirlikli_secim()
    u = r.Üreteç(777)
    öğeler = ["az", "çok"]
    ağırlıklar = [1, 9]
    değişken çok_sayı = 0
    1 .. 400 arası her i için
        eğer u.ağırlıklı_seç(öğeler, ağırlıklar) == "çok" ise
            çok_sayı += 1
    doğrula(çok_sayı > 300, "Yüksek ağırlıklı öğe belirgin biçimde daha sık seçilmeli.")

    # Sıfır ağırlıklı öğe hiç seçilmemeli
    1 .. 50 arası her i için
        doğrula(u.ağırlıklı_seç(["yok", "var"], [0, 5]) == "var", "Sıfır ağırlıklı öğe seçilmemeli.")

işlev test_torba_ve_indeks_torbasi()
    t = r.Torba(2026, ["kırmızı", "mavi", "yeşil", "sarı"])
    doğrula(t.kalan() == 4, "Yeni torbada 4 öğe kalmalı.")
    değişken ilk_tur = [t.çek(), t.çek(), t.çek(), t.çek()]
    doğrula(t.kalan() == 0, "4 çekişten sonra 0 öğe kalmalı.")
    doğrula(sırala(ilk_tur) == sırala(["kırmızı", "mavi", "yeşil", "sarı"]), "İlk tur her öğeyi tam bir kez vermeli.")

    değişken ikinci_tur = [t.çek(), t.çek(), t.çek(), t.çek()]
    doğrula(sırala(ikinci_tur) == sırala(["kırmızı", "mavi", "yeşil", "sarı"]), "İkinci tur da tam permütasyon olmalı.")

    t.sıfırla()
    değişken tekrar_tur = [t.çek(), t.çek(), t.çek(), t.çek()]
    doğrula(tekrar_tur == ilk_tur, "Torba sıfırla() aynı ilk turu üretmeli.")

    it = r.İndeksTorbası(55, 5)
    değişken indeksler = [it.çek(), it.çek(), it.çek(), it.çek(), it.çek()]
    doğrula(sırala(indeksler) == [0, 1, 2, 3, 4], "İndeksTorbası 0..4 permütasyonu vermeli.")

işlev test_hata_durumlari()
    u = r.Üreteç(1)
    değişken yakalandı = yanlış
    dene
        u.tam(10, 5)
    yakala h
        yakalandı = doğru
    doğrula(yakalandı, "Geçersiz sınır hata vermeli.")

    yakalandı = yanlış
    dene
        u.seç([])
    yakala h
        yakalandı = doğru
    doğrula(yakalandı, "Boş listeden seç() hata vermeli.")

# Beklenen değerler Python'un random.Random(tohum) nesnesinden alınmıştır.
işlev test_mersenne_ham_dizi()
    vakalar = [
        [0, 3626764237, 1654615998, 3255389356],
        [1, 577090037, 2444712010, 3639700191],
        [7, 1390851128, 4071050724, 647892279],
        [19, 2908233303, 185773678, 3371168582],
        [37, 2929187291, 2610295353, 393430179],
        [4294967301, 675479763, 2085189291, 1213270837],
        [-7, 1390851128, 4071050724, 647892279]
    ]
    her v içinde vakalar
        u = r.MersenneÜreteci(v[0])
        doğrula([u.sonraki(), u.sonraki(), u.sonraki()] == [v[1], v[2], v[3]], "Tohum {v[0]} Python'daki diziyi vermeli.")
        u.sıfırla()
        doğrula(u.bitler(32) == v[1], "sıfırla() diziyi baştan başlatmalı.")

işlev test_mersenne_bitler()
    u = r.MersenneÜreteci(19)
    700 kez tekrarla
        u.bitler(17)
    doğrula(u.bitler(17) == 87742, "624 sözcükten sonra durum yenilenmeli.")
    doğrula(u.bitler(53) == 308789296054238, "bitler(53) iki sözcükten kurulmalı.")
    doğrula(u.bitler(33) == 3195055536, "bitler(33) iki sözcükten kurulmalı.")
    doğrula(u.bitler(1) == 1, "bitler(1) en üst biti vermeli.")

işlev test_mersenne_python_yontemleri()
    u = r.MersenneÜreteci(7)
    her beklenen içinde [0.32383276483316237, 0.15084917392450192, 0.6509344730398537]
        doğrula(yakın_mı(u.gerçek(), beklenen, 0.00000000000001), "gerçek() Python random() ile aynı olmalı.")
    doğrula(yakın_mı(u.aralık_gerçek(-35, 35), -29.929459933272007, 0.0000000000001), "aralık_gerçek() Python uniform() ile aynı olmalı.")
    zarlar = [u.tam(1, 6) her i için 1 .. 12 arası]
    doğrula(zarlar == [5, 1, 3, 5, 1, 5, 2, 1, 1, 4, 4, 1], "tam() Python randint() ile aynı olmalı.")
    doğrula(u.tam(-5, 1000000) == 252348, "tam() eksi alt sınırla da aynı olmalı.")
    harfler = [u.seç(["a", "b", "c"]) her i için 1 .. 8 arası]
    doğrula(harfler == ["a", "c", "b", "a", "c", "a", "a", "c"], "seç() Python choice() ile aynı olmalı.")
    kaynak = [1, 2, 3, 4, 5, 6, 7, 8]
    doğrula(u.karışık(kaynak) == [2, 3, 6, 8, 4, 7, 5, 1], "karışık() Python shuffle() ile aynı sırayı vermeli.")
    doğrula(kaynak == [1, 2, 3, 4, 5, 6, 7, 8], "karışık() özgün listeyi değiştirmemeli.")

işlev test_mersenne_hatalari()
    u = r.MersenneÜreteci(1)
    değişken hatalar = 0
    dene
        u.bitler(0)
    yakala h
        hatalar += 1
    dene
        u.bitler(54)
    yakala h
        hatalar += 1
    dene
        u.tam(10, 5)
    yakala h
        hatalar += 1
    dene
        u.seç([])
    yakala h
        hatalar += 1
    dene
        r.MersenneÜreteci(1.5)
    yakala h
        hatalar += 1
    doğrula(hatalar == 5, "Geçersiz argümanlar hata vermeli.")
