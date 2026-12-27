# sikistirma — RFC 1950 (zlib), RFC 1951 (DEFLATE) ve RFC 1952 (gzip) sıkıştırma ve açma

kullan "sifreleme" sf olarak

sabit _ADLER_MOD = 65521
sabit _ADLER_BLOK = 5552
sabit _PENCERE = 32768
sabit _PENCERE_MASKE = 32767
sabit _BLOK_SIMGE = 32768
sabit _VARSAYILAN_EN_COK = 67108864
sabit _KOK_BIT = 9
sabit _KOK_BOY = 512
sabit _KOK_MASKE = 511

# Uzunluk kodları (257..285): taban uzunluk ve ek bit sayısı
sabit _UZ_TABAN = [
    3, 4, 5, 6, 7, 8, 9, 10, 11, 13, 15, 17, 19, 23, 27, 31,
    35, 43, 51, 59, 67, 83, 99, 115, 131, 163, 195, 227, 258
]
sabit _UZ_EK = [
    0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2,
    3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5, 0
]

# Uzaklık kodları (0..29): taban uzaklık ve ek bit sayısı
sabit _UZK_TABAN = [
    1, 2, 3, 4, 5, 7, 9, 13, 17, 25, 33, 49, 65, 97, 129, 193,
    257, 385, 513, 769, 1025, 1537, 2049, 3073, 4097, 6145, 8193, 12289, 16385, 24577
]
sabit _UZK_EK = [
    0, 0, 0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6,
    7, 7, 8, 8, 9, 9, 10, 10, 11, 11, 12, 12, 13, 13
]

# Dinamik başlıkta kod uzunluğu alfabesinin iletim sırası (RFC 1951 §3.2.7)
sabit _CL_SIRA = [16, 17, 18, 0, 8, 7, 9, 6, 10, 5, 11, 4, 12, 3, 13, 2, 14, 1, 15]

# Düzey parametreleri (0..9): [zincir, iyi_uz, tembel_uz, guzel_uz, tembel_mi]
sabit _DUZEY_ZINCIR = [0, 4, 8, 16, 16, 32, 64, 128, 256, 1024]
sabit _DUZEY_IYI = [0, 4, 4, 4, 4, 8, 8, 8, 32, 32]
sabit _DUZEY_TEMBEL = [0, 4, 5, 6, 4, 16, 16, 32, 128, 258]
sabit _DUZEY_GUZEL = [0, 8, 16, 32, 16, 32, 128, 128, 258, 258]

işlev _sıfır_liste(n)
    değişken l = []
    değişken i = 0
    iken i < n
        l.ekle(0)
        i += 1
    döndür l

işlev _dolu_liste(n, deger)
    değişken l = []
    değişken i = 0
    iken i < n
        l.ekle(deger)
        i += 1
    döndür l

işlev _bayt_denetle(veri)
    değişken n = uzunluk(veri)
    değişken i = 0
    iken i < n
        değişken b = veri[i]
        eğer b < 0 veya b > 255 ise
            hata_fırlat("Bayt değeri 0 ile 255 arasında olmalı ({i}. konumda {b} verildi).")
        i += 1

işlev _bit_ters(deger, bit_say)
    değişken sonuc = 0
    değişken v = deger
    değişken i = 0
    iken i < bit_say
        sonuc = bit_veya(sola_kaydır(sonuc, 1), bit_ve(v, 1))
        v = sağa_kaydır(v, 1)
        i += 1
    döndür sonuc

# --- Adler-32 (RFC 1950) ---

işlev adler32(veri)
    değişken s1 = 1
    değişken s2 = 0
    değişken n = uzunluk(veri)
    değişken i = 0
    iken i < n
        değişken bitis = i + _ADLER_BLOK
        eğer bitis > n ise
            bitis = n
        iken i < bitis
            değişken b = veri[i]
            eğer b < 0 veya b > 255 ise
                hata_fırlat("Bayt değeri 0 ile 255 arasında olmalı ({i}. konumda {b} verildi).")
            s1 += b
            s2 += s1
            i += 1
        s1 = s1 % _ADLER_MOD
        s2 = s2 % _ADLER_MOD
    döndür bit_veya(sola_kaydır(s2, 16), s1)
örnekler:
    adler32([]) == 1
    adler32(baytlar("Wikipedia")) == 300286872

# --- Huffman Tablo Kurulumu (Açma) ---

işlev _huffman_tablo_kur(uzunluklar, kok_bit, kip)
    # tablo türü: 0 = kod uzunluğu (CL), 1 = lit/uzunluk, 2 = uzaklık
    # Tablo girişi: >0 -> (simge << 5) | bit_uz; <0 -> -((alt_taban << 5) | alt_bit); 0 -> geçersiz
    değişken n = uzunluk(uzunluklar)
    değişken en_cok_bit = kip == 0 ise 7 yoksa 15
    değişken sayim = _sıfır_liste(16)
    değişken en_uz = 0
    değişken i = 0
    iken i < n
        değişken u = uzunluklar[i]
        eğer u < 0 veya u > en_cok_bit ise
            hata_fırlat("Geçersiz Huffman kod uzunluğu: {u}.")
        eğer u > 0 ise
            sayim[u] += 1
            eğer u > en_uz ise
                en_uz = u
        i += 1

    değişken kok_boy = sola_kaydır(1, kok_bit)
    değişken kok_maske = kok_boy - 1
    değişken tablo = _sıfır_liste(kok_boy)

    eğer en_uz == 0 ise
        eğer kip == 2 ise
            döndür tablo
        hata_fırlat("Eksik Huffman kod uzunlukları: hiç kod tanımlı değil.")

    eğer kip == 1 ise
        eğer n <= 256 veya uzunluklar[256] == 0 ise
            hata_fırlat("Geçersiz Huffman tablosu: blok sonu simgesi (256) eksik.")

    # Aşırı dolu / eksik kod kontrolü
    değişken kalan = 1
    değişken b = 1
    iken b <= en_uz
        kalan = sola_kaydır(kalan, 1) - sayim[b]
        eğer kalan < 0 ise
            hata_fırlat("Aşırı dolu Huffman kod uzunlukları.")
        b += 1

    eğer kalan > 0 ise
        eğer kip == 0 ise
            hata_fırlat("Eksik Huffman kod uzunluğu tablosu.")
        eğer en_uz != 1 ise
            hata_fırlat("Eksik Huffman kod uzunlukları.")

    # Kanonik ilk kodlar
    değişken sonraki = _sıfır_liste(16)
    değişken kod = 0
    b = 1
    iken b <= en_uz
        kod = sola_kaydır(kod + sayim[b - 1], 1)
        sonraki[b] = kod
        b += 1

    değişken alt_bit = en_uz > kok_bit ise en_uz - kok_bit yoksa 0
    değişken alt_boy = alt_bit > 0 ise sola_kaydır(1, alt_bit) yoksa 0

    i = 0
    iken i < n
        değişken u = uzunluklar[i]
        eğer u > 0 ise
            değişken k = sonraki[u]
            sonraki[u] = k + 1
            değişken ters = _bit_ters(k, u)
            eğer u <= kok_bit ise
                değişken giris = sola_kaydır(i, 5) + u
                değişken adim = sola_kaydır(1, u)
                değişken j = ters
                iken j < kok_boy
                    tablo[j] = giris
                    j += adim
            değilse
                değişken kok_idx = bit_ve(ters, kok_maske)
                değişken alt_taban = 0
                eğer tablo[kok_idx] == 0 ise
                    alt_taban = uzunluk(tablo)
                    tablo[kok_idx] = 0 - (sola_kaydır(alt_taban, 5) + alt_bit)
                    değişken z = 0
                    iken z < alt_boy
                        tablo.ekle(0)
                        z += 1
                değilse
                    alt_taban = sağa_kaydır(0 - tablo[kok_idx], 5)
                değişken alt_u = u - kok_bit
                değişken alt_ters = sağa_kaydır(ters, kok_bit)
                değişken alt_giris = sola_kaydır(i, 5) + alt_u
                değişken alt_adim = sola_kaydır(1, alt_u)
                değişken j = alt_ters
                iken j < alt_boy
                    tablo[alt_taban + j] = alt_giris
                    j += alt_adim
        i += 1

    döndür tablo

işlev _sabit_lit_uzunluklar()
    değişken u = _sıfır_liste(288)
    değişken i = 0
    iken i <= 143
        u[i] = 8
        i += 1
    iken i <= 255
        u[i] = 9
        i += 1
    iken i <= 279
        u[i] = 7
        i += 1
    iken i <= 287
        u[i] = 8
        i += 1
    döndür u

işlev _sabit_uzk_uzunluklar()
    döndür _dolu_liste(32, 5)

sabit _SABIT_LIT_UZ = _sabit_lit_uzunluklar()
sabit _SABIT_UZK_UZ = _sabit_uzk_uzunluklar()
sabit _SABIT_LIT_TABLO = _huffman_tablo_kur(_SABIT_LIT_UZ, _KOK_BIT, 1)
sabit _SABIT_UZK_TABLO = _huffman_tablo_kur(_SABIT_UZK_UZ, 5, 2)

# Uzunluk (3..258) -> kod (257..285) ve ek bit tablosu (sıkıştırma için)
işlev _uz_kod_tablosu_kur()
    değişken tab = _sıfır_liste(259)
    değişken k = 0
    iken k < 29
        değişken bas = _UZ_TABAN[k]
        değişken son = k == 28 ise 258 yoksa _UZ_TABAN[k + 1] - 1
        değişken u = bas
        iken u <= son
            tab[u] = k
            u += 1
        k += 1
    döndür tab

sabit _UZ_KOD_TAB = _uz_kod_tablosu_kur()

# Uzaklık (1..32768) -> kod (0..29) için 512 elemanlı hızlı tablo
işlev _uzk_kod_kucuk_kur()
    değişken tab = _sıfır_liste(512)
    değişken k = 0
    iken k < 30
        değişken bas = _UZK_TABAN[k]
        değişken son = bas + sola_kaydır(1, _UZK_EK[k]) - 1
        eğer bas > 256 ise
            kır
        değişken u = bas
        iken u <= son ve u <= 256
            tab[u - 1] = k
            u += 1
        k += 1
    # 257..32768 için: d - 1 >> 7 aralığı (2..255)
    k = 16
    iken k < 30
        değişken bas = sağa_kaydır(_UZK_TABAN[k] - 1, 7)
        değişken son = sağa_kaydır(_UZK_TABAN[k] + sola_kaydır(1, _UZK_EK[k]) - 2, 7)
        değişken u = bas
        iken u <= son ve u < 256
            tab[256 + u] = k
            u += 1
        k += 1
    döndür tab

sabit _UZK_KOD_TAB = _uzk_kod_kucuk_kur()

# --- DEFLATE Açma (RFC 1951) ---

işlev _deflate_ac(paket, baslangic, bitis, cikti, en_cok, pencere)
    # Çıktıyı `cikti` listesinin sonuna ekler; bitiş bayt konumunu döndürür.
    değişken konum = baslangic
    değişken bit_depo = 0
    değişken bit_say = 0
    değişken cikti_bas = uzunluk(cikti)
    değişken bfinal = 0

    iken bfinal == 0
        # Blok başlığı (3 bit)
        iken bit_say < 3
            eğer konum >= bitis ise
                hata_fırlat("Sıkıştırılmış veri yarım kesilmiş: blok başlığı eksik.")
            bit_depo = bit_veya(bit_depo, sola_kaydır(paket[konum], bit_say))
            bit_say += 8
            konum += 1
        bfinal = bit_ve(bit_depo, 1)
        değişken btype = bit_ve(sağa_kaydır(bit_depo, 1), 3)
        bit_depo = sağa_kaydır(bit_depo, 3)
        bit_say -= 3

        eğer btype == 0 ise
            # Saklı (sıkıştırılmamış) blok
            değişken geri_bayt = sağa_kaydır(bit_say, 3)
            konum -= geri_bayt
            bit_depo = 0
            bit_say = 0
            eğer konum + 4 > bitis ise
                hata_fırlat("Sıkıştırılmış veri yarım kesilmiş: saklı blok uzunluğu eksik.")
            değişken blen = bit_veya(paket[konum], sola_kaydır(paket[konum + 1], 8))
            değişken nlen = bit_veya(paket[konum + 2], sola_kaydır(paket[konum + 3], 8))
            konum += 4
            eğer bit_özel_veya(blen, nlen) != 65535 ise
                hata_fırlat("Geçersiz saklı blok: uzunluk tümleyeni tutmuyor.")
            eğer konum + blen > bitis ise
                hata_fırlat("Sıkıştırılmış veri yarım kesilmiş: saklı blok verisi eksik.")
            eğer uzunluk(cikti) + blen > en_cok ise
                hata_fırlat("Açılan veri en_çok sınırını aştı ({en_cok} bayt).")
            değişken son_k = konum + blen
            iken konum < son_k
                cikti.ekle(paket[konum])
                konum += 1
        değilse eğer btype == 1 veya btype == 2 ise
            değişken lit_tablo = _SABIT_LIT_TABLO
            değişken uzk_tablo = _SABIT_UZK_TABLO
            değişken uzk_kok_bit = 5
            değişken uzk_kok_maske = 31

            eğer btype == 2 ise
                # Dinamik Huffman başlığı (14 bit)
                iken bit_say < 14
                    eğer konum >= bitis ise
                        hata_fırlat("Sıkıştırılmış veri yarım kesilmiş: dinamik blok başlığı eksik.")
                    bit_depo = bit_veya(bit_depo, sola_kaydır(paket[konum], bit_say))
                    bit_say += 8
                    konum += 1
                değişken hlit = bit_ve(bit_depo, 31) + 257
                değişken hdist = bit_ve(sağa_kaydır(bit_depo, 5), 31) + 1
                değişken hclen = bit_ve(sağa_kaydır(bit_depo, 10), 15) + 4
                bit_depo = sağa_kaydır(bit_depo, 14)
                bit_say -= 14

                eğer hlit > 286 ise
                    hata_fırlat("Geçersiz dinamik blok: HLIT 286'dan büyük ({hlit}).")
                eğer hdist > 30 ise
                    hata_fırlat("Geçersiz dinamik blok: HDIST 30'dan büyük ({hdist}).")

                # Kod uzunluğu alfabesi (hclen x 3 bit)
                değişken cl_uz = _sıfır_liste(19)
                değişken ci = 0
                iken ci < hclen
                    iken bit_say < 3
                        eğer konum >= bitis ise
                            hata_fırlat("Sıkıştırılmış veri yarım kesilmiş: kod uzunluğu tablosu eksik.")
                        bit_depo = bit_veya(bit_depo, sola_kaydır(paket[konum], bit_say))
                        bit_say += 8
                        konum += 1
                    cl_uz[_CL_SIRA[ci]] = bit_ve(bit_depo, 7)
                    bit_depo = sağa_kaydır(bit_depo, 3)
                    bit_say -= 3
                    ci += 1

                değişken cl_tablo = _huffman_tablo_kur(cl_uz, 7, 0)

                # Lit/uzunluk ve uzaklık kod uzunluklarını çöz
                değişken toplam_kod = hlit + hdist
                değişken kod_uz = _sıfır_liste(toplam_kod)
                değişken idx = 0
                iken idx < toplam_kod
                    iken bit_say < 15 ve konum < bitis
                        bit_depo = bit_veya(bit_depo, sola_kaydır(paket[konum], bit_say))
                        bit_say += 8
                        konum += 1
                    değişken cg = cl_tablo[bit_ve(bit_depo, 127)]
                    eğer cg <= 0 ise
                        hata_fırlat("Geçersiz kod uzunluğu Huffman kodu.")
                    değişken c_uz = bit_ve(cg, 31)
                    eğer bit_say < c_uz ise
                        hata_fırlat("Sıkıştırılmış veri yarım kesilmiş: kod uzunlukları eksik.")
                    bit_depo = sağa_kaydır(bit_depo, c_uz)
                    bit_say -= c_uz
                    değişken c_sim = sağa_kaydır(cg, 5)
                    eğer c_sim < 16 ise
                        kod_uz[idx] = c_sim
                        idx += 1
                    değilse
                        değişken ek_b = c_sim == 16 ise 2 yoksa (c_sim == 17 ise 3 yoksa 7)
                        değişken taban_t = c_sim == 16 ise 3 yoksa (c_sim == 17 ise 3 yoksa 11)
                        iken bit_say < ek_b
                            eğer konum >= bitis ise
                                hata_fırlat("Sıkıştırılmış veri yarım kesilmiş: kod uzunluğu tekrarı eksik.")
                            bit_depo = bit_veya(bit_depo, sola_kaydır(paket[konum], bit_say))
                            bit_say += 8
                            konum += 1
                        değişken tekrar = taban_t + bit_ve(bit_depo, sola_kaydır(1, ek_b) - 1)
                        bit_depo = sağa_kaydır(bit_depo, ek_b)
                        bit_say -= ek_b
                        değişken tekrar_deg = 0
                        eğer c_sim == 16 ise
                            eğer idx == 0 ise
                                hata_fırlat("Geçersiz kod uzunluğu tekrarı: önceki uzunluk yok.")
                            tekrar_deg = kod_uz[idx - 1]
                        eğer idx + tekrar > toplam_kod ise
                            hata_fırlat("Geçersiz kod uzunluğu tekrarı: tablo boyutunu aşıyor.")
                        değişken ti = 0
                        iken ti < tekrar
                            kod_uz[idx] = tekrar_deg
                            idx += 1
                            ti += 1

                değişken lit_uz = kod_uz[0 : hlit]
                değişken uzk_uz = kod_uz[hlit : toplam_kod]
                lit_tablo = _huffman_tablo_kur(lit_uz, _KOK_BIT, 1)
                uzk_kok_bit = 8
                uzk_kok_maske = 255
                uzk_tablo = _huffman_tablo_kur(uzk_uz, uzk_kok_bit, 2)

            # Ana Huffman + LZ77 çözme döngüsü
            değişken cikti_uz = uzunluk(cikti)
            sürekli tekrarla
                eğer bit_say < 30 ise
                    eğer konum + 4 <= bitis ise
                        değişken w32 = bit_veya(bit_veya(paket[konum], sola_kaydır(paket[konum + 1], 8)), bit_veya(sola_kaydır(paket[konum + 2], 16), sola_kaydır(paket[konum + 3], 24)))
                        bit_depo = bit_veya(bit_depo, sola_kaydır(w32, bit_say))
                        bit_say += 32
                        konum += 4
                    değilse
                        iken bit_say <= 48 ve konum < bitis
                            bit_depo = bit_veya(bit_depo, sola_kaydır(paket[konum], bit_say))
                            bit_say += 8
                            konum += 1

                değişken giris = lit_tablo[bit_ve(bit_depo, _KOK_MASKE)]
                değişken simge = 0
                eğer giris > 0 ise
                    değişken b_uz = bit_ve(giris, 31)
                    eğer bit_say < b_uz ise
                        hata_fırlat("Sıkıştırılmış veri yarım kesilmiş.")
                    bit_depo = sağa_kaydır(bit_depo, b_uz)
                    bit_say -= b_uz
                    simge = sağa_kaydır(giris, 5)
                değilse eğer giris < 0 ise
                    eğer bit_say < _KOK_BIT ise
                        hata_fırlat("Sıkıştırılmış veri yarım kesilmiş.")
                    değişken alt = 0 - giris
                    değişken alt_bit = bit_ve(alt, 31)
                    değişken alt_taban = sağa_kaydır(alt, 5)
                    değişken alt_g = lit_tablo[alt_taban + bit_ve(sağa_kaydır(bit_depo, _KOK_BIT), sola_kaydır(1, alt_bit) - 1)]
                    eğer alt_g <= 0 ise
                        hata_fırlat("Geçersiz Huffman kodu.")
                    değişken top_uz = _KOK_BIT + bit_ve(alt_g, 31)
                    eğer bit_say < top_uz ise
                        hata_fırlat("Sıkıştırılmış veri yarım kesilmiş.")
                    bit_depo = sağa_kaydır(bit_depo, top_uz)
                    bit_say -= top_uz
                    simge = sağa_kaydır(alt_g, 5)
                değilse
                    hata_fırlat("Geçersiz Huffman kodu.")

                eğer simge < 256 ise
                    eğer cikti_uz >= en_cok ise
                        hata_fırlat("Açılan veri en_çok sınırını aştı ({en_cok} bayt).")
                    cikti.ekle(simge)
                    cikti_uz += 1
                değilse eğer simge == 256 ise
                    kır
                değilse
                    eğer simge > 285 ise
                        hata_fırlat("Geçersiz uzunluk simgesi: {simge}.")
                    değişken uz_idx = simge - 257
                    değişken es_uz = _UZ_TABAN[uz_idx]
                    değişken ek = _UZ_EK[uz_idx]
                    eğer ek > 0 ise
                        eğer bit_say < ek ise
                            hata_fırlat("Sıkıştırılmış veri yarım kesilmiş: uzunluk ek bitleri eksik.")
                        es_uz += bit_ve(bit_depo, sola_kaydır(1, ek) - 1)
                        bit_depo = sağa_kaydır(bit_depo, ek)
                        bit_say -= ek

                    # Uzaklık simgesi için bit tamponunu doldur (en çok 15 + 13 = 28 bit gerekir)
                    eğer bit_say < 28 ise
                        eğer konum + 4 <= bitis ise
                            değişken w32 = bit_veya(bit_veya(paket[konum], sola_kaydır(paket[konum + 1], 8)), bit_veya(sola_kaydır(paket[konum + 2], 16), sola_kaydır(paket[konum + 3], 24)))
                            bit_depo = bit_veya(bit_depo, sola_kaydır(w32, bit_say))
                            bit_say += 32
                            konum += 4
                        değilse
                            iken bit_say <= 48 ve konum < bitis
                                bit_depo = bit_veya(bit_depo, sola_kaydır(paket[konum], bit_say))
                                bit_say += 8
                                konum += 1

                    değişken ug = uzk_tablo[bit_ve(bit_depo, uzk_kok_maske)]
                    değişken u_sim = 0
                    eğer ug > 0 ise
                        değişken ub = bit_ve(ug, 31)
                        eğer bit_say < ub ise
                            hata_fırlat("Sıkıştırılmış veri yarım kesilmiş: uzaklık kodu eksik.")
                        bit_depo = sağa_kaydır(bit_depo, ub)
                        bit_say -= ub
                        u_sim = sağa_kaydır(ug, 5)
                    değilse eğer ug < 0 ise
                        eğer bit_say < uzk_kok_bit ise
                            hata_fırlat("Sıkıştırılmış veri yarım kesilmiş: uzaklık kodu eksik.")
                        değişken ualt = 0 - ug
                        değişken ualt_bit = bit_ve(ualt, 31)
                        değişken ualt_taban = sağa_kaydır(ualt, 5)
                        değişken ualt_g = uzk_tablo[ualt_taban + bit_ve(sağa_kaydır(bit_depo, uzk_kok_bit), sola_kaydır(1, ualt_bit) - 1)]
                        eğer ualt_g <= 0 ise
                            hata_fırlat("Geçersiz Huffman uzaklık kodu.")
                        değişken utop = uzk_kok_bit + bit_ve(ualt_g, 31)
                        eğer bit_say < utop ise
                            hata_fırlat("Sıkıştırılmış veri yarım kesilmiş: uzaklık kodu eksik.")
                        bit_depo = sağa_kaydır(bit_depo, utop)
                        bit_say -= utop
                        u_sim = sağa_kaydır(ualt_g, 5)
                    değilse
                        hata_fırlat("Geçersiz Huffman uzaklık kodu.")

                    eğer u_sim > 29 ise
                        hata_fırlat("Geçersiz uzaklık simgesi: {u_sim}.")
                    değişken uzak = _UZK_TABAN[u_sim]
                    değişken uek = _UZK_EK[u_sim]
                    eğer uek > 0 ise
                        eğer bit_say < uek ise
                            hata_fırlat("Sıkıştırılmış veri yarım kesilmiş: uzaklık ek bitleri eksik.")
                        uzak += bit_ve(bit_depo, sola_kaydır(1, uek) - 1)
                        bit_depo = sağa_kaydır(bit_depo, uek)
                        bit_say -= uek

                    eğer uzak > pencere veya uzak > cikti_uz - cikti_bas ise
                        hata_fırlat("Pencere dışı geri başvuru uzaklığı ({uzak}).")
                    eğer cikti_uz + es_uz > en_cok ise
                        hata_fırlat("Açılan veri en_çok sınırını aştı ({en_cok} bayt).")

                    eğer uzak == 1 ise
                        değişken tekrar_b = cikti[cikti_uz - 1]
                        değişken k = 0
                        iken k < es_uz
                            cikti.ekle(tekrar_b)
                            k += 1
                    değilse
                        değişken src = cikti_uz - uzak
                        değişken son_src = src + es_uz
                        iken src < son_src
                            cikti.ekle(cikti[src])
                            src += 1
                    cikti_uz += es_uz
        değilse
            hata_fırlat("Geçersiz DEFLATE blok türü (3).")

    # Tamponda okunmamış tam baytları geri sar
    konum -= sağa_kaydır(bit_say, 3)
    döndür konum

# --- Zlib ve Gzip Açma Sarmalayıcıları ---

işlev _oku_u32_be(veri, konum)
    döndür bit_veya(bit_veya(sola_kaydır(veri[konum], 24), sola_kaydır(veri[konum + 1], 16)), bit_veya(sola_kaydır(veri[konum + 2], 8), veri[konum + 3]))

işlev _oku_u32_le(veri, konum)
    döndür bit_veya(bit_veya(veri[konum], sola_kaydır(veri[konum + 1], 8)), bit_veya(sola_kaydır(veri[konum + 2], 16), sola_kaydır(veri[konum + 3], 24)))

işlev _zlib_ac(paket, en_cok)
    değişken n = uzunluk(paket)
    eğer n < 6 ise
        hata_fırlat("Zlib verisi çok kısa ({n} bayt).")
    değişken cmf = paket[0]
    değişken flg = paket[1]
    eğer bit_ve(cmf, 15) != 8 ise
        hata_fırlat("Desteklenmeyen zlib sıkıştırma yöntemi ({bit_ve(cmf, 15)}).")
    değişken cinfo = sağa_kaydır(cmf, 4)
    eğer cinfo > 7 ise
        hata_fırlat("Geçersiz zlib pencere boyutu (CINFO={cinfo}).")
    eğer (cmf * 256 + flg) % 31 != 0 ise
        hata_fırlat("Geçersiz zlib başlık sağlama toplamı.")
    eğer bit_ve(flg, 32) != 0 ise
        hata_fırlat("Ön tanımlı sözlüklü (FDICT) zlib akışı desteklenmiyor.")

    değişken pencere = sola_kaydır(1, cinfo + 8)
    değişken cikti = []
    değişken son_konum = _deflate_ac(paket, 2, n - 4, cikti, en_cok, pencere)
    eğer son_konum + 4 > n ise
        hata_fırlat("Zlib verisi yarım kesilmiş: Adler-32 son eki eksik.")
    eğer son_konum + 4 != n ise
        hata_fırlat("Zlib akışının sonunda beklenmeyen fazladan veri var.")
    değişken beklenen = _oku_u32_be(paket, son_konum)
    değişken gercek = adler32(cikti)
    eğer beklenen != gercek ise
        hata_fırlat("Zlib Adler-32 denetim toplamı tutmuyor.")
    döndür cikti

işlev _gzip_ac(paket, en_cok)
    değişken n = uzunluk(paket)
    eğer n < 18 ise
        hata_fırlat("Gzip verisi çok kısa ({n} bayt).")
    değişken cikti = []
    değişken konum = 0

    iken konum < n
        değişken uye_bas = konum
        eğer konum + 10 > n ise
            hata_fırlat("Gzip üye başlığı yarım kesilmiş.")
        eğer paket[konum] != 31 veya paket[konum + 1] != 139 ise
            hata_fırlat("Geçersiz gzip imzası.")
        eğer paket[konum + 2] != 8 ise
            hata_fırlat("Desteklenmeyen gzip sıkıştırma yöntemi ({paket[konum + 2]}).")
        değişken flg = paket[konum + 3]
        eğer bit_ve(flg, 224) != 0 ise
            hata_fırlat("Gzip başlığında ayrılmış bayrak bitleri dolu.")
        konum += 10

        # FEXTRA (bit 2)
        eğer bit_ve(flg, 4) != 0 ise
            eğer konum + 2 > n ise
                hata_fırlat("Gzip FEXTRA uzunluğu yarım kesilmiş.")
            değişken xlen = bit_veya(paket[konum], sola_kaydır(paket[konum + 1], 8))
            konum += 2
            eğer konum + xlen > n ise
                hata_fırlat("Gzip FEXTRA alanı yarım kesilmiş.")
            konum += xlen

        # FNAME (bit 3)
        eğer bit_ve(flg, 8) != 0 ise
            iken konum < n ve paket[konum] != 0
                konum += 1
            eğer konum >= n ise
                hata_fırlat("Gzip FNAME alanı sonlandırılmamış.")
            konum += 1

        # FCOMMENT (bit 4)
        eğer bit_ve(flg, 16) != 0 ise
            iken konum < n ve paket[konum] != 0
                konum += 1
            eğer konum >= n ise
                hata_fırlat("Gzip FCOMMENT alanı sonlandırılmamış.")
            konum += 1

        # FHCRC (bit 1)
        eğer bit_ve(flg, 2) != 0 ise
            eğer konum + 2 > n ise
                hata_fırlat("Gzip FHCRC alanı yarım kesilmiş.")
            değişken beklenen_hcrc = bit_veya(paket[konum], sola_kaydır(paket[konum + 1], 8))
            değişken baslik_crc = bit_ve(sf.crc32_bayt_sayı(paket[uye_bas : konum]), 65535)
            eğer beklenen_hcrc != baslik_crc ise
                hata_fırlat("Gzip başlık CRC16 (FHCRC) denetimi tutmuyor.")
            konum += 2

        değişken cikti_uye_bas = uzunluk(cikti)
        eğer konum + 8 > n ise
            hata_fırlat("Gzip verisi yarım kesilmiş.")
        konum = _deflate_ac(paket, konum, n - 8, cikti, en_cok, _PENCERE)
        eğer konum + 8 > n ise
            hata_fırlat("Gzip son eki (CRC32/ISIZE) yarım kesilmiş.")

        değişken beklenen_crc = _oku_u32_le(paket, konum)
        değişken beklenen_boy = _oku_u32_le(paket, konum + 4)
        konum += 8

        değişken uye_veri = cikti_uye_bas == 0 ise cikti yoksa cikti[cikti_uye_bas : uzunluk(cikti)]
        değişken gercek_crc = sf.crc32_bayt_sayı(uye_veri)
        eğer beklenen_crc != gercek_crc ise
            hata_fırlat("Gzip CRC32 denetim toplamı tutmuyor.")
        değişken gercek_boy = bit_ve(uzunluk(cikti) - cikti_uye_bas, 4294967295)
        eğer beklenen_boy != gercek_boy ise
            hata_fırlat("Gzip ISIZE uzunluk denetimi tutmuyor.")

    döndür cikti

işlev aç(paket, biçim = "", en_çok = _VARSAYILAN_EN_COK)
    eğer en_çok < 0 ise
        hata_fırlat("'en_çok' sınırı negatif olamaz.")
    _bayt_denetle(paket)
    değişken gercek_bicim = biçim
    eğer gercek_bicim == "" ise
        değişken n = uzunluk(paket)
        eğer n < 2 ise
            hata_fırlat("Sıkıştırılmış veri çok kısa, biçim başlıktan tanınamadı.")
        eğer paket[0] == 31 ve paket[1] == 139 ise
            gercek_bicim = "gzip"
        değilse eğer bit_ve(paket[0], 15) == 8 ve sağa_kaydır(paket[0], 4) <= 7 ve (paket[0] * 256 + paket[1]) % 31 == 0 ise
            gercek_bicim = "zlib"
        değilse
            hata_fırlat("Sıkıştırma biçimi başlıktan tanınamadı (zlib ya da gzip değil).")

    eğer gercek_bicim == "zlib" ise
        döndür _zlib_ac(paket, en_çok)
    eğer gercek_bicim == "gzip" ise
        döndür _gzip_ac(paket, en_çok)
    eğer gercek_bicim == "ham" ise
        değişken cikti = []
        değişken son_konum = _deflate_ac(paket, 0, uzunluk(paket), cikti, en_çok, _PENCERE)
        eğer son_konum != uzunluk(paket) ise
            hata_fırlat("Ham DEFLATE akışının sonunda beklenmeyen fazladan veri var.")
        döndür cikti
    hata_fırlat("Bilinmeyen sıkıştırma biçimi: '{gercek_bicim}' ('zlib', 'gzip' ya da 'ham' olmalı).")

# --- Sıkıştırma: Uzunluk Sınırlı Optimal Huffman (Paket-Birleştirme) ---

işlev _sinirli_huffman_uzunluklar(frekanslar, en_cok_bit)
    değişken n = uzunluk(frekanslar)
    değişken uz = _sıfır_liste(n)
    değişken aktif = []
    değişken i = 0
    iken i < n
        eğer frekanslar[i] > 0 ise
            aktif.ekle(i)
        i += 1
    değişken k = uzunluk(aktif)
    eğer k == 0 ise
        döndür uz
    eğer k == 1 ise
        uz[aktif[0]] = 1
        döndür uz

    # Aktif simgeleri (frekans, simge) sırasına göre ekleme sıralamasıyla sırala (k <= 286)
    i = 1
    iken i < k
        değişken anahtar = aktif[i]
        değişken anahtar_f = frekanslar[anahtar]
        değişken j = i - 1
        iken j >= 0 ve (frekanslar[aktif[j]] > anahtar_f veya (frekanslar[aktif[j]] == anahtar_f ve aktif[j] > anahtar))
            aktif[j + 1] = aktif[j]
            j -= 1
        aktif[j + 1] = anahtar
        i += 1

    # Yaprak ağırlıkları
    değişken yaprak_w = []
    i = 0
    iken i < k
        yaprak_w.ekle(frekanslar[aktif[i]])
        i += 1

    # Paket-Birleştirme (Package-Merge): en_cok_bit - 1 tur
    değişken pkg_sol = []
    değişken pkg_sag = []
    değişken cur_id = []
    değişken cur_w = []
    i = 0
    iken i < k
        cur_id.ekle(i)
        cur_w.ekle(yaprak_w[i])
        i += 1

    değişken tur = 1
    iken tur < en_cok_bit
        # cur içinden ardışık çiftleri paketle
        değişken cift_say = sağa_kaydır(uzunluk(cur_id), 1)
        değişken yeni_pkg_id = []
        değişken yeni_pkg_w = []
        değişken p = 0
        iken p < cift_say
            değişken s1 = cur_id[p * 2]
            değişken s2 = cur_id[p * 2 + 1]
            değişken pid = k + uzunluk(pkg_sol)
            pkg_sol.ekle(s1)
            pkg_sag.ekle(s2)
            yeni_pkg_id.ekle(pid)
            yeni_pkg_w.ekle(cur_w[p * 2] + cur_w[p * 2 + 1])
            p += 1

        # Sıralı yapraklar ile sıralı yeni paketleri birleştir
        değişken birlesik_id = []
        değişken birlesik_w = []
        değişken a = 0
        değişken b = 0
        iken a < k ve b < cift_say
            eğer yaprak_w[a] <= yeni_pkg_w[b] ise
                birlesik_id.ekle(a)
                birlesik_w.ekle(yaprak_w[a])
                a += 1
            değilse
                birlesik_id.ekle(yeni_pkg_id[b])
                birlesik_w.ekle(yeni_pkg_w[b])
                b += 1
        iken a < k
            birlesik_id.ekle(a)
            birlesik_w.ekle(yaprak_w[a])
            a += 1
        iken b < cift_say
            birlesik_id.ekle(yeni_pkg_id[b])
            birlesik_w.ekle(yeni_pkg_w[b])
            b += 1

        cur_id = birlesik_id
        cur_w = birlesik_w
        tur += 1

    # İlk 2*k - 2 öğeyi seç ve paketleri ters sırada açarak yaprak uzunluklarını say
    değişken pkg_say = uzunluk(pkg_sol)
    değişken sayac = _sıfır_liste(k + pkg_say)
    değişken secim = 2 * k - 2
    i = 0
    iken i < secim
        sayac[cur_id[i]] += 1
        i += 1

    değişken p = pkg_say - 1
    iken p >= 0
        değişken c = sayac[k + p]
        eğer c > 0 ise
            sayac[pkg_sol[p]] += c
            sayac[pkg_sag[p]] += c
        p -= 1

    i = 0
    iken i < k
        uz[aktif[i]] = sayac[i]
        i += 1
    döndür uz

işlev _kanonik_kodlar(uzunluklar)
    # Her simge için bit-terslenmiş kanonik Huffman kodunu döndürür
    değişken n = uzunluk(uzunluklar)
    değişken sayim = _sıfır_liste(16)
    değişken en_uz = 0
    değişken i = 0
    iken i < n
        değişken u = uzunluklar[i]
        eğer u > 0 ise
            sayim[u] += 1
            eğer u > en_uz ise
                en_uz = u
        i += 1
    değişken sonraki = _sıfır_liste(16)
    değişken kod = 0
    değişken b = 1
    iken b <= en_uz
        kod = sola_kaydır(kod + sayim[b - 1], 1)
        sonraki[b] = kod
        b += 1
    değişken kodlar = _sıfır_liste(n)
    i = 0
    iken i < n
        değişken u = uzunluklar[i]
        eğer u > 0 ise
            değişken k = sonraki[u]
            sonraki[u] = k + 1
            kodlar[i] = _bit_ters(k, u)
        i += 1
    döndür kodlar

sabit _SABIT_LIT_KOD = _kanonik_kodlar(_SABIT_LIT_UZ)
sabit _SABIT_UZK_KOD = _kanonik_kodlar(_SABIT_UZK_UZ)

# --- Bit Yazıcı ---

kalıp _BitYazıcı:
    cikti = []
    depo = 0
    say = 0

    işlev bit_yaz(deger, bit_say)
        bu.depo = bit_veya(bu.depo, sola_kaydır(deger, bu.say))
        bu.say += bit_say
        iken bu.say >= 8
            bu.cikti.ekle(bit_ve(bu.depo, 255))
            bu.depo = sağa_kaydır(bu.depo, 8)
            bu.say -= 8

    işlev hizala()
        eğer bu.say > 0 ise
            bu.cikti.ekle(bit_ve(bu.depo, 255))
            bu.depo = 0
            bu.say = 0

    işlev u16_le_yaz(v)
        bu.cikti.ekle(bit_ve(v, 255))
        bu.cikti.ekle(bit_ve(sağa_kaydır(v, 8), 255))

# --- Blok Kodlama (Saklı / Sabit / Dinamik Seçimi) ---

işlev _cl_rle_kodla(kod_uz, cl_sim, cl_ek, cl_say)
    değişken n = uzunluk(kod_uz)
    değişken i = 0
    iken i < n
        değişken v = kod_uz[i]
        değişken j = i + 1
        iken j < n ve kod_uz[j] == v
            j += 1
        değişken tekrar = j - i
        eğer v == 0 ise
            iken tekrar > 0
                eğer tekrar >= 11 ise
                    değişken c = tekrar > 138 ise 138 yoksa tekrar
                    cl_sim.ekle(18)
                    cl_ek.ekle(c - 11)
                    cl_say[18] += 1
                    tekrar -= c
                değilse eğer tekrar >= 3 ise
                    cl_sim.ekle(17)
                    cl_ek.ekle(tekrar - 3)
                    cl_say[17] += 1
                    tekrar = 0
                değilse
                    cl_sim.ekle(0)
                    cl_ek.ekle(0)
                    cl_say[0] += 1
                    tekrar -= 1
        değilse
            cl_sim.ekle(v)
            cl_ek.ekle(0)
            cl_say[v] += 1
            tekrar -= 1
            iken tekrar > 0
                eğer tekrar >= 3 ise
                    değişken c = tekrar > 6 ise 6 yoksa tekrar
                    cl_sim.ekle(16)
                    cl_ek.ekle(c - 3)
                    cl_say[16] += 1
                    tekrar -= c
                değilse
                    cl_sim.ekle(v)
                    cl_ek.ekle(0)
                    cl_say[v] += 1
                    tekrar -= 1
        i = j

işlev _sakli_bloklar_yaz(bw, veri, bas, son, bfinal_mi)
    değişken kalan = son - bas
    değişken pos = bas
    eğer kalan == 0 ise
        bw.bit_yaz(bfinal_mi ise 1 yoksa 0, 3)
        bw.hizala()
        bw.u16_le_yaz(0)
        bw.u16_le_yaz(65535)
        döndür
    iken kalan > 0
        değişken parca = kalan > 65535 ise 65535 yoksa kalan
        değişken son_mu = bfinal_mi ve (kalan == parca)
        bw.bit_yaz(son_mu ise 1 yoksa 0, 3)
        bw.hizala()
        bw.u16_le_yaz(parca)
        bw.u16_le_yaz(bit_özel_veya(parca, 65535))
        değişken bitis = pos + parca
        değişken cikti = bw.cikti
        iken pos < bitis
            cikti.ekle(veri[pos])
            pos += 1
        kalan -= parca

işlev _blok_bosalt(bw, veri, blok_bas, blok_son, tok_uz, tok_val, lit_say, uzk_say, bfinal_mi)
    # 1) Saklı (stored) bit maliyeti
    değişken ham_uz = blok_son - blok_bas
    değişken sakli_parca = ham_uz == 0 ise 1 yoksa (ham_uz + 65534) // 65535
    değişken hiza_ek = bit_ve(8 - bit_ve(bw.say + 3, 7), 7)
    değişken sakli_bit = 3 + hiza_ek + 32 + ham_uz * 8 + (sakli_parca - 1) * 40

    # EOB ekle
    lit_say[256] += 1

    # 2) Sabit (fixed) Huffman bit maliyeti
    değişken sabit_bit = 3
    değişken i = 0
    iken i < 286
        değişken f = lit_say[i]
        eğer f > 0 ise
            değişken ek = i >= 257 ise _UZ_EK[i - 257] yoksa 0
            sabit_bit += f * (_SABIT_LIT_UZ[i] + ek)
        i += 1
    i = 0
    iken i < 30
        değişken f = uzk_say[i]
        eğer f > 0 ise
            sabit_bit += f * (5 + _UZK_EK[i])
        i += 1

    # 3) Dinamik Huffman ağaçları ve bit maliyeti
    değişken din_lit_uz = _sinirli_huffman_uzunluklar(lit_say, 15)
    değişken din_uzk_uz = _sinirli_huffman_uzunluklar(uzk_say, 15)

    değişken hlit = 286
    iken hlit > 257 ve din_lit_uz[hlit - 1] == 0
        hlit -= 1
    değişken hdist = 30
    iken hdist > 1 ve din_uzk_uz[hdist - 1] == 0
        hdist -= 1

    değişken birlesik_uz = []
    i = 0
    iken i < hlit
        birlesik_uz.ekle(din_lit_uz[i])
        i += 1
    i = 0
    iken i < hdist
        birlesik_uz.ekle(din_uzk_uz[i])
        i += 1

    değişken cl_sim = []
    değişken cl_ek = []
    değişken cl_say = _sıfır_liste(19)
    _cl_rle_kodla(birlesik_uz, cl_sim, cl_ek, cl_say)
    değişken cl_uz = _sinirli_huffman_uzunluklar(cl_say, 7)

    # RFC 1951: tek simgeli CL tablosu eksik sayılır; ikinci bir kukla kod ekle
    değişken cl_aktif = 0
    i = 0
    iken i < 19
        eğer cl_uz[i] > 0 ise
            cl_aktif += 1
        i += 1
    eğer cl_aktif == 1 ise
        değişken kukla = cl_uz[0] == 0 ise 0 yoksa 1
        cl_uz[kukla] = 1

    değişken hclen = 19
    iken hclen > 4 ve cl_uz[_CL_SIRA[hclen - 1]] == 0
        hclen -= 1

    değişken din_bit = 17 + hclen * 3
    i = 0
    iken i < 19
        değişken f = cl_say[i]
        eğer f > 0 ise
            değişken ek = i == 16 ise 2 yoksa (i == 17 ise 3 yoksa (i == 18 ise 7 yoksa 0))
            din_bit += f * (cl_uz[i] + ek)
        i += 1
    i = 0
    iken i < hlit
        değişken f = lit_say[i]
        eğer f > 0 ise
            değişken ek = i >= 257 ise _UZ_EK[i - 257] yoksa 0
            din_bit += f * (din_lit_uz[i] + ek)
        i += 1
    i = 0
    iken i < hdist
        değişken f = uzk_say[i]
        eğer f > 0 ise
            din_bit += f * (din_uzk_uz[i] + _UZK_EK[i])
        i += 1

    # En küçük blok türünü seç
    eğer sakli_bit <= sabit_bit ve sakli_bit <= din_bit ise
        _sakli_bloklar_yaz(bw, veri, blok_bas, blok_son, bfinal_mi)
        döndür

    değişken lit_kod = _SABIT_LIT_KOD
    değişken lit_u = _SABIT_LIT_UZ
    değişken uzk_kod = _SABIT_UZK_KOD
    değişken uzk_u = _SABIT_UZK_UZ

    eğer sabit_bit <= din_bit ise
        bw.bit_yaz(bfinal_mi ise 3 yoksa 2, 3)
    değilse
        bw.bit_yaz(bfinal_mi ise 5 yoksa 4, 3)
        bw.bit_yaz(hlit - 257, 5)
        bw.bit_yaz(hdist - 1, 5)
        bw.bit_yaz(hclen - 4, 4)
        i = 0
        iken i < hclen
            bw.bit_yaz(cl_uz[_CL_SIRA[i]], 3)
            i += 1
        değişken cl_kod = _kanonik_kodlar(cl_uz)
        değişken cn = uzunluk(cl_sim)
        i = 0
        iken i < cn
            değişken cs = cl_sim[i]
            bw.bit_yaz(cl_kod[cs], cl_uz[cs])
            eğer cs == 16 ise
                bw.bit_yaz(cl_ek[i], 2)
            değilse eğer cs == 17 ise
                bw.bit_yaz(cl_ek[i], 3)
            değilse eğer cs == 18 ise
                bw.bit_yaz(cl_ek[i], 7)
            i += 1
        lit_kod = _kanonik_kodlar(din_lit_uz)
        lit_u = din_lit_uz
        uzk_kod = _kanonik_kodlar(din_uzk_uz)
        uzk_u = din_uzk_uz

    # Simgeleri doğrudan bit tamponu üzerinden yaz (döngü içinde hızlı)
    değişken cikti = bw.cikti
    değişken depo = bw.depo
    değişken say = bw.say
    değişken tn = uzunluk(tok_uz)
    i = 0
    iken i < tn
        değişken tu = tok_uz[i]
        değişken tv = tok_val[i]
        eğer tu == 0 ise
            depo = bit_veya(depo, sola_kaydır(lit_kod[tv], say))
            say += lit_u[tv]
            iken say >= 8
                cikti.ekle(bit_ve(depo, 255))
                depo = sağa_kaydır(depo, 8)
                say -= 8
        değilse
            değişken uk = _UZ_KOD_TAB[tu]
            değişken lsim = 257 + uk
            depo = bit_veya(depo, sola_kaydır(lit_kod[lsim], say))
            say += lit_u[lsim]
            değişken uek = _UZ_EK[uk]
            eğer uek > 0 ise
                depo = bit_veya(depo, sola_kaydır(tu - _UZ_TABAN[uk], say))
                say += uek
            değişken dk = tv <= 256 ise _UZK_KOD_TAB[tv - 1] yoksa _UZK_KOD_TAB[256 + sağa_kaydır(tv - 1, 7)]
            depo = bit_veya(depo, sola_kaydır(uzk_kod[dk], say))
            say += uzk_u[dk]
            değişken dek = _UZK_EK[dk]
            eğer dek > 0 ise
                depo = bit_veya(depo, sola_kaydır(tv - _UZK_TABAN[dk], say))
                say += dek
            iken say >= 8
                cikti.ekle(bit_ve(depo, 255))
                depo = sağa_kaydır(depo, 8)
                say -= 8
        i += 1

    # EOB (256)
    depo = bit_veya(depo, sola_kaydır(lit_kod[256], say))
    say += lit_u[256]
    iken say >= 8
        cikti.ekle(bit_ve(depo, 255))
        depo = sağa_kaydır(depo, 8)
        say -= 8

    bw.depo = depo
    bw.say = say

# --- LZ77 Sıkıştırma (Karma Zinciri + Tembel Eşleme) ---

işlev _deflate_sikistir(veri, duzey, cikti)
    değişken n = uzunluk(veri)
    değişken bw = _BitYazıcı(cikti, 0, 0)

    eğer duzey == 0 veya n < 3 ise
        _sakli_bloklar_yaz(bw, veri, 0, n, doğru)
        bw.hizala()
        döndür

    # Girdi boyutuna göre uyarlanmış karma tablosu (küçük testlerde hızlı, büyükte 32K)
    değişken hshift = 17
    değişken hsize = 32768
    eğer n < 256 ise
        hshift = 24
        hsize = 256
    değilse eğer n < 2048 ise
        hshift = 21
        hsize = 2048
    değilse eğer n < 8192 ise
        hshift = 19
        hsize = 8192
    değişken hmask = hsize - 1
    değişken pboy = n < _PENCERE ise n yoksa _PENCERE
    değişken pmask = pboy == _PENCERE ise _PENCERE_MASKE yoksa 0

    değişken bas = _dolu_liste(hsize, -1)
    değişken onceki = _dolu_liste(pboy, -1)

    değişken max_zincir = _DUZEY_ZINCIR[duzey]
    değişken iyi_uz = _DUZEY_IYI[duzey]
    değişken tembel_uz = _DUZEY_TEMBEL[duzey]
    değişken guzel_uz = _DUZEY_GUZEL[duzey]
    değişken tembel_mi = duzey >= 6

    değişken tok_uz = []
    değişken tok_val = []
    değişken lit_say = _sıfır_liste(286)
    değişken uzk_say = _sıfır_liste(30)
    değişken blok_bas = 0

    değişken pos = 0
    değişken sinir3 = n - 2

    # Tembel eşleme durumu (düzey >= 6)
    değişken bek_uz = 0
    değişken bek_uzak = 0

    iken pos < n
        değişken en_uz = 0
        değişken en_uzak = 0

        eğer pos < sinir3 ise
            değişken b0 = veri[pos]
            değişken b1 = veri[pos + 1]
            değişken b2 = veri[pos + 2]
            değişken h = bit_ve(sağa_kaydır((sola_kaydır(b0, 16) + sola_kaydır(b1, 8) + b2) * 2654435761, hshift), hmask)
            değişken aday = bas[h]
            değişken pidx = pmask != 0 ise bit_ve(pos, pmask) yoksa pos
            onceki[pidx] = aday
            bas[h] = pos

            eğer aday >= 0 ise
                değişken en_fazla = n - pos
                eğer en_fazla > 258 ise
                    en_fazla = 258
                eğer bek_uz < en_fazla ise
                    değişken en_eski = pos - _PENCERE
                    değişken hedef_uz = bek_uz > 2 ise bek_uz yoksa 2
                    değişken z_limit = bek_uz >= iyi_uz ise sağa_kaydır(max_zincir, 2) yoksa max_zincir
                    eğer z_limit < 1 ise
                        z_limit = 1
                    değişken son_bayt = veri[pos + hedef_uz]
                    değişken once_bayt = veri[pos + hedef_uz - 1]
                    değişken adim = 0

                    iken aday >= 0 ve aday >= en_eski ve adim < z_limit
                        eğer veri[aday + hedef_uz] == son_bayt ve veri[aday + hedef_uz - 1] == once_bayt ve veri[aday] == b0 ve veri[aday + 1] == b1 ve veri[aday + 2] == b2 ise
                            değişken l = 3
                            iken l < en_fazla ve veri[aday + l] == veri[pos + l]
                                l += 1
                            eğer l > hedef_uz ise
                                en_uz = l
                                en_uzak = pos - aday
                                eğer l >= guzel_uz veya l == en_fazla ise
                                    kır
                                hedef_uz = l
                                son_bayt = veri[pos + hedef_uz]
                                once_bayt = veri[pos + hedef_uz - 1]
                        değişken aidx = pmask != 0 ise bit_ve(aday, pmask) yoksa aday
                        değişken bir_once = onceki[aidx]
                        eğer bir_once >= aday ise
                            kır
                        aday = bir_once
                        adim += 1

        eğer tembel_mi ise
            eğer bek_uz >= 3 ise
                eğer en_uz > bek_uz ise
                    # Önceki konumu düz bayt olarak çıkar, yeni eşleşmeyi beklet
                    değişken eb = veri[pos - 1]
                    tok_uz.ekle(0)
                    tok_val.ekle(eb)
                    lit_say[eb] += 1
                    bek_uz = en_uz
                    bek_uzak = en_uzak
                    pos += 1
                değilse
                    # Önceki bekleyen eşleşmeyi çıkar
                    tok_uz.ekle(bek_uz)
                    tok_val.ekle(bek_uzak)
                    lit_say[257 + _UZ_KOD_TAB[bek_uz]] += 1
                    değişken dk = bek_uzak <= 256 ise _UZK_KOD_TAB[bek_uzak - 1] yoksa _UZK_KOD_TAB[256 + sağa_kaydır(bek_uzak - 1, 7)]
                    uzk_say[dk] += 1

                    # Eşleşmenin kalan baytlarını karma zincirine ekle (pos zaten pos-1'in 1 ilerisi)
                    değişken hedef_pos = pos + bek_uz - 1
                    değişken p = pos + 1
                    iken p < hedef_pos ve p < sinir3
                        değişken kh = bit_ve(sağa_kaydır((sola_kaydır(veri[p], 16) + sola_kaydır(veri[p + 1], 8) + veri[p + 2]) * 2654435761, hshift), hmask)
                        değişken kp = pmask != 0 ise bit_ve(p, pmask) yoksa p
                        onceki[kp] = bas[kh]
                        bas[kh] = p
                        p += 1
                    pos = hedef_pos
                    bek_uz = 0
                    bek_uzak = 0
            değilse
                eğer en_uz >= 3 ise
                    eğer en_uz >= tembel_uz ise
                        # Yeterince uzun eşleşme: tembel bekleme yapmadan hemen çıkar
                        tok_uz.ekle(en_uz)
                        tok_val.ekle(en_uzak)
                        lit_say[257 + _UZ_KOD_TAB[en_uz]] += 1
                        değişken dk = en_uzak <= 256 ise _UZK_KOD_TAB[en_uzak - 1] yoksa _UZK_KOD_TAB[256 + sağa_kaydır(en_uzak - 1, 7)]
                        uzk_say[dk] += 1

                        değişken hedef_pos = pos + en_uz
                        # Uzun tek-bayt tekrarında ara karma eklemelerini kısalt
                        eğer en_uzak == 1 ve en_uz >= 64 ise
                            değişken p = hedef_pos - 2
                            eğer p < pos + 1 ise
                                p = pos + 1
                            iken p < hedef_pos ve p < sinir3
                                değişken kh = bit_ve(sağa_kaydır((sola_kaydır(veri[p], 16) + sola_kaydır(veri[p + 1], 8) + veri[p + 2]) * 2654435761, hshift), hmask)
                                değişken kp = pmask != 0 ise bit_ve(p, pmask) yoksa p
                                onceki[kp] = bas[kh]
                                bas[kh] = p
                                p += 1
                        değilse
                            değişken p = pos + 1
                            iken p < hedef_pos ve p < sinir3
                                değişken kh = bit_ve(sağa_kaydır((sola_kaydır(veri[p], 16) + sola_kaydır(veri[p + 1], 8) + veri[p + 2]) * 2654435761, hshift), hmask)
                                değişken kp = pmask != 0 ise bit_ve(p, pmask) yoksa p
                                onceki[kp] = bas[kh]
                                bas[kh] = p
                                p += 1
                        pos = hedef_pos
                    değilse
                        bek_uz = en_uz
                        bek_uzak = en_uzak
                        pos += 1
                değilse
                    değişken b = veri[pos]
                    tok_uz.ekle(0)
                    tok_val.ekle(b)
                    lit_say[b] += 1
                    pos += 1
        değilse
            # Açgözlü eşleme (düzey 1..5)
            eğer en_uz >= 3 ise
                tok_uz.ekle(en_uz)
                tok_val.ekle(en_uzak)
                lit_say[257 + _UZ_KOD_TAB[en_uz]] += 1
                değişken dk = en_uzak <= 256 ise _UZK_KOD_TAB[en_uzak - 1] yoksa _UZK_KOD_TAB[256 + sağa_kaydır(en_uzak - 1, 7)]
                uzk_say[dk] += 1

                değişken hedef_pos = pos + en_uz
                eğer duzey >= 4 veya en_uz <= tembel_uz ise
                    değişken p = pos + 1
                    iken p < hedef_pos ve p < sinir3
                        değişken kh = bit_ve(sağa_kaydır((sola_kaydır(veri[p], 16) + sola_kaydır(veri[p + 1], 8) + veri[p + 2]) * 2654435761, hshift), hmask)
                        değişken kp = pmask != 0 ise bit_ve(p, pmask) yoksa p
                        onceki[kp] = bas[kh]
                        bas[kh] = p
                        p += 1
                pos = hedef_pos
            değilse
                değişken b = veri[pos]
                tok_uz.ekle(0)
                tok_val.ekle(b)
                lit_say[b] += 1
                pos += 1

        # Blok dolduğunda (ve bekleyen tembel eşleme yokken) bloğu boşalt
        eğer uzunluk(tok_uz) >= _BLOK_SIMGE ve bek_uz == 0 ve pos < n ise
            _blok_bosalt(bw, veri, blok_bas, pos, tok_uz, tok_val, lit_say, uzk_say, yanlış)
            tok_uz = []
            tok_val = []
            lit_say = _sıfır_liste(286)
            uzk_say = _sıfır_liste(30)
            blok_bas = pos

    # Kalan bekleyen tembel eşleme varsa çıkar
    eğer bek_uz >= 3 ise
        tok_uz.ekle(bek_uz)
        tok_val.ekle(bek_uzak)
        lit_say[257 + _UZ_KOD_TAB[bek_uz]] += 1
        değişken dk = bek_uzak <= 256 ise _UZK_KOD_TAB[bek_uzak - 1] yoksa _UZK_KOD_TAB[256 + sağa_kaydır(bek_uzak - 1, 7)]
        uzk_say[dk] += 1

    _blok_bosalt(bw, veri, blok_bas, n, tok_uz, tok_val, lit_say, uzk_say, doğru)
    bw.hizala()

# --- Genel Sıkıştırma İşlevi ---

işlev _yaz_u32_be(cikti, v)
    cikti.ekle(bit_ve(sağa_kaydır(v, 24), 255))
    cikti.ekle(bit_ve(sağa_kaydır(v, 16), 255))
    cikti.ekle(bit_ve(sağa_kaydır(v, 8), 255))
    cikti.ekle(bit_ve(v, 255))

işlev _yaz_u32_le(cikti, v)
    cikti.ekle(bit_ve(v, 255))
    cikti.ekle(bit_ve(sağa_kaydır(v, 8), 255))
    cikti.ekle(bit_ve(sağa_kaydır(v, 16), 255))
    cikti.ekle(bit_ve(sağa_kaydır(v, 24), 255))

işlev sıkıştır(veri, düzey = 6, biçim = "zlib")
    eğer düzey < 0 veya düzey > 9 ise
        hata_fırlat("Sıkıştırma düzeyi 0 ile 9 arasında olmalı ({düzey} verildi).")
    eğer biçim != "zlib" ve biçim != "gzip" ve biçim != "ham" ise
        hata_fırlat("Bilinmeyen sıkıştırma biçimi: '{biçim}' ('zlib', 'gzip' ya da 'ham' olmalı).")
    _bayt_denetle(veri)

    değişken cikti = []
    eğer biçim == "zlib" ise
        değişken cmf = 120
        değişken flevel = düzey <= 1 ise 0 yoksa (düzey <= 5 ise 1 yoksa (düzey == 6 ise 2 yoksa 3))
        değişken flg_taban = sola_kaydır(flevel, 6)
        değişken fcheck = (31 - ((cmf * 256 + flg_taban) % 31)) % 31
        cikti.ekle(cmf)
        cikti.ekle(flg_taban + fcheck)
        _deflate_sikistir(veri, düzey, cikti)
        _yaz_u32_be(cikti, adler32(veri))
        döndür cikti

    eğer biçim == "gzip" ise
        değişken xfl = düzey == 9 ise 2 yoksa (düzey == 1 ise 4 yoksa 0)
        cikti.ekle(31)
        cikti.ekle(139)
        cikti.ekle(8)
        cikti.ekle(0)
        cikti.ekle(0)
        cikti.ekle(0)
        cikti.ekle(0)
        cikti.ekle(0)
        cikti.ekle(xfl)
        cikti.ekle(255)
        _deflate_sikistir(veri, düzey, cikti)
        _yaz_u32_le(cikti, sf.crc32_bayt_sayı(veri))
        _yaz_u32_le(cikti, bit_ve(uzunluk(veri), 4294967295))
        döndür cikti

    _deflate_sikistir(veri, düzey, cikti)
    döndür cikti
örnekler:
    aç(sıkıştır(baytlar("Merhaba Petek!"))) == baytlar("Merhaba Petek!")
    aç(sıkıştır(baytlar("Merhaba Petek!"), biçim: "gzip")) == baytlar("Merhaba Petek!")
    aç(sıkıştır(baytlar("Merhaba Petek!"), biçim: "ham"), biçim: "ham") == baytlar("Merhaba Petek!")
