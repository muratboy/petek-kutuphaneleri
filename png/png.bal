# png — Saf Petek PNG okuyucu, yazıcı, çözücü, kodlayıcı ve üstveri okuyucu

kullan "sifreleme" sf olarak
kullan "sikistirma" sk olarak
kullan "goruntu_isleme" gi olarak

sabit _PNG_IMZA = [137, 80, 78, 71, 13, 10, 26, 10]
sabit _ADAM7_X0 = [0, 4, 0, 2, 0, 1, 0]
sabit _ADAM7_Y0 = [0, 0, 4, 0, 2, 0, 1]
sabit _ADAM7_DX = [8, 8, 4, 4, 2, 2, 1]
sabit _ADAM7_DY = [8, 8, 8, 4, 4, 2, 2]

kalıp PngBilgi:
    genişlik = 0
    yükseklik = 0
    bit_derinliği = 8
    renk_türü = 6
    geçişli = yanlış
    metinler = {}

    işlev kur(genişlik, yükseklik, bit_derinliği, renk_türü, geçişli, metinler)
        bu.genişlik = genişlik
        bu.yükseklik = yükseklik
        bu.bit_derinliği = bit_derinliği
        bu.renk_türü = renk_türü
        bu.geçişli = geçişli
        bu.metinler = metinler

işlev _sifir_liste(n)
    değişken l = []
    değişken i = 0
    iken i < n
        l.ekle(0)
        i += 1
    döndür l

işlev _oku_u32_be(b, i)
    döndür bit_veya(bit_veya(sola_kaydır(b[i], 24), sola_kaydır(b[i + 1], 16)), bit_veya(sola_kaydır(b[i + 2], 8), b[i + 3]))

işlev _oku_u16_be(b, i)
    döndür bit_veya(sola_kaydır(b[i], 8), b[i + 1])

işlev _yaz_u32_be(out, v)
    out.ekle(bit_ve(sağa_kaydır(v, 24), 255))
    out.ekle(bit_ve(sağa_kaydır(v, 16), 255))
    out.ekle(bit_ve(sağa_kaydır(v, 8), 255))
    out.ekle(bit_ve(v, 255))

işlev _bayt_denetle(veri)
    değişken n = uzunluk(veri)
    değişken i = 0
    iken i < n
        değişken b = veri[i]
        eğer b < 0 veya b > 255 ise
            hata_fırlat("Bayt değeri 0 ile 255 arasında olmalı ({i}. konumda {b} verildi).")
        i += 1

işlev _latin1_metin(bayt_listesi)
    değişken utf8 = []
    değişken n = uzunluk(bayt_listesi)
    değişken i = 0
    iken i < n
        değişken b = bayt_listesi[i]
        eğer b < 128 ise
            utf8.ekle(b)
        değilse
            utf8.ekle(192 + sağa_kaydır(b, 6))
            utf8.ekle(128 + bit_ve(b, 63))
        i += 1
    döndür bayttan_metin(utf8)

işlev _parca_adi_gecerli_mi(b0, b1, b2, b3)
    değişken i = 0
    değişken harfler = [b0, b1, b2, b3]
    iken i < 4
        değişken c = harfler[i]
        değişken buyuk = c >= 65 ve c <= 90
        değişken kucuk = c >= 97 ve c <= 122
        eğer değil buyuk ve değil kucuk ise
            döndür yanlış
        i += 1
    döndür doğru

işlev _parca_adi(b0, b1, b2, b3)
    döndür bayttan_metin([b0, b1, b2, b3])

işlev _ihdr_denetle(veri)
    eğer uzunluk(veri) != 13 ise
        hata_fırlat("IHDR parçası tam 13 bayt olmalı ({uzunluk(veri)} bayt verildi).")
    değişken w = _oku_u32_be(veri, 0)
    değişken h = _oku_u32_be(veri, 4)
    eğer w <= 0 veya w >= 2147483648 veya h <= 0 veya h >= 2147483648 ise
        hata_fırlat("Geçersiz PNG boyutu: {w}×{h}.")
    değişken bd = veri[8]
    değişken rt = veri[9]
    değişken sik = veri[10]
    değişken suz = veri[11]
    değişken gec = veri[12]
    eğer sik != 0 ise
        hata_fırlat("Desteklenmeyen PNG sıkıştırma yöntemi ({sik}).")
    eğer suz != 0 ise
        hata_fırlat("Desteklenmeyen PNG süzgeç yöntemi ({suz}).")
    eğer gec != 0 ve gec != 1 ise
        hata_fırlat("Geçersiz PNG geçiş yöntemi ({gec}).")

    değişken gecerli = yanlış
    eğer rt == 0 ise
        gecerli = bd == 1 veya bd == 2 veya bd == 4 veya bd == 8 veya bd == 16
    değilse eğer rt == 2 veya rt == 4 veya rt == 6 ise
        gecerli = bd == 8 veya bd == 16
    değilse eğer rt == 3 ise
        gecerli = bd == 1 veya bd == 2 veya bd == 4 veya bd == 8
    eğer değil gecerli ise
        hata_fırlat("Geçersiz PNG renk türü ({rt}) ve bit derinliği ({bd}) birleşimi.")
    döndür [w, h, bd, rt, gec]

işlev _kanal_sayisi(renk_turu)
    eğer renk_turu == 0 veya renk_turu == 3 ise
        döndür 1
    eğer renk_turu == 2 ise
        döndür 3
    eğer renk_turu == 4 ise
        döndür 2
    döndür 4

işlev _metin_parcasi_coz(tur, veri, metinler)
    değişken n = uzunluk(veri)
    # İlk NUL (0) anahtarı ayırır
    değişken nul = 0
    iken nul < n ve veri[nul] != 0
        nul += 1
    eğer nul == 0 veya nul >= n ise
        hata_fırlat("Geçersiz {tur} parçası: anahtar ayracı (NUL) eksik.")
    değişken anahtar = _latin1_metin(veri[0 : nul])

    eğer tur == "tEXt" ise
        metinler[anahtar] = _latin1_metin(veri[nul + 1 : n])
        döndür

    eğer tur == "zTXt" ise
        eğer nul + 2 > n ise
            hata_fırlat("Geçersiz zTXt parçası: sıkıştırma yöntemi eksik.")
        eğer veri[nul + 1] != 0 ise
            hata_fırlat("Desteklenmeyen zTXt sıkıştırma yöntemi ({veri[nul + 1]}).")
        değişken acik = sk.aç(veri[nul + 2 : n], "zlib")
        metinler[anahtar] = _latin1_metin(acik)
        döndür

    eğer tur == "iTXt" ise
        eğer nul + 3 > n ise
            hata_fırlat("Geçersiz iTXt parçası: başlık alanları eksik.")
        değişken sik_bayrak = veri[nul + 1]
        değişken sik_yontem = veri[nul + 2]
        eğer sik_bayrak != 0 ve sik_bayrak != 1 ise
            hata_fırlat("Geçersiz iTXt sıkıştırma bayrağı ({sik_bayrak}).")
        eğer sik_bayrak == 1 ve sik_yontem != 0 ise
            hata_fırlat("Desteklenmeyen iTXt sıkıştırma yöntemi ({sik_yontem}).")
        # Dil etiketi sonu NUL
        değişken p = nul + 3
        iken p < n ve veri[p] != 0
            p += 1
        eğer p >= n ise
            hata_fırlat("Geçersiz iTXt parçası: dil etiketi sonlandırılmamış.")
        p += 1
        # Çevrilmiş anahtar sonu NUL
        iken p < n ve veri[p] != 0
            p += 1
        eğer p >= n ise
            hata_fırlat("Geçersiz iTXt parçası: çevrilmiş anahtar sonlandırılmamış.")
        p += 1
        değişken metin_bayt = veri[p : n]
        eğer sik_bayrak == 1 ise
            metin_bayt = sk.aç(metin_bayt, "zlib")
        metinler[anahtar] = bayttan_metin(metin_bayt)

işlev _imza_denetle(baytlar)
    eğer uzunluk(baytlar) < 8 ise
        hata_fırlat("Geçersiz PNG: veri 8 baytlık imzadan kısa.")
    değişken i = 0
    iken i < 8
        eğer baytlar[i] != _PNG_IMZA[i] ise
            hata_fırlat("Geçersiz PNG imzası.")
        i += 1

# --- PNG Bilgi (Üstveri Okuma) ---

# piksel_denetle yanlışsa piksel verisi (IDAT) atlanır, bayt aralığı ve CRC32'si denetlenmez: çok sayıda büyük dosyanın
# yalnız üst verisi okunurken çok daha hızlıdır.
işlev png_bilgi(baytlar, piksel_denetle = doğru)
    eğer piksel_denetle ise
        _bayt_denetle(baytlar)
    _imza_denetle(baytlar)

    değişken n = uzunluk(baytlar)
    değişken konum = 8
    değişken ihdr_goruldu = yanlış
    değişken iend_goruldu = yanlış
    değişken w = 0
    değişken h = 0
    değişken bd = 0
    değişken rt = 0
    değişken gec = 0
    değişken metinler = {}

    iken konum < n
        eğer konum + 12 > n ise
            hata_fırlat("PNG parça başlığı yarım kesilmiş.")
        değişken uz = _oku_u32_be(baytlar, konum)
        eğer uz >= 2147483648 veya konum + 12 + uz > n ise
            hata_fırlat("PNG parçası yarım kesilmiş ya da uzunluğu geçersiz.")
        değişken t0 = baytlar[konum + 4]
        değişken t1 = baytlar[konum + 5]
        değişken t2 = baytlar[konum + 6]
        değişken t3 = baytlar[konum + 7]
        eğer değil _parca_adi_gecerli_mi(t0, t1, t2, t3) ise
            hata_fırlat("Geçersiz PNG parça adı.")
        değişken tur = _parca_adi(t0, t1, t2, t3)
        eğer piksel_denetle veya tur != "IDAT" ise
            eğer değil piksel_denetle ise
                _bayt_denetle(baytlar[konum : konum + 12 + uz])
            değişken crc_beklenen = _oku_u32_be(baytlar, konum + 8 + uz)
            değişken crc_gercek = sf.crc32_bayt_sayı(baytlar[konum + 4 : konum + 8 + uz])
            eğer crc_beklenen != crc_gercek ise
                hata_fırlat("PNG '{tur}' parçasının CRC32 denetimi tutmuyor.")

        değişken v_bas = konum + 8
        değişken v_son = v_bas + uz
        konum = v_son + 4

        eğer değil ihdr_goruldu ise
            eğer tur != "IHDR" ise
                hata_fırlat("İlk PNG parçası IHDR olmalı ('{tur}' bulundu).")
            değişken ih = _ihdr_denetle(baytlar[v_bas : v_son])
            w = ih[0]
            h = ih[1]
            bd = ih[2]
            rt = ih[3]
            gec = ih[4]
            ihdr_goruldu = doğru
        değilse eğer tur == "IHDR" ise
            hata_fırlat("Birden fazla IHDR parçası olamaz.")
        değilse eğer tur == "IEND" ise
            eğer uz != 0 ise
                hata_fırlat("IEND parçası boş olmalı.")
            iend_goruldu = doğru
            kır
        değilse eğer tur == "tEXt" veya tur == "zTXt" veya tur == "iTXt" ise
            _metin_parcasi_coz(tur, baytlar[v_bas : v_son], metinler)
        değilse eğer tur != "PLTE" ve tur != "IDAT" ve tur != "tRNS" ise
            eğer bit_ve(t0, 32) == 0 ise
                hata_fırlat("Bilinmeyen zorunlu PNG parçası: '{tur}'.")

    eğer değil ihdr_goruldu ise
        hata_fırlat("PNG dosyasında IHDR parçası yok.")
    eğer değil iend_goruldu ise
        hata_fırlat("PNG dosyasında IEND parçası eksik.")

    döndür PngBilgi(w, h, bd, rt, gec == 1, metinler)

# --- Süzgeç Çözme (5 PNG Süzgeci) ---

işlev _satir_suzgec_coz(ftur, ham, ham_bas, onceki, hedef, satir_bayt, bpp)
    eğer ftur == 0 ise
        değişken i = 0
        iken i < satir_bayt
            hedef[i] = ham[ham_bas + i]
            i += 1
        döndür

    eğer ftur == 1 ise
        değişken i = 0
        iken i < bpp ve i < satir_bayt
            hedef[i] = ham[ham_bas + i]
            i += 1
        iken i < satir_bayt
            hedef[i] = bit_ve(ham[ham_bas + i] + hedef[i - bpp], 255)
            i += 1
        döndür

    eğer ftur == 2 ise
        değişken i = 0
        iken i < satir_bayt
            hedef[i] = bit_ve(ham[ham_bas + i] + onceki[i], 255)
            i += 1
        döndür

    eğer ftur == 3 ise
        değişken i = 0
        iken i < bpp ve i < satir_bayt
            hedef[i] = bit_ve(ham[ham_bas + i] + sağa_kaydır(onceki[i], 1), 255)
            i += 1
        iken i < satir_bayt
            hedef[i] = bit_ve(ham[ham_bas + i] + sağa_kaydır(hedef[i - bpp] + onceki[i], 1), 255)
            i += 1
        döndür

    eğer ftur == 4 ise
        değişken i = 0
        iken i < bpp ve i < satir_bayt
            hedef[i] = bit_ve(ham[ham_bas + i] + onceki[i], 255)
            i += 1
        iken i < satir_bayt
            değişken a = hedef[i - bpp]
            değişken b = onceki[i]
            değişken c = onceki[i - bpp]
            değişken p = a + b - c
            değişken pa = p - a
            eğer pa < 0 ise
                pa = 0 - pa
            değişken pb = p - b
            eğer pb < 0 ise
                pb = 0 - pb
            değişken pc = p - c
            eğer pc < 0 ise
                pc = 0 - pc
            değişken pr = c
            eğer pa <= pb ve pa <= pc ise
                pr = a
            değilse eğer pb <= pc ise
                pr = b
            hedef[i] = bit_ve(ham[ham_bas + i] + pr, 255)
            i += 1
        döndür

    hata_fırlat("Geçersiz PNG satır süzgeç türü: {ftur}.")

# Hızlı yol: geçişsiz 8-bit RGB (tRNS'siz) ve 8-bit RGBA — ara satır kopyası olmadan doğrudan çıktı tamponuna
işlev _hizli_coz_8bit(ham, w, h, kanal)
    değişken satir_bayt = w * kanal
    değişken veri = []
    değişken ham_pos = 0
    değişken y = 0
    iken y < h
        değişken ftur = ham[ham_pos]
        ham_pos += 1
        değişken satir_bas = y * satir_bayt
        değişken ust_bas = satir_bas - satir_bayt

        eğer ftur == 0 ise
            değişken son = ham_pos + satir_bayt
            iken ham_pos < son
                veri.ekle(ham[ham_pos])
                ham_pos += 1
        değilse eğer ftur == 1 ise
            değişken i = 0
            iken i < kanal
                veri.ekle(ham[ham_pos])
                ham_pos += 1
                i += 1
            iken i < satir_bayt
                veri.ekle(bit_ve(ham[ham_pos] + veri[satir_bas + i - kanal], 255))
                ham_pos += 1
                i += 1
        değilse eğer ftur == 2 ise
            eğer y == 0 ise
                değişken son = ham_pos + satir_bayt
                iken ham_pos < son
                    veri.ekle(ham[ham_pos])
                    ham_pos += 1
            değilse
                değişken i = 0
                iken i < satir_bayt
                    veri.ekle(bit_ve(ham[ham_pos] + veri[ust_bas + i], 255))
                    ham_pos += 1
                    i += 1
        değilse eğer ftur == 3 ise
            eğer y == 0 ise
                değişken i = 0
                iken i < kanal
                    veri.ekle(ham[ham_pos])
                    ham_pos += 1
                    i += 1
                iken i < satir_bayt
                    veri.ekle(bit_ve(ham[ham_pos] + sağa_kaydır(veri[satir_bas + i - kanal], 1), 255))
                    ham_pos += 1
                    i += 1
            değilse
                değişken i = 0
                iken i < kanal
                    veri.ekle(bit_ve(ham[ham_pos] + sağa_kaydır(veri[ust_bas + i], 1), 255))
                    ham_pos += 1
                    i += 1
                iken i < satir_bayt
                    veri.ekle(bit_ve(ham[ham_pos] + sağa_kaydır(veri[satir_bas + i - kanal] + veri[ust_bas + i], 1), 255))
                    ham_pos += 1
                    i += 1
        değilse eğer ftur == 4 ise
            eğer y == 0 ise
                değişken i = 0
                iken i < kanal
                    veri.ekle(ham[ham_pos])
                    ham_pos += 1
                    i += 1
                iken i < satir_bayt
                    veri.ekle(bit_ve(ham[ham_pos] + veri[satir_bas + i - kanal], 255))
                    ham_pos += 1
                    i += 1
            değilse
                değişken i = 0
                iken i < kanal
                    veri.ekle(bit_ve(ham[ham_pos] + veri[ust_bas + i], 255))
                    ham_pos += 1
                    i += 1
                iken i < satir_bayt
                    değişken a = veri[satir_bas + i - kanal]
                    değişken b = veri[ust_bas + i]
                    değişken c = veri[ust_bas + i - kanal]
                    değişken p = a + b - c
                    değişken pa = p - a
                    eğer pa < 0 ise
                        pa = 0 - pa
                    değişken pb = p - b
                    eğer pb < 0 ise
                        pb = 0 - pb
                    değişken pc = p - c
                    eğer pc < 0 ise
                        pc = 0 - pc
                    değişken pr = c
                    eğer pa <= pb ve pa <= pc ise
                        pr = a
                    değilse eğer pb <= pc ise
                        pr = b
                    veri.ekle(bit_ve(ham[ham_pos] + pr, 255))
                    ham_pos += 1
                    i += 1
        değilse
            hata_fırlat("Geçersiz PNG satır süzgeç türü: {ftur}.")
        y += 1
    döndür gi.Görüntü(w, h, kanal, veri)

işlev _gecis_beklenen_bayt(w, h, bd, rt, gec)
    değişken bpp_bit = _kanal_sayisi(rt) * bd
    eğer gec == 0 ise
        değişken satir_bayt = (w * bpp_bit + 7) // 8
        döndür h * (1 + satir_bayt)
    değişken toplam = 0
    değişken p = 0
    iken p < 7
        değişken x0 = _ADAM7_X0[p]
        değişken y0 = _ADAM7_Y0[p]
        eğer w > x0 ve h > y0 ise
            değişken pw = (w - x0 + _ADAM7_DX[p] - 1) // _ADAM7_DX[p]
            değişken ph = (h - y0 + _ADAM7_DY[p] - 1) // _ADAM7_DY[p]
            değişken satir_bayt = (pw * bpp_bit + 7) // 8
            toplam += ph * (1 + satir_bayt)
        p += 1
    döndür toplam

işlev _piksel_satiri_yerlestir(satir, pw, bd, rt, palet, palet_say, trns_var, trns_gri, trns_r, trns_g, trns_b, trns_alfa, veri, w, hedef_k, py, x0, dx)
    değişken x = 0
    değişken maske = bd < 8 ise sola_kaydır(1, bd) - 1 yoksa 255
    değişken olcek = bd == 1 ise 255 yoksa (bd == 2 ise 85 yoksa (bd == 4 ise 17 yoksa 1))

    iken x < pw
        değişken px = x0 + x * dx
        değişken dst = (py * w + px) * hedef_k

        eğer rt == 0 ise
            değişken ham_s = 0
            değişken g8 = 0
            eğer bd < 8 ise
                değişken bit_konum = x * bd
                değişken kay = 8 - bd - bit_ve(bit_konum, 7)
                ham_s = bit_ve(sağa_kaydır(satir[sağa_kaydır(bit_konum, 3)], kay), maske)
                g8 = ham_s * olcek
            değilse eğer bd == 8 ise
                ham_s = satir[x]
                g8 = ham_s
            değilse
                ham_s = _oku_u16_be(satir, x * 2)
                g8 = sağa_kaydır(ham_s, 8)
            veri[dst] = g8
            veri[dst + 1] = g8
            veri[dst + 2] = g8
            eğer hedef_k == 4 ise
                veri[dst + 3] = (trns_var ve ham_s == trns_gri) ise 0 yoksa 255
        değilse eğer rt == 2 ise
            eğer bd == 8 ise
                değişken r = satir[x * 3]
                değişken g = satir[x * 3 + 1]
                değişken b = satir[x * 3 + 2]
                veri[dst] = r
                veri[dst + 1] = g
                veri[dst + 2] = b
                eğer hedef_k == 4 ise
                    veri[dst + 3] = (trns_var ve r == trns_r ve g == trns_g ve b == trns_b) ise 0 yoksa 255
            değilse
                değişken p6 = x * 6
                değişken r16 = _oku_u16_be(satir, p6)
                değişken g16 = _oku_u16_be(satir, p6 + 2)
                değişken b16 = _oku_u16_be(satir, p6 + 4)
                veri[dst] = sağa_kaydır(r16, 8)
                veri[dst + 1] = sağa_kaydır(g16, 8)
                veri[dst + 2] = sağa_kaydır(b16, 8)
                eğer hedef_k == 4 ise
                    veri[dst + 3] = (trns_var ve r16 == trns_r ve g16 == trns_g ve b16 == trns_b) ise 0 yoksa 255
        değilse eğer rt == 3 ise
            değişken idx = 0
            eğer bd < 8 ise
                değişken bit_konum = x * bd
                değişken kay = 8 - bd - bit_ve(bit_konum, 7)
                idx = bit_ve(sağa_kaydır(satir[sağa_kaydır(bit_konum, 3)], kay), maske)
            değilse
                idx = satir[x]
            eğer idx >= palet_say ise
                hata_fırlat("PNG palet indeksi sınır dışında ({idx} >= {palet_say}).")
            değişken pi = idx * 3
            veri[dst] = palet[pi]
            veri[dst + 1] = palet[pi + 1]
            veri[dst + 2] = palet[pi + 2]
            eğer hedef_k == 4 ise
                veri[dst + 3] = idx < uzunluk(trns_alfa) ise trns_alfa[idx] yoksa 255
        değilse eğer rt == 4 ise
            değişken g8 = 0
            değişken a8 = 0
            eğer bd == 8 ise
                g8 = satir[x * 2]
                a8 = satir[x * 2 + 1]
            değilse
                g8 = satir[x * 4]
                a8 = satir[x * 4 + 2]
            veri[dst] = g8
            veri[dst + 1] = g8
            veri[dst + 2] = g8
            veri[dst + 3] = a8
        değilse
            # rt == 6 (RGBA)
            eğer bd == 8 ise
                değişken p4 = x * 4
                veri[dst] = satir[p4]
                veri[dst + 1] = satir[p4 + 1]
                veri[dst + 2] = satir[p4 + 2]
                veri[dst + 3] = satir[p4 + 3]
            değilse
                değişken p8 = x * 8
                veri[dst] = satir[p8]
                veri[dst + 1] = satir[p8 + 2]
                veri[dst + 2] = satir[p8 + 4]
                veri[dst + 3] = satir[p8 + 6]
        x += 1

# --- PNG Çözme ---

işlev png_çöz(baytlar)
    _bayt_denetle(baytlar)
    _imza_denetle(baytlar)

    değişken n = uzunluk(baytlar)
    değişken konum = 8
    değişken ihdr_goruldu = yanlış
    değişken plte_goruldu = yanlış
    değişken trns_goruldu = yanlış
    değişken idat_goruldu = yanlış
    değişken idat_bitti = yanlış
    değişken iend_goruldu = yanlış

    değişken w = 0
    değişken h = 0
    değişken bd = 0
    değişken rt = 0
    değişken gec = 0

    değişken palet = []
    değişken palet_say = 0
    değişken trns_gri = 0
    değişken trns_r = 0
    değişken trns_g = 0
    değişken trns_b = 0
    değişken trns_alfa = []

    değişken idat_say = 0
    değişken tek_idat_bas = 0
    değişken tek_idat_son = 0
    değişken idat_veri = []

    iken konum < n
        eğer konum + 12 > n ise
            hata_fırlat("PNG parça başlığı yarım kesilmiş.")
        değişken uz = _oku_u32_be(baytlar, konum)
        eğer uz >= 2147483648 veya konum + 12 + uz > n ise
            hata_fırlat("PNG parçası yarım kesilmiş ya da uzunluğu geçersiz.")
        değişken t0 = baytlar[konum + 4]
        değişken t1 = baytlar[konum + 5]
        değişken t2 = baytlar[konum + 6]
        değişken t3 = baytlar[konum + 7]
        eğer değil _parca_adi_gecerli_mi(t0, t1, t2, t3) ise
            hata_fırlat("Geçersiz PNG parça adı.")
        değişken tur = _parca_adi(t0, t1, t2, t3)

        değişken crc_beklenen = _oku_u32_be(baytlar, konum + 8 + uz)
        değişken crc_gercek = sf.crc32_bayt_sayı(baytlar[konum + 4 : konum + 8 + uz])
        eğer crc_beklenen != crc_gercek ise
            hata_fırlat("PNG '{tur}' parçasının CRC32 denetimi tutmuyor.")

        değişken v_bas = konum + 8
        değişken v_son = v_bas + uz
        konum = v_son + 4

        eğer değil ihdr_goruldu ise
            eğer tur != "IHDR" ise
                hata_fırlat("İlk PNG parçası IHDR olmalı ('{tur}' bulundu).")
            değişken ih = _ihdr_denetle(baytlar[v_bas : v_son])
            w = ih[0]
            h = ih[1]
            bd = ih[2]
            rt = ih[3]
            gec = ih[4]
            ihdr_goruldu = doğru
            devam

        eğer tur == "IHDR" ise
            hata_fırlat("Birden fazla IHDR parçası olamaz.")

        eğer tur != "IDAT" ve idat_goruldu ise
            idat_bitti = doğru

        eğer tur == "PLTE" ise
            eğer plte_goruldu ise
                hata_fırlat("Birden fazla PLTE parçası olamaz.")
            eğer idat_goruldu ise
                hata_fırlat("PLTE parçası IDAT'tan sonra gelemez.")
            eğer rt == 0 veya rt == 4 ise
                hata_fırlat("Gri tonlamalı PNG'de PLTE parçası bulunamaz.")
            eğer uz == 0 veya uz > 768 veya uz % 3 != 0 ise
                hata_fırlat("Geçersiz PLTE parça uzunluğu ({uz} bayt).")
            palet = baytlar[v_bas : v_son]
            palet_say = uz // 3
            plte_goruldu = doğru
        değilse eğer tur == "tRNS" ise
            eğer trns_goruldu ise
                hata_fırlat("Birden fazla tRNS parçası olamaz.")
            eğer idat_goruldu ise
                hata_fırlat("tRNS parçası IDAT'tan sonra gelemez.")
            eğer rt == 4 veya rt == 6 ise
                hata_fırlat("Alfa kanallı PNG'de tRNS parçası bulunamaz.")
            eğer rt == 0 ise
                eğer uz != 2 ise
                    hata_fırlat("Gri tonlamalı tRNS parçası 2 bayt olmalı.")
                trns_gri = _oku_u16_be(baytlar, v_bas)
            değilse eğer rt == 2 ise
                eğer uz != 6 ise
                    hata_fırlat("RGB tRNS parçası 6 bayt olmalı.")
                trns_r = _oku_u16_be(baytlar, v_bas)
                trns_g = _oku_u16_be(baytlar, v_bas + 2)
                trns_b = _oku_u16_be(baytlar, v_bas + 4)
            değilse
                eğer değil plte_goruldu ise
                    hata_fırlat("Paletli PNG'de tRNS parçası PLTE'den önce gelemez.")
                eğer uz > palet_say ise
                    hata_fırlat("tRNS parçası palet giriş sayısından uzun ({uz} > {palet_say}).")
                trns_alfa = baytlar[v_bas : v_son]
            trns_goruldu = doğru
        değilse eğer tur == "IDAT" ise
            eğer idat_bitti ise
                hata_fırlat("IDAT parçaları art arda olmalı.")
            eğer idat_say == 0 ise
                tek_idat_bas = v_bas
                tek_idat_son = v_son
            değilse
                eğer idat_say == 1 ise
                    değişken k = tek_idat_bas
                    iken k < tek_idat_son
                        idat_veri.ekle(baytlar[k])
                        k += 1
                değişken k = v_bas
                iken k < v_son
                    idat_veri.ekle(baytlar[k])
                    k += 1
            idat_say += 1
            idat_goruldu = doğru
        değilse eğer tur == "IEND" ise
            eğer uz != 0 ise
                hata_fırlat("IEND parçası boş olmalı.")
            iend_goruldu = doğru
            kır
        değilse
            eğer bit_ve(t0, 32) == 0 ise
                hata_fırlat("Bilinmeyen zorunlu PNG parçası: '{tur}'.")

    eğer değil ihdr_goruldu ise
        hata_fırlat("PNG dosyasında IHDR parçası yok.")
    eğer değil iend_goruldu ise
        hata_fırlat("PNG dosyasında IEND parçası eksik.")
    eğer değil idat_goruldu ise
        hata_fırlat("PNG dosyasında IDAT parçası yok.")
    eğer rt == 3 ve değil plte_goruldu ise
        hata_fırlat("Paletli PNG'de PLTE parçası eksik.")

    değişken beklenen_bayt = _gecis_beklenen_bayt(w, h, bd, rt, gec)
    değişken idat_paket = idat_say == 1 ise baytlar[tek_idat_bas : tek_idat_son] yoksa idat_veri
    değişken ham = []
    dene
        ham = sk.aç(idat_paket, "zlib", beklenen_bayt)
    yakala h
        eğer içerir_mi(h, "en_çok sınırını aştı") ise
            hata_fırlat("PNG IDAT piksel verisi beklenenden fazla ({beklenen_bayt} bayt bekleniyordu).")
        hata_fırlat(h)
    eğer uzunluk(ham) != beklenen_bayt ise
        hata_fırlat("Açılan PNG piksel verisi beklenen uzunlukla uyuşmuyor ({uzunluk(ham)} != {beklenen_bayt}).")

    # Hızlı yol: geçişsiz 8-bit RGB (saydamlıksız) ve 8-bit RGBA
    eğer gec == 0 ve bd == 8 ve ((rt == 2 ve değil trns_goruldu) veya rt == 6) ise
        döndür _hizli_coz_8bit(ham, w, h, rt == 2 ise 3 yoksa 4)

    # Genel yol: bütün renk türleri, bit derinlikleri, tRNS ve Adam7
    değişken hedef_k = (rt == 4 veya rt == 6 veya trns_goruldu) ise 4 yoksa 3
    değişken veri = _sifir_liste(w * h * hedef_k)
    değişken bpp_bit = _kanal_sayisi(rt) * bd
    değişken bpp = (bpp_bit + 7) // 8
    değişken ham_pos = 0

    eğer gec == 0 ise
        değişken satir_bayt = (w * bpp_bit + 7) // 8
        değişken onceki = _sifir_liste(satir_bayt)
        değişken simdiki = _sifir_liste(satir_bayt)
        değişken y = 0
        iken y < h
            değişken ftur = ham[ham_pos]
            ham_pos += 1
            _satir_suzgec_coz(ftur, ham, ham_pos, onceki, simdiki, satir_bayt, bpp)
            ham_pos += satir_bayt
            _piksel_satiri_yerlestir(simdiki, w, bd, rt, palet, palet_say, trns_goruldu, trns_gri, trns_r, trns_g, trns_b, trns_alfa, veri, w, hedef_k, y, 0, 1)
            değişken gecici_s = onceki
            onceki = simdiki
            simdiki = gecici_s
            y += 1
    değilse
        değişken p = 0
        iken p < 7
            değişken x0 = _ADAM7_X0[p]
            değişken y0 = _ADAM7_Y0[p]
            değişken dx = _ADAM7_DX[p]
            değişken dy = _ADAM7_DY[p]
            eğer w > x0 ve h > y0 ise
                değişken pw = (w - x0 + dx - 1) // dx
                değişken ph = (h - y0 + dy - 1) // dy
                değişken satir_bayt = (pw * bpp_bit + 7) // 8
                değişken onceki = _sifir_liste(satir_bayt)
                değişken simdiki = _sifir_liste(satir_bayt)
                değişken y = 0
                iken y < ph
                    değişken ftur = ham[ham_pos]
                    ham_pos += 1
                    _satir_suzgec_coz(ftur, ham, ham_pos, onceki, simdiki, satir_bayt, bpp)
                    ham_pos += satir_bayt
                    _piksel_satiri_yerlestir(simdiki, pw, bd, rt, palet, palet_say, trns_goruldu, trns_gri, trns_r, trns_g, trns_b, trns_alfa, veri, w, hedef_k, y0 + y * dy, x0, dx)
                    değişken gecici_s = onceki
                    onceki = simdiki
                    simdiki = gecici_s
                    y += 1
            p += 1

    döndür gi.Görüntü(w, h, hedef_k, veri)

# --- PNG Kodlama (RGB/RGBA 8-bit, En Küçük Mutlak Toplam Süzgeci) ---

işlev _parca_yaz(cikti, tur_bayt, veri)
    değişken uz = uzunluk(veri)
    _yaz_u32_be(cikti, uz)
    değişken crc_girdi = [tur_bayt[0], tur_bayt[1], tur_bayt[2], tur_bayt[3]]
    değişken i = 0
    iken i < uz
        crc_girdi.ekle(veri[i])
        i += 1
    değişken crc = sf.crc32_bayt_sayı(crc_girdi)
    değişken cn = uzunluk(crc_girdi)
    i = 0
    iken i < cn
        cikti.ekle(crc_girdi[i])
        i += 1
    _yaz_u32_be(cikti, crc)

işlev _sadece_ascii_mi(bayt_listesi)
    değişken n = uzunluk(bayt_listesi)
    değişken i = 0
    iken i < n
        değişken b = bayt_listesi[i]
        eğer b == 0 veya b >= 128 ise
            döndür yanlış
        i += 1
    döndür doğru

işlev _anahtar_latin1_bayt(anahtar)
    değişken ad = metin(anahtar)
    değişken ub = baytlar(ad)
    değişken n = uzunluk(ub)
    değişken latin1 = []
    değişken i = 0
    iken i < n
        değişken b0 = ub[i]
        eğer b0 < 128 ise
            eğer b0 < 32 veya b0 == 127 ise
                hata_fırlat("PNG metin anahtarında geçersiz denetim karakteri (kod {b0}): '{ad}' (yalnız U+0020..U+007E ve U+00A1..U+00FF aralığındaki Latin-1 karakterlerine izin verilir).")
            latin1.ekle(b0)
            i += 1
        değilse eğer b0 >= 192 ve b0 <= 223 ve i + 1 < n ise
            değişken b1 = ub[i + 1]
            eğer b1 < 128 veya b1 > 191 ise
                hata_fırlat("PNG metin anahtarı geçersiz UTF-8 dizisi içeriyor: '{ad}'.")
            değişken cp = bit_veya(sola_kaydır(bit_ve(b0, 31), 6), bit_ve(b1, 63))
            eğer cp >= 161 ve cp <= 255 ise
                latin1.ekle(cp)
            değilse eğer cp <= 160 ise
                hata_fırlat("PNG metin anahtarında izin verilmeyen karakter (kod {cp}): '{ad}' (U+0080..U+00A0 aralığı PNG anahtarlarında kullanılamaz).")
            değilse
                değişken kar = bayttan_metin([b0, b1])
                hata_fırlat("PNG metin anahtarında '{kar}' karakteri kullanılamaz: PNG kuralı anahtarlarda yalnız Latin-1 karakterlerine (U+0020..U+007E ve U+00A1..U+00FF) izin verir ('{ad}').")
            i += 2
        değilse eğer b0 >= 224 ve b0 <= 239 ve i + 2 < n ise
            değişken kar = bayttan_metin([b0, ub[i + 1], ub[i + 2]])
            hata_fırlat("PNG metin anahtarında '{kar}' karakteri kullanılamaz: PNG kuralı anahtarlarda yalnız Latin-1 karakterlerine (U+0020..U+007E ve U+00A1..U+00FF) izin verir ('{ad}').")
        değilse eğer b0 >= 240 ve b0 <= 247 ve i + 3 < n ise
            değişken kar = bayttan_metin([b0, ub[i + 1], ub[i + 2], ub[i + 3]])
            hata_fırlat("PNG metin anahtarında '{kar}' karakteri kullanılamaz: PNG kuralı anahtarlarda yalnız Latin-1 karakterlerine (U+0020..U+007E ve U+00A1..U+00FF) izin verir ('{ad}').")
        değilse
            hata_fırlat("PNG metin anahtarı geçersiz UTF-8 dizisi içeriyor: '{ad}'.")

    değişken uz = uzunluk(latin1)
    eğer uz < 1 veya uz > 79 ise
        hata_fırlat("PNG metin anahtarı 1..79 karakterlik Latin-1 olmalı ({uz} karakter verildi): '{ad}'.")
    eğer latin1[0] == 32 veya latin1[uz - 1] == 32 ise
        hata_fırlat("PNG metin anahtarı boşlukla başlayamaz ya da bitemez: '{ad}'.")
    değişken j = 1
    iken j < uz
        eğer latin1[j] == 32 ve latin1[j - 1] == 32 ise
            hata_fırlat("PNG metin anahtarında art arda boşluk bulunamaz: '{ad}'.")
        j += 1
    döndür latin1

işlev png_kodla(g, düzey = 6, metinler = {})
    eğer düzey < 0 veya düzey > 9 ise
        hata_fırlat("Sıkıştırma düzeyi 0 ile 9 arasında olmalı ({düzey} verildi).")
    eğer g.genişlik <= 0 veya g.yükseklik <= 0 ise
        hata_fırlat("Görüntü boyutları pozitif olmalı.")
    eğer g.kanal != 3 ve g.kanal != 4 ise
        hata_fırlat("'png_kodla' yalnız 3 (RGB) ya da 4 (RGBA) kanallı 8 bit görüntüleri destekler.")
    değişken w = g.genişlik
    değişken h = g.yükseklik
    değişken k = g.kanal
    değişken v = g.veri
    eğer uzunluk(v) != w * h * k ise
        hata_fırlat("Görüntü tampon uzunluğu boyutla uyuşmuyor.")
    _bayt_denetle(v)

    değişken cikti = [137, 80, 78, 71, 13, 10, 26, 10]

    # IHDR
    değişken ihdr = []
    _yaz_u32_be(ihdr, w)
    _yaz_u32_be(ihdr, h)
    ihdr.ekle(8)
    ihdr.ekle(k == 3 ise 2 yoksa 6)
    ihdr.ekle(0)
    ihdr.ekle(0)
    ihdr.ekle(0)
    _parca_yaz(cikti, [73, 72, 68, 82], ihdr)

    # Metin alanları (Latin-1 anahtar; ASCII değer -> tEXt, UTF-8 değer -> iTXt)
    metinler içinden her anahtar, deger için
        değişken ab = _anahtar_latin1_bayt(anahtar)
        değişken db = baytlar(metin(deger))
        eğer _sadece_ascii_mi(db) ise
            değişken pv = []
            değişken i = 0
            iken i < uzunluk(ab)
                pv.ekle(ab[i])
                i += 1
            pv.ekle(0)
            i = 0
            iken i < uzunluk(db)
                pv.ekle(db[i])
                i += 1
            _parca_yaz(cikti, [116, 69, 88, 116], pv)
        değilse
            # iTXt: anahtar + NUL + comp_flag(0) + comp_method(0) + NUL + NUL + UTF-8 metin
            değişken pv = []
            değişken i = 0
            iken i < uzunluk(ab)
                pv.ekle(ab[i])
                i += 1
            pv.ekle(0)
            pv.ekle(0)
            pv.ekle(0)
            pv.ekle(0)
            pv.ekle(0)
            i = 0
            iken i < uzunluk(db)
                pv.ekle(db[i])
                i += 1
            _parca_yaz(cikti, [105, 84, 88, 116], pv)

    # Satır başına en küçük mutlak toplam süzgeci (0..4)
    değişken satir_bayt = w * k
    değişken f1 = _sifir_liste(satir_bayt)
    değişken f2 = _sifir_liste(satir_bayt)
    değişken f3 = _sifir_liste(satir_bayt)
    değişken f4 = _sifir_liste(satir_bayt)
    değişken suzgecli = []

    değişken y = 0
    iken y < h
        değişken row = y * satir_bayt
        değişken prev = row - satir_bayt
        değişken s0 = 0
        değişken s1 = 0
        değişken s2 = 0
        değişken s3 = 0
        değişken s4 = 0

        değişken x = 0
        iken x < satir_bayt
            değişken cur = v[row + x]
            değişken a = x >= k ise v[row + x - k] yoksa 0
            değişken b = y > 0 ise v[prev + x] yoksa 0
            değişken c = (y > 0 ve x >= k) ise v[prev + x - k] yoksa 0

            # 0: None
            s0 += cur < 128 ise cur yoksa 256 - cur

            # 1: Sub
            değişken d1 = bit_ve(cur - a, 255)
            f1[x] = d1
            s1 += d1 < 128 ise d1 yoksa 256 - d1

            # 2: Up
            değişken d2 = bit_ve(cur - b, 255)
            f2[x] = d2
            s2 += d2 < 128 ise d2 yoksa 256 - d2

            # 3: Average
            değişken d3 = bit_ve(cur - sağa_kaydır(a + b, 1), 255)
            f3[x] = d3
            s3 += d3 < 128 ise d3 yoksa 256 - d3

            # 4: Paeth
            değişken p = a + b - c
            değişken pa = p - a
            eğer pa < 0 ise
                pa = 0 - pa
            değişken pb = p - b
            eğer pb < 0 ise
                pb = 0 - pb
            değişken pc = p - c
            eğer pc < 0 ise
                pc = 0 - pc
            değişken pr = c
            eğer pa <= pb ve pa <= pc ise
                pr = a
            değilse eğer pb <= pc ise
                pr = b
            değişken d4 = bit_ve(cur - pr, 255)
            f4[x] = d4
            s4 += d4 < 128 ise d4 yoksa 256 - d4
            x += 1

        değişken en_iyi = 0
        değişken en_az = s0
        eğer s1 < en_az ise
            en_az = s1
            en_iyi = 1
        eğer s2 < en_az ise
            en_az = s2
            en_iyi = 2
        eğer s3 < en_az ise
            en_az = s3
            en_iyi = 3
        eğer s4 < en_az ise
            en_iyi = 4

        suzgecli.ekle(en_iyi)
        eğer en_iyi == 0 ise
            değişken i = 0
            iken i < satir_bayt
                suzgecli.ekle(v[row + i])
                i += 1
        değilse
            değişken secilen = en_iyi == 1 ise f1 yoksa (en_iyi == 2 ise f2 yoksa (en_iyi == 3 ise f3 yoksa f4))
            değişken i = 0
            iken i < satir_bayt
                suzgecli.ekle(secilen[i])
                i += 1
        y += 1

    # IDAT
    değişken idat = sk.sıkıştır(suzgecli, düzey, "zlib")
    _parca_yaz(cikti, [73, 68, 65, 84], idat)

    # IEND
    _parca_yaz(cikti, [73, 69, 78, 68], [])
    döndür cikti
örnekler:
    png_çöz(png_kodla(gi.görüntü(2, 1, 3, [255, 0, 0, 0, 255, 0]))).veri == [255, 0, 0, 0, 255, 0]
    png_bilgi(png_kodla(gi.görüntü(2, 1, 4, [1, 2, 3, 4, 5, 6, 7, 8]), 6, {"yazar": "Petek"})).metinler["yazar"] == "Petek"

# --- Dosya Okuma ve Güvenli Yazma ---

işlev png_oku(yol)
    döndür png_çöz(dosya_bayt_oku(yol))

işlev png_yaz(yol, g, düzey = 6, metinler = {})
    değişken baytlar = png_kodla(g, düzey, metinler)
    değişken gecici = yol + ".gecici.tmp"
    değişken sayac = 1
    iken dosya_var_mı(gecici)
        gecici = "{yol}.gecici.{sayac}.tmp"
        sayac += 1
    dene
        dosya_bayt_yaz(gecici, baytlar)
        dosya_taşı(gecici, yol)
    yakala h
        dene
            eğer dosya_var_mı(gecici) ise
                dosya_sil(gecici)
        yakala temiz_h
            boş
        hata_fırlat(h)
