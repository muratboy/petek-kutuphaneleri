# matris — 2B matris aritmetiği, determinant, ters matris ve doğrusal denklem sistemi çözücüsü

_EPS = 0.000000000001

kalıp Matris:
    satır = 0
    sütun = 0
    veriler = []

    işlev kur(satır, sütun, değer = 0.0)
        eğer satır <= 0 veya sütun <= 0 ise
            hata_fırlat("Matris boyutları sıfırdan büyük olmalı.")
        bu.satır = satır
        bu.sütun = sütun
        bu.veriler = []
        değişken baslangic = değer + 0.0
        değişken toplam = satır * sütun
        değişken i = 0
        iken i < toplam
            bu.veriler.ekle(baslangic)
            i += 1

    işlev _konum(r, c)
        eğer r < 0 veya r >= bu.satır veya c < 0 veya c >= bu.sütun ise
            hata_fırlat("Matris indeksi sınır dışında: (" + metin(r) + ", " + metin(c) + ")")
        döndür r * bu.sütun + c

    işlev al(r, c)
        döndür bu.veriler[bu._konum(r, c)]

    işlev koy(r, c, değer)
        bu.veriler[bu._konum(r, c)] = değer + 0.0

    işlev satır_al(r)
        eğer r < 0 veya r >= bu.satır ise
            hata_fırlat("Satır indeksi sınır dışında.")
        değişken bas = r * bu.sütun
        döndür bu.veriler[bas : bas + bu.sütun]

    işlev sütun_al(c)
        eğer c < 0 veya c >= bu.sütun ise
            hata_fırlat("Sütun indeksi sınır dışında.")
        değişken sonuc = []
        değişken r = 0
        iken r < bu.satır
            sonuc.ekle(bu.veriler[r * bu.sütun + c])
            r += 1
        döndür sonuc

    işlev kare_mi()
        döndür bu.satır == bu.sütun

    işlev kopyala()
        değişken k = Matris(bu.satır, bu.sütun, 0.0)
        k.veriler = kopya(bu.veriler)
        döndür k

    işlev yakın_eşit_mi(diğer, tol = 0.000001)
        eğer bu.satır != diğer.satır veya bu.sütun != diğer.sütun ise
            döndür yanlış
        değişken n = uzunluk(bu.veriler)
        değişken i = 0
        iken i < n
            eğer mutlak(bu.veriler[i] - diğer.veriler[i]) > tol ise
                döndür yanlış
            i += 1
        döndür doğru

    işlev topla(diğer)
        eğer bu.satır != diğer.satır veya bu.sütun != diğer.sütun ise
            hata_fırlat("Matris toplama için boyutlar eşit olmalı.")
        değişken sonuc = Matris(bu.satır, bu.sütun, 0.0)
        değişken n = uzunluk(bu.veriler)
        değişken i = 0
        iken i < n
            sonuc.veriler[i] = bu.veriler[i] + diğer.veriler[i]
            i += 1
        döndür sonuc

    işlev çıkar(diğer)
        eğer bu.satır != diğer.satır veya bu.sütun != diğer.sütun ise
            hata_fırlat("Matris çıkarma için boyutlar eşit olmalı.")
        değişken sonuc = Matris(bu.satır, bu.sütun, 0.0)
        değişken n = uzunluk(bu.veriler)
        değişken i = 0
        iken i < n
            sonuc.veriler[i] = bu.veriler[i] - diğer.veriler[i]
            i += 1
        döndür sonuc

    işlev ölçekle(katsayı)
        değişken k = katsayı + 0.0
        değişken sonuc = Matris(bu.satır, bu.sütun, 0.0)
        değişken n = uzunluk(bu.veriler)
        değişken i = 0
        iken i < n
            sonuc.veriler[i] = bu.veriler[i] * k
            i += 1
        döndür sonuc

    işlev çarp(diğer)
        eğer bu.sütun != diğer.satır ise
            hata_fırlat("Matris çarpımı için sol sütun sayısı sağ satır sayısına eşit olmalı.")
        değişken sonuc = Matris(bu.satır, diğer.sütun, 0.0)
        değişken r = 0
        iken r < bu.satır
            değişken c = 0
            iken c < diğer.sütun
                değişken toplam = 0.0
                değişken k = 0
                iken k < bu.sütun
                    toplam += bu.veriler[r * bu.sütun + k] * diğer.veriler[k * diğer.sütun + c]
                    k += 1
                sonuc.veriler[r * diğer.sütun + c] = toplam
                c += 1
            r += 1
        döndür sonuc

    işlev devrik()
        değişken sonuc = Matris(bu.sütun, bu.satır, 0.0)
        değişken r = 0
        iken r < bu.satır
            değişken c = 0
            iken c < bu.sütun
                sonuc.veriler[c * bu.satır + r] = bu.veriler[r * bu.sütun + c]
                c += 1
            r += 1
        döndür sonuc

    işlev iz()
        eğer bu.satır != bu.sütun ise
            hata_fırlat("İz yalnızca kare matrislerde hesaplanır.")
        değişken toplam = 0.0
        değişken i = 0
        iken i < bu.satır
            toplam += bu.veriler[i * bu.sütun + i]
            i += 1
        döndür toplam

    işlev determinant()
        eğer bu.satır != bu.sütun ise
            hata_fırlat("Determinant yalnızca kare matrislerde hesaplanır.")
        değişken n = bu.satır
        eğer n == 1 ise
            döndür bu.veriler[0]
        eğer n == 2 ise
            döndür bu.veriler[0] * bu.veriler[3] - bu.veriler[1] * bu.veriler[2]
        değişken a = kopya(bu.veriler)
        değişken isaret = 1.0
        değişken det = 1.0
        değişken k = 0
        iken k < n
            değişken piv = k
            değişken en_buyuk = mutlak(a[k * n + k])
            değişken r = k + 1
            iken r < n
                değişken aday = mutlak(a[r * n + k])
                eğer aday > en_buyuk ise
                    en_buyuk = aday
                    piv = r
                r += 1
            eğer en_buyuk <= _EPS ise
                döndür 0.0
            eğer piv != k ise
                değişken c = 0
                iken c < n
                    değişken gecici = a[k * n + c]
                    a[k * n + c] = a[piv * n + c]
                    a[piv * n + c] = gecici
                    c += 1
                isaret = -isaret
            değişken pivot_val = a[k * n + k]
            det = det * pivot_val
            r = k + 1
            iken r < n
                değişken carpan = a[r * n + k] / pivot_val
                değişken c = k + 1
                iken c < n
                    a[r * n + c] = a[r * n + c] - carpan * a[k * n + c]
                    c += 1
                r += 1
            k += 1
        döndür isaret * det

    işlev ters()
        eğer bu.satır != bu.sütun ise
            hata_fırlat("Ters matris yalnızca kare matrislerde hesaplanır.")
        değişken n = bu.satır
        değişken a = kopya(bu.veriler)
        değişken inv = []
        değişken r0 = 0
        iken r0 < n
            değişken c0 = 0
            iken c0 < n
                eğer r0 == c0 ise
                    inv.ekle(1.0)
                değilse
                    inv.ekle(0.0)
                c0 += 1
            r0 += 1
        değişken k = 0
        iken k < n
            değişken piv = k
            değişken en_buyuk = mutlak(a[k * n + k])
            değişken r = k + 1
            iken r < n
                değişken aday = mutlak(a[r * n + k])
                eğer aday > en_buyuk ise
                    en_buyuk = aday
                    piv = r
                r += 1
            eğer en_buyuk <= _EPS ise
                hata_fırlat("Tekil matrisin tersi alınamaz.")
            eğer piv != k ise
                değişken c = 0
                iken c < n
                    değişken g1 = a[k * n + c]
                    a[k * n + c] = a[piv * n + c]
                    a[piv * n + c] = g1
                    değişken g2 = inv[k * n + c]
                    inv[k * n + c] = inv[piv * n + c]
                    inv[piv * n + c] = g2
                    c += 1
            değişken pivot_val = a[k * n + k]
            değişken c1 = 0
            iken c1 < n
                a[k * n + c1] = a[k * n + c1] / pivot_val
                inv[k * n + c1] = inv[k * n + c1] / pivot_val
                c1 += 1
            r = 0
            iken r < n
                eğer r != k ise
                    değişken carpan = a[r * n + k]
                    eğer carpan != 0.0 ise
                        değişken c2 = 0
                        iken c2 < n
                            a[r * n + c2] = a[r * n + c2] - carpan * a[k * n + c2]
                            inv[r * n + c2] = inv[r * n + c2] - carpan * inv[k * n + c2]
                            c2 += 1
                r += 1
            k += 1
        değişken sonuc = Matris(n, n, 0.0)
        sonuc.veriler = inv
        döndür sonuc

    işlev metne(basamak = 2)
        değişken satirlar = []
        değişken r = 0
        iken r < bu.satır
            değişken hucreler = []
            değişken c = 0
            iken c < bu.sütun
                hucreler.ekle(biçimle(bu.veriler[r * bu.sütun + c], basamak))
                c += 1
            satirlar.ekle("[" + birleştir(hucreler, ", ") + "]")
            r += 1
        döndür birleştir(satirlar, "\n")

işlev sıfır_matris(satır, sütun)
    döndür Matris(satır, sütun, 0.0)
örnekler:
    sıfır_matris(2, 3).satır == 2
    sıfır_matris(2, 3).al(1, 2) == 0.0

işlev birim_matris(n)
    değişken m = Matris(n, n, 0.0)
    değişken i = 0
    iken i < n
        m.koy(i, i, 1.0)
        i += 1
    döndür m
örnekler:
    birim_matris(3).iz() == 3.0
    birim_matris(3).determinant() == 1.0

işlev köşegen_matris(değerler)
    değişken n = uzunluk(değerler)
    eğer n == 0 ise
        hata_fırlat("Köşegen değer listesi boş olamaz.")
    değişken m = Matris(n, n, 0.0)
    değişken i = 0
    iken i < n
        m.koy(i, i, değerler[i] + 0.0)
        i += 1
    döndür m
örnekler:
    köşegen_matris([2.0, 3.0, 4.0]).determinant() == 24.0

işlev listeden_matris(satırlar)
    değişken r_sayisi = uzunluk(satırlar)
    eğer r_sayisi == 0 ise
        hata_fırlat("Matris satır listesi boş olamaz.")
    değişken c_sayisi = uzunluk(satırlar[0])
    eğer c_sayisi == 0 ise
        hata_fırlat("Matris sütun sayısı sıfır olamaz.")
    değişken m = Matris(r_sayisi, c_sayisi, 0.0)
    değişken r = 0
    iken r < r_sayisi
        eğer uzunluk(satırlar[r]) != c_sayisi ise
            hata_fırlat("Tüm matris satırları aynı uzunlukta olmalı.")
        değişken c = 0
        iken c < c_sayisi
            m.veriler[r * c_sayisi + c] = satırlar[r][c] + 0.0
            c += 1
        r += 1
    döndür m
örnekler:
    listeden_matris([[1.0, 2.0], [3.0, 4.0]]).iz() == 5.0
    listeden_matris([[1.0, 2.0], [3.0, 4.0]]).determinant() == -2.0

işlev vektör_çarp(m, vektör)
    eğer uzunluk(vektör) != m.sütun ise
        hata_fırlat("Vektör uzunluğu matris sütun sayısına eşit olmalı.")
    değişken sonuc = []
    değişken r = 0
    iken r < m.satır
        değişken toplam = 0.0
        değişken c = 0
        iken c < m.sütun
            toplam += m.veriler[r * m.sütun + c] * (vektör[c] + 0.0)
            c += 1
        sonuc.ekle(toplam)
        r += 1
    döndür sonuc
örnekler:
    vektör_çarp(birim_matris(2), [3.0, 4.0]) == [3.0, 4.0]

işlev sistem_çöz(a_matris, b_vektör)
    eğer a_matris.satır != a_matris.sütun ise
        hata_fırlat("Katsayı matrisi kare olmalı.")
    değişken n = a_matris.satır
    eğer uzunluk(b_vektör) != n ise
        hata_fırlat("Sağ taraf vektörü matris boyutuna eşit olmalı.")
    değişken a = kopya(a_matris.veriler)
    değişken b = []
    her deger içinde b_vektör
        b.ekle(deger + 0.0)
    değişken k = 0
    iken k < n
        değişken piv = k
        değişken en_buyuk = mutlak(a[k * n + k])
        değişken r = k + 1
        iken r < n
            değişken aday = mutlak(a[r * n + k])
            eğer aday > en_buyuk ise
                en_buyuk = aday
                piv = r
            r += 1
        eğer en_buyuk <= _EPS ise
            hata_fırlat("Tekil veya çözümsüz doğrusal sistem.")
        eğer piv != k ise
            değişken c = 0
            iken c < n
                değişken g = a[k * n + c]
                a[k * n + c] = a[piv * n + c]
                a[piv * n + c] = g
                c += 1
            değişken gb = b[k]
            b[k] = b[piv]
            b[piv] = gb
        değişken pivot_val = a[k * n + k]
        r = k + 1
        iken r < n
            değişken carpan = a[r * n + k] / pivot_val
            değişken c = k + 1
            iken c < n
                a[r * n + c] = a[r * n + c] - carpan * a[k * n + c]
                c += 1
            b[r] = b[r] - carpan * b[k]
            r += 1
        k += 1
    değişken x = []
    değişken xi = 0
    iken xi < n
        x.ekle(0.0)
        xi += 1
    değişken i = n - 1
    iken i >= 0
        değişken toplam = b[i]
        değişken c = i + 1
        iken c < n
            toplam -= a[i * n + c] * x[c]
            c += 1
        x[i] = toplam / a[i * n + i]
        i -= 1
    döndür x

işlev döndürme_matrisi_2b(açı_derece)
    değişken c = kosinüs(açı_derece + 0.0)
    değişken s = sinüs(açı_derece + 0.0)
    döndür listeden_matris([[c, -s], [s, c]])

işlev ölçek_matrisi_2b(sx, sy)
    döndür listeden_matris([[sx + 0.0, 0.0], [0.0, sy + 0.0]])
örnekler:
    vektör_çarp(ölçek_matrisi_2b(2.0, 3.0), [4.0, 5.0]) == [8.0, 15.0]
