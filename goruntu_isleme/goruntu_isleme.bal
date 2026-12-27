# goruntu_isleme — Düz bayt tamponları üzerinde görüntü işleme: kırpma, yeniden boyutlandırma, maske ve beyaz zemin dekupesi

sabit _KESINLIK = 4194304        # 2 ** 22: yeniden boyutlandırma katsayılarının sabit noktalı ölçeği
sabit _YARIM = 2097152           # 2 ** 21: sabit noktalı yuvarlama payı

kalıp Görüntü:
    # Satır satır, iç içe kanallı tampon: veri[(y * genişlik + x) * kanal + k], değerler 0..255.
    # kanal: 1 (gri ya da maske), 3 (RGB), 4 (RGBA)
    genişlik = 0
    yükseklik = 0
    kanal = 4
    veri = []

    işlev kur(genişlik, yükseklik, kanal, veri)
        bu.genişlik = genişlik
        bu.yükseklik = yükseklik
        bu.kanal = kanal
        bu.veri = veri

    işlev piksel(x, y)
        değişken i = (y * bu.genişlik + x) * bu.kanal
        döndür bu.veri[i : i + bu.kanal]

işlev görüntü(genişlik, yükseklik, kanal, veri)
    eğer genişlik <= 0 veya yükseklik <= 0 ise
        hata_fırlat("Görüntünün genişliği ve yüksekliği pozitif olmalı.")
    eğer kanal != 1 ve kanal != 3 ve kanal != 4 ise
        hata_fırlat("Görüntünün kanal sayısı 1, 3 ya da 4 olmalı.")
    eğer uzunluk(veri) != genişlik * yükseklik * kanal ise
        hata_fırlat("Tampon uzunluğu görüntü boyutuna uymuyor: {uzunluk(veri)} bayt, beklenen {genişlik * yükseklik * kanal}.")
    döndür Görüntü(genişlik, yükseklik, kanal, veri)

işlev dolu_görüntü(genişlik, yükseklik, renk)
    # Tek renkle dolu görüntü; renk kanal sayısı kadar değer taşır: [r, g, b] ya da [r, g, b, a]
    değişken veri = []
    değişken k = uzunluk(renk)
    değişken i = 0
    i < genişlik * yükseklik iken
        değişken c = 0
        c < k iken
            veri.ekle(renk[c])
            c += 1
        i += 1
    döndür görüntü(genişlik, yükseklik, k, veri)
örnekler:
    dolu_görüntü(2, 1, [1, 2, 3]).veri == [1, 2, 3, 1, 2, 3]

işlev kanal_dönüştür(g, kanal)
    # RGB → RGBA (alfa 255), RGBA → RGB (alfa atılır), gri → RGB/RGBA
    eğer g.kanal == kanal ise
        döndür Görüntü(g.genişlik, g.yükseklik, kanal, g.veri[:])
    eğer kanal != 3 ve kanal != 4 ise
        hata_fırlat("'kanal_dönüştür' için hedef kanal sayısı 3 ya da 4 olmalı.")
    değişken veri = []
    değişken v = g.veri
    değişken n = uzunluk(v)
    değişken adım = g.kanal
    değişken i = 0
    i < n iken
        eğer adım == 1 ise
            veri.ekle(v[i])
            veri.ekle(v[i])
            veri.ekle(v[i])
        değilse
            veri.ekle(v[i])
            veri.ekle(v[i + 1])
            veri.ekle(v[i + 2])
        eğer kanal == 4 ise
            veri.ekle(255)
        i += adım
    döndür Görüntü(g.genişlik, g.yükseklik, kanal, veri)

işlev alfa_koy(g, maske)
    # RGB'nin üzerine tek kanallı maskeyi alfa olarak koyar; RGBA'nın alfasını değiştirir
    eğer maske.kanal != 1 veya maske.genişlik != g.genişlik veya maske.yükseklik != g.yükseklik ise
        hata_fırlat("'alfa_koy' için maske tek kanallı ve görüntüyle aynı boyutta olmalı.")
    değişken s = kanal_dönüştür(g, 4)
    değişken v = s.veri
    değişken m = maske.veri
    değişken n = uzunluk(m)
    değişken i = 0
    i < n iken
        v[i * 4 + 3] = m[i]
        i += 1
    döndür s

işlev gri_yap(g)
    # Parlaklık (ITU-R 601): tek kanallı görüntü verir; alfa göz önüne alınmaz
    eğer g.kanal == 1 ise
        döndür Görüntü(g.genişlik, g.yükseklik, 1, g.veri[:])
    değişken v = g.veri
    değişken veri = []
    değişken n = uzunluk(v)
    değişken i = 0
    i < n iken
        veri.ekle((v[i] * 19595 + v[i + 1] * 38470 + v[i + 2] * 7471 + 32768) // 65536)
        i += g.kanal
    döndür Görüntü(g.genişlik, g.yükseklik, 1, veri)
örnekler:
    gri_yap(görüntü(2, 1, 3, [255, 255, 255, 255, 0, 0])).veri == [255, 76]

işlev üstüne_koy(zemin, g, x, y)
    # `g` görüntüsünü alfasına göre zemin tuvaline karıştırır (zemini yerinde değiştirir); tuvalin dışı atlanır
    eğer zemin.kanal != 3 veya (g.kanal != 3 ve g.kanal != 4) ise
        hata_fırlat("'üstüne_koy' için zemin RGB, üstteki görüntü RGB ya da RGBA olmalı.")
    değişken zv = zemin.veri
    değişken gv = g.veri
    değişken k = g.kanal
    değişken gy = 0
    gy < g.yükseklik iken
        değişken ty = y + gy
        eğer ty >= 0 ve ty < zemin.yükseklik ise
            değişken gx = 0
            gx < g.genişlik iken
                değişken tx = x + gx
                eğer tx >= 0 ve tx < zemin.genişlik ise
                    değişken p = (gy * g.genişlik + gx) * k
                    değişken h = (ty * zemin.genişlik + tx) * 3
                    değişken a = k == 4 ise gv[p + 3] yoksa 255
                    değişken c = 0
                    c < 3 iken
                        değişken t = zv[h + c] * (255 - a) + gv[p + c] * a + 128
                        zv[h + c] = (t // 256 + t) // 256
                        c += 1
                gx += 1
        gy += 1

işlev sınır_kutusu(g)
    # Boş olmayan alan: [sol, üst, sağ, alt] (sağ ve alt hariç). RGBA'da yalnız alfaya bakılır.
    # Görüntü tümüyle boşsa boş liste döner.
    değişken w = g.genişlik
    değişken h = g.yükseklik
    değişken k = g.kanal
    değişken v = g.veri
    değişken sol = w
    değişken sağ = 0
    değişken üst = -1
    değişken alt = 0
    değişken y = 0
    y < h iken
        değişken satır = y * w * k
        değişken ilk = -1
        değişken x = 0
        x < w iken
            değişken i = satır + x * k
            değişken dolu = v[i + k - 1] != 0
            eğer k == 3 ve değil dolu ise
                dolu = v[i] != 0 veya v[i + 1] != 0
            eğer dolu ise
                ilk = x
                kır
            x += 1
        eğer ilk >= 0 ise
            eğer üst < 0 ise
                üst = y
            alt = y + 1
            eğer ilk < sol ise
                sol = ilk
            x = w - 1
            x >= sağ iken
                değişken i = satır + x * k
                değişken dolu = v[i + k - 1] != 0
                eğer k == 3 ve değil dolu ise
                    dolu = v[i] != 0 veya v[i + 1] != 0
                eğer dolu ise
                    sağ = x + 1
                    kır
                x -= 1
        y += 1
    eğer üst < 0 ise
        döndür []
    döndür [sol, üst, sağ, alt]

işlev kes(g, sol, üst, sağ, alt)
    # [sol, sağ) × [üst, alt) dikdörtgenini yeni görüntü olarak verir
    eğer sol < 0 veya üst < 0 veya sağ > g.genişlik veya alt > g.yükseklik veya sol >= sağ veya üst >= alt ise
        hata_fırlat("'kes' dikdörtgeni görüntünün dışına taşıyor ya da boş: {sol}, {üst}, {sağ}, {alt} (görüntü {g.genişlik}×{g.yükseklik}).")
    değişken k = g.kanal
    değişken v = g.veri
    değişken veri = []
    değişken y = üst
    y < alt iken
        değişken i = (y * g.genişlik + sol) * k
        değişken son = (y * g.genişlik + sağ) * k
        i < son iken
            veri.ekle(v[i])
            i += 1
        y += 1
    döndür Görüntü(sağ - sol, alt - üst, k, veri)

işlev boşluğu_kes(g)
    # Görüntüyü boş olmayan alanına kırpar; tümüyle boş görüntüyü olduğu gibi verir
    değişken kutu = sınır_kutusu(g)
    eğer uzunluk(kutu) == 0 ise
        döndür g
    eğer kutu[0] == 0 ve kutu[1] == 0 ve kutu[2] == g.genişlik ve kutu[3] == g.yükseklik ise
        döndür g
    döndür kes(g, kutu[0], kutu[1], kutu[2], kutu[3])

# --- Yeniden boyutlandırma (Pillow'un sabit noktalı 8 bitlik yöntemi) ---

işlev _süzgeç_yarıçapı(süzgeç)
    eğer süzgeç == "lanczos" ise
        döndür 3.0
    eğer süzgeç == "bikübik" ise
        döndür 2.0
    eğer süzgeç == "doğrusal" ise
        döndür 1.0
    hata_fırlat("Bilinmeyen süzgeç: '{süzgeç}' (lanczos, bikübik, doğrusal).")

işlev _sinc(x)
    eğer x == 0.0 ise
        döndür 1.0
    döndür sinüs(x * 180.0) / (x * PI)

işlev _süzgeç_değeri(süzgeç, x)
    değişken m = x < 0.0 ise -x yoksa x
    eğer süzgeç == "lanczos" ise
        eğer x >= -3.0 ve x < 3.0 ise
            döndür _sinc(x) * _sinc(x / 3.0)
        döndür 0.0
    eğer süzgeç == "bikübik" ise
        eğer m < 1.0 ise
            döndür (1.5 * m - 2.5) * m * m + 1.0
        eğer m < 2.0 ise
            döndür (((m - 5.0) * m + 8.0) * m - 4.0) * -0.5
        döndür 0.0
    döndür m < 1.0 ise 1.0 - m yoksa 0.0

işlev _katsayılar(girdi_boyu, çıktı_boyu, süzgeç)
    # Her çıktı pikseli için: baş indeksi, katsayı sayısı ve toplamı 2 ** 22 olan sabit noktalı katsayılar.
    # Düz liste: [baş, adet, k0, k1, …, baş, adet, …]; konumlar ayrı listede
    değişken ölçek = (girdi_boyu + 0.0) / çıktı_boyu
    değişken süzgeç_ölçeği = ölçek < 1.0 ise 1.0 yoksa ölçek
    değişken yarıçap = _süzgeç_yarıçapı(süzgeç) * süzgeç_ölçeği
    değişken düz = []
    değişken xx = 0
    xx < çıktı_boyu iken
        değişken merkez = (xx + 0.5) * ölçek
        değişken baş = taban(merkez - yarıçap + 0.5)
        eğer baş < 0 ise
            baş = 0
        değişken son = taban(merkez + yarıçap + 0.5)
        eğer son > girdi_boyu ise
            son = girdi_boyu
        değişken ağırlıklar = []
        değişken toplam_ağırlık = 0.0
        değişken x = baş
        x < son iken
            değişken ağırlık = _süzgeç_değeri(süzgeç, (x - merkez + 0.5) / süzgeç_ölçeği) + 0.0
            ağırlıklar.ekle(ağırlık)
            toplam_ağırlık += ağırlık
            x += 1
        düz.ekle(baş)
        düz.ekle(son - baş)
        değişken i = 0
        i < son - baş iken
            değişken a = ağırlıklar[i]
            eğer toplam_ağırlık != 0.0 ise
                a = a / toplam_ağırlık
            # sıfırdan uzağa yarım yuvarlama
            eğer a < 0.0 ise
                düz.ekle(0 - taban(0.5 - a * _KESINLIK))
            değilse
                düz.ekle(taban(0.5 + a * _KESINLIK))
            i += 1
        xx += 1
    döndür düz

işlev _yatay_geçiş(v, w, h, k, yeni_w, süzgeç)
    değişken kat = _katsayılar(w, yeni_w, süzgeç)
    değişken nk = uzunluk(kat)
    değişken veri = []
    değişken y = 0
    y < h iken
        değişken satır = y * w * k
        değişken p = 0
        p < nk iken
            değişken baş = satır + kat[p] * k
            değişken adet = kat[p + 1]
            p += 2
            değişken c = 0
            c < k iken
                değişken t = _YARIM
                değişken i = baş + c
                değişken j = 0
                j < adet iken
                    t += v[i] * kat[p + j]
                    i += k
                    j += 1
                eğer t < 0 ise
                    veri.ekle(0)
                değilse
                    t = t // _KESINLIK
                    veri.ekle(t > 255 ise 255 yoksa t)
                c += 1
            p += adet
        y += 1
    döndür veri

işlev _dikey_geçiş(v, w, h, k, yeni_h, süzgeç)
    değişken kat = _katsayılar(h, yeni_h, süzgeç)
    değişken nk = uzunluk(kat)
    değişken veri = []
    değişken satır_boyu = w * k
    değişken p = 0
    p < nk iken
        değişken baş = kat[p] * satır_boyu
        değişken adet = kat[p + 1]
        p += 2
        değişken x = 0
        x < satır_boyu iken
            değişken t = _YARIM
            değişken i = baş + x
            değişken j = 0
            j < adet iken
                t += v[i] * kat[p + j]
                i += satır_boyu
                j += 1
            eğer t < 0 ise
                veri.ekle(0)
            değilse
                t = t // _KESINLIK
                veri.ekle(t > 255 ise 255 yoksa t)
            x += 1
        p += adet
    döndür veri

işlev _alfa_ile_çarp(v)
    # RGB'yi alfa ile çarpar (kenarda saydam piksellerin rengi karışmasın diye); a * b / 255 yuvarlaması
    değişken veri = []
    değişken n = uzunluk(v)
    değişken i = 0
    i < n iken
        değişken a = v[i + 3]
        eğer a == 255 ise
            veri.ekle(v[i])
            veri.ekle(v[i + 1])
            veri.ekle(v[i + 2])
        değilse eğer a == 0 ise
            veri.ekle(0)
            veri.ekle(0)
            veri.ekle(0)
        değilse
            değişken c = 0
            c < 3 iken
                değişken t = v[i + c] * a + 128
                veri.ekle((t // 256 + t) // 256)
                c += 1
        veri.ekle(a)
        i += 4
    döndür veri

işlev _alfaya_böl(v)
    değişken n = uzunluk(v)
    değişken i = 0
    i < n iken
        değişken a = v[i + 3]
        eğer a != 255 ve a != 0 ise
            değişken c = 0
            c < 3 iken
                değişken t = 255 * v[i + c] // a
                v[i + c] = t > 255 ise 255 yoksa t
                c += 1
        i += 4

işlev yeniden_boyutla(g, genişlik, yükseklik, süzgeç = "lanczos")
    # Süzgeçler: lanczos, bikübik, doğrusal. Sonuç Pillow'un Image.resize çıktısıyla aynıdır.
    eğer genişlik <= 0 veya yükseklik <= 0 ise
        hata_fırlat("'yeniden_boyutla' için genişlik ve yükseklik pozitif olmalı.")
    değişken yarıçap = _süzgeç_yarıçapı(süzgeç)
    eğer genişlik == g.genişlik ve yükseklik == g.yükseklik ise
        döndür Görüntü(genişlik, yükseklik, g.kanal, g.veri[:])
    değişken v = g.veri
    eğer g.kanal == 4 ise
        v = _alfa_ile_çarp(v)
    eğer genişlik != g.genişlik ise
        v = _yatay_geçiş(v, g.genişlik, g.yükseklik, g.kanal, genişlik, süzgeç)
    eğer yükseklik != g.yükseklik ise
        v = _dikey_geçiş(v, genişlik, g.yükseklik, g.kanal, yükseklik, süzgeç)
    eğer g.kanal == 4 ise
        _alfaya_böl(v)
    döndür Görüntü(genişlik, yükseklik, g.kanal, v)

# --- Maskeler: tek kanallı, 0 ya da 1 değerli düz listeler ---

işlev kenar_dolgusu(maske, genişlik, yükseklik)
    # Maskenin görüntü kenarına (4 komşulukla) bağlı bölümü
    değişken n = genişlik * yükseklik
    değişken sonuç = [0 her i için 1 .. n içinde]
    değişken yığın = []
    değişken x = 0
    x < genişlik iken
        yığın.ekle(x)
        yığın.ekle(n - genişlik + x)
        x += 1
    değişken y = 0
    y < yükseklik iken
        yığın.ekle(y * genişlik)
        yığın.ekle(y * genişlik + genişlik - 1)
        y += 1
    değişken üst = uzunluk(yığın)
    üst > 0 iken
        üst -= 1
        değişken i = yığın[üst]
        eğer maske[i] == 0 veya sonuç[i] == 1 ise
            devam
        # Satır boyunca iki yana yayıl, üst ve alt satırların yeni parçalarını yığına koy
        değişken satır = i // genişlik * genişlik
        değişken sol = i
        sol > satır ve maske[sol - 1] == 1 ve sonuç[sol - 1] == 0 iken
            sol -= 1
        değişken sağ = i
        sağ < satır + genişlik - 1 ve maske[sağ + 1] == 1 ve sonuç[sağ + 1] == 0 iken
            sağ += 1
        değişken üst_açık = yanlış
        değişken alt_açık = yanlış
        değişken j = sol
        j <= sağ iken
            sonuç[j] = 1
            eğer j >= genişlik ise
                değişken yukarı = maske[j - genişlik] == 1 ve sonuç[j - genişlik] == 0
                eğer yukarı ve değil üst_açık ise
                    eğer üst < uzunluk(yığın) ise
                        yığın[üst] = j - genişlik
                    değilse
                        yığın.ekle(j - genişlik)
                    üst += 1
                üst_açık = yukarı
            eğer j < n - genişlik ise
                değişken aşağı = maske[j + genişlik] == 1 ve sonuç[j + genişlik] == 0
                eğer aşağı ve değil alt_açık ise
                    eğer üst < uzunluk(yığın) ise
                        yığın[üst] = j + genişlik
                    değilse
                        yığın.ekle(j + genişlik)
                    üst += 1
                alt_açık = aşağı
            j += 1
    döndür sonuç
örnekler:
    kenar_dolgusu([1, 0, 0, 0, 1, 0, 0, 0, 0], 3, 3) == [1, 0, 0, 0, 0, 0, 0, 0, 0]

işlev genişlet(maske, genişlik, yükseklik, yarıçap = 1)
    # Maskeyi 4 komşulukla `yarıçap` kez büyütür
    değişken kaynak = maske[:]
    değişken tur = 0
    tur < yarıçap iken
        değişken hedef = kaynak[:]
        değişken i = 0
        değişken y = 0
        y < yükseklik iken
            değişken x = 0
            x < genişlik iken
                eğer kaynak[i] == 1 ise
                    eğer x > 0 ise
                        hedef[i - 1] = 1
                    eğer x < genişlik - 1 ise
                        hedef[i + 1] = 1
                    eğer y > 0 ise
                        hedef[i - genişlik] = 1
                    eğer y < yükseklik - 1 ise
                        hedef[i + genişlik] = 1
                i += 1
                x += 1
            y += 1
        kaynak = hedef
        tur += 1
    döndür kaynak
örnekler:
    genişlet([0, 0, 0, 0, 1, 0, 0, 0, 0], 3, 3) == [0, 1, 0, 1, 1, 1, 0, 1, 0]

işlev büyük_bölgeler(maske, genişlik, yükseklik, en_az)
    # Maskenin 4 komşulukla bağlı bölgelerinden en az `en_az` pikselli olanlar
    değişken n = genişlik * yükseklik
    değişken görüldü = [0 her i için 1 .. n içinde]
    değişken sonuç = [0 her i için 1 .. n içinde]
    değişken başlangıç = 0
    başlangıç < n iken
        eğer maske[başlangıç] == 1 ve görüldü[başlangıç] == 0 ise
            değişken bölge = [başlangıç]
            görüldü[başlangıç] = 1
            değişken okunan = 0
            okunan < uzunluk(bölge) iken
                değişken i = bölge[okunan]
                okunan += 1
                değişken x = i % genişlik
                eğer x > 0 ve maske[i - 1] == 1 ve görüldü[i - 1] == 0 ise
                    görüldü[i - 1] = 1
                    bölge.ekle(i - 1)
                eğer x < genişlik - 1 ve maske[i + 1] == 1 ve görüldü[i + 1] == 0 ise
                    görüldü[i + 1] = 1
                    bölge.ekle(i + 1)
                eğer i >= genişlik ve maske[i - genişlik] == 1 ve görüldü[i - genişlik] == 0 ise
                    görüldü[i - genişlik] = 1
                    bölge.ekle(i - genişlik)
                eğer i < n - genişlik ve maske[i + genişlik] == 1 ve görüldü[i + genişlik] == 0 ise
                    görüldü[i + genişlik] = 1
                    bölge.ekle(i + genişlik)
            eğer uzunluk(bölge) >= en_az ise
                değişken j = 0
                j < uzunluk(bölge) iken
                    sonuç[bölge[j]] = 1
                    j += 1
        başlangıç += 1
    döndür sonuç
örnekler:
    büyük_bölgeler([1, 0, 1, 0, 0, 1], 3, 2, 2) == [0, 0, 1, 0, 0, 1]

# --- Beyaz zemin dekupesi ---

işlev _yumuşak_alfalar()
    # Kenar pikselinin alfası: en koyu kanalı 70 ve altındaysa 1, 255 ise 0, arada (255 - m) / 185.
    # Oran 24 anlamlı bite yuvarlanır (tek duyarlıklı sayı); böylece kesme sonrası bayt her kipte aynı çıkar.
    değişken sonuç = []
    değişken m = 0
    m < 256 iken
        değişken pay = 255 - m
        eğer pay >= 185 ise
            sonuç.ekle(1.0)
        değilse eğer pay == 0 ise
            sonuç.ekle(0.0)
        değilse
            değişken t = 1
            pay * t < 185 iken
                t = t * 2
            değişken k = (pay * t * 16777216 + 185) // 370
            sonuç.ekle((k + 0.0) / (8388608 * t))
        m += 1
    döndür sonuç

işlev _arındırılmış_renkler(alfalar)
    # [m * 256 + c]: en koyu kanalı m olan kenar pikselinin c değerli kanalından beyaz zemin payı çıkarılmış hâli
    değişken sonuç = []
    değişken m = 0
    m < 256 iken
        değişken a = alfalar[m]
        değişken c = 0
        c < 256 iken
            değişken d = 0
            eğer a > 0.0 ise
                d = taban(255.0 - (255 - c) / a)
            sonuç.ekle(d < 0 ise 0 yoksa d)
            c += 1
        m += 1
    döndür sonuç

işlev beyaz_zemini_kaldır(g, beyaz_en_az = 232, renk_farkı = 22, bant = 2, gölge = yanlış, delik = 0.0, kırp = doğru)
    # Beyaz zeminli, koyu konturlu çizimi saydam zemine alır:
    #   1) kenara bağlı beyaza yakın alan zemindir (gölge doğruysa kenara bağlı açık gri yer gölgesi de)
    #   2) zemine `bant` piksel yakın kenar yumuşak alfa alır ve rengindeki beyaz payı çıkarılır
    #   3) delik > 0 ise görüntünün bu oranından büyük kapalı bembeyaz alanlar da (makas sapı gibi) delinir
    eğer g.kanal != 3 ve g.kanal != 4 ise
        hata_fırlat("'beyaz_zemini_kaldır' için görüntü RGB ya da RGBA olmalı.")
    değişken w = g.genişlik
    değişken h = g.yükseklik
    değişken k = g.kanal
    değişken v = g.veri
    değişken n = w * h
    değişken en_az = []        # pikselin en koyu ve en açık kanalı
    değişken fark = []
    değişken zemin_gibi = []
    değişken i = 0
    i < n iken
        değişken r = v[i * k]
        değişken y = v[i * k + 1]
        değişken m = v[i * k + 2]
        değişken küçük = r < y ise r yoksa y
        eğer m < küçük ise
            küçük = m
        değişken büyük = r > y ise r yoksa y
        eğer m > büyük ise
            büyük = m
        en_az.ekle(küçük)
        fark.ekle(büyük - küçük)
        değişken z = küçük >= beyaz_en_az ve büyük - küçük <= renk_farkı
        eğer gölge ve değil z ise
            z = küçük >= 170 ve büyük - küçük <= 16
        zemin_gibi.ekle(z ise 1 yoksa 0)
        i += 1
    değişken zemin = kenar_dolgusu(zemin_gibi, w, h)
    eğer delik > 0.0 ise
        değişken kapalı = []
        i = 0
        i < n iken
            kapalı.ekle(en_az[i] >= 246 ve fark[i] <= 12 ve zemin[i] == 0 ise 1 yoksa 0)
            i += 1
        değişken delikler = büyük_bölgeler(kapalı, w, h, delik * n)
        i = 0
        i < n iken
            eğer delikler[i] == 1 ise
                zemin[i] = 1
            i += 1
    değişken yakın = genişlet(zemin, w, h, bant)
    değişken alfalar = _yumuşak_alfalar()
    değişken renkler = _arındırılmış_renkler(alfalar)
    değişken veri = []
    i = 0
    i < n iken
        değişken p = i * k
        eğer zemin[i] == 1 ise
            veri.ekle(v[p])
            veri.ekle(v[p + 1])
            veri.ekle(v[p + 2])
            veri.ekle(0)
        değilse eğer yakın[i] == 1 ise
            değişken t = en_az[i] * 256
            veri.ekle(renkler[t + v[p]])
            veri.ekle(renkler[t + v[p + 1]])
            veri.ekle(renkler[t + v[p + 2]])
            veri.ekle(taban(alfalar[en_az[i]] * 255.0))
        değilse
            veri.ekle(v[p])
            veri.ekle(v[p + 1])
            veri.ekle(v[p + 2])
            veri.ekle(255)
        i += 1
    değişken sonuç = Görüntü(w, h, 4, veri)
    eğer kırp ise
        döndür boşluğu_kes(sonuç)
    döndür sonuç
