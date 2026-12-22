# ifade_cozucu — Matematiksel ifade ayrıştırıcı, RPN derleyici ve değişkenli hesaplayıcı

_PI = 3.141592653589793
_E = 2.718281828459045
_RAKAMLAR = "0123456789"
_HARFLER = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ_çğıöşüÇĞİÖŞÜ"

işlev _rakam_mi(ch)
    döndür içerir_mi(_RAKAMLAR, ch)

işlev _harf_mi(ch)
    döndür içerir_mi(_HARFLER, ch)

işlev _tam_us_al(taban, us_tam)
    değişken e = us_tam
    değişken negatif = yanlış
    eğer e < 0 ise
        negatif = doğru
        e = -e
    değişken sonuc = 1.0
    değişken baz = taban + 0.0
    iken e > 0
        eğer e % 2 == 1 ise
            sonuc = sonuc * baz
        baz = baz * baz
        e = e // 2
    eğer negatif ise
        eğer sonuc == 0.0 ise
            hata_fırlat("Sıfırın negatif kuvveti tanımsızdır.")
        döndür 1.0 / sonuc
    döndür sonuc

işlev _us_al(taban, us)
    eğer tam_mı(us) ise
        döndür _tam_us_al(taban, taban_tam(us))
    eğer taban < 0.0 ise
        hata_fırlat("Negatif sayının kesirli kuvveti hesaplanamaz.")
    eğer mutlak(us - 0.5) <= 0.000000000001 ise
        döndür karekök(taban)
    hata_fırlat("Kesirli kuvvet olarak yalnızca 0.5 (karekök) veya tam üs desteklenir.")

işlev taban_tam(x)
    döndür taban(x)

kalıp _Belirteç:
    tür = ""
    metin = ""
    sayı = 0.0
    konum = 0

    işlev kur(tür = "", metin = "", sayı = 0.0, konum = 0)
        bu.tür = tür
        bu.metin = metin
        bu.sayı = sayı + 0.0
        bu.konum = konum

kalıp _Komut:
    tür = ""
    ad = ""
    değer = 0.0
    arg_sayısı = 0

    işlev kur(tür = "", ad = "", değer = 0.0, arg_sayısı = 0)
        bu.tür = tür
        bu.ad = ad
        bu.değer = değer + 0.0
        bu.arg_sayısı = arg_sayısı

işlev _belirtecle(kaynak)
    değişken belirtecler = []
    değişken n = uzunluk(kaynak)
    değişken i = 0
    iken i < n
        değişken ch = kaynak[i]
        eğer ch == " " veya ch == "\t" veya ch == "\n" veya ch == "\r" ise
            i += 1
            devam
        eğer _rakam_mi(ch) veya (ch == "." ve i + 1 < n ve _rakam_mi(kaynak[i + 1])) ise
            değişken bas = i
            değişken nokta_say = 0
            iken i < n ve (_rakam_mi(kaynak[i]) veya kaynak[i] == ".")
                eğer kaynak[i] == "." ise
                    nokta_say += 1
                    eğer nokta_say > 1 ise
                        hata_fırlat("Geçersiz sayı biçimi (konum " + metin(i) + ").")
                i += 1
            değişken parca = kaynak[bas:i]
            belirtecler.ekle(_Belirteç("SAYI", parca, sayı(parca) + 0.0, bas))
            devam
        eğer _harf_mi(ch) ise
            değişken bas = i
            iken i < n ve (_harf_mi(kaynak[i]) veya _rakam_mi(kaynak[i]))
                i += 1
            belirtecler.ekle(_Belirteç("AD", kaynak[bas:i], 0.0, bas))
            devam
        eğer ch == "/" ve i + 1 < n ve kaynak[i + 1] == "/" ise
            belirtecler.ekle(_Belirteç("OP", "//", 0.0, i))
            i += 2
            devam
        eğer ch == "*" ve i + 1 < n ve kaynak[i + 1] == "*" ise
            belirtecler.ekle(_Belirteç("OP", "^", 0.0, i))
            i += 2
            devam
        eğer ch == "+" veya ch == "-" veya ch == "*" veya ch == "/" veya ch == "%" veya ch == "^" ise
            belirtecler.ekle(_Belirteç("OP", ch, 0.0, i))
            i += 1
            devam
        eğer ch == "(" ise
            belirtecler.ekle(_Belirteç("AC", "(", 0.0, i))
            i += 1
            devam
        eğer ch == ")" ise
            belirtecler.ekle(_Belirteç("KAPA", ")", 0.0, i))
            i += 1
            devam
        eğer ch == "," ise
            belirtecler.ekle(_Belirteç("VIRGUL", ",", 0.0, i))
            i += 1
            devam
        hata_fırlat("Beklenmeyen karakter '" + ch + "' (konum " + metin(i) + ").")
    belirtecler.ekle(_Belirteç("SON", "", 0.0, n))
    döndür belirtecler

kalıp _Derleyici:
    belirtecler = []
    imleç = 0
    komutlar = []
    adlar = []
    ad_kume = {}

    işlev kur(belirtecler)
        bu.belirtecler = belirtecler
        bu.imleç = 0
        bu.komutlar = []
        bu.adlar = []
        bu.ad_kume = {}

    işlev _bak()
        döndür bu.belirtecler[bu.imleç]

    işlev _ilerle()
        değişken b = bu.belirtecler[bu.imleç]
        bu.imleç += 1
        döndür b

    işlev _degisken_kaydet(ad)
        eğer ad != "pi" ve ad != "e" ve değil (ad içinde bu.ad_kume) ise
            bu.ad_kume[ad] = doğru
            bu.adlar.ekle(ad)

    işlev _ifade()
        bu._terim()
        iken bu._bak().tür == "OP" ve (bu._bak().metin == "+" veya bu._bak().metin == "-")
            değişken op = bu._ilerle().metin
            bu._terim()
            bu.komutlar.ekle(_Komut("OP", op, 0.0, 2))

    işlev _terim()
        bu._tekli()
        iken bu._bak().tür == "OP" ve (bu._bak().metin == "*" veya bu._bak().metin == "/" veya bu._bak().metin == "//" veya bu._bak().metin == "%")
            değişken op = bu._ilerle().metin
            bu._tekli()
            bu.komutlar.ekle(_Komut("OP", op, 0.0, 2))

    işlev _tekli()
        eğer bu._bak().tür == "OP" ve bu._bak().metin == "+" ise
            bu._ilerle()
            bu._tekli()
            döndür
        eğer bu._bak().tür == "OP" ve bu._bak().metin == "-" ise
            bu._ilerle()
            bu._tekli()
            bu.komutlar.ekle(_Komut("TEKLI_EKSI", "-", 0.0, 1))
            döndür
        bu._kuvvet()

    işlev _kuvvet()
        bu._birincil()
        eğer bu._bak().tür == "OP" ve bu._bak().metin == "^" ise
            bu._ilerle()
            bu._tekli()
            bu.komutlar.ekle(_Komut("OP", "^", 0.0, 2))

    işlev _birincil()
        değişken b = bu._bak()
        eğer b.tür == "SAYI" ise
            bu._ilerle()
            bu.komutlar.ekle(_Komut("SAYI", "", b.sayı, 0))
            döndür
        eğer b.tür == "AD" ise
            bu._ilerle()
            eğer bu._bak().tür == "AC" ise
                bu._ilerle()
                değişken arg_say = 0
                eğer bu._bak().tür != "KAPA" ise
                    bu._ifade()
                    arg_say = 1
                    iken bu._bak().tür == "VIRGUL"
                        bu._ilerle()
                        bu._ifade()
                        arg_say += 1
                eğer bu._bak().tür != "KAPA" ise
                    hata_fırlat("'" + b.metin + "' çağrısında kapanmamış parantez.")
                bu._ilerle()
                bu.komutlar.ekle(_Komut("ISLEV", b.metin, 0.0, arg_say))
                döndür
            bu._degisken_kaydet(b.metin)
            bu.komutlar.ekle(_Komut("DEG", b.metin, 0.0, 0))
            döndür
        eğer b.tür == "AC" ise
            bu._ilerle()
            bu._ifade()
            eğer bu._bak().tür != "KAPA" ise
                hata_fırlat("Kapanmamış parantez (konum " + metin(b.konum) + ").")
            bu._ilerle()
            döndür
        hata_fırlat("Beklenmeyen belirteç '" + b.metin + "' (konum " + metin(b.konum) + ").")

    işlev çöz()
        eğer bu._bak().tür == "SON" ise
            hata_fırlat("Boş ifade hesaplanamaz.")
        bu._ifade()
        eğer bu._bak().tür != "SON" ise
            hata_fırlat("İfade sonunda beklenmeyen belirteç '" + bu._bak().metin + "' (konum " + metin(bu._bak().konum) + ").")

işlev _islev_uygula(ad, arglar)
    değişken n = uzunluk(arglar)
    eğer ad == "mutlak" ise
        eğer n != 1 ise
            hata_fırlat("'mutlak' 1 argüman bekler.")
        döndür mutlak(arglar[0])
    eğer ad == "karekök" ise
        eğer n != 1 ise
            hata_fırlat("'karekök' 1 argüman bekler.")
        eğer arglar[0] < 0.0 ise
            hata_fırlat("Negatif sayının karekökü alınamaz.")
        döndür karekök(arglar[0]) + 0.0
    eğer ad == "taban" ise
        eğer n != 1 ise
            hata_fırlat("'taban' 1 argüman bekler.")
        döndür taban(arglar[0]) + 0.0
    eğer ad == "tavan" ise
        eğer n != 1 ise
            hata_fırlat("'tavan' 1 argüman bekler.")
        döndür tavan(arglar[0]) + 0.0
    eğer ad == "yuvarla" ise
        eğer n != 1 ise
            hata_fırlat("'yuvarla' 1 argüman bekler.")
        döndür yuvarla(arglar[0], 0) + 0.0
    eğer ad == "sinüs" ise
        eğer n != 1 ise
            hata_fırlat("'sinüs' 1 argüman bekler.")
        döndür sinüs(arglar[0]) + 0.0
    eğer ad == "kosinüs" ise
        eğer n != 1 ise
            hata_fırlat("'kosinüs' 1 argüman bekler.")
        döndür kosinüs(arglar[0]) + 0.0
    eğer ad == "tanjant" ise
        eğer n != 1 ise
            hata_fırlat("'tanjant' 1 argüman bekler.")
        döndür tanjant(arglar[0]) + 0.0
    eğer ad == "işaret" ise
        eğer n != 1 ise
            hata_fırlat("'işaret' 1 argüman bekler.")
        eğer arglar[0] > 0.0 ise
            döndür 1.0
        eğer arglar[0] < 0.0 ise
            döndür -1.0
        döndür 0.0
    eğer ad == "en_küçük" ise
        eğer n != 2 ise
            hata_fırlat("'en_küçük' 2 argüman bekler.")
        döndür arglar[0] < arglar[1] ise arglar[0] yoksa arglar[1]
    eğer ad == "en_büyük" ise
        eğer n != 2 ise
            hata_fırlat("'en_büyük' 2 argüman bekler.")
        döndür arglar[0] > arglar[1] ise arglar[0] yoksa arglar[1]
    eğer ad == "kuvvet" ise
        eğer n != 2 ise
            hata_fırlat("'kuvvet' 2 argüman bekler.")
        döndür _us_al(arglar[0], arglar[1])
    eğer ad == "sınırla" ise
        eğer n != 3 ise
            hata_fırlat("'sınırla' 3 argüman bekler: (değer, alt, üst).")
        değişken x = arglar[0]
        eğer x < arglar[1] ise
            döndür arglar[1]
        eğer x > arglar[2] ise
            döndür arglar[2]
        döndür x
    hata_fırlat("Bilinmeyen matematik işlevi: '" + ad + "'")

kalıp İfade:
    kaynak = ""
    komutlar = []
    adlar = []

    işlev kur(kaynak, komutlar, adlar)
        bu.kaynak = kaynak
        bu.komutlar = komutlar
        bu.adlar = adlar

    işlev değişkenler()
        döndür kopya(bu.adlar)

    işlev hesapla(bağlam = {})
        değişken yigin = []
        her k içinde bu.komutlar
            eğer k.tür == "SAYI" ise
                yigin.ekle(k.değer)
            yoksa eğer k.tür == "DEG" ise
                eğer k.ad == "pi" ise
                    yigin.ekle(_PI)
                yoksa eğer k.ad == "e" ise
                    yigin.ekle(_E)
                yoksa eğer k.ad içinde bağlam ise
                    yigin.ekle(bağlam[k.ad] + 0.0)
                değilse
                    hata_fırlat("Tanımsız değişken: '" + k.ad + "'")
            yoksa eğer k.tür == "TEKLI_EKSI" ise
                değişken a = yigin.çıkar()
                yigin.ekle(-a)
            yoksa eğer k.tür == "OP" ise
                değişken b = yigin.çıkar()
                değişken a = yigin.çıkar()
                eğer k.ad == "+" ise
                    yigin.ekle(a + b)
                yoksa eğer k.ad == "-" ise
                    yigin.ekle(a - b)
                yoksa eğer k.ad == "*" ise
                    yigin.ekle(a * b)
                yoksa eğer k.ad == "/" ise
                    eğer b == 0.0 ise
                        hata_fırlat("Sıfıra bölme hatası.")
                    yigin.ekle(a / b)
                yoksa eğer k.ad == "//" ise
                    eğer b == 0.0 ise
                        hata_fırlat("Sıfıra bölme hatası.")
                    yigin.ekle(taban(a / b) + 0.0)
                yoksa eğer k.ad == "%" ise
                    eğer b == 0.0 ise
                        hata_fırlat("Sıfıra mod alma hatası.")
                    yigin.ekle(a - taban(a / b) * b)
                yoksa eğer k.ad == "^" ise
                    yigin.ekle(_us_al(a, b))
            yoksa eğer k.tür == "ISLEV" ise
                değişken ters_arg = []
                değişken say = 0
                iken say < k.arg_sayısı
                    ters_arg.ekle(yigin.çıkar())
                    say += 1
                değişken arglar = []
                değişken j = uzunluk(ters_arg) - 1
                iken j >= 0
                    arglar.ekle(ters_arg[j])
                    j -= 1
                yigin.ekle(_islev_uygula(k.ad, arglar))
        döndür yigin[0]

işlev derle(metin_ifade)
    değişken belirtecler = _belirtecle(metin_ifade)
    değişken d = _Derleyici(belirtecler)
    d.çöz()
    döndür İfade(metin_ifade, d.komutlar, d.adlar)

işlev hesapla(metin_ifade, bağlam = {})
    döndür derle(metin_ifade).hesapla(bağlam)
örnekler:
    hesapla("2 + 3 * 4") == 14.0
    hesapla("(2 + 3) * 4") == 20.0
    hesapla("2 ^ 3 ^ 2") == 512.0
    hesapla("-2 ^ 2") == -4.0

işlev değişkenleri_bul(metin_ifade)
    döndür derle(metin_ifade).değişkenler()
örnekler:
    değişkenleri_bul("a * x ^ 2 + b * x + pi") == ["a", "x", "b"]

işlev geçerli_mi(metin_ifade)
    dene:
        derle(metin_ifade)
        döndür doğru
    yakala hata:
        döndür yanlış
örnekler:
    geçerli_mi("sınırla(x * 2, 0, 100)") == doğru
    geçerli_mi("2 + * 3") == yanlış
    geçerli_mi("(1 + 2") == yanlış
