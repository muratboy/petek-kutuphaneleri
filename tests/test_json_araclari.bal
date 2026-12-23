kullan "json_araclari" js olarak

işlev test_ayristirma_ve_turler()
    met = "{{\"bos\": null, \"evet\": true, \"hayir\": false, \"tam\": -42, \"ondalik\": 3.14, \"bilimsel\": 1.5e-2, \"metin\": \"Merhaba\\nDünya\", \"dizi\": [1, 2, 3]}}"
    kok = js.json_ayrıştır(met)
    doğrula(kok.nesne_mi(), "Kök nesne olmalı.")
    doğrula(kok.al("bos").boş_mu(), "null boş düğüm olmalı.")
    doğrula(kok.al("evet").mantık_al() == doğru, "true doğru olmalı.")
    doğrula(kok.al("hayir").mantık_al() == yanlış, "false yanlış olmalı.")
    doğrula(kok.al("tam").tam_sayı_mı() ve kok.al("tam").tam_al() == -42, "Tam sayı okunmalı.")
    doğrula(yakın_mı(kok.al("ondalik").sayı_al(), 3.14), "Ondalık sayı okunmalı.")
    doğrula(yakın_mı(kok.al("bilimsel").sayı_al(), 0.015), "Bilimsel gösterim okunmalı.")
    doğrula(kok.al("bilimsel").sayı_metin == "1.5e-2", "Özgün sayı metni korunmalı.")
    doğrula(kok.al("metin").metin_al() == "Merhaba\nDünya", "Kaçış dizisi çözülmeli.")
    doğrula(kok.al("dizi").uzunluk_al() == 3 ve kok.al("dizi").indeks_al(2).tam_al() == 3, "Dizi elemanları okunmalı.")

    # 64-bit tam sayı hassasiyeti (nanosaniye zaman damgası)
    ts = js.json_ayrıştır("1797932593123456789")
    doğrula(ts.tam_sayı_mı() ve ts.tam_al() == 1797932593123456789, "64-bit tam sayı kayıpsız okunmalı.")

işlev test_kacis_ve_vekil_cift()
    # BMP içi ve BMP dışı (vekil çift) \uXXXX çözme ve geri yazma
    d = js.json_ayrıştır("\"\\u0130stanbul \\uD83D\\uDC8E \\b\\f\\n\\r\\t\\\"\\\\\\/\\u0007\"")
    beklenen_metin = "İstanbul 💎 " + bayttan_metin([8, 12, 10, 13, 9, 34, 92, 47, 7])
    doğrula(d.metin_al() == beklenen_metin, "Unicode ve vekil çift kaçışları çözülmeli.")
    doğrula(js.json_yaz(d, doğru) == "\"\\u0130stanbul \\ud83d\\udc8e \\b\\f\\n\\r\\t\\\"\\\\/\\u0007\"", "ascii_zorunlu=doğru küçük harfli \\uXXXX ve vekil çift yazmalı.")
    doğrula(js.json_yaz(d, yanlış) == "\"İstanbul 💎 \\b\\f\\n\\r\\t\\\"\\\\/\\u0007\"", "ascii_zorunlu=yanlış ham UTF-8 yazmalı.")

    # 0x7F (DEL): ascii_zorunlu=doğru iken \u007f, kapalıyken ham
    del_d = js.düğüm_metin(bayttan_metin([127]))
    doğrula(js.json_yaz(del_d, doğru) == "\"\\u007f\"", "DEL karakteri ascii_zorunlu açıkken kaçırılmalı.")
    doğrula(baytlar(js.json_yaz(del_d, yanlış)) == [34, 127, 34], "DEL karakteri ascii_zorunlu kapalıyken ham yazılmalı.")

işlev test_sira_yol_ve_bicimleme()
    n = js.düğüm_nesne()
    n.koy("z", js.düğüm_tam(1))
    n.koy("a", js.düğüm_dizi([js.düğüm_metin("ilk"), js.düğüm_metin("ikinci")]))
    n.koy("m", js.düğüm_nesne())
    n.koy("bos_dizi", js.düğüm_dizi())
    # Var olan anahtarı güncelleme sırayı korumalı
    n.koy("z", js.düğüm_tam(9))
    doğrula(n.anahtar_listesi() == ["z", "a", "m", "bos_dizi"], "Nesne anahtar sırası korunmalı.")

    doğrula(js.yol_al(n, "z").tam_al() == 9, "yol_al nesne erişimi çalışmalı.")
    doğrula(js.yol_al(n, "a.1").metin_al() == "ikinci", "yol_al dizi indeksi erişimi çalışmalı.")
    doğrula(js.yol_al(n, "a.99") == boş, "Sınır dışı dizi yolu boş dönmeli.")
    doğrula(js.yol_al(n, "yok.alan") == boş, "Olmayan yol boş dönmeli.")
    doğrula(js.yol_al(n, "a.99999999999999999999") == boş, "64 biti aşan dizi indeksi boş dönmeli.")

    # Kompakt ve standart ayraçlar
    doğrula(js.json_yaz(n, yanlış, -1, ",", ":") == "{{\"z\":9,\"a\":[\"ilk\",\"ikinci\"],\"m\":{{}},\"bos_dizi\":[]}}", "Kompakt yazım yanlış.")
    doğrula(js.json_yaz(n, yanlış) == "{{\"z\": 9, \"a\": [\"ilk\", \"ikinci\"], \"m\": {{}}, \"bos_dizi\": []}}", "Varsayılan yazım yanlış.")

    # Yalnız bir ayraç verilince öteki varsayılanını almalı
    kucuk = js.json_ayrıştır("{{\"a\":[1,2],\"b\":3}}")
    doğrula(js.json_yaz(kucuk, öğe_ayracı: ",") == "{{\"a\": [1,2],\"b\": 3}}", "Yalnız öğe ayracı verilebilmeli.")
    doğrula(js.json_yaz(kucuk, değer_ayracı: ":") == "{{\"a\":[1, 2], \"b\":3}}", "Yalnız değer ayracı verilebilmeli.")

    # girinti=0 (her öğe yeni satırda, girintisiz, öğe ayracı ',', boş [] ve {} satır içi)
    beklenen_g0 = "{{\n\"z\": 9,\n\"a\": [\n\"ilk\",\n\"ikinci\"\n],\n\"m\": {{}},\n\"bos_dizi\": []\n}}"
    doğrula(js.json_yaz(n, yanlış, 0) == beklenen_g0, "girinti=0 biçimi yanlış.")

    # girinti=2
    beklenen_g2 = "{{\n  \"z\": 9,\n  \"a\": [\n    \"ilk\",\n    \"ikinci\"\n  ],\n  \"m\": {{}},\n  \"bos_dizi\": []\n}}"
    doğrula(js.json_yaz(n, yanlış, 2) == beklenen_g2, "girinti=2 biçimi yanlış.")

    # Silme ve eşitlik
    n2 = js.json_ayrıştır(js.json_yaz(n, yanlış))
    doğrula(js.json_eşit_mi(n, n2), "Gidiş-dönüş sonrası düğümler eşit olmalı.")
    doğrula(n.sil("m") ve değil n.var_mı("m"), "Anahtar silme çalışmalı.")
    doğrula(değil js.json_eşit_mi(n, n2), "Silme sonrası eşitlik bozulmalı.")

işlev test_gecersiz_json_hatalari()
    bozuklar = [
        "",
        "   ",
        "{{",
        "[1, 2,]",
        "{{\"a\": 1,}}",
        "{{a: 1}}",
        "'metin'",
        "01",
        "+1",
        "1.",
        "1e",
        "true false",
        "\"satir\natlama\"",
        "\"\\x20\"",
        "\"\\uD83D\"",
        "\"\\uDC8E\"",
        "NaN",
        "1e100000"
    ]
    her b içinde bozuklar
        değişken hata_oldu = yanlış
        dene
            js.json_ayrıştır(b)
        yakala h
            hata_oldu = doğru
        doğrula(hata_oldu, "Geçersiz JSON reddedilmeli: " + b)

işlev test_sayi_degerleri()
    # sayı_al(), kaynağa yazılan aynı sayıyla birebir aynı değeri vermeli
    doğrula(js.json_ayrıştır("0.3").sayı_al() == 0.3 ve js.json_ayrıştır("-0.7").sayı_al() == -0.7, "Ondalık sayı birebir okunmalı.")
    doğrula(js.json_ayrıştır("123.456").sayı_al() == 123.456 ve js.json_ayrıştır("0.000123").sayı_al() == 0.000123, "Kesirli basamaklar birebir okunmalı.")
    doğrula(js.json_ayrıştır("1.5e-7").sayı_al() == 0.00000015 ve js.json_ayrıştır("-2.5E3").sayı_al() == -2500, "Üslü sayı birebir okunmalı.")
    doğrula(js.json_ayrıştır("6.02214076e23").sayı_al() == 602214076000000000000000.0, "Büyük üs birebir okunmalı.")
    doğrula(js.json_ayrıştır("0e400").sayı_al() == 0 ve js.json_ayrıştır("-0.0").sayı_al() == 0, "Sıfır her üsle sıfır kalmalı.")

    buyuk = js.json_ayrıştır("12345678901234567890")
    doğrula(değil buyuk.tam_sayı_mı() ve buyuk.sayı_al() == 12345678901234567890.0, "64 biti aşan tam sayı gerçek sayı olarak okunmalı.")
    doğrula(js.json_yaz(buyuk) == "12345678901234567890", "64 biti aşan tam sayı kayıpsız geri yazılmalı.")

    sifirli = js.json_ayrıştır("\"a\\u0000b\"")
    doğrula(baytlar(sifirli.metin_al()) == [97, 0, 98] ve js.json_yaz(sifirli) == "\"a\\u0000b\"", "\\u0000 korunmalı.")
