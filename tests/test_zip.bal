kullan "zip" zp olarak

işlev _hata_verir_mi(is)
    dene
        is()
    yakala h
        doğrula(değil içerir_mi(h, "Beklenmeyen iç hata"), "İç hata olmamalı: " + h)
        döndür doğru
    döndür yanlış

# Python zipfile ile üretilmiş standart ZIP doğrulama vektörleri
sabit _PY_ZIP = [80, 75, 3, 4, 20, 0, 0, 0, 8, 0, 202, 83, 174, 92, 10, 115, 151, 2, 20, 0, 0, 0, 90, 0, 0, 0, 16, 0, 0, 0, 98, 101, 108, 103, 101, 108, 101, 114, 47, 110, 111, 116, 46, 116, 120, 116, 243, 77, 45, 202, 72, 76, 74, 84, 8, 72, 45, 73, 205, 86, 84, 240, 165, 30, 23, 0, 80, 75, 3, 4, 20, 0, 0, 8, 0, 0, 202, 83, 174, 92, 190, 142, 251, 84, 12, 0, 0, 0, 12, 0, 0, 0, 23, 0, 0, 0, 84, 195, 188, 114, 107, 195, 167, 101, 47, 195, 167, 97, 108, 196, 177, 197, 159, 109, 97, 46, 116, 120, 116, 195, 156, 196, 159, 197, 159, 195, 167, 195, 182, 196, 176, 80, 75, 3, 4, 20, 0, 0, 0, 0, 0, 202, 83, 174, 92, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 11, 0, 0, 0, 98, 111, 115, 95, 107, 108, 97, 115, 111, 114, 47, 80, 75, 1, 2, 20, 3, 20, 0, 0, 0, 8, 0, 202, 83, 174, 92, 10, 115, 151, 2, 20, 0, 0, 0, 90, 0, 0, 0, 16, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 128, 1, 0, 0, 0, 0, 98, 101, 108, 103, 101, 108, 101, 114, 47, 110, 111, 116, 46, 116, 120, 116, 80, 75, 1, 2, 20, 3, 20, 0, 0, 8, 0, 0, 202, 83, 174, 92, 190, 142, 251, 84, 12, 0, 0, 0, 12, 0, 0, 0, 23, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 128, 1, 66, 0, 0, 0, 84, 195, 188, 114, 107, 195, 167, 101, 47, 195, 167, 97, 108, 196, 177, 197, 159, 109, 97, 46, 116, 120, 116, 80, 75, 1, 2, 20, 3, 20, 0, 0, 0, 0, 0, 202, 83, 174, 92, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 11, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 128, 1, 131, 0, 0, 0, 98, 111, 115, 95, 107, 108, 97, 115, 111, 114, 47, 80, 75, 5, 6, 0, 0, 0, 0, 3, 0, 3, 0, 188, 0, 0, 0, 172, 0, 0, 0, 11, 0, 80, 101, 116, 101, 107, 32, 97, 114, 115, 105, 118]
sabit _DD_ZIP = [80, 75, 3, 4, 20, 0, 8, 8, 8, 0, 0, 0, 33, 92, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 8, 0, 0, 0, 97, 107, 105, 115, 46, 116, 120, 116, 75, 204, 206, 204, 205, 201, 84, 40, 75, 45, 202, 84, 72, 164, 1, 27, 0, 80, 75, 7, 8, 138, 105, 161, 20, 17, 0, 0, 0, 96, 0, 0, 0, 80, 75, 1, 2, 20, 0, 20, 0, 8, 8, 8, 0, 0, 0, 33, 92, 138, 105, 161, 20, 17, 0, 0, 0, 96, 0, 0, 0, 8, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 97, 107, 105, 115, 46, 116, 120, 116, 80, 75, 5, 6, 0, 0, 0, 0, 1, 0, 1, 0, 54, 0, 0, 0, 71, 0, 0, 0, 0, 0]

işlev test_standart_python_vektorleri()
    a = zp.zip_çöz(_PY_ZIP)
    doğrula(a.açıklama == "Petek arsiv", "Arşiv açıklaması okunmalı.")
    doğrula(a.listele() == ["belgeler/not.txt", "Türkçe/çalışma.txt", "bos_klasor/"], "Girdiler sırasıyla listelenmeli.")
    doğrula(a.oku_metin("belgeler/not.txt") == "Merhaba Petek! " * 6, "DEFLATE girdisi açılmalı.")
    doğrula(a.oku_metin("Türkçe/çalışma.txt") == "Üğşçöİ", "UTF-8 Türkçe ad ve içerik okunmalı.")
    b1 = a.bilgi_al("belgeler/not.txt")
    doğrula(b1.yöntem == 8 ve b1.tarih == [2026, 5, 14, 10, 30, 20], "Yöntem ve DOS tarihi çözülmeli.")
    doğrula(a.bilgi_al("bos_klasor/").klasör_mü, "Klasör girdisi tanınmalı.")

    dd = zp.zip_çöz(_DD_ZIP)
    doğrula(dd.oku_metin("akis.txt") == "akimli veri " * 8, "Data Descriptor (bit 3) akımlı ZIP açılmalı.")

işlev test_olustur_kodla_coz_gidis_donus()
    a = zp.ZipArşiv()
    a.açıklama = "Sürüm 1"
    a.ekle_klasör("raporlar", tarih: [2026, 12, 25, 14, 20, 10])
    a.ekle_metin("raporlar/ozet.txt", "Tekrarlanan satır!\n" * 20, düzey: 6, tarih: [2026, 12, 25, 14, 20, 10], açıklama: "Özet")
    a.ekle_metin("kisa.txt", "abc", düzey: 0)
    a.ekle_bayt("ikili.bin", [0, 1, 2, 254, 255], düzey: 6)
    a.ekle_metin("silinecek.txt", "gecici")
    doğrula(a.sil("silinecek.txt") ve değil a.var_mı("silinecek.txt"), "Girdi silinebilmeli.")

    paket = a.kodla()
    geri = zp.zip_çöz(paket)
    doğrula(geri.açıklama == "Sürüm 1", "Arşiv açıklaması gidiş-dönüş korunmalı.")
    doğrula(geri.listele() == ["raporlar/", "raporlar/ozet.txt", "kisa.txt", "ikili.bin"], "Girdi sırası korunmalı.")
    doğrula(geri.bilgi_al("raporlar/ozet.txt").yöntem == 8, "Tekrarlı veri DEFLATE ile sıkıştırılmalı.")
    doğrula(geri.bilgi_al("raporlar/ozet.txt").açıklama == "Özet", "Girdi açıklaması korunmalı.")
    doğrula(geri.oku_metin("raporlar/ozet.txt") == "Tekrarlanan satır!\n" * 20, "Sıkıştırılmış metin birebir dönmeli.")
    doğrula(geri.oku_metin("kisa.txt") == "abc", "STORE girdisi birebir dönmeli.")
    doğrula(geri.oku_bayt("ikili.bin") == [0, 1, 2, 254, 255], "İkili baytlar birebir dönmeli.")

    # Boş arşiv gidiş-dönüş
    bos_arsiv = zp.ZipArşiv()
    doğrula(zp.zip_çöz(bos_arsiv.kodla()).listele() == [], "Boş ZIP gidiş-dönüş çalışmalı.")

işlev test_guvenlik_ve_hatalar()
    a = zp.ZipArşiv()
    a.ekle_metin("2026/not.txt", "ok")
    doğrula(a.oku_metin("2026/not.txt") == "ok", "Sıfır rakamı içeren ad kabul edilmeli.")
    doğrula(_hata_verir_mi(() => a.ekle_metin("a" + bayttan_metin([0]) + "b.txt", "x")), "NUL baytı içeren ad reddedilmeli.")
    doğrula(_hata_verir_mi(() => a.ekle_metin("../kacis.txt", "x")), "'..' içeren yol reddedilmeli.")
    doğrula(_hata_verir_mi(() => a.ekle_metin("/etc/passwd", "x")), "Mutlak yol reddedilmeli.")
    doğrula(_hata_verir_mi(() => a.ekle_metin("C:/a.txt", "x")), "Sürücü öneki reddedilmeli.")
    doğrula(_hata_verir_mi(() => a.ekle_metin("", "x")), "Boş ad reddedilmeli.")
    doğrula(_hata_verir_mi(() => a.ekle_metin("a.txt", "x", düzey: 10)), "Geçersiz düzey reddedilmeli.")

    # Bozuk CRC32
    bozuk = _PY_ZIP[:]
    bozuk[46] = bit_özel_veya(bozuk[46], 1)
    b_arsiv = zp.zip_çöz(bozuk)
    doğrula(_hata_verir_mi(() => b_arsiv.oku_bayt("belgeler/not.txt")), "Bozuk veri / CRC32 reddedilmeli.")

    # Zip-bombası (en_çok sınırı)
    gercek = zp.zip_çöz(_PY_ZIP)
    doğrula(_hata_verir_mi(() => gercek.oku_bayt("belgeler/not.txt", en_çok: 10)), "en_çok sınırı aşılınca hata verilmeli.")

    # Yarım dosya ve geçersiz imza
    doğrula(_hata_verir_mi(() => zp.zip_çöz([80, 75, 5, 6])), "Çok kısa veri reddedilmeli.")
    doğrula(_hata_verir_mi(() => zp.zip_çöz(_PY_ZIP[:40])), "EOCD eksik veri reddedilmeli.")

işlev test_disk_yaz_oku_ve_cikar()
    damga = metin(taban(zaman_damgası() * 1000))
    zip_yol = "/tmp/petek_zip_test_" + damga + ".zip"
    hedef = "/tmp/petek_zip_cikti_" + damga

    zp.zip_yaz(zip_yol, {"ana.txt": "Merhaba", "alt/veri.txt": "Değer=42"})
    okunan = zp.zip_oku(zip_yol)
    doğrula(okunan.oku_metin("ana.txt") == "Merhaba", "Diskten okunan ZIP doğru açılmalı.")
    cikanlar = okunan.çıkar(hedef)
    doğrula(uzunluk(cikanlar) == 2, "İki dosya çıkarılmalı.")
    doğrula(dosya_oku(hedef + "/alt/veri.txt") == "Değer=42", "Çıkarılan dosya içeriği tutmalı.")

    dosya_sil(zip_yol)
    dosya_sil(hedef + "/ana.txt")
    dosya_sil(hedef + "/alt/veri.txt")
