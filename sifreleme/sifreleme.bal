# sifreleme — CRC32, FNV-1a, DJB2 bütünlük özetleri, Base64/Hex/URL kodlama ve Türkçe eğitim şifreleri

_HEX_KUCUK = "0123456789abcdef"
_HEX_BUYUK = "0123456789ABCDEF"
_B64_ALFABE = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
_URL_SERBEST = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_.~"
_TR_KUCUK = "abcçdefgğhıijklmnoöprsştuüvyz"
_TR_BUYUK = "ABCÇDEFGĞHIİJKLMNOÖPRSŞTUÜVYZ"
_ASCII_YAZILABILIR = " !\"#$%&'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[\\]^_`abcdefghijklmnopqrstuvwxyz{{|}}~"
_MOD32 = 4294967296

# 4-bit (0..15) x (0..15) XOR tablosu — bit yerleşiği gerektirmeden tüm 5 motorda birebir çalışır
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

işlev _b64_degeri(ch)
    değişken i = 0
    iken i < 64
        eğer _B64_ALFABE[i] == ch ise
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
    değişken parcalar = []
    değişken i = 0
    değişken n = uzunluk(bayt_listesi)
    iken i < n
        değişken b = bayt_listesi[i]
        eğer b >= 32 ve b <= 126 ise
            parcalar.ekle(_ASCII_YAZILABILIR[b - 32])
            i += 1
            devam
        eğer b == 10 ise
            parcalar.ekle("\n")
            i += 1
            devam
        eğer b == 13 ise
            parcalar.ekle("\r")
            i += 1
            devam
        eğer b == 9 ise
            parcalar.ekle("\t")
            i += 1
            devam
        # Türkçe UTF-8 2 baytlı karakterler
        eğer i + 1 < n ise
            değişken b2 = bayt_listesi[i + 1]
            eğer b == 195 ve b2 == 135 ise
                parcalar.ekle("Ç")
                i += 2
                devam
            eğer b == 195 ve b2 == 167 ise
                parcalar.ekle("ç")
                i += 2
                devam
            eğer b == 195 ve b2 == 150 ise
                parcalar.ekle("Ö")
                i += 2
                devam
            eğer b == 195 ve b2 == 182 ise
                parcalar.ekle("ö")
                i += 2
                devam
            eğer b == 195 ve b2 == 156 ise
                parcalar.ekle("Ü")
                i += 2
                devam
            eğer b == 195 ve b2 == 188 ise
                parcalar.ekle("ü")
                i += 2
                devam
            eğer b == 196 ve b2 == 158 ise
                parcalar.ekle("Ğ")
                i += 2
                devam
            eğer b == 196 ve b2 == 159 ise
                parcalar.ekle("ğ")
                i += 2
                devam
            eğer b == 196 ve b2 == 176 ise
                parcalar.ekle("İ")
                i += 2
                devam
            eğer b == 196 ve b2 == 177 ise
                parcalar.ekle("ı")
                i += 2
                devam
            eğer b == 197 ve b2 == 158 ise
                parcalar.ekle("Ş")
                i += 2
                devam
            eğer b == 197 ve b2 == 159 ise
                parcalar.ekle("ş")
                i += 2
                devam
        eğer i + 2 < n ve b == 226 ve bayt_listesi[i + 1] == 130 ve bayt_listesi[i + 2] == 186 ise
            parcalar.ekle("₺")
            i += 3
            devam
        hata_fırlat("Desteklenmeyen UTF-8 bayt dizisi (bayt " + metin(b) + "); ham ikili veri için '*_bayt_çöz' kullanın.")
    döndür birleştir(parcalar, "")

# --- Bütünlük Özetleri ---

işlev crc32_sayı(veri)
    değişken crc = 4294967295
    her b içinde baytlar(veri)
        crc = _xor32(crc, b)
        değişken bit = 0
        iken bit < 8
            eğer crc % 2 == 1 ise
                crc = _xor32(crc // 2, 3988292384)
            değilse
                crc = crc // 2
            bit += 1
    döndür _xor32(crc, 4294967295)
örnekler:
    crc32_sayı("") == 0
    crc32_sayı("123456789") == 3421780262

işlev crc32(veri)
    döndür _hex8(crc32_sayı(veri))
örnekler:
    crc32("") == "00000000"
    crc32("123456789") == "cbf43926"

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

# --- Base64 (RFC 4648) ---

işlev base64_bayt_kodla(bayt_listesi)
    değişken n = uzunluk(bayt_listesi)
    değişken parcalar = []
    değişken i = 0
    iken i < n
        değişken b0 = bayt_listesi[i]
        eğer b0 < 0 veya b0 > 255 ise
            hata_fırlat("Bayt değeri 0 ile 255 arasında olmalı.")
        değişken b1_var = i + 1 < n
        değişken b2_var = i + 2 < n
        değişken b1 = b1_var ise bayt_listesi[i + 1] yoksa 0
        değişken b2 = b2_var ise bayt_listesi[i + 2] yoksa 0
        eğer b1 < 0 veya b1 > 255 veya b2 < 0 veya b2 > 255 ise
            hata_fırlat("Bayt değeri 0 ile 255 arasında olmalı.")
        değişken uclu = b0 * 65536 + b1 * 256 + b2
        parcalar.ekle(_B64_ALFABE[(uclu // 262144) % 64])
        parcalar.ekle(_B64_ALFABE[(uclu // 4096) % 64])
        eğer b1_var ise
            parcalar.ekle(_B64_ALFABE[(uclu // 64) % 64])
        değilse
            parcalar.ekle("=")
        eğer b2_var ise
            parcalar.ekle(_B64_ALFABE[uclu % 64])
        değilse
            parcalar.ekle("=")
        i += 3
    döndür birleştir(parcalar, "")

işlev base64_bayt_çöz(kod)
    değişken temiz = değiştir(değiştir(değiştir(kırp(kod), "\n", ""), "\r", ""), " ", "")
    değişken n = uzunluk(temiz)
    eğer n == 0 ise
        döndür []
    eğer n % 4 != 0 ise
        hata_fırlat("Base64 uzunluğu 4'ün katı olmalı.")
    değişken sonuc = []
    değişken i = 0
    iken i < n
        değişken c0 = temiz[i]
        değişken c1 = temiz[i + 1]
        değişken c2 = temiz[i + 2]
        değişken c3 = temiz[i + 3]
        değişken v0 = _b64_degeri(c0)
        değişken v1 = _b64_degeri(c1)
        eğer v0 < 0 veya v1 < 0 ise
            hata_fırlat("Geçersiz Base64 karakteri.")
        değişken pad2 = c2 == "="
        değişken pad3 = c3 == "="
        eğer pad2 ve değil pad3 ise
            hata_fırlat("Geçersiz Base64 dolgu ('=') yerleşimi.")
        eğer (pad2 veya pad3) ve i + 4 != n ise
            hata_fırlat("Base64 dolgusu yalnız metnin sonunda olabilir.")
        değişken v2 = pad2 ise 0 yoksa _b64_degeri(c2)
        değişken v3 = pad3 ise 0 yoksa _b64_degeri(c3)
        eğer v2 < 0 veya v3 < 0 ise
            hata_fırlat("Geçersiz Base64 karakteri.")
        değişken uclu = v0 * 262144 + v1 * 4096 + v2 * 64 + v3
        sonuc.ekle((uclu // 65536) % 256)
        eğer değil pad2 ise
            sonuc.ekle((uclu // 256) % 256)
        eğer değil pad3 ise
            sonuc.ekle(uclu % 256)
        i += 4
    döndür sonuc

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
