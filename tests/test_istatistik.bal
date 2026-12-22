kullan "istatistik" ist olarak

işlev test_merkezi_egilim_ve_dagilim()
    veri = [2, 4, 4, 4, 5, 5, 7, 9]
    doğrula(ist.medyan(veri) == 4.5, "Medyan 4.5 olmalı.")
    doğrula(ist.mod(veri) == 4, "Mod 4 olmalı.")
    doğrula(ist.varyans(veri) == 4.0, "Popülasyon varyansı 4.0 olmalı.")
    doğrula(ist.standart_sapma(veri) == 2.0, "Popülasyon standart sapması 2.0 olmalı.")
    doğrula(yakın_mı(ist.varyans(veri, doğru), 32.0 / 7.0), "Örneklem varyansı 32/7 olmalı.")
    doğrula(ist.z_puanı(9, 5, 2) == 2.0, "z_puanı 2.0 olmalı.")

    oz = ist.özet(veri)
    doğrula(oz.adet == 8 ve oz.en_küçük == 2.0 ve oz.en_büyük == 9.0, "Özet uç değerleri yanlış.")
    doğrula(oz.ortalama == 5.0 ve oz.medyan == 4.5 ve oz.sapma == 2.0, "Özet merkezi ölçüler yanlış.")

işlev test_yuzdelik_ve_hareketli_ortalama()
    doğrula(ist.yüzdelik([10, 20, 30, 40, 50], 25) == 20.0, "25. yüzdelik 20.0 olmalı.")
    doğrula(ist.yüzdelik([10, 20, 30, 40, 50], 90) == 46.0, "90. yüzdelik 46.0 olmalı.")
    doğrula(ist.çeyrekler([10, 20, 30, 40, 50]) == [20.0, 30.0, 40.0], "Çeyrekler yanlış.")
    doğrula(ist.hareketli_ortalama([10, 20, 30, 40, 50], 3) == [20.0, 30.0, 40.0], "Hareketli ortalama yanlış.")
    doğrula(ist.hareketli_ortalama([1, 2], 5) == [], "Pencere veriden büyükse boş dönmeli.")

işlev test_korelasyon_regresyon_ve_histogram()
    xs = [1, 2, 3, 4, 5]
    ys = [3, 5, 7, 9, 11]
    doğrula(yakın_mı(ist.korelasyon(xs, ys), 1.0), "Doğrusal veride korelasyon 1.0 olmalı.")
    model = ist.doğrusal_regresyon(xs, ys)
    doğrula(yakın_mı(model.eğim, 2.0) ve yakın_mı(model.kesişim, 1.0) ve yakın_mı(model.r_kare, 1.0), "Regresyon katsayıları yanlış.")
    doğrula(yakın_mı(model.tahmin(10), 21.0), "Tahmin 21.0 olmalı.")

    kovalar = ist.aralık_dağılımı([0, 1, 2, 7, 8, 10], 2)
    doğrula(uzunluk(kovalar) == 2 ve kovalar[0].adet == 3 ve kovalar[1].adet == 3, "2 kovalı histogram 3+3 olmalı.")
