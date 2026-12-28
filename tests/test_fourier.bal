kullan "fourier" fr olarak

işlev _en_büyük_fark(a, b)
    doğrula(uzunluk(a) == uzunluk(b), "Uzunluklar eşit olmalı: {uzunluk(a)} ve {uzunluk(b)}.")
    değişken e = 0.0
    değişken i = 0
    i < uzunluk(a) iken
        e = en_büyük(e, mutlak(a[i] - b[i])) + 0.0
        i += 1
    döndür e

işlev _doğrudan(re, im)
    # Tanımdan hesap: yavaş ama tartışmasız
    değişken n = uzunluk(re)
    değişken a = []
    değişken b = []
    değişken k = 0
    k < n iken
        değişken x = 0.0
        değişken y = 0.0
        değişken t = 0
        t < n iken
            değişken açı = 360.0 * (k * t % n) / n
            x += re[t] * kosinüs(açı) + im[t] * sinüs(açı)
            y += im[t] * kosinüs(açı) - re[t] * sinüs(açı)
            t += 1
        a.ekle(x)
        b.ekle(y)
        k += 1
    döndür [a, b]

işlev test_tanimla_ayni()
    # 2'nin kuvveti, bileşik ve asal uzunluklar
    her n içinde [1, 2, 3, 4, 5, 8, 12, 13, 16]
        değişken re = []
        değişken im = []
        değişken i = 0
        i < n iken
            re.ekle((i * 37 % 11) / 7.0)
            im.ekle((i * 23 % 13) / 9.0 - 0.5)
            i += 1
        s = fr.fourier(re, im)
        d = _doğrudan(re, im)
        doğrula(_en_büyük_fark(s[0], d[0]) < 0.000000000001, "Gerçek kısım yanlış (n = {n}).")
        doğrula(_en_büyük_fark(s[1], d[1]) < 0.000000000001, "Sanal kısım yanlış (n = {n}).")
        t = fr.ters_fourier(s[0], s[1])
        doğrula(_en_büyük_fark(t[0], re) < 0.000000000001, "Ters dönüşüm özgün listeyi vermeli (n = {n}).")
        doğrula(_en_büyük_fark(t[1], im) < 0.000000000001, "Ters dönüşüm özgün listeyi vermeli (n = {n}).")

işlev test_genlikler_tonu_bulur()
    değişken x = []
    değişken i = 0
    i < 32 iken
        x.ekle(3.0 * kosinüs(360.0 * 5 * i / 32) + 1.0)
        i += 1
    g = fr.genlikler(x)
    doğrula(uzunluk(g) == 17, "n/2 + 1 kutu olmalı.")
    doğrula(yakın_mı(g[0], 32.0) ve yakın_mı(g[5], 48.0), "Sabit bileşen ve 5. kutu yanlış.")
    doğrula(g[4] < 0.000001 ve g[6] < 0.000001, "Öteki kutular boş olmalı.")

işlev test_tam_sayi_listeleri_ve_girdi_korunur()
    a = [1, 2, 3]
    b = [0, 1, 4, 2]
    y = fr.evrişim(a, b)
    doğrula(_en_büyük_fark(y, [0.0, 1.0, 6.0, 13.0, 16.0, 6.0]) < 0.000000000001, "Evrişim yanlış.")
    doğrula(a == [1, 2, 3] ve b == [0, 1, 4, 2], "Girdi listeleri değişmemeli.")
    s = fr.gerçek_fourier([1, 0, 0, 0])
    doğrula(s[0] == [1.0, 1.0, 1.0] ve s[1] == [0.0, 0.0, 0.0], "Birim darbenin tayfı düz olmalı.")

işlev test_yeniden_ornekleme()
    # Tam periyotlu sinüs, hangi uzunluğa taşınırsa taşınsın aynı sinüs kalır
    her m içinde [7, 12, 17, 30]
        değişken x = []
        değişken y = []
        değişken i = 0
        i < 12 iken
            x.ekle(sinüs(360.0 * 2 * i / 12) + 0.25)
            i += 1
        i = 0
        i < m iken
            y.ekle(sinüs(360.0 * 2 * i / m) + 0.25)
            i += 1
        doğrula(_en_büyük_fark(fr.yeniden_örnekle(x, m), y) < 0.000000000001, "12 → {m} örnek yanlış.")
    # Nyquist kutusu: scipy.signal.resample ile aynı kural
    doğrula(_en_büyük_fark(fr.yeniden_örnekle([1, 2, 3, 5], 2), [1.75, 3.75]) < 0.000000000001, "4 → 2 örnek yanlış.")
    doğrula(_en_büyük_fark(fr.yeniden_örnekle([1, -1], 4), [1.0, 0.0, -1.0, 0.0]) < 0.000000000001, "2 → 4 örnek yanlış.")

işlev test_pencere()
    doğrula(fr.hann_penceresi(1) == [1.0], "Tek öğeli pencere 1 olmalı.")
    p = fr.hann_penceresi(4, periyodik: doğru)
    doğrula(yakın_mı(p[1], 0.5) ve yakın_mı(p[2], 1.0) ve yakın_mı(p[3], 0.5), "Periyodik pencere yanlış.")

işlev _hata_verir_mi(işlem)
    dene
        işlem()
    yakala h
        döndür doğru
    döndür yanlış

işlev test_hatali_girdiler()
    doğrula(_hata_verir_mi(() => fr.Fourier(0)), "Sıfır uzunluk hata vermeli.")
    doğrula(_hata_verir_mi(() => fr.Fourier(4).ileri([1.0], [0.0])), "Uzunluk uyuşmazlığı hata vermeli.")
    doğrula(_hata_verir_mi(() => fr.yeniden_örnekle([1.0, 2.0], 0)), "Sıfır uzunluğa taşıma hata vermeli.")
