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
