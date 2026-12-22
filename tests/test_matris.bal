kullan "matris" mt olarak

işlev test_temel_aritmetik_ve_devrik()
    a = mt.listeden_matris([[1.0, 2.0], [3.0, 4.0]])
    b = mt.listeden_matris([[5.0, 6.0], [7.0, 8.0]])

    doğrula(a.topla(b).yakın_eşit_mi(mt.listeden_matris([[6.0, 8.0], [10.0, 12.0]])), "Matris toplama yanlış.")
    doğrula(b.çıkar(a).yakın_eşit_mi(mt.listeden_matris([[4.0, 4.0], [4.0, 4.0]])), "Matris çıkarma yanlış.")
    doğrula(a.ölçekle(2.0).yakın_eşit_mi(mt.listeden_matris([[2.0, 4.0], [6.0, 8.0]])), "Skaler ölçekleme yanlış.")
    doğrula(a.çarp(b).yakın_eşit_mi(mt.listeden_matris([[19.0, 22.0], [43.0, 50.0]])), "Matris çarpımı yanlış.")
    doğrula(a.devrik().yakın_eşit_mi(mt.listeden_matris([[1.0, 3.0], [2.0, 4.0]])), "Devrik yanlış.")
    doğrula(yakın_mı(a.iz(), 5.0), "İz 5.0 olmalı.")
    doğrula(a.satır_al(1) == [3.0, 4.0] ve a.sütun_al(0) == [1.0, 3.0], "Satır/sütun çekme yanlış.")
    doğrula(mt.birim_matris(2).metne(1) == "[1.0, 0.0]\n[0.0, 1.0]", "Matris metin biçimi yanlış.")

işlev test_determinant_ters_ve_sistem()
    a = mt.listeden_matris([[2.0, 1.0, -1.0], [-3.0, -1.0, 2.0], [-2.0, 1.0, 2.0]])
    doğrula(yakın_mı(a.determinant(), -1.0), "3x3 determinant -1.0 olmalı.")

    inv = a.ters()
    doğrula(a.çarp(inv).yakın_eşit_mi(mt.birim_matris(3)), "A * A^-1 birim matris olmalı.")
    doğrula(inv.çarp(a).yakın_eşit_mi(mt.birim_matris(3)), "A^-1 * A birim matris olmalı.")

    x = mt.sistem_çöz(a, [8.0, -11.0, -3.0])
    doğrula(yakın_mı(x[0], 2.0) ve yakın_mı(x[1], 3.0) ve yakın_mı(x[2], -1.0), "Doğrusal sistem çözümü [2, 3, -1] olmalı.")

    # Satır takası (kısmi pivot) gerektiren sistem: a[0][0] == 0
    p = mt.listeden_matris([[0.0, 2.0, 1.0], [1.0, -2.0, -3.0], [-1.0, 1.0, 2.0]])
    xp = mt.sistem_çöz(p, [-8.0, 0.0, 3.0])
    kontrol = mt.vektör_çarp(p, xp)
    doğrula(yakın_mı(kontrol[0], -8.0) ve yakın_mı(kontrol[1], 0.0) ve yakın_mı(kontrol[2], 3.0), "Pivotlu çözüm doğrulaması tutmalı.")

işlev test_2b_donusum_ve_tekil_hata()
    rot = mt.döndürme_matrisi_2b(90.0)
    v = mt.vektör_çarp(rot, [1.0, 0.0])
    doğrula(yakın_mı(v[0], 0.0) ve yakın_mı(v[1], 1.0), "90 derece döndürme [0, 1] vermeli.")

    tekil = mt.listeden_matris([[1.0, 2.0], [2.0, 4.0]])
    doğrula(yakın_mı(tekil.determinant(), 0.0), "Tekil matrisin determinantı 0.0 olmalı.")
    değişken yakalandi = yanlış
    dene:
        tekil.ters()
    yakala hata:
        yakalandi = doğru
    doğrula(yakalandi, "Tekil matrisin tersi hata fırlatmalı.")
