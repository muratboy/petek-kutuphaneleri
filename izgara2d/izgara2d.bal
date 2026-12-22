# izgara2d — 2B ızgara, A* en kısa yol bulma, bölge doldurma (flood fill) ve Bresenham görüş hattı

işlev manhattan(x1, y1, x2, y2)
    döndür mutlak(x1 - x2) + mutlak(y1 - y2)
örnekler:
    manhattan(0, 0, 3, 4) == 7
    manhattan(2, 5, 2, 5) == 0

işlev chebyshev(x1, y1, x2, y2)
    değişken dx = mutlak(x1 - x2)
    değişken dy = mutlak(y1 - y2)
    döndür dx > dy ise dx yoksa dy
örnekler:
    chebyshev(0, 0, 3, 4) == 4
    chebyshev(5, 2, 1, 2) == 4

işlev oklid(x1, y1, x2, y2)
    değişken dx = (x1 - x2) + 0.0
    değişken dy = (y1 - y2) + 0.0
    döndür karekök(dx * dx + dy * dy)
örnekler:
    oklid(0, 0, 3, 4) == 5

işlev çizgi_noktaları(x0, y0, x1, y1)
    değişken noktalar = []
    değişken x = x0
    değişken y = y0
    değişken dx = mutlak(x1 - x0)
    değişken dy = mutlak(y1 - y0)
    değişken sx = x0 < x1 ise 1 yoksa -1
    değişken sy = y0 < y1 ise 1 yoksa -1
    değişken err = dx - dy
    sürekli tekrarla
        noktalar.ekle([x, y])
        eğer x == x1 ve y == y1 ise
            kır
        değişken e2 = 2 * err
        eğer e2 > -dy ise
            err -= dy
            x += sx
        eğer e2 < dx ise
            err += dx
            y += sy
    döndür noktalar
örnekler:
    çizgi_noktaları(0, 0, 2, 0) == [[0, 0], [1, 0], [2, 0]]
    çizgi_noktaları(0, 0, 2, 2) == [[0, 0], [1, 1], [2, 2]]

işlev _yigin_ekle(f_ler, indeksler, f_deger, idx)
    f_ler.ekle(f_deger)
    indeksler.ekle(idx)
    değişken i = uzunluk(f_ler) - 1
    i > 0 iken
        değişken p = (i - 1) // 2
        eğer f_ler[i] < f_ler[p] ise
            değişken tf = f_ler[i]
            f_ler[i] = f_ler[p]
            f_ler[p] = tf
            değişken ti = indeksler[i]
            indeksler[i] = indeksler[p]
            indeksler[p] = ti
            i = p
        değilse
            kır

işlev _yigin_cikar(f_ler, indeksler)
    değişken n = uzunluk(f_ler)
    değişken en_iyi = indeksler[0]
    değişken son_f = f_ler.çıkar()
    değişken son_i = indeksler.çıkar()
    eğer n > 1 ise
        f_ler[0] = son_f
        indeksler[0] = son_i
        değişken i = 0
        değişken boyut = n - 1
        sürekli tekrarla
            değişken sol = 2 * i + 1
            değişken sag = 2 * i + 2
            değişken kucuk = i
            eğer sol < boyut ve f_ler[sol] < f_ler[kucuk] ise
                kucuk = sol
            eğer sag < boyut ve f_ler[sag] < f_ler[kucuk] ise
                kucuk = sag
            eğer kucuk == i ise
                kır
            değişken tf = f_ler[i]
            f_ler[i] = f_ler[kucuk]
            f_ler[kucuk] = tf
            değişken ti = indeksler[i]
            indeksler[i] = indeksler[kucuk]
            indeksler[kucuk] = ti
            i = kucuk
    döndür en_iyi

kalıp Izgara:
    genişlik = 1
    yükseklik = 1
    hücreler = []

    işlev kur(genişlik, yükseklik, varsayılan = 0)
        eğer genişlik <= 0 veya yükseklik <= 0 ise
            hata_fırlat("Izgara boyutları sıfırdan büyük olmalı.")
        bu.genişlik = genişlik
        bu.yükseklik = yükseklik
        bu.hücreler = []
        değişken toplam_h = genişlik * yükseklik
        değişken i = 0
        i < toplam_h iken
            bu.hücreler.ekle(varsayılan)
            i += 1

    işlev sınırda_mı(x, y)
        döndür x >= 0 ve x < bu.genişlik ve y >= 0 ve y < bu.yükseklik

    işlev _indeks(x, y)
        eğer değil bu.sınırda_mı(x, y) ise
            hata_fırlat("Izgara koordinatı sınır dışında: ({x}, {y})")
        döndür y * bu.genişlik + x

    işlev al(x, y)
        döndür bu.hücreler[bu._indeks(x, y)]

    işlev koy(x, y, değer)
        bu.hücreler[bu._indeks(x, y)] = değer

    işlev doldur(değer)
        değişken n = uzunluk(bu.hücreler)
        değişken i = 0
        i < n iken
            bu.hücreler[i] = değer
            i += 1

    işlev dikdörtgen_doldur(x0, y0, x1, y1, değer)
        değişken y = y0
        y <= y1 iken
            değişken x = x0
            x <= x1 iken
                eğer bu.sınırda_mı(x, y) ise
                    bu.hücreler[y * bu.genişlik + x] = değer
                x += 1
            y += 1

    işlev geçilebilir_mi(x, y, duvar_değeri = 1)
        döndür bu.sınırda_mı(x, y) ve bu.hücreler[y * bu.genişlik + x] != duvar_değeri

    işlev komşular(x, y, duvar_değeri = 1, çapraz = yanlış)
        değişken sonuç = []
        değişken yönler = [[1, 0], [-1, 0], [0, 1], [0, -1]]
        her yon içinde yönler
            değişken nx = x + yon[0]
            değişken ny = y + yon[1]
            eğer bu.geçilebilir_mi(nx, ny, duvar_değeri) ise
                sonuç.ekle([nx, ny])
        eğer çapraz ise
            değişken caprazlar = [[1, 1], [1, -1], [-1, 1], [-1, -1]]
            her yon içinde caprazlar
                değişken nx = x + yon[0]
                değişken ny = y + yon[1]
                # Köşe kesmeyi önle: iki dik komşunun ikisi de geçilebilir olmalı
                eğer bu.geçilebilir_mi(nx, ny, duvar_değeri) ve bu.geçilebilir_mi(x + yon[0], y, duvar_değeri) ve bu.geçilebilir_mi(x, y + yon[1], duvar_değeri) ise
                    sonuç.ekle([nx, ny])
        döndür sonuç

    işlev en_kısa_yol(bas_x, bas_y, hedef_x, hedef_y, duvar_değeri = 1, çapraz = yanlış)
        eğer değil bu.geçilebilir_mi(bas_x, bas_y, duvar_değeri) veya değil bu.geçilebilir_mi(hedef_x, hedef_y, duvar_değeri) ise
            döndür []
        değişken bas_idx = bas_y * bu.genişlik + bas_x
        değişken hedef_idx = hedef_y * bu.genişlik + hedef_x
        eğer bas_idx == hedef_idx ise
            döndür [[bas_x, bas_y]]

        değişken n = bu.genişlik * bu.yükseklik
        sabit SONSUZ = 999999999
        değişken g_skor = []
        değişken onceki = []
        değişken kapali = []
        değişken i = 0
        i < n iken
            g_skor.ekle(SONSUZ)
            onceki.ekle(-1)
            kapali.ekle(yanlış)
            i += 1

        g_skor[bas_idx] = 0
        değişken acik_f = []
        değişken acik_i = []
        değişken ilk_h = çapraz ise (chebyshev(bas_x, bas_y, hedef_x, hedef_y) * 10) yoksa (manhattan(bas_x, bas_y, hedef_x, hedef_y) * 10)
        _yigin_ekle(acik_f, acik_i, ilk_h, bas_idx)

        değişken bulundu = yanlış
        uzunluk(acik_i) > 0 iken
            değişken cur = _yigin_cikar(acik_f, acik_i)
            eğer kapali[cur] ise
                devam
            kapali[cur] = doğru
            eğer cur == hedef_idx ise
                bulundu = doğru
                kır
            değişken cx = cur % bu.genişlik
            değişken cy = cur // bu.genişlik
            her k içinde bu.komşular(cx, cy, duvar_değeri, çapraz)
                değişken nx = k[0]
                değişken ny = k[1]
                değişken nidx = ny * bu.genişlik + nx
                eğer kapali[nidx] ise
                    devam
                değişken adim_maliyeti = (nx != cx ve ny != cy) ise 14 yoksa 10
                değişken yeni_g = g_skor[cur] + adim_maliyeti
                eğer yeni_g < g_skor[nidx] ise
                    g_skor[nidx] = yeni_g
                    onceki[nidx] = cur
                    değişken h = çapraz ise (chebyshev(nx, ny, hedef_x, hedef_y) * 10) yoksa (manhattan(nx, ny, hedef_x, hedef_y) * 10)
                    _yigin_ekle(acik_f, acik_i, yeni_g + h, nidx)

        eğer değil bulundu ise
            döndür []
        değişken ters_yol = []
        değişken iz = hedef_idx
        iz != -1 iken
            ters_yol.ekle([iz % bu.genişlik, iz // bu.genişlik])
            iz = onceki[iz]
        döndür ters(ters_yol)

    işlev bölge_bul(bas_x, bas_y)
        eğer değil bu.sınırda_mı(bas_x, bas_y) ise
            döndür []
        değişken hedef_deger = bu.al(bas_x, bas_y)
        değişken n = bu.genişlik * bu.yükseklik
        değişken goruldu = []
        değişken i = 0
        i < n iken
            goruldu.ekle(yanlış)
            i += 1
        değişken bas_idx = bas_y * bu.genişlik + bas_x
        goruldu[bas_idx] = doğru
        değişken kuyruk = [bas_idx]
        değişken sonuc = []
        değişken bas = 0
        bas < uzunluk(kuyruk) iken
            değişken cur = kuyruk[bas]
            bas += 1
            değişken cx = cur % bu.genişlik
            değişken cy = cur // bu.genişlik
            sonuc.ekle([cx, cy])
            her yon içinde [[1, 0], [-1, 0], [0, 1], [0, -1]]
                değişken nx = cx + yon[0]
                değişken ny = cy + yon[1]
                eğer bu.sınırda_mı(nx, ny) ise
                    değişken nidx = ny * bu.genişlik + nx
                    eğer değil goruldu[nidx] ve bu.hücreler[nidx] == hedef_deger ise
                        goruldu[nidx] = doğru
                        kuyruk.ekle(nidx)
        döndür sonuc

    işlev görüş_açık_mı(x0, y0, x1, y1, duvar_değeri = 1)
        eğer değil bu.sınırda_mı(x0, y0) veya değil bu.sınırda_mı(x1, y1) ise
            döndür yanlış
        her nokta içinde çizgi_noktaları(x0, y0, x1, y1)
            eğer bu.al(nokta[0], nokta[1]) == duvar_değeri ise
                döndür yanlış
        döndür doğru

    işlev metne_çiz(duvar_değeri = 1, yol = [])
        değişken yol_indeks = {}
        her p içinde yol
            yol_indeks[p[1] * bu.genişlik + p[0]] = doğru
        değişken satirlar = []
        değişken y = 0
        y < bu.yükseklik iken
            değişken parcalar = []
            değişken x = 0
            x < bu.genişlik iken
                değişken idx = y * bu.genişlik + x
                eğer idx yol_indeks içinde ise
                    parcalar.ekle("*")
                değilse eğer bu.hücreler[idx] == duvar_değeri ise
                    parcalar.ekle("#")
                değilse
                    parcalar.ekle(".")
                x += 1
            satirlar.ekle(birleştir(parcalar))
            y += 1
        döndür birleştir(satirlar, "\n")

işlev haritadan_izgara(satırlar)
    eğer uzunluk(satırlar) == 0 ise
        hata_fırlat("Harita satırları boş olamaz.")
    değişken yük = uzunluk(satırlar)
    değişken gen = uzunluk(satırlar[0])
    eğer gen == 0 ise
        hata_fırlat("Harita satırları boş olamaz.")
    değişken izg = Izgara(gen, yük, 0)
    değişken y = 0
    y < yük iken
        değişken harfler = karakterler(satırlar[y])
        eğer uzunluk(harfler) != gen ise
            hata_fırlat("Tüm harita satırları eşit uzunlukta olmalı.")
        değişken x = 0
        x < gen iken
            eğer harfler[x] == "#" ise
                izg.koy(x, y, 1)
            x += 1
        y += 1
    döndür izg
