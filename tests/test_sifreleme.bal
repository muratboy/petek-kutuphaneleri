kullan "sifreleme" sf olarak

işlev test_ozet_vektorleri()
    doğrula(sf.crc32("") == "00000000", "Boş CRC32 00000000 olmalı.")
    doğrula(sf.crc32("123456789") == "cbf43926", "Standart CRC32 test vektörü eşleşmeli.")
    doğrula(sf.fnv1a("") == "811c9dc5", "Boş FNV-1a 811c9dc5 olmalı.")
    doğrula(sf.fnv1a("foobar") == "bf9cf968", "Standart FNV-1a test vektörü eşleşmeli.")
    doğrula(sf.djb2("") == "00001505" ve sf.djb2("petek") != sf.djb2("peten"), "DJB2 farklı girdilerde ayrışmalı.")

işlev test_base64_hex_ve_url()
    doğrula(sf.base64_kodla("f") == "Zg==" ve sf.base64_kodla("fo") == "Zm8=" ve sf.base64_kodla("foo") == "Zm9v", "RFC 4648 Base64 vektörleri yanlış.")
    tr_metin = "Çiçek, Öğle, Iğdır, Şehir, Üzüm ₺"
    b64 = sf.base64_kodla(tr_metin)
    doğrula(sf.base64_çöz(b64) == tr_metin, "Türkçe UTF-8 Base64 gidiş-dönüşü tutmalı.")

    ham = [0, 127, 128, 255, 42]
    doğrula(sf.base64_bayt_çöz(sf.base64_bayt_kodla(ham)) == ham, "Ham bayt Base64 gidiş-dönüşü tutmalı.")
    doğrula(sf.onaltılık_bayt_çöz(sf.onaltılık_bayt_kodla(ham)) == ham, "Ham bayt Hex gidiş-dönüşü tutmalı.")
    doğrula(sf.onaltılık_çöz(sf.onaltılık_kodla(tr_metin)) == tr_metin, "Türkçe Hex gidiş-dönüşü tutmalı.")

    u = sf.url_kodla("İstanbul Merkezi / 2026?")
    doğrula(içerir_mi(u, "%20") ve sf.url_çöz(u) == "İstanbul Merkezi / 2026?", "URL kodlama gidiş-dönüşü tutmalı.")

işlev test_egitim_sifreleri()
    orijinal = "İstanbul & İzmir 2026!"
    sez = sf.sezar_şifrele(orijinal, 7)
    doğrula(sez != orijinal ve sf.sezar_çöz(sez, 7) == orijinal, "Türkçe Sezar gidiş-dönüşü tutmalı.")

    vig = sf.vigenere_şifrele(orijinal, "Petek")
    doğrula(vig != orijinal ve sf.vigenere_çöz(vig, "Petek") == orijinal, "Türkçe Vigenère gidiş-dönüşü tutmalı.")

    veri = [10, 20, 30, 40, 250]
    anahtar = [171, 205]
    sifreli = sf.xor_bayt(veri, anahtar)
    doğrula(sifreli != veri ve sf.xor_bayt(sifreli, anahtar) == veri, "XOR tersinir olmalı.")
