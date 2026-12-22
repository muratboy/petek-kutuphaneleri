kullan "izgara2d" iz olarak

işlev test_izgara_temel_ve_sinir()
    g = iz.Izgara(4, 3, 0)
    doğrula(g.sınırda_mı(0, 0) ve g.sınırda_mı(3, 2), "Köşeler sınır içinde olmalı.")
    doğrula(değil g.sınırda_mı(-1, 0) ve değil g.sınırda_mı(4, 0), "Taşan koordinatlar sınır dışı olmalı.")
    g.dikdörtgen_doldur(1, 0, 2, 1, 1)
    doğrula(g.al(1, 0) == 1 ve g.al(2, 1) == 1 ve g.al(0, 0) == 0, "dikdörtgen_doldur doğru hücreleri boyamalı.")

işlev test_a_yildiz_en_kisa_yol()
    harita = iz.haritadan_izgara([
        ".....",
        ".###.",
        "...#.",
        ".#...",
    ])
    yol = harita.en_kısa_yol(0, 0, 4, 3)
    doğrula(uzunluk(yol) == 8, "En kısa 4-yönlü yol 8 hücre (7 adım) olmalı.")
    doğrula(yol[0] == [0, 0] ve yol[-1] == [4, 3], "Yol başlangıç ve hedefle örtüşmeli.")

    # Sıkı labirentte köşe kesme engeli nedeniyle çapraz hareket yolu kısaltmamalı
    yol_sik = harita.en_kısa_yol(0, 0, 4, 3, 1, doğru)
    doğrula(uzunluk(yol_sik) == 8, "Köşe kesme engeli duvar köşesinden çapraz geçişi engellemeli.")

    # Açık koridorda çapraz hareket yolu belirgin biçimde kısaltmalı
    acik = iz.haritadan_izgara([
        ".....",
        "..#..",
        ".....",
        ".....",
    ])
    yol_dik = acik.en_kısa_yol(0, 0, 4, 3, 1, yanlış)
    yol_capraz = acik.en_kısa_yol(0, 0, 4, 3, 1, doğru)
    doğrula(uzunluk(yol_capraz) < uzunluk(yol_dik), "Açık haritada çapraz hareket yolu kısaltmalı.")

    # Kapalı duvar arkasındaki hedef ulaşılamaz olmalı
    kapali = iz.haritadan_izgara([
        ".#.",
        ".#.",
        ".#.",
    ])
    doğrula(kapali.en_kısa_yol(0, 0, 2, 2) == [], "Duvarla bölünen hedefe yol olmamalı.")

işlev test_bolge_bul_ve_gorus_hatti()
    harita = iz.haritadan_izgara([
        "..#..",
        "..#..",
        "#####",
        ".....",
    ])
    sol_oda = harita.bölge_bul(0, 0)
    alt_oda = harita.bölge_bul(0, 3)
    doğrula(uzunluk(sol_oda) == 4, "Sol üst odada 4 hücre olmalı.")
    doğrula(uzunluk(alt_oda) == 5, "Alt odada 5 hücre olmalı.")

    doğrula(harita.görüş_açık_mı(0, 0, 1, 1), "Aynı odadaki iki hücre birbirini görmeli.")
    doğrula(değil harita.görüş_açık_mı(0, 0, 4, 0), "Duvar arkasındaki hücre görünmemeli.")

    cizim = harita.metne_çiz(1, [[0, 3], [1, 3]])
    doğrula(biter_mi(cizim, "**..."), "metne_çiz yolu '*' ile işaretlemeli.")
