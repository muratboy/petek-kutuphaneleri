# json_araclari — RFC 8259 uyumlu saf Petek JSON ayrıştırıcı, yazıcı ve yol sorgu motoru

_HEX_BAYT = [48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 97, 98, 99, 100, 101, 102]
_MAKS_DERINLIK = 512
_MANTIS_SINIR = 100000000000000000

işlev _hex_deger(b)
    eğer b >= 48 ve b <= 57 ise
        döndür b - 48
    eğer b >= 97 ve b <= 102 ise
        döndür b - 87
    eğer b >= 65 ve b <= 70 ise
        döndür b - 55
    döndür -1

işlev _tam_metin_mi(s)
    değişken bs = baytlar(s)
    değişken n = uzunluk(bs)
    eğer n == 0 ise
        döndür yanlış
    değişken i = 0
    iken i < n
        eğer bs[i] < 48 veya bs[i] > 57 ise
            döndür yanlış
        i += 1
    döndür doğru

işlev _utf8_kodla_ekle(hedef, cp)
    eğer cp <= 127 ise
        hedef.ekle(cp)
    değilse eğer cp <= 2047 ise
        hedef.ekle(bit_veya(192, sağa_kaydır(cp, 6)))
        hedef.ekle(bit_veya(128, bit_ve(cp, 63)))
    değilse eğer cp <= 65535 ise
        hedef.ekle(bit_veya(224, sağa_kaydır(cp, 12)))
        hedef.ekle(bit_veya(128, bit_ve(sağa_kaydır(cp, 6), 63)))
        hedef.ekle(bit_veya(128, bit_ve(cp, 63)))
    değilse
        hedef.ekle(bit_veya(240, sağa_kaydır(cp, 18)))
        hedef.ekle(bit_veya(128, bit_ve(sağa_kaydır(cp, 12), 63)))
        hedef.ekle(bit_veya(128, bit_ve(sağa_kaydır(cp, 6), 63)))
        hedef.ekle(bit_veya(128, bit_ve(cp, 63)))

işlev _u4_ekle(hedef, cp)
    hedef.ekle(92)
    hedef.ekle(117)
    hedef.ekle(_HEX_BAYT[bit_ve(sağa_kaydır(cp, 12), 15)])
    hedef.ekle(_HEX_BAYT[bit_ve(sağa_kaydır(cp, 8), 15)])
    hedef.ekle(_HEX_BAYT[bit_ve(sağa_kaydır(cp, 4), 15)])
    hedef.ekle(_HEX_BAYT[bit_ve(cp, 15)])

işlev _baytlari_ekle(hedef, kaynak)
    değişken i = 0
    değişken n = uzunluk(kaynak)
    iken i < n
        hedef.ekle(kaynak[i])
        i += 1

işlev _bosluk_ekle(hedef, adet)
    değişken i = 0
    iken i < adet
        hedef.ekle(32)
        i += 1

işlev _on_us(us)
    değişken sonuc = 1.0
    değişken i = 0
    iken i < us
        sonuc = sonuc * 10.0
        i += 1
    döndür sonuc

# mantis × 10^us. 10^22'ye kadarki güçler double'da da tam gösterilir: mantis < 2^53 ve |us| <= 22 iken tek işlem yapılır
# ve sonuç doğru yuvarlanır (basamakları 0.1 ile çarpıp toplamak '--hızlı-gerçek' kipinde 0.3 yerine 0.30000000000000004 verir).
işlev _us_uygula(mantis, us)
    değişken x = mantis + 0.0
    değişken kalan = us < 0 ise -us yoksa us
    iken kalan > 0 ve x != 0.0
        değişken adim = kalan > 22 ise 22 yoksa kalan
        eğer us < 0 ise
            x = x / _on_us(adim)
        değilse
            x = x * _on_us(adim)
        kalan -= adim
    döndür x

kalıp JsonDüğüm:
    tür_adı = "boş"
    mantık_değer = yanlış
    tam_mı = yanlış
    tam_değer = 0
    sayı_değer = 0.0
    sayı_metin = ""
    metin_değer = ""
    dizi = []
    anahtarlar = []
    değerler = []
    indeks = {}

    işlev kur(tür_adı = "boş")
        bu.tür_adı = tür_adı
        bu.mantık_değer = yanlış
        bu.tam_mı = yanlış
        bu.tam_değer = 0
        bu.sayı_değer = 0.0
        bu.sayı_metin = ""
        bu.metin_değer = ""
        bu.dizi = []
        bu.anahtarlar = []
        bu.değerler = []
        bu.indeks = {}

    işlev boş_mu()
        döndür bu.tür_adı == "boş"

    işlev mantık_mı()
        döndür bu.tür_adı == "mantık"

    işlev sayı_mı()
        döndür bu.tür_adı == "sayı"

    işlev tam_sayı_mı()
        döndür bu.tür_adı == "sayı" ve bu.tam_mı

    işlev metin_mi()
        döndür bu.tür_adı == "metin"

    işlev dizi_mi()
        döndür bu.tür_adı == "dizi"

    işlev nesne_mi()
        döndür bu.tür_adı == "nesne"

    işlev mantık_al()
        eğer bu.tür_adı != "mantık" ise
            hata_fırlat("JsonDüğüm mantık türünde değil: " + bu.tür_adı)
        döndür bu.mantık_değer

    işlev tam_al()
        eğer bu.tür_adı != "sayı" ise
            hata_fırlat("JsonDüğüm sayı türünde değil: " + bu.tür_adı)
        eğer bu.tam_mı ise
            döndür bu.tam_değer
        hata_fırlat("JsonDüğüm tam sayı değil: " + bu.sayı_metin)

    işlev sayı_al()
        eğer bu.tür_adı != "sayı" ise
            hata_fırlat("JsonDüğüm sayı türünde değil: " + bu.tür_adı)
        döndür bu.sayı_değer

    işlev metin_al()
        eğer bu.tür_adı != "metin" ise
            hata_fırlat("JsonDüğüm metin türünde değil: " + bu.tür_adı)
        döndür bu.metin_değer

    işlev dizi_al()
        eğer bu.tür_adı != "dizi" ise
            hata_fırlat("JsonDüğüm dizi türünde değil: " + bu.tür_adı)
        döndür bu.dizi

    işlev uzunluk_al()
        eğer bu.tür_adı == "dizi" ise
            döndür uzunluk(bu.dizi)
        eğer bu.tür_adı == "nesne" ise
            döndür uzunluk(bu.anahtarlar)
        eğer bu.tür_adı == "metin" ise
            döndür uzunluk(bu.metin_değer)
        hata_fırlat("Bu JSON düğümünün uzunluğu alınamaz: " + bu.tür_adı)

    işlev ekle(eleman)
        eğer bu.tür_adı != "dizi" ise
            hata_fırlat("Yalnız dizi türüne eleman eklenebilir.")
        bu.dizi.ekle(eleman)
        döndür bu

    işlev indeks_al(i)
        eğer bu.tür_adı != "dizi" ise
            hata_fırlat("Yalnız dizi türünde indeks erişimi yapılabilir.")
        eğer i < 0 veya i >= uzunluk(bu.dizi) ise
            hata_fırlat("JSON dizi indeksi sınır dışında: " + metin(i))
        döndür bu.dizi[i]

    işlev var_mı(anahtar)
        eğer bu.tür_adı != "nesne" ise
            döndür yanlış
        döndür anahtar içinde bu.indeks

    işlev al(anahtar)
        eğer bu.tür_adı != "nesne" ise
            döndür boş
        eğer anahtar içinde bu.indeks ise
            döndür bu.değerler[bu.indeks[anahtar]]
        döndür boş

    işlev zorunlu_al(anahtar)
        eğer bu.tür_adı != "nesne" ise
            hata_fırlat("JsonDüğüm nesne türünde değil: " + bu.tür_adı)
        eğer değil (anahtar içinde bu.indeks) ise
            hata_fırlat("JSON nesnesinde anahtar bulunamadı: '" + anahtar + "'")
        döndür bu.değerler[bu.indeks[anahtar]]

    işlev koy(anahtar, değer)
        eğer bu.tür_adı != "nesne" ise
            hata_fırlat("Yalnız nesne türüne anahtar eklenebilir.")
        eğer anahtar içinde bu.indeks ise
            bu.değerler[bu.indeks[anahtar]] = değer
        değilse
            bu.indeks[anahtar] = uzunluk(bu.anahtarlar)
            bu.anahtarlar.ekle(anahtar)
            bu.değerler.ekle(değer)
        döndür bu

    işlev sil(anahtar)
        eğer bu.tür_adı != "nesne" ise
            hata_fırlat("Yalnız nesne türünden anahtar silinebilir.")
        eğer değil (anahtar içinde bu.indeks) ise
            döndür yanlış
        değişken sil_idx = bu.indeks[anahtar]
        değişken yeni_a = []
        değişken yeni_d = []
        değişken yeni_idx = {}
        değişken i = 0
        değişken n = uzunluk(bu.anahtarlar)
        iken i < n
            eğer i != sil_idx ise
                değişken k = bu.anahtarlar[i]
                yeni_idx[k] = uzunluk(yeni_a)
                yeni_a.ekle(k)
                yeni_d.ekle(bu.değerler[i])
            i += 1
        bu.anahtarlar = yeni_a
        bu.değerler = yeni_d
        bu.indeks = yeni_idx
        döndür doğru

    işlev anahtar_listesi()
        eğer bu.tür_adı != "nesne" ise
            hata_fırlat("JsonDüğüm nesne türünde değil: " + bu.tür_adı)
        döndür kopya(bu.anahtarlar)

    işlev yol_al(yol)
        döndür yol_al(bu, yol)

    işlev eşit_mi(diğer)
        döndür json_eşit_mi(bu, diğer)

    işlev metne(ascii_zorunlu = doğru, girinti = -1, öğe_ayracı = "", değer_ayracı = "")
        döndür json_yaz(bu, ascii_zorunlu, girinti, öğe_ayracı, değer_ayracı)

# --- Düğüm Kurucuları ---

işlev düğüm_boş()
    döndür JsonDüğüm("boş")

işlev düğüm_mantık(değer)
    değişken d = JsonDüğüm("mantık")
    d.mantık_değer = değer
    döndür d

işlev düğüm_tam(değer)
    değişken d = JsonDüğüm("sayı")
    d.tam_mı = doğru
    d.tam_değer = değer
    d.sayı_değer = değer + 0.0
    d.sayı_metin = ""
    döndür d

işlev düğüm_sayı(değer)
    değişken d = JsonDüğüm("sayı")
    d.tam_mı = yanlış
    d.sayı_değer = değer + 0.0
    d.sayı_metin = ""
    döndür d

işlev düğüm_metin(değer)
    değişken d = JsonDüğüm("metin")
    d.metin_değer = değer
    döndür d

işlev düğüm_dizi(elemanlar = [])
    değişken d = JsonDüğüm("dizi")
    her e içinde elemanlar
        d.dizi.ekle(e)
    döndür d

işlev düğüm_nesne()
    döndür JsonDüğüm("nesne")

# --- Yol Sorgusu ve Yapısal Eşitlik ---

işlev yol_al(kök, yol)
    eğer kök == boş ise
        döndür boş
    eğer yol == "" ise
        döndür kök
    değişken parcalar = böl(yol, ".")
    değişken mevcut = kök
    değişken i = 0
    değişken n = uzunluk(parcalar)
    iken i < n
        değişken adim = parcalar[i]
        eğer mevcut.tür_adı == "nesne" ise
            eğer değil (adim içinde mevcut.indeks) ise
                döndür boş
            mevcut = mevcut.değerler[mevcut.indeks[adim]]
        değilse eğer mevcut.tür_adı == "dizi" ise
            eğer değil _tam_metin_mi(adim) veya uzunluk(adim) > 18 ise
                döndür boş
            değişken idx = sayı(adim)
            eğer idx < 0 veya idx >= uzunluk(mevcut.dizi) ise
                döndür boş
            mevcut = mevcut.dizi[idx]
        değilse
            döndür boş
        i += 1
    döndür mevcut

işlev json_eşit_mi(a, b)
    eğer a == boş ve b == boş ise
        döndür doğru
    eğer a == boş veya b == boş ise
        döndür yanlış
    eğer a.tür_adı != b.tür_adı ise
        döndür yanlış
    eğer a.tür_adı == "boş" ise
        döndür doğru
    eğer a.tür_adı == "mantık" ise
        döndür a.mantık_değer == b.mantık_değer
    eğer a.tür_adı == "sayı" ise
        eğer a.tam_mı ve b.tam_mı ise
            döndür a.tam_değer == b.tam_değer
        eğer a.sayı_metin != "" ve b.sayı_metin != "" ve a.sayı_metin == b.sayı_metin ise
            döndür doğru
        döndür a.sayı_değer == b.sayı_değer
    eğer a.tür_adı == "metin" ise
        döndür a.metin_değer == b.metin_değer
    eğer a.tür_adı == "dizi" ise
        değişken n = uzunluk(a.dizi)
        eğer n != uzunluk(b.dizi) ise
            döndür yanlış
        değişken i = 0
        iken i < n
            eğer değil json_eşit_mi(a.dizi[i], b.dizi[i]) ise
                döndür yanlış
            i += 1
        döndür doğru
    eğer a.tür_adı == "nesne" ise
        değişken n = uzunluk(a.anahtarlar)
        eğer n != uzunluk(b.anahtarlar) ise
            döndür yanlış
        değişken i = 0
        iken i < n
            değişken k = a.anahtarlar[i]
            eğer değil (k içinde b.indeks) ise
                döndür yanlış
            eğer değil json_eşit_mi(a.değerler[i], b.değerler[b.indeks[k]]) ise
                döndür yanlış
            i += 1
        döndür doğru
    döndür yanlış

# --- RFC 8259 JSON Ayrıştırıcı ---

kalıp _JsonOkuyucu:
    bs = []
    n = 0
    konum = 0
    derinlik = 0

    işlev kur(bs)
        bu.bs = bs
        bu.n = uzunluk(bs)
        bu.konum = 0
        bu.derinlik = 0

    işlev bosluk_atla()
        iken bu.konum < bu.n
            değişken b = bu.bs[bu.konum]
            eğer b == 32 veya b == 10 veya b == 13 veya b == 9 ise
                bu.konum += 1
            değilse
                kır

    işlev u4_oku()
        eğer bu.konum + 4 > bu.n ise
            hata_fırlat("Eksik \\uXXXX kaçış dizisi (konum " + metin(bu.konum) + ").")
        değişken h0 = _hex_deger(bu.bs[bu.konum])
        değişken h1 = _hex_deger(bu.bs[bu.konum + 1])
        değişken h2 = _hex_deger(bu.bs[bu.konum + 2])
        değişken h3 = _hex_deger(bu.bs[bu.konum + 3])
        eğer h0 < 0 veya h1 < 0 veya h2 < 0 veya h3 < 0 ise
            hata_fırlat("Geçersiz onaltılık \\uXXXX kaçış dizisi (konum " + metin(bu.konum) + ").")
        bu.konum += 4
        döndür h0 * 4096 + h1 * 256 + h2 * 16 + h3

    işlev metin_oku()
        # Açılış tırnağı ('"') zaten doğrulandı
        bu.konum += 1
        değişken bas = bu.konum
        değişken j = bas
        iken j < bu.n
            değişken b = bu.bs[j]
            eğer b == 34 ise
                bu.konum = j + 1
                eğer j == bas ise
                    döndür ""
                döndür bayttan_metin(bu.bs[bas:j])
            eğer b == 92 ise
                kır
            eğer b < 32 ise
                hata_fırlat("JSON metni içinde kaçırılmamış denetim karakteri (konum " + metin(j) + ").")
            j += 1
        eğer j >= bu.n ise
            hata_fırlat("Kapanmamış JSON metni.")

        # Kaçış içeren metinler için tamponlu yol
        değişken buf = []
        değişken sifir_var = yanlış
        değişken k = bas
        iken k < j
            buf.ekle(bu.bs[k])
            k += 1
        bu.konum = j
        iken bu.konum < bu.n
            değişken b = bu.bs[bu.konum]
            eğer b == 34 ise
                bu.konum += 1
                değişken s = bayttan_metin(buf)
                # Derlenmiş programda metin U+0000 taşıyamaz: sessizce kesilmek yerine durur ("derlenmiş program" sınırları 'dene' ile yakalanmaz)
                eğer sifir_var ve uzunluk(baytlar(s)) != uzunluk(buf) ise
                    hata_fırlat("JSON metnindeki \\u0000 derlenmiş programda saklanamaz (konum " + metin(bas) + ").")
                döndür s
            eğer b < 32 ise
                hata_fırlat("JSON metni içinde kaçırılmamış denetim karakteri (konum " + metin(bu.konum) + ").")
            eğer b == 92 ise
                bu.konum += 1
                eğer bu.konum >= bu.n ise
                    hata_fırlat("Eksik kaçış karakteri.")
                değişken c = bu.bs[bu.konum]
                bu.konum += 1
                eğer c == 34 ise
                    buf.ekle(34)
                değilse eğer c == 92 ise
                    buf.ekle(92)
                değilse eğer c == 47 ise
                    buf.ekle(47)
                değilse eğer c == 98 ise
                    buf.ekle(8)
                değilse eğer c == 102 ise
                    buf.ekle(12)
                değilse eğer c == 110 ise
                    buf.ekle(10)
                değilse eğer c == 114 ise
                    buf.ekle(13)
                değilse eğer c == 116 ise
                    buf.ekle(9)
                değilse eğer c == 117 ise
                    değişken cp = bu.u4_oku()
                    eğer cp >= 55296 ve cp <= 56319 ise
                        # Yüksek vekil çift — ardından \uXXXX düşük vekil gelmeli
                        eğer bu.konum + 2 > bu.n veya bu.bs[bu.konum] != 92 veya bu.bs[bu.konum + 1] != 117 ise
                            hata_fırlat("Eşleşmemiş yüksek vekil çift (surrogate) kaçışı.")
                        bu.konum += 2
                        değişken cp2 = bu.u4_oku()
                        eğer cp2 < 56320 veya cp2 > 57343 ise
                            hata_fırlat("Geçersiz düşük vekil çift (surrogate) kaçışı.")
                        cp = 65536 + (cp - 55296) * 1024 + (cp2 - 56320)
                    değilse eğer cp >= 56320 ve cp <= 57343 ise
                        hata_fırlat("Eşleşmemiş düşük vekil çift (surrogate) kaçışı.")
                    eğer cp == 0 ise
                        sifir_var = doğru
                    _utf8_kodla_ekle(buf, cp)
                değilse
                    hata_fırlat("Geçersiz JSON kaçış karakteri (bayt " + metin(c) + ").")
            değilse
                buf.ekle(b)
                bu.konum += 1
        hata_fırlat("Kapanmamış JSON metni.")

    işlev sayi_oku()
        değişken bas = bu.konum
        değişken negatif = yanlış
        eğer bu.konum < bu.n ve bu.bs[bu.konum] == 45 ise
            negatif = doğru
            bu.konum += 1
        eğer bu.konum >= bu.n ise
            hata_fırlat("Geçersiz JSON sayısı (konum " + metin(bas) + ").")
        değişken ilk = bu.bs[bu.konum]
        değişken tam_deger = 0
        değişken tam_sigar = doğru
        değişken mantis = 0        # ilk 18 anlamlı basamak
        değişken mantis_us = 0     # mantisin 10 üssü
        eğer ilk == 48 ise
            bu.konum += 1
            eğer bu.konum < bu.n ve bu.bs[bu.konum] >= 48 ve bu.bs[bu.konum] <= 57 ise
                hata_fırlat("JSON sayısında baştaki sıfır kullanılamaz (konum " + metin(bas) + ").")
        değilse eğer ilk >= 49 ve ilk <= 57 ise
            iken bu.konum < bu.n ve bu.bs[bu.konum] >= 48 ve bu.bs[bu.konum] <= 57
                değişken rk = bu.bs[bu.konum] - 48
                eğer tam_sigar ise
                    eğer tam_deger < 922337203685477580 veya (tam_deger == 922337203685477580 ve rk <= 7) ise
                        tam_deger = tam_deger * 10 + rk
                    değilse
                        tam_sigar = yanlış
                eğer mantis < _MANTIS_SINIR ise
                    mantis = mantis * 10 + rk
                değilse
                    mantis_us += 1
                bu.konum += 1
        değilse
            hata_fırlat("Geçersiz JSON sayısı (konum " + metin(bas) + ").")

        değişken ondalikli = yanlış
        eğer bu.konum < bu.n ve bu.bs[bu.konum] == 46 ise
            ondalikli = doğru
            bu.konum += 1
            eğer bu.konum >= bu.n veya bu.bs[bu.konum] < 48 veya bu.bs[bu.konum] > 57 ise
                hata_fırlat("JSON ondalık noktasından sonra rakam gelmeli (konum " + metin(bas) + ").")
            iken bu.konum < bu.n ve bu.bs[bu.konum] >= 48 ve bu.bs[bu.konum] <= 57
                eğer mantis < _MANTIS_SINIR ise
                    mantis = mantis * 10 + (bu.bs[bu.konum] - 48)
                    mantis_us -= 1
                bu.konum += 1

        değişken uslu = yanlış
        eğer bu.konum < bu.n ve (bu.bs[bu.konum] == 101 veya bu.bs[bu.konum] == 69) ise
            ondalikli = doğru
            uslu = doğru
            bu.konum += 1
            değişken us_neg = yanlış
            eğer bu.konum < bu.n ve (bu.bs[bu.konum] == 43 veya bu.bs[bu.konum] == 45) ise
                us_neg = bu.bs[bu.konum] == 45
                bu.konum += 1
            eğer bu.konum >= bu.n veya bu.bs[bu.konum] < 48 veya bu.bs[bu.konum] > 57 ise
                hata_fırlat("JSON üs ifadesinde rakam eksik (konum " + metin(bas) + ").")
            değişken us = 0
            iken bu.konum < bu.n ve bu.bs[bu.konum] >= 48 ve bu.bs[bu.konum] <= 57
                eğer us >= 10000 ise
                    hata_fırlat("JSON sayısının üssü çok büyük (konum " + metin(bas) + ").")
                us = us * 10 + (bu.bs[bu.konum] - 48)
                bu.konum += 1
            mantis_us += us_neg ise -us yoksa us

        değişken ham = bayttan_metin(bu.bs[bas:bu.konum])
        değişken d = JsonDüğüm("sayı")
        d.sayı_metin = ham
        eğer değil ondalikli ve tam_sigar ise
            d.tam_mı = doğru
            d.tam_değer = negatif ise -tam_deger yoksa tam_deger
            d.sayı_değer = d.tam_değer + 0.0
        değilse
            d.tam_mı = yanlış
            eğer değil uslu ve bu.konum - bas <= 36 ise
                # 'sayı' her motorda kaynağa yazılan aynı sayıyla birebir aynı değeri verir (derlenmiş kipte en çok 38 basamak)
                d.sayı_değer = sayı(ondalikli ise ham yoksa ham + ".0") + 0.0
            değilse
                değişken buyukluk = _us_uygula(mantis, mantis_us)
                d.sayı_değer = negatif ise -buyukluk yoksa buyukluk
        döndür d

    işlev dizi_oku()
        bu.konum += 1
        bu.derinlik += 1
        eğer bu.derinlik > _MAKS_DERINLIK ise
            hata_fırlat("JSON iç içe geçme derinliği sınırı aşıldı.")
        değişken d = JsonDüğüm("dizi")
        bu.bosluk_atla()
        eğer bu.konum < bu.n ve bu.bs[bu.konum] == 93 ise
            bu.konum += 1
            bu.derinlik -= 1
            döndür d
        iken doğru
            değişken eleman = bu.deger_oku()
            d.dizi.ekle(eleman)
            bu.bosluk_atla()
            eğer bu.konum >= bu.n ise
                hata_fırlat("Kapanmamış JSON dizisi.")
            değişken b = bu.bs[bu.konum]
            eğer b == 44 ise
                bu.konum += 1
                bu.bosluk_atla()
            değilse eğer b == 93 ise
                bu.konum += 1
                bu.derinlik -= 1
                döndür d
            değilse
                hata_fırlat("JSON dizisinde ',' veya ']' bekleniyordu (konum " + metin(bu.konum) + ").")
        döndür d

    işlev nesne_oku()
        bu.konum += 1
        bu.derinlik += 1
        eğer bu.derinlik > _MAKS_DERINLIK ise
            hata_fırlat("JSON iç içe geçme derinliği sınırı aşıldı.")
        değişken d = JsonDüğüm("nesne")
        bu.bosluk_atla()
        eğer bu.konum < bu.n ve bu.bs[bu.konum] == 125 ise
            bu.konum += 1
            bu.derinlik -= 1
            döndür d
        iken doğru
            eğer bu.konum >= bu.n veya bu.bs[bu.konum] != 34 ise
                hata_fırlat("JSON nesnesinde metin anahtar bekleniyordu (konum " + metin(bu.konum) + ").")
            değişken anahtar = bu.metin_oku()
            bu.bosluk_atla()
            eğer bu.konum >= bu.n veya bu.bs[bu.konum] != 58 ise
                hata_fırlat("JSON nesnesinde ':' bekleniyordu (konum " + metin(bu.konum) + ").")
            bu.konum += 1
            değişken deger = bu.deger_oku()
            d.koy(anahtar, deger)
            bu.bosluk_atla()
            eğer bu.konum >= bu.n ise
                hata_fırlat("Kapanmamış JSON nesnesi.")
            değişken b = bu.bs[bu.konum]
            eğer b == 44 ise
                bu.konum += 1
                bu.bosluk_atla()
            değilse eğer b == 125 ise
                bu.konum += 1
                bu.derinlik -= 1
                döndür d
            değilse
                hata_fırlat("JSON nesnesinde ',' veya '}' bekleniyordu (konum " + metin(bu.konum) + ").")
        döndür d

    işlev deger_oku()
        bu.bosluk_atla()
        eğer bu.konum >= bu.n ise
            hata_fırlat("Beklenmeyen JSON sonu.")
        değişken b = bu.bs[bu.konum]
        eğer b == 123 ise
            döndür bu.nesne_oku()
        eğer b == 91 ise
            döndür bu.dizi_oku()
        eğer b == 34 ise
            döndür düğüm_metin(bu.metin_oku())
        eğer b == 45 veya (b >= 48 ve b <= 57) ise
            döndür bu.sayi_oku()
        eğer b == 116 ise
            eğer bu.konum + 4 <= bu.n ve bu.bs[bu.konum + 1] == 114 ve bu.bs[bu.konum + 2] == 117 ve bu.bs[bu.konum + 3] == 101 ise
                bu.konum += 4
                döndür düğüm_mantık(doğru)
            hata_fırlat("Geçersiz JSON belirteci (konum " + metin(bu.konum) + ").")
        eğer b == 102 ise
            eğer bu.konum + 5 <= bu.n ve bu.bs[bu.konum + 1] == 97 ve bu.bs[bu.konum + 2] == 108 ve bu.bs[bu.konum + 3] == 115 ve bu.bs[bu.konum + 4] == 101 ise
                bu.konum += 5
                döndür düğüm_mantık(yanlış)
            hata_fırlat("Geçersiz JSON belirteci (konum " + metin(bu.konum) + ").")
        eğer b == 110 ise
            eğer bu.konum + 4 <= bu.n ve bu.bs[bu.konum + 1] == 117 ve bu.bs[bu.konum + 2] == 108 ve bu.bs[bu.konum + 3] == 108 ise
                bu.konum += 4
                döndür düğüm_boş()
            hata_fırlat("Geçersiz JSON belirteci (konum " + metin(bu.konum) + ").")
        hata_fırlat("Beklenmeyen JSON karakteri (konum " + metin(bu.konum) + ").")

işlev json_ayrıştır(metin_veri)
    değişken okuyucu = _JsonOkuyucu(baytlar(metin_veri))
    değişken kok = okuyucu.deger_oku()
    okuyucu.bosluk_atla()
    eğer okuyucu.konum < okuyucu.n ise
        hata_fırlat("JSON kök değerinden sonra fazladan veri var (konum " + metin(okuyucu.konum) + ").")
    döndür kok
örnekler:
    json_ayrıştır("{{\"a\": [1, true, null]}}").yol_al("a.0").tam_al() == 1

# --- Python json.dumps ile Bayt Bayt Uyumlu JSON Yazıcı ---

işlev _metin_yaz_bayt(s, cikti, ascii_zorunlu)
    cikti.ekle(34)
    değişken bs = baytlar(s)
    değişken n = uzunluk(bs)
    değişken i = 0
    iken i < n
        değişken b = bs[i]
        eğer b >= 32 ve b <= 126 ise
            eğer b == 34 ise
                cikti.ekle(92)
                cikti.ekle(34)
            değilse eğer b == 92 ise
                cikti.ekle(92)
                cikti.ekle(92)
            değilse
                cikti.ekle(b)
            i += 1
        değilse eğer b < 32 ise
            eğer b == 8 ise
                cikti.ekle(92)
                cikti.ekle(98)
            değilse eğer b == 12 ise
                cikti.ekle(92)
                cikti.ekle(102)
            değilse eğer b == 10 ise
                cikti.ekle(92)
                cikti.ekle(110)
            değilse eğer b == 13 ise
                cikti.ekle(92)
                cikti.ekle(114)
            değilse eğer b == 9 ise
                cikti.ekle(92)
                cikti.ekle(116)
            değilse
                _u4_ekle(cikti, b)
            i += 1
        değilse eğer b == 127 ise
            eğer ascii_zorunlu ise
                _u4_ekle(cikti, 127)
            değilse
                cikti.ekle(127)
            i += 1
        değilse
            # UTF-8 çok baytlı karakter (>= 128)
            eğer değil ascii_zorunlu ise
                cikti.ekle(b)
                i += 1
            değilse
                değişken cp = 0
                eğer bit_ve(b, 224) == 192 ve i + 1 < n ise
                    cp = bit_veya(sola_kaydır(bit_ve(b, 31), 6), bit_ve(bs[i + 1], 63))
                    i += 2
                değilse eğer bit_ve(b, 240) == 224 ve i + 2 < n ise
                    cp = bit_veya(bit_veya(sola_kaydır(bit_ve(b, 15), 12), sola_kaydır(bit_ve(bs[i + 1], 63), 6)), bit_ve(bs[i + 2], 63))
                    i += 3
                değilse eğer bit_ve(b, 248) == 240 ve i + 3 < n ise
                    cp = bit_veya(bit_veya(sola_kaydır(bit_ve(b, 7), 18), sola_kaydır(bit_ve(bs[i + 1], 63), 12)), bit_veya(sola_kaydır(bit_ve(bs[i + 2], 63), 6), bit_ve(bs[i + 3], 63)))
                    i += 4
                değilse
                    cp = b
                    i += 1
                eğer cp <= 65535 ise
                    _u4_ekle(cikti, cp)
                değilse
                    değişken u = cp - 65536
                    değişken yuksek = 55296 + sağa_kaydır(u, 10)
                    değişken dusuk = 56320 + bit_ve(u, 1023)
                    _u4_ekle(cikti, yuksek)
                    _u4_ekle(cikti, dusuk)
    cikti.ekle(34)

işlev _sayi_metni(d)
    eğer d.sayı_metin != "" ise
        döndür d.sayı_metin
    eğer d.tam_mı ise
        döndür metin(d.tam_değer)
    değişken s = metin(d.sayı_değer)
    değişken bs = baytlar(s)
    değişken son = bs[uzunluk(bs) - 1]
    eğer son < 48 veya son > 57 ise
        hata_fırlat("JSON'a yazılamayan sayı: " + s)
    döndür s

işlev _dugum_yaz_ic(d, cikti, ascii_zorunlu, girinti, seviye, oge_bayt, deger_bayt)
    eğer d == boş veya d.tür_adı == "boş" ise
        cikti.ekle(110)
        cikti.ekle(117)
        cikti.ekle(108)
        cikti.ekle(108)
        döndür
    eğer d.tür_adı == "mantık" ise
        eğer d.mantık_değer ise
            cikti.ekle(116)
            cikti.ekle(114)
            cikti.ekle(117)
            cikti.ekle(101)
        değilse
            cikti.ekle(102)
            cikti.ekle(97)
            cikti.ekle(108)
            cikti.ekle(115)
            cikti.ekle(101)
        döndür
    eğer d.tür_adı == "sayı" ise
        _baytlari_ekle(cikti, baytlar(_sayi_metni(d)))
        döndür
    eğer d.tür_adı == "metin" ise
        _metin_yaz_bayt(d.metin_değer, cikti, ascii_zorunlu)
        döndür
    eğer d.tür_adı == "dizi" ise
        değişken n = uzunluk(d.dizi)
        eğer n == 0 ise
            cikti.ekle(91)
            cikti.ekle(93)
            döndür
        cikti.ekle(91)
        değişken alt_seviye = seviye + 1
        değişken i = 0
        eğer girinti >= 0 ise
            cikti.ekle(10)
            iken i < n
                eğer i > 0 ise
                    _baytlari_ekle(cikti, oge_bayt)
                    cikti.ekle(10)
                _bosluk_ekle(cikti, girinti * alt_seviye)
                _dugum_yaz_ic(d.dizi[i], cikti, ascii_zorunlu, girinti, alt_seviye, oge_bayt, deger_bayt)
                i += 1
            cikti.ekle(10)
            _bosluk_ekle(cikti, girinti * seviye)
        değilse
            iken i < n
                eğer i > 0 ise
                    _baytlari_ekle(cikti, oge_bayt)
                _dugum_yaz_ic(d.dizi[i], cikti, ascii_zorunlu, girinti, alt_seviye, oge_bayt, deger_bayt)
                i += 1
        cikti.ekle(93)
        döndür
    eğer d.tür_adı == "nesne" ise
        değişken n = uzunluk(d.anahtarlar)
        eğer n == 0 ise
            cikti.ekle(123)
            cikti.ekle(125)
            döndür
        cikti.ekle(123)
        değişken alt_seviye = seviye + 1
        değişken i = 0
        eğer girinti >= 0 ise
            cikti.ekle(10)
            iken i < n
                eğer i > 0 ise
                    _baytlari_ekle(cikti, oge_bayt)
                    cikti.ekle(10)
                _bosluk_ekle(cikti, girinti * alt_seviye)
                _metin_yaz_bayt(d.anahtarlar[i], cikti, ascii_zorunlu)
                _baytlari_ekle(cikti, deger_bayt)
                _dugum_yaz_ic(d.değerler[i], cikti, ascii_zorunlu, girinti, alt_seviye, oge_bayt, deger_bayt)
                i += 1
            cikti.ekle(10)
            _bosluk_ekle(cikti, girinti * seviye)
        değilse
            iken i < n
                eğer i > 0 ise
                    _baytlari_ekle(cikti, oge_bayt)
                _metin_yaz_bayt(d.anahtarlar[i], cikti, ascii_zorunlu)
                _baytlari_ekle(cikti, deger_bayt)
                _dugum_yaz_ic(d.değerler[i], cikti, ascii_zorunlu, girinti, alt_seviye, oge_bayt, deger_bayt)
                i += 1
        cikti.ekle(125)
        döndür
    hata_fırlat("Bilinmeyen JsonDüğüm türü: " + d.tür_adı)

işlev json_yaz(düğüm, ascii_zorunlu = doğru, girinti = -1, öğe_ayracı = "", değer_ayracı = "")
    değişken g_oge = öğe_ayracı
    değişken g_deger = değer_ayracı
    eğer g_oge == "" ise
        g_oge = girinti >= 0 ise "," yoksa ", "
    eğer g_deger == "" ise
        g_deger = ": "
    değişken cikti = []
    _dugum_yaz_ic(düğüm, cikti, ascii_zorunlu, girinti, 0, baytlar(g_oge), baytlar(g_deger))
    döndür bayttan_metin(cikti)
örnekler:
    json_yaz(json_ayrıştır("{{\"b\":2,\"a\":1}}"), doğru, -1, ",", ":") == "{{\"b\":2,\"a\":1}}"
    json_yaz(düğüm_metin("İstanbul")) == "\"\\u0130stanbul\""
    json_yaz(düğüm_metin("İstanbul"), yanlış) == "\"İstanbul\""
