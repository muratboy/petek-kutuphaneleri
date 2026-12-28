# sifreleme — CRC32, FNV-1a, DJB2, SHA-256 özetleri, Base64/Base64url/Hex/URL kodlama ve Türkçe eğitim şifreleri

_HEX_KUCUK = "0123456789abcdef"
_HEX_BUYUK = "0123456789ABCDEF"
_B64_BAYT = [
    65, 66, 67, 68, 69, 70, 71, 72, 73, 74, 75, 76, 77, 78, 79, 80,
    81, 82, 83, 84, 85, 86, 87, 88, 89, 90, 97, 98, 99, 100, 101, 102,
    103, 104, 105, 106, 107, 108, 109, 110, 111, 112, 113, 114, 115, 116, 117, 118,
    119, 120, 121, 122, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 43, 47
]
_B64URL_BAYT = [
    65, 66, 67, 68, 69, 70, 71, 72, 73, 74, 75, 76, 77, 78, 79, 80,
    81, 82, 83, 84, 85, 86, 87, 88, 89, 90, 97, 98, 99, 100, 101, 102,
    103, 104, 105, 106, 107, 108, 109, 110, 111, 112, 113, 114, 115, 116, 117, 118,
    119, 120, 121, 122, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 45, 95
]
_B64_TERS = [
    -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
    -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
    -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 62, -1, -1, -1, 63,
    52, 53, 54, 55, 56, 57, 58, 59, 60, 61, -1, -1, -1, -1, -1, -1,
    -1,  0,  1,  2,  3,  4,  5,  6,  7,  8,  9, 10, 11, 12, 13, 14,
    15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, -1, -1, -1, -1, -1,
    -1, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40,
    41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, -1, -1, -1, -1, -1
]
_B64URL_TERS = [
    -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
    -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1,
    -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, 62, -1, -1,
    52, 53, 54, 55, 56, 57, 58, 59, 60, 61, -1, -1, -1, -1, -1, -1,
    -1,  0,  1,  2,  3,  4,  5,  6,  7,  8,  9, 10, 11, 12, 13, 14,
    15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, -1, -1, -1, -1, 63,
    -1, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40,
    41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, -1, -1, -1, -1, -1
]
_SHA256_K = [
    1116352408, 1899447441, 3049323471, 3921009573,  961987163, 1508970993, 2453635748, 2870763221,
    3624381080,  310598401,  607225278, 1426881987, 1925078388, 2162078206, 2614888103, 3248222580,
    3835390401, 4022224774,  264347078,  604807628,  770255983, 1249150122, 1555081692, 1996064986,
    2554220882, 2821834349, 2952996808, 3210313671, 3336571891, 3584528711,  113926993,  338241895,
     666307205,  773529912, 1294757372, 1396182291, 1695183700, 1986661051, 2177026350, 2456956037,
    2730485921, 2820302411, 3259730800, 3345764771, 3516065817, 3600352804, 4094571909,  275423344,
     430227734,  506948616,  659060556,  883997877,  958139571, 1322822218, 1537002063, 1747873779,
    1955562222, 2024104815, 2227730452, 2361852424, 2428436474, 2756734187, 3204031479, 3329325298
]
_MASK32 = 4294967295
_URL_SERBEST = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_.~"
_TR_KUCUK = "abcçdefgğhıijklmnoöprsştuüvyz"
_TR_BUYUK = "ABCÇDEFGĞHIİJKLMNOÖPRSŞTUÜVYZ"
_ASCII_YAZILABILIR = " !\"#$%&'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[\\]^_`abcdefghijklmnopqrstuvwxyz{{|}}~"
_MOD32 = 4294967296

# Ogg CRC32 (RFC 3533) tablosu: polinom 0x04C11DB7, yansımasız (MSB-önde), başlangıç 0, son XOR 0
_OGG_CRC32_TABLO = [
    0, 79764919, 159529838, 222504665, 319059676, 398814059, 445009330, 507990021,
    638119352, 583659535, 797628118, 726387553, 890018660, 835552979, 1015980042, 944750013,
    1276238704, 1221641927, 1167319070, 1095957929, 1595256236, 1540665371, 1452775106, 1381403509,
    1780037320, 1859660671, 1671105958, 1733955601, 2031960084, 2111593891, 1889500026, 1952343757,
    2552477408, 2632100695, 2443283854, 2506133561, 2334638140, 2414271883, 2191915858, 2254759653,
    3190512472, 3135915759, 3081330742, 3009969537, 2905550212, 2850959411, 2762807018, 2691435357,
    3560074640, 3505614887, 3719321342, 3648080713, 3342211916, 3287746299, 3467911202, 3396681109,
    4063920168, 4143685023, 4223187782, 4286162673, 3779000052, 3858754371, 3904687514, 3967668269,
    881225847, 809987520, 1023691545, 969234094, 662832811, 591600412, 771767749, 717299826,
    311336399, 374308984, 453813921, 533576470, 25881363, 88864420, 134795389, 214552010,
    2023205639, 2086057648, 1897238633, 1976864222, 1804852699, 1867694188, 1645340341, 1724971778,
    1587496639, 1516133128, 1461550545, 1406951526, 1302016099, 1230646740, 1142491917, 1087903418,
    2896545431, 2825181984, 2770861561, 2716262478, 3215044683, 3143675388, 3055782693, 3001194130,
    2326604591, 2389456536, 2200899649, 2280525302, 2578013683, 2640855108, 2418763421, 2498394922,
    3769900519, 3832873040, 3912640137, 3992402750, 4088425275, 4151408268, 4197601365, 4277358050,
    3334271071, 3263032808, 3476998961, 3422541446, 3585640067, 3514407732, 3694837229, 3640369242,
    1762451694, 1842216281, 1619975040, 1682949687, 2047383090, 2127137669, 1938468188, 2001449195,
    1325665622, 1271206113, 1183200824, 1111960463, 1543535498, 1489069629, 1434599652, 1363369299,
    622672798, 568075817, 748617968, 677256519, 907627842, 853037301, 1067152940, 995781531,
    51762726, 131386257, 177728840, 240578815, 269590778, 349224269, 429104020, 491947555,
    4046411278, 4126034873, 4172115296, 4234965207, 3794477266, 3874110821, 3953728444, 4016571915,
    3609705398, 3555108353, 3735388376, 3664026991, 3290680682, 3236090077, 3449943556, 3378572211,
    3174993278, 3120533705, 3032266256, 2961025959, 2923101090, 2868635157, 2813903052, 2742672763,
    2604032198, 2683796849, 2461293480, 2524268063, 2284983834, 2364738477, 2175806836, 2238787779,
    1569362073, 1498123566, 1409854455, 1355396672, 1317987909, 1246755826, 1192025387, 1137557660,
    2072149281, 2135122070, 1912620623, 1992383480, 1753615357, 1816598090, 1627664531, 1707420964,
    295390185, 358241886, 404320391, 483945776, 43990325, 106832002, 186451547, 266083308,
    932423249, 861060070, 1041341759, 986742920, 613929101, 542559546, 756411363, 701822548,
    3316196985, 3244833742, 3425377559, 3370778784, 3601682597, 3530312978, 3744426955, 3689838204,
    3819031489, 3881883254, 3928223919, 4007849240, 4037393693, 4100235434, 4180117107, 4259748804,
    2310601993, 2373574846, 2151335527, 2231098320, 2596047829, 2659030626, 2470359227, 2550115596,
    2947551409, 2876312838, 2788305887, 2733848168, 3165939309, 3094707162, 3040238851, 2985771188
]

# 4-bit (0..15) x (0..15) XOR tablosu (_xor32)
_XOR4 = [
    0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15,
    1, 0, 3, 2, 5, 4, 7, 6, 9, 8, 11, 10, 13, 12, 15, 14,
    2, 3, 0, 1, 6, 7, 4, 5, 10, 11, 8, 9, 14, 15, 12, 13,
    3, 2, 1, 0, 7, 6, 5, 4, 11, 10, 9, 8, 15, 14, 13, 12,
    4, 5, 6, 7, 0, 1, 2, 3, 12, 13, 14, 15, 8, 9, 10, 11,
    5, 4, 7, 6, 1, 0, 3, 2, 13, 12, 15, 14, 9, 8, 11, 10,
    6, 7, 4, 5, 2, 3, 0, 1, 14, 15, 12, 13, 10, 11, 8, 9,
    7, 6, 5, 4, 3, 2, 1, 0, 15, 14, 13, 12, 11, 10, 9, 8,
    8, 9, 10, 11, 12, 13, 14, 15, 0, 1, 2, 3, 4, 5, 6, 7,
    9, 8, 11, 10, 13, 12, 15, 14, 1, 0, 3, 2, 5, 4, 7, 6,
    10, 11, 8, 9, 14, 15, 12, 13, 2, 3, 0, 1, 6, 7, 4, 5,
    11, 10, 9, 8, 15, 14, 13, 12, 3, 2, 1, 0, 7, 6, 5, 4,
    12, 13, 14, 15, 8, 9, 10, 11, 4, 5, 6, 7, 0, 1, 2, 3,
    13, 12, 15, 14, 9, 8, 11, 10, 5, 4, 7, 6, 1, 0, 3, 2,
    14, 15, 12, 13, 10, 11, 8, 9, 6, 7, 4, 5, 2, 3, 0, 1,
    15, 14, 13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1, 0
]

işlev _xor32(a, b)
    değişken sonuc = 0
    değişken carpan = 1
    değişken x = a
    değişken y = b
    iken x > 0 veya y > 0
        değişken nx = x % 16
        değişken ny = y % 16
        sonuc += _XOR4[nx * 16 + ny] * carpan
        x = x // 16
        y = y // 16
        carpan *= 16
    döndür sonuc

işlev _hex8(deger)
    değişken v = deger % _MOD32
    değişken parcalar = []
    değişken i = 0
    iken i < 8
        parcalar.ekle(_HEX_KUCUK[v % 16])
        v = v // 16
        i += 1
    değişken ters_p = []
    değişken j = 7
    iken j >= 0
        ters_p.ekle(parcalar[j])
        j -= 1
    döndür birleştir(ters_p, "")

işlev _hex_degeri(ch)
    değişken i = 0
    iken i < 16
        eğer _HEX_KUCUK[i] == ch veya _HEX_BUYUK[i] == ch ise
            döndür i
        i += 1
    döndür -1

işlev _tr_harf_indeks(alfabe, ch)
    değişken i = 0
    değişken n = uzunluk(alfabe)
    iken i < n
        eğer alfabe[i] == ch ise
            döndür i
        i += 1
    döndür -1

işlev _baytlardan_metin(bayt_listesi)
    döndür bayttan_metin(bayt_listesi)

# --- Bütünlük Özetleri ---

işlev _crc32_tablo_kur()
    değişken tablo = []
    değişken n = 0
    iken n < 256
        değişken c = n
        değişken k = 0
        iken k < 8
            eğer bit_ve(c, 1) == 1 ise
                c = bit_özel_veya(sağa_kaydır(c, 1), 3988292384)
            değilse
                c = sağa_kaydır(c, 1)
            k += 1
        tablo.ekle(c)
        n += 1
    döndür tablo

sabit _CRC32_TABLO = _crc32_tablo_kur()

işlev crc32_bayt_sayı(bayt_listesi)
    değişken crc = 4294967295
    değişken i = 0
    değişken n = uzunluk(bayt_listesi)
    iken i < n
        değişken b = bayt_listesi[i]
        eğer b < 0 veya b > 255 ise
            hata_fırlat("Bayt değeri 0 ile 255 arasında olmalı.")
        crc = bit_özel_veya(sağa_kaydır(crc, 8), _CRC32_TABLO[bit_ve(bit_özel_veya(crc, b), 255)])
        i += 1
    döndür bit_ve(bit_özel_veya(crc, 4294967295), _MASK32)

işlev crc32_bayt(bayt_listesi)
    döndür _hex8(crc32_bayt_sayı(bayt_listesi))

işlev crc32_sayı(veri)
    döndür crc32_bayt_sayı(baytlar(veri))
örnekler:
    crc32_sayı("") == 0
    crc32_sayı("123456789") == 3421780262

işlev crc32(veri)
    döndür _hex8(crc32_sayı(veri))
örnekler:
    crc32("") == "00000000"
    crc32("123456789") == "cbf43926"

işlev crc32_ogg_sayı(bayt_listesi)
    değişken crc = 0
    değişken i = 0
    değişken n = uzunluk(bayt_listesi)
    iken i < n
        değişken b = bayt_listesi[i]
        eğer b < 0 veya b > 255 ise
            hata_fırlat("Bayt değeri 0 ile 255 arasında olmalı.")
        değişken idx = bit_ve(bit_özel_veya(sağa_kaydır(crc, 24), b), 255)
        crc = bit_ve(bit_özel_veya(sola_kaydır(crc, 8), _OGG_CRC32_TABLO[idx]), _MASK32)
        i += 1
    döndür crc
örnekler:
    crc32_ogg_sayı([]) == 0
    crc32_ogg_sayı(baytlar("123456789")) == 2309065087

işlev crc32_ogg(bayt_listesi)
    döndür _hex8(crc32_ogg_sayı(bayt_listesi))
örnekler:
    crc32_ogg([]) == "00000000"
    crc32_ogg(baytlar("123456789")) == "89a1897f"

işlev fnv1a_sayı(veri)
    değişken h = 2166136261
    her b içinde baytlar(veri)
        h = _xor32(h, b)
        h = (h * 16777619) % _MOD32
    döndür h
örnekler:
    fnv1a_sayı("") == 2166136261

işlev fnv1a(veri)
    döndür _hex8(fnv1a_sayı(veri))
örnekler:
    fnv1a("") == "811c9dc5"
    fnv1a("foobar") == "bf9cf968"

işlev djb2(veri)
    değişken h = 5381
    her b içinde baytlar(veri)
        h = (h * 33 + b) % _MOD32
    döndür _hex8(h)
örnekler:
    djb2("") == "00001505"

işlev _sha256_blok(h, w)
    # Bir bloğu özete işler: h 8, w 64 sözcüktür; w'nin ilk 16'sı dolu gelir.
    # Çift sözcük x + (x'in alt 31 biti) * 2^32: döndürmeler tek kaydırma, maske en sonda.
    değişken j = 16
    iken j < 64
        değişken x = w[j - 15]
        değişken y = w[j - 2]
        değişken cx = bit_veya(x, sola_kaydır(bit_ve(x, 2147483647), 32))
        değişken cy = bit_veya(y, sola_kaydır(bit_ve(y, 2147483647), 32))
        değişken s0 = bit_özel_veya(bit_özel_veya(sağa_kaydır(cx, 7), sağa_kaydır(cx, 18)), sağa_kaydır(x, 3))
        değişken s1 = bit_özel_veya(bit_özel_veya(sağa_kaydır(cy, 17), sağa_kaydır(cy, 19)), sağa_kaydır(y, 10))
        w[j] = bit_ve(w[j - 16] + w[j - 7] + bit_ve(s0, _MASK32) + bit_ve(s1, _MASK32), _MASK32)
        j += 1

    değişken a = h[0]
    değişken b = h[1]
    değişken c = h[2]
    değişken d = h[3]
    değişken e = h[4]
    değişken f = h[5]
    değişken g = h[6]
    değişken k = h[7]
    değişken r = 0
    iken r < 64
        değişken ce = bit_veya(e, sola_kaydır(bit_ve(e, 2147483647), 32))
        değişken S1 = bit_ve(bit_özel_veya(bit_özel_veya(sağa_kaydır(ce, 6), sağa_kaydır(ce, 11)), sağa_kaydır(ce, 25)), _MASK32)
        değişken t1 = k + S1 + bit_özel_veya(g, bit_ve(e, bit_özel_veya(f, g))) + _SHA256_K[r] + w[r]
        değişken ca = bit_veya(a, sola_kaydır(bit_ve(a, 2147483647), 32))
        değişken S0 = bit_ve(bit_özel_veya(bit_özel_veya(sağa_kaydır(ca, 2), sağa_kaydır(ca, 13)), sağa_kaydır(ca, 22)), _MASK32)
        değişken t2 = S0 + bit_veya(bit_ve(a, b), bit_ve(c, bit_veya(a, b)))
        k = g
        g = f
        f = e
        e = bit_ve(d + t1, _MASK32)
        d = c
        c = b
        b = a
        a = bit_ve(t1 + t2, _MASK32)
        r += 1

    h[0] = bit_ve(h[0] + a, _MASK32)
    h[1] = bit_ve(h[1] + b, _MASK32)
    h[2] = bit_ve(h[2] + c, _MASK32)
    h[3] = bit_ve(h[3] + d, _MASK32)
    h[4] = bit_ve(h[4] + e, _MASK32)
    h[5] = bit_ve(h[5] + f, _MASK32)
    h[6] = bit_ve(h[6] + g, _MASK32)
    h[7] = bit_ve(h[7] + k, _MASK32)

işlev _sha256_yukle(w, l, konum)
    # l[konum .. konum + 63] baytlarını büyük uçlu 16 sözcük olarak w'ye koyar.
    değişken j = 0
    değişken p = konum
    iken j < 16
        değişken b0 = l[p]
        değişken b1 = l[p + 1]
        değişken b2 = l[p + 2]
        değişken b3 = l[p + 3]
        değişken hepsi = bit_veya(bit_veya(b0, b1), bit_veya(b2, b3))
        eğer hepsi < 0 veya hepsi > 255 ise
            hata_fırlat("Bayt değeri 0 ile 255 arasında olmalı.")
        w[j] = b0 * 16777216 + b1 * 65536 + b2 * 256 + b3
        j += 1
        p += 4

işlev sha256_bayt(bayt_listesi)
    değişken n = uzunluk(bayt_listesi)
    değişken h = [1779033703, 3144134277, 1013904242, 2773480762, 1359893119, 2600822924, 528734635, 1541459225]
    değişken w = [0 her _ için 1 .. 64 içinde]
    değişken konum = 0
    iken konum + 64 <= n
        _sha256_yukle(w, bayt_listesi, konum)
        _sha256_blok(h, w)
        konum += 64

    # Son baytlar + 128 + sıfırlar + 8 baytlık bit uzunluğu (bir ya da iki blok)
    değişken son = []
    iken konum < n
        son.ekle(bayt_listesi[konum])
        konum += 1
    son.ekle(128)
    iken uzunluk(son) % 64 != 56
        son.ekle(0)
    değişken kaydirma = 56
    iken kaydirma >= 0
        son.ekle(bit_ve(sağa_kaydır(n * 8, kaydirma), 255))
        kaydirma -= 8
    konum = 0
    iken konum < uzunluk(son)
        _sha256_yukle(w, son, konum)
        _sha256_blok(h, w)
        konum += 64

    değişken sonuc = ""
    her x içinde h
        sonuc = sonuc + _hex8(x)
    döndür sonuc

işlev sha256(veri)
    döndür sha256_bayt(baytlar(veri))
örnekler:
    sha256("") == "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855"
    sha256("abc") == "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"

# --- Base64 & Base64url (RFC 4648) ---

işlev _b64_kodla_ic(bayt_listesi, tablo, dolgulu)
    değişken n = uzunluk(bayt_listesi)
    eğer n == 0 ise
        döndür ""
    değişken cikti = []
    değişken tam_son = n - (n % 3)
    değişken i = 0
    iken i < tam_son
        değişken b0 = bayt_listesi[i]
        değişken b1 = bayt_listesi[i + 1]
        değişken b2 = bayt_listesi[i + 2]
        değişken birlesik = bit_veya(bit_veya(b0, b1), b2)
        eğer birlesik < 0 veya birlesik > 255 ise
            hata_fırlat("Bayt değeri 0 ile 255 arasında olmalı.")
        cikti.ekle(tablo[sağa_kaydır(b0, 2)])
        cikti.ekle(tablo[bit_veya(sola_kaydır(bit_ve(b0, 3), 4), sağa_kaydır(b1, 4))])
        cikti.ekle(tablo[bit_veya(sola_kaydır(bit_ve(b1, 15), 2), sağa_kaydır(b2, 6))])
        cikti.ekle(tablo[bit_ve(b2, 63)])
        i += 3
    değişken kalan = n - tam_son
    eğer kalan == 1 ise
        değişken b0 = bayt_listesi[tam_son]
        eğer b0 < 0 veya b0 > 255 ise
            hata_fırlat("Bayt değeri 0 ile 255 arasında olmalı.")
        cikti.ekle(tablo[sağa_kaydır(b0, 2)])
        cikti.ekle(tablo[sola_kaydır(bit_ve(b0, 3), 4)])
        eğer dolgulu ise
            cikti.ekle(61)
            cikti.ekle(61)
    değilse eğer kalan == 2 ise
        değişken b0 = bayt_listesi[tam_son]
        değişken b1 = bayt_listesi[tam_son + 1]
        eğer b0 < 0 veya b0 > 255 veya b1 < 0 veya b1 > 255 ise
            hata_fırlat("Bayt değeri 0 ile 255 arasında olmalı.")
        cikti.ekle(tablo[sağa_kaydır(b0, 2)])
        cikti.ekle(tablo[bit_veya(sola_kaydır(bit_ve(b0, 3), 4), sağa_kaydır(b1, 4))])
        cikti.ekle(tablo[sola_kaydır(bit_ve(b1, 15), 2)])
        eğer dolgulu ise
            cikti.ekle(61)
    döndür bayttan_metin(cikti)

işlev _b64_coz_ic(kod, ters_tablo, dolgusuz_izin)
    değişken ham = baytlar(kod)
    değişken temiz = []
    değişken hn = uzunluk(ham)
    değişken k = 0
    iken k < hn
        değişken c = ham[k]
        eğer c != 10 ve c != 13 ve c != 32 ve c != 9 ise
            temiz.ekle(c)
        k += 1
    değişken n = uzunluk(temiz)
    eğer n == 0 ise
        döndür []
    değişken mod4 = n % 4
    eğer mod4 != 0 ise
        eğer değil dolgusuz_izin veya mod4 == 1 ise
            hata_fırlat("Base64 uzunluğu 4'ün katı olmalı.")
        değişken eksik = 4 - mod4
        değişken e_i = 0
        iken e_i < eksik
            temiz.ekle(61)
            e_i += 1
        n = uzunluk(temiz)
    değişken sonuc = []
    değişken i = 0
    iken i < n
        değişken c0 = temiz[i]
        değişken c1 = temiz[i + 1]
        değişken c2 = temiz[i + 2]
        değişken c3 = temiz[i + 3]
        değişken v0 = (c0 >= 0 ve c0 < 128) ise ters_tablo[c0] yoksa -1
        değişken v1 = (c1 >= 0 ve c1 < 128) ise ters_tablo[c1] yoksa -1
        eğer v0 < 0 veya v1 < 0 ise
            hata_fırlat("Geçersiz Base64 karakteri.")
        değişken pad2 = c2 == 61
        değişken pad3 = c3 == 61
        eğer pad2 ve değil pad3 ise
            hata_fırlat("Geçersiz Base64 dolgu ('=') yerleşimi.")
        eğer (pad2 veya pad3) ve i + 4 != n ise
            hata_fırlat("Base64 dolgusu yalnız metnin sonunda olabilir.")
        değişken v2 = pad2 ise 0 yoksa ((c2 >= 0 ve c2 < 128) ise ters_tablo[c2] yoksa -1)
        değişken v3 = pad3 ise 0 yoksa ((c3 >= 0 ve c3 < 128) ise ters_tablo[c3] yoksa -1)
        eğer v2 < 0 veya v3 < 0 ise
            hata_fırlat("Geçersiz Base64 karakteri.")
        sonuc.ekle(bit_veya(sola_kaydır(v0, 2), sağa_kaydır(v1, 4)))
        eğer değil pad2 ise
            sonuc.ekle(bit_ve(bit_veya(sola_kaydır(v1, 4), sağa_kaydır(v2, 2)), 255))
        eğer değil pad3 ise
            sonuc.ekle(bit_ve(bit_veya(sola_kaydır(v2, 6), v3), 255))
        i += 4
    döndür sonuc

işlev base64_bayt_kodla(bayt_listesi)
    döndür _b64_kodla_ic(bayt_listesi, _B64_BAYT, doğru)

işlev base64_bayt_çöz(kod)
    döndür _b64_coz_ic(kod, _B64_TERS, yanlış)

işlev base64_kodla(metin_deger)
    döndür base64_bayt_kodla(baytlar(metin_deger))
örnekler:
    base64_kodla("") == ""
    base64_kodla("f") == "Zg=="
    base64_kodla("fo") == "Zm8="
    base64_kodla("foobar") == "Zm9vYmFy"

işlev base64_çöz(kod)
    döndür _baytlardan_metin(base64_bayt_çöz(kod))
örnekler:
    base64_çöz("Zm9vYmFy") == "foobar"

işlev base64url_bayt_kodla(bayt_listesi, dolgulu = yanlış)
    döndür _b64_kodla_ic(bayt_listesi, _B64URL_BAYT, dolgulu)

işlev base64url_bayt_çöz(kod)
    döndür _b64_coz_ic(kod, _B64URL_TERS, doğru)

işlev base64url_kodla(metin_deger, dolgulu = yanlış)
    döndür base64url_bayt_kodla(baytlar(metin_deger), dolgulu)
örnekler:
    base64url_kodla("") == ""
    base64url_kodla("f") == "Zg"
    base64url_kodla("f", doğru) == "Zg=="
    base64url_kodla("foobar") == "Zm9vYmFy"

işlev base64url_çöz(kod)
    döndür _baytlardan_metin(base64url_bayt_çöz(kod))
örnekler:
    base64url_çöz("Zm9vYmFy") == "foobar"
    base64url_çöz("Zg") == "f"

# --- Onaltılık (Hex) ---

işlev onaltılık_bayt_kodla(bayt_listesi)
    değişken parcalar = []
    her b içinde bayt_listesi
        eğer b < 0 veya b > 255 ise
            hata_fırlat("Bayt değeri 0 ile 255 arasında olmalı.")
        parcalar.ekle(_HEX_KUCUK[b // 16] + _HEX_KUCUK[b % 16])
    döndür birleştir(parcalar, "")

işlev onaltılık_bayt_çöz(hex_metin)
    değişken temiz = değiştir(kırp(hex_metin), " ", "")
    değişken n = uzunluk(temiz)
    eğer n % 2 != 0 ise
        hata_fırlat("Onaltılık metnin uzunluğu çift olmalı.")
    değişken sonuc = []
    değişken i = 0
    iken i < n
        değişken ust = _hex_degeri(temiz[i])
        değişken alt = _hex_degeri(temiz[i + 1])
        eğer ust < 0 veya alt < 0 ise
            hata_fırlat("Geçersiz onaltılık karakter.")
        sonuc.ekle(ust * 16 + alt)
        i += 2
    döndür sonuc

işlev onaltılık_kodla(metin_deger)
    döndür onaltılık_bayt_kodla(baytlar(metin_deger))
örnekler:
    onaltılık_kodla("ABC") == "414243"

işlev onaltılık_çöz(hex_metin)
    döndür _baytlardan_metin(onaltılık_bayt_çöz(hex_metin))
örnekler:
    onaltılık_çöz("414243") == "ABC"

# --- URL Yüzde-Kodlama (RFC 3986) ---

işlev url_kodla(metin_deger)
    değişken parcalar = []
    her b içinde baytlar(metin_deger)
        eğer b >= 32 ve b <= 126 ve içerir_mi(_URL_SERBEST, _ASCII_YAZILABILIR[b - 32]) ise
            parcalar.ekle(_ASCII_YAZILABILIR[b - 32])
        değilse
            parcalar.ekle("%" + _HEX_BUYUK[b // 16] + _HEX_BUYUK[b % 16])
    döndür birleştir(parcalar, "")
örnekler:
    url_kodla("petek 2026") == "petek%202026"

işlev url_çöz(kod)
    değişken bayt_dizisi = []
    değişken i = 0
    değişken n = uzunluk(kod)
    iken i < n
        eğer kod[i] == "%" ise
            eğer i + 2 >= n ise
                hata_fırlat("Eksik URL yüzde kodlaması.")
            değişken ust = _hex_degeri(kod[i + 1])
            değişken alt = _hex_degeri(kod[i + 2])
            eğer ust < 0 veya alt < 0 ise
                hata_fırlat("Geçersiz URL yüzde kodlaması.")
            bayt_dizisi.ekle(ust * 16 + alt)
            i += 3
        değilse
            her b içinde baytlar(kod[i])
                bayt_dizisi.ekle(b)
            i += 1
    döndür _baytlardan_metin(bayt_dizisi)
örnekler:
    url_çöz("petek%202026") == "petek 2026"

# --- Eğitim Şifreleri (Türkçe 29 harfli alfabe ve XOR) ---

işlev sezar_şifrele(metin_deger, kaydırma)
    değişken parcalar = []
    değişken m = 29
    değişken k = ((kaydırma % m) + m) % m
    her ch içinde metin_deger
        değişken ik = _tr_harf_indeks(_TR_KUCUK, ch)
        eğer ik >= 0 ise
            parcalar.ekle(_TR_KUCUK[(ik + k) % m])
            devam
        değişken ib = _tr_harf_indeks(_TR_BUYUK, ch)
        eğer ib >= 0 ise
            parcalar.ekle(_TR_BUYUK[(ib + k) % m])
            devam
        parcalar.ekle(ch)
    döndür birleştir(parcalar, "")
örnekler:
    sezar_şifrele("Petek", 3) == "Şğvğn"

işlev sezar_çöz(metin_deger, kaydırma)
    döndür sezar_şifrele(metin_deger, -kaydırma)
örnekler:
    sezar_çöz("Şğvğn", 3) == "Petek"

işlev _vigenere_uygula(metin_deger, anahtar, yon)
    değişken anahtar_kay = []
    her ch içinde anahtar
        değişken ik = _tr_harf_indeks(_TR_KUCUK, ch)
        eğer ik >= 0 ise
            anahtar_kay.ekle(ik)
            devam
        değişken ib = _tr_harf_indeks(_TR_BUYUK, ch)
        eğer ib >= 0 ise
            anahtar_kay.ekle(ib)
    eğer uzunluk(anahtar_kay) == 0 ise
        hata_fırlat("Vigenère anahtarı en az bir Türkçe harf içermeli.")
    değişken parcalar = []
    değişken a_len = uzunluk(anahtar_kay)
    değişken j = 0
    her ch içinde metin_deger
        değişken ik = _tr_harf_indeks(_TR_KUCUK, ch)
        eğer ik >= 0 ise
            değişken k = anahtar_kay[j % a_len] * yon
            parcalar.ekle(_TR_KUCUK[((ik + k) % 29 + 29) % 29])
            j += 1
            devam
        değişken ib = _tr_harf_indeks(_TR_BUYUK, ch)
        eğer ib >= 0 ise
            değişken k = anahtar_kay[j % a_len] * yon
            parcalar.ekle(_TR_BUYUK[((ib + k) % 29 + 29) % 29])
            j += 1
            devam
        parcalar.ekle(ch)
    döndür birleştir(parcalar, "")

işlev vigenere_şifrele(metin_deger, anahtar)
    döndür _vigenere_uygula(metin_deger, anahtar, 1)

işlev vigenere_çöz(metin_deger, anahtar)
    döndür _vigenere_uygula(metin_deger, anahtar, -1)

işlev xor_bayt(bayt_listesi, anahtar_baytlar)
    değişken a_len = uzunluk(anahtar_baytlar)
    eğer a_len == 0 ise
        hata_fırlat("XOR anahtarı boş olamaz.")
    değişken sonuc = []
    değişken i = 0
    iken i < uzunluk(bayt_listesi)
        sonuc.ekle(_xor32(bayt_listesi[i] % 256, anahtar_baytlar[i % a_len] % 256))
        i += 1
    döndür sonuc
