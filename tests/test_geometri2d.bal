kullan "geometri2d" geo olarak

işlev test_nokta_cember_ve_dogru_parcasi()
    p1 = geo.Nokta(0.0, 0.0)
    p2 = geo.Nokta(3.0, 4.0)
    doğrula(yakın_mı(p1.uzaklık(p2), 5.0), "3-4-5 uzaklığı 5.0 olmalı.")

    c1 = geo.Çember(0.0, 0.0, 5.0)
    c2 = geo.Çember(8.0, 0.0, 4.0)
    c3 = geo.Çember(12.0, 0.0, 1.0)
    doğrula(c1.nokta_içerir_mi(p2), "(3,4) çember sınırında yer almalı.")
    doğrula(c1.çemberle_kesişir_mi(c2) ve değil c1.çemberle_kesişir_mi(c3), "Çember kesişimi yanlış.")
    doğrula(c1.kutuyla_kesişir_mi(4.0, -1.0, 10.0, 1.0), "Çember-kutu kesişimi doğru olmalı.")
    doğrula(değil c1.kutuyla_kesişir_mi(6.0, 6.0, 9.0, 9.0), "Uzak kutu çemberle kesişmemeli.")

    d1 = geo.DoğruParçası(geo.Nokta(0.0, 0.0), geo.Nokta(4.0, 4.0))
    d2 = geo.DoğruParçası(geo.Nokta(0.0, 4.0), geo.Nokta(4.0, 0.0))
    d3 = geo.DoğruParçası(geo.Nokta(0.0, 1.0), geo.Nokta(4.0, 5.0))
    doğrula(d1.kesişir_mi(d2) ve değil d1.kesişir_mi(d3), "Doğru parçası kesişim testi yanlış.")

    kes = d1.kesişim_noktası(d2)
    doğrula(kes.kesişir ve kes.nokta.yakın_mı(geo.Nokta(2.0, 2.0)), "Çapraz kesişim (2, 2) olmalı.")
    doğrula(değil d1.kesişim_noktası(d3).kesişir, "Paralel doğrular kesişmemeli.")

    yatay = geo.DoğruParçası(geo.Nokta(0.0, 0.0), geo.Nokta(10.0, 0.0))
    doğrula(yakın_mı(yatay.nokta_uzaklığı(geo.Nokta(5.0, 3.0)), 3.0), "Dik uzaklık 3.0 olmalı.")
    doğrula(yakın_mı(yatay.nokta_uzaklığı(geo.Nokta(13.0, 4.0)), 5.0), "Uç noktaya uzaklık 5.0 olmalı.")

işlev test_cokgen_ve_disbukey_zarf()
    dikdortgen = [geo.Nokta(0.0, 0.0), geo.Nokta(6.0, 0.0), geo.Nokta(6.0, 4.0), geo.Nokta(0.0, 4.0)]
    doğrula(yakın_mı(geo.çokgen_alanı(dikdortgen), 24.0), "Dikdörtgen alanı 24 olmalı.")
    doğrula(yakın_mı(geo.çokgen_çevresi(dikdortgen), 20.0), "Dikdörtgen çevresi 20 olmalı.")
    doğrula(geo.çokgen_ağırlık_merkezi(dikdortgen).yakın_mı(geo.Nokta(3.0, 2.0)), "Ağırlık merkezi (3, 2) olmalı.")
    doğrula(geo.nokta_çokgende_mi(geo.Nokta(3.0, 2.0), dikdortgen), "İç nokta doğru olmalı.")
    doğrula(geo.nokta_çokgende_mi(geo.Nokta(0.0, 2.0), dikdortgen), "Kenar üstü nokta içeride sayılmalı.")
    doğrula(değil geo.nokta_çokgende_mi(geo.Nokta(7.0, 2.0), dikdortgen), "Dış nokta yanlış olmalı.")

    # İçbükey L-şekli
    l_sekli = [
        geo.Nokta(0.0, 0.0), geo.Nokta(4.0, 0.0), geo.Nokta(4.0, 1.0),
        geo.Nokta(1.0, 1.0), geo.Nokta(1.0, 4.0), geo.Nokta(0.0, 4.0)
    ]
    doğrula(yakın_mı(geo.çokgen_alanı(l_sekli), 7.0), "L-şekli alanı 7 olmalı.")
    doğrula(geo.nokta_çokgende_mi(geo.Nokta(0.5, 3.0), l_sekli), "L dikey kolu içeride olmalı.")
    doğrula(değil geo.nokta_çokgende_mi(geo.Nokta(2.5, 2.5), l_sekli), "L oyuğu dışarıda olmalı.")

    # Dışbükey zarf (iç nokta ve yinelenen köşe elenmeli)
    bulut = [
        geo.Nokta(0.0, 0.0), geo.Nokta(4.0, 0.0), geo.Nokta(4.0, 4.0),
        geo.Nokta(0.0, 4.0), geo.Nokta(2.0, 2.0), geo.Nokta(1.0, 3.0),
        geo.Nokta(2.0, 0.0), geo.Nokta(4.0, 4.0)
    ]
    zarf = geo.dışbükey_zarf(bulut)
    doğrula(uzunluk(zarf) == 4 ve yakın_mı(geo.çokgen_alanı(zarf), 16.0), "Dışbükey zarf 4 köşeli 4x4 kare olmalı.")
