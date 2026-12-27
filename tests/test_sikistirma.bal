kullan "sikistirma" sk olarak

işlev _hata_verir_mi(is)
    dene
        is()
    yakala h
        doğrula(değil içerir_mi(h, "Beklenmeyen iç hata"), "İç hata olmamalı: " + h)
        döndür doğru
    döndür yanlış

# Python zlib ile üretilmiş sabit doğrulama vektörleri
sabit _ORNEK_VERI = baytlar("AAABBBCCCAAABBBCCC123456")
sabit _Z_FIX = [120, 1, 115, 116, 116, 116, 114, 114, 114, 118, 118, 118, 132, 49, 12, 141, 140, 77, 76, 205, 0, 76, 10, 5, 218]
sabit _Z_HUF = [120, 1, 115, 116, 116, 116, 114, 114, 114, 118, 118, 118, 116, 116, 116, 114, 114, 114, 118, 118, 54, 52, 50, 54, 49, 53, 3, 0, 76, 10, 5, 218]
sabit _Z_RLE = [120, 1, 115, 132, 2, 39, 40, 0, 0, 34, 188, 4, 25]
sabit _Z_W9 = [24, 149, 115, 116, 116, 116, 114, 114, 114, 118, 118, 118, 132, 49, 12, 141, 140, 77, 76, 205, 0, 76, 10, 5, 218]
sabit _GZ_RICH = [31, 139, 8, 30, 0, 0, 0, 0, 0, 255, 2, 0, 1, 2, 97, 46, 116, 120, 116, 0, 111, 107, 0, 181, 238, 11, 72, 45, 73, 205, 6, 0, 89, 216, 219, 99, 5, 0, 0, 0]
sabit _GZ_2MEM = [31, 139, 8, 0, 0, 0, 0, 0, 0, 255, 203, 204, 201, 214, 5, 0, 200, 187, 113, 229, 4, 0, 0, 0, 31, 139, 8, 0, 0, 0, 0, 0, 0, 255, 203, 204, 206, 4, 0, 45, 66, 32, 10, 3, 0, 0, 0]
sabit _BOMBA = [120, 218, 237, 193, 49, 1, 0, 0, 0, 194, 160, 245, 79, 109, 10, 63, 160, 0, 0, 0, 0, 128, 183, 1, 19, 136, 0, 1]

işlev test_adler32()
    doğrula(sk.adler32([]) == 1, "Boş Adler-32 1 olmalı.")
    doğrula(sk.adler32(baytlar("Wikipedia")) == 300286872, "Wikipedia Adler-32 vektörü tutmalı.")
    doğrula(sk.adler32([0, 127, 128, 255]) == 58720767, "Ham bayt Adler-32 tutmalı.")
    doğrula(_hata_verir_mi(() => sk.adler32([-1])), "Negatif bayt reddedilmeli.")
    doğrula(_hata_verir_mi(() => sk.adler32([256])), "255 üstü bayt reddedilmeli.")

işlev test_gidis_donus_ve_duzeyler()
    metin_veri = baytlar("Petek sıkıştırma sınaması! " * 4)
    duzeyler = [0, 1, 6, 9]
    her d içinde duzeyler
        z = sk.sıkıştır(metin_veri, d, "zlib")
        doğrula(sk.aç(z) == metin_veri, "zlib düzey {d} gidiş-dönüş tutmalı.")
        g = sk.sıkıştır(metin_veri, d, "gzip")
        doğrula(sk.aç(g) == metin_veri, "gzip düzey {d} gidiş-dönüş tutmalı.")
        h = sk.sıkıştır(metin_veri, d, "ham")
        doğrula(sk.aç(h, "ham") == metin_veri, "ham düzey {d} gidiş-dönüş tutmalı.")

    # Boş, tek bayt ve iki bayt
    her ornek içinde [[], [42], [1, 2], [7, 7, 7, 7, 7, 7, 7, 7]]
        doğrula(sk.aç(sk.sıkıştır(ornek, 6, "zlib")) == ornek, "Küçük zlib gidiş-dönüş tutmalı.")
        doğrula(sk.aç(sk.sıkıştır(ornek, 6, "gzip")) == ornek, "Küçük gzip gidiş-dönüş tutmalı.")
        doğrula(sk.aç(sk.sıkıştır(ornek, 6, "ham"), "ham") == ornek, "Küçük ham gidiş-dönüş tutmalı.")

işlev test_python_vektorleri_ve_gzip_ozellikleri()
    doğrula(sk.aç(_Z_FIX) == _ORNEK_VERI, "Z_FIXED akışı doğru açılmalı.")
    doğrula(sk.aç(_Z_HUF) == _ORNEK_VERI, "Z_HUFFMAN_ONLY akışı doğru açılmalı.")
    doğrula(sk.aç(_Z_RLE) == baytlar("AAAAAAAABBBBBBBB"), "Z_RLE tek uzaklıklı ağaç doğru açılmalı.")
    doğrula(sk.aç(_Z_W9) == _ORNEK_VERI, "wbits=9 zlib akışı doğru açılmalı.")
    doğrula(sk.aç(_GZ_RICH) == baytlar("Petek"), "FEXTRA/FNAME/FCOMMENT/FHCRC içeren gzip açılmalı.")
    doğrula(sk.aç(_GZ_2MEM) == baytlar("ilk-iki"), "Art arda iki gzip üyesi birleştirilerek açılmalı.")

işlev test_bozuk_girdiler_ve_sinirlar()
    # Geçersiz argümanlar
    doğrula(_hata_verir_mi(() => sk.sıkıştır([1, 2], -1)), "Negatif düzey reddedilmeli.")
    doğrula(_hata_verir_mi(() => sk.sıkıştır([1, 2], 10)), "10 düzeyi reddedilmeli.")
    doğrula(_hata_verir_mi(() => sk.sıkıştır([1, 2], 6, "lzw")), "Bilinmeyen biçim reddedilmeli.")
    doğrula(_hata_verir_mi(() => sk.aç([], "")), "Boş paket reddedilmeli.")
    doğrula(_hata_verir_mi(() => sk.aç([1, 2, 3], "")), "Tanınmayan başlık reddedilmeli.")

    # Yarım kesilmiş zlib ve gzip
    doğrula(_hata_verir_mi(() => sk.aç(_Z_FIX[0 : 8])), "Yarım kesilmiş zlib reddedilmeli.")
    doğrula(_hata_verir_mi(() => sk.aç(_GZ_RICH[0 : 16])), "Yarım kesilmiş gzip reddedilmeli.")

    # Geçersiz blok türü (btype=3 -> 0b111 = 7)
    doğrula(_hata_verir_mi(() => sk.aç([7], "ham")), "Geçersiz blok türü 3 reddedilmeli.")

    # Saklı blok uzunluk tümleyeni uyuşmazlığı
    doğrula(_hata_verir_mi(() => sk.aç([1, 2, 0, 0, 0, 65, 66], "ham")), "Bozuk saklı blok tümleyeni reddedilmeli.")

    # Tutmayan Adler-32, gzip CRC32 ve FHCRC
    bozuk_adler = _Z_FIX[:]
    bozuk_adler[-1] = bit_özel_veya(bozuk_adler[-1], 1)
    doğrula(_hata_verir_mi(() => sk.aç(bozuk_adler)), "Tutmayan Adler-32 reddedilmeli.")

    bozuk_hcrc = _GZ_RICH[:]
    bozuk_hcrc[23] = bit_özel_veya(bozuk_hcrc[23], 1)
    doğrula(_hata_verir_mi(() => sk.aç(bozuk_hcrc)), "Tutmayan gzip FHCRC reddedilmeli.")

    bozuk_gcrc = _GZ_RICH[:]
    bozuk_gcrc[-5] = bit_özel_veya(bozuk_gcrc[-5], 1)
    doğrula(_hata_verir_mi(() => sk.aç(bozuk_gcrc)), "Tutmayan gzip CRC32 reddedilmeli.")

    # Pencere dışı uzaklık (sabit blokta 0 çıktı varken uzaklık=1 geri başvurusu)
    # BFINAL=1, BTYPE=01 (sabit), len=3 (257 -> 7 bit 0000001), dist=1 (5 bit 00000), EOB (7 bit 0000000)
    doğrula(_hata_verir_mi(() => sk.aç([3, 128, 0], "ham")), "Pencere dışı uzaklık reddedilmeli.")

    # Sıkıştırma bombası (en_çok sınırı)
    doğrula(_hata_verir_mi(() => sk.aç(_BOMBA, "zlib", 100)), "en_çok sınırını aşan çıktı reddedilmeli.")
    doğrula(_hata_verir_mi(() => sk.aç(_BOMBA, "zlib", 0)), "en_çok=0 iken boş olmayan çıktı reddedilmeli.")
