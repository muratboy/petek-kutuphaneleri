kullan "sifreleme" sf olarak

işlev test_ozet_vektorleri()
    doğrula(sf.crc32("") == "00000000", "Boş CRC32 00000000 olmalı.")
    doğrula(sf.crc32("123456789") == "cbf43926", "Standart CRC32 test vektörü eşleşmeli.")
    doğrula(sf.crc32_bayt([]) == "00000000" ve sf.crc32_bayt(baytlar("123456789")) == "cbf43926", "Bayt CRC32 test vektörü eşleşmeli.")
    doğrula(sf.crc32_ogg([]) == "00000000", "Boş Ogg CRC32 00000000 olmalı.")
    doğrula(sf.crc32_ogg_sayı(baytlar("123456789")) == 2309065087 ve sf.crc32_ogg(baytlar("123456789")) == "89a1897f", "Ogg CRC32 test vektörü eşleşmeli.")
    doğrula(sf.crc32_ogg(baytlar("OggS")) == "5fb0a94f" ve sf.crc32_ogg([0, 127, 128, 255]) == "6801c2d1", "Ogg CRC32 ham bayt vektörleri eşleşmeli.")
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

işlev test_base64url_ve_hatalar()
    # 0xFB 0xFF 0xBF -> standart Base64 "+/+/", Base64url "-_-_"
    ozel = [251, 255, 191]
    doğrula(sf.base64_bayt_kodla(ozel) == "+/+/", "Standart Base64 + ve / kullanmalı.")
    doğrula(sf.base64url_bayt_kodla(ozel) == "-_-_", "Base64url - ve _ kullanmalı.")
    doğrula(sf.base64url_bayt_çöz("-_-_") == ozel, "Base64url bayt çözme tutmalı.")

    # Dolgusuz ve dolgulu Base64url gidiş-dönüşü
    doğrula(sf.base64url_bayt_kodla([251]) == "-w", "1 bayt dolgusuz Base64url yanlış.")
    doğrula(sf.base64url_bayt_kodla([251], doğru) == "-w==", "1 bayt dolgulu Base64url yanlış.")
    doğrula(sf.base64url_bayt_kodla([251, 255]) == "-_8", "2 bayt dolgusuz Base64url yanlış.")
    doğrula(sf.base64url_bayt_kodla([251, 255], doğru) == "-_8=", "2 bayt dolgulu Base64url yanlış.")
    doğrula(sf.base64url_bayt_çöz("-w") == [251], "Dolgusuz 2 karakter Base64url çözülmeli.")
    doğrula(sf.base64url_bayt_çöz("-w==") == [251], "Dolgulu 2 karakter Base64url çözülmeli.")
    doğrula(sf.base64url_bayt_çöz("-_8") == [251, 255], "Dolgusuz 3 karakter Base64url çözülmeli.")
    doğrula(sf.base64url_çöz(sf.base64url_kodla("Türkçe & URL? 2026")) == "Türkçe & URL? 2026", "Metin Base64url gidiş-dönüşü tutmalı.")

    # Base64url standart '+' karakterini reddetmeli
    değişken yakalandi = yanlış
    dene
        sf.base64url_bayt_çöz("+/+/")
    yakala h
        yakalandi = doğru
    doğrula(yakalandi, "Base64url '+'/'/' karakterlerini reddetmeli.")

işlev test_sha256_blok_sinirlari()
    # Beklenenler: Python hashlib; i. bayt (i * 7 + n) % 256
    değişken beklenen = {
        55: "81afe5b788dc2ce138ff83d9b20164db75a94d75d2b2432eea4a0ef605088c72",
        56: "2aba54f0ac632420a2b502431408866e40e1d5e430df4cd822642c78ab2eb9c1",
        63: "733d3d4ee79ee67145bf73da13588f6f235d37414fc64b14a2f00f1762792f5e",
        64: "79322907b3e9d013d7dc2c2f256674dbf733045cde01df3539271c6f5605feb8",
        65: "d85c007c6eb440f085afa2b84f6f2bce4658b240e9f62cb1364bf0485a57e720",
        119: "6c87eedf096b345de205b702e5223b73b447a3207791ded3ea007ba15ed6736e",
        120: "42500cf6a1e3936d6b9e0bcfe296d654b63255e525487d3634d0b15fde591c4d",
        128: "489d55fea9a73af36b6dd0be7b4117d8e5683386d39544e8a44c99a87f368707"
    }
    her n, ozet içinde beklenen
        değişken l = []
        değişken i = 0
        iken i < n
            l.ekle((i * 7 + n) % 256)
            i += 1
        doğrula(sf.sha256_bayt(l) == ozet, "{n} baytlık SHA-256 yanlış.")

işlev test_sha256_gecersiz_bayt()
    # Geçersiz bayt tam blokta da son parçada da reddedilir
    değişken dolu = [0 her _ için 1 .. 64 içinde]
    her kotu içinde [[-1], [256], [1, 2, 300, 4], [-5] + dolu, dolu + [256]]
        değişken yakalandi = yanlış
        dene
            sf.sha256_bayt(kotu)
        yakala
            yakalandi = doğru
        doğrula(yakalandi, "0-255 dışındaki bayt reddedilmeli.")

işlev test_sha256_vektorleri()
    # NIST FIPS 180-4 standart test vektörleri
    doğrula(sf.sha256("") == "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855", "Boş SHA-256 yanlış.")
    doğrula(sf.sha256("abc") == "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad", "abc SHA-256 yanlış.")
    doğrula(sf.sha256("abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq") == "248d6a61d20638b8e5c026930c3e6039a33ce45964ff2167f6ecedd419db06c1", "56 baytlık (2 bloklu) SHA-256 yanlış.")
    doğrula(sf.sha256("abcdefghbcdefghicdefghijdefghijkefghijklfghijklmghijklmnhijklmnoijklmnopjklmnopqklmnopqrlmnopqrsmnopqrstnopqrstu") == "cf5b16a778af8380036ce59e7b0492370b249b11e8f07a51afac45037afee9d1", "112 baytlık SHA-256 yanlış.")
    # İkili bayt listesi (0x00..0xFF)
    doğrula(sf.sha256_bayt([]) == "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855", "Boş bayt SHA-256 yanlış.")
    doğrula(sf.sha256_bayt([0, 127, 128, 255]) == "89273d2f70b93285bb7ddb4bcee86a5347ca7159352e3cbdd20c23e9d1e507d3", "Ham bayt SHA-256 yanlış.")
    # 55 ve 64 bayt blok sınırları
    değişken b55 = []
    değişken i = 0
    iken i < 55
        b55.ekle(97)
        i += 1
    doğrula(sf.sha256_bayt(b55) == "9f4390f8d30c2dd92ec9f095b65e2b9ae9b0a925a5258e241c9f1e910f734318", "55 bayt sınır SHA-256 yanlış.")
    değişken b64 = []
    i = 0
    iken i < 64
        b64.ekle(97)
        i += 1
    doğrula(sf.sha256_bayt(b64) == "ffe054fe7ae0cb6dc65c3af9b61d5209f439851db43d0ba5997337df154668eb", "64 bayt sınır SHA-256 yanlış.")
