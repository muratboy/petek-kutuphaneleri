kullan "ayar_dosyasi" ay olarak

işlev _hata_verir_mi(is)
    dene
        is()
    yakala h
        doğrula(değil içerir_mi(h, "Beklenmeyen iç hata"), "İç hata olmamalı: " + h)
        döndür doğru
    döndür yanlış

işlev test_ini_coz_ve_tipli_oku()
    bom = bayttan_metin([239, 187, 191])
    kaynak = bom + "# Genel ayar\nsurum = 2\n\n[sunucu]\nadres = 127.0.0.1 # yerel\nkapi : 8080 ; noktalı virgül\netkin = evet\noran = 0.75\netiketler = web, api , yerel\nbaslik = \"Merhaba\\n\\\"Petek\\\"\"\ntek = 'ham\\nmetin'\n\n[veritabani.yedek]\nhata_ayikla = hayır\n"
    a = ay.ini_çöz(kaynak)

    doğrula(a.tam_al("", "surum") == 2, "Genel bölüm okunmalı.")
    doğrula(a.bölümler() == ["sunucu", "veritabani.yedek"], "Bölüm sırası korunmalı.")
    doğrula(a.al("sunucu", "adres") == "127.0.0.1", "Satır içi # yorumu temizlenmeli.")
    doğrula(a.tam_al("sunucu", "kapi") == 8080, "':' ayırıcısı ve tam_al çalışmalı.")
    doğrula(a.mantık_al("sunucu", "etkin") == doğru, "'evet' doğru çözülmeli.")
    doğrula(a.mantık_al("veritabani.yedek", "hata_ayikla") == yanlış, "'hayır' yanlış çözülmeli.")
    doğrula(yakın_mı(a.gerçek_al("sunucu", "oran"), 0.75), "gerçek_al çalışmalı.")
    doğrula(a.liste_al("sunucu", "etiketler") == ["web", "api", "yerel"], "liste_al kırparak bölmeli.")
    doğrula(a.al("sunucu", "baslik") == "Merhaba\n\"Petek\"", "Çift tırnak kaçışları çözülmeli.")
    doğrula(a.al("sunucu", "tek") == "ham\\nmetin", "Tek tırnak kaçışsız korunmalı.")
    doğrula(a.al("sunucu", "yok", "vars") == "vars", "Eksik anahtar varsayılanı döndürmeli.")
    doğrula(a.zorunlu_al("sunucu", "adres") == "127.0.0.1", "zorunlu_al mevcut anahtarı döndürmeli.")

    # Gidiş-dönüş (yaz -> tekrar çöz)
    dokum = ay.ini_yaz(a)
    geri = ay.ini_çöz(dokum)
    doğrula(geri.bölümler() == a.bölümler(), "Yazıp okuyunca bölüm sırası korunmalı.")
    doğrula(geri.al("sunucu", "baslik") == "Merhaba\n\"Petek\"", "Çok satırlı tırnaklı değer gidiş-dönüş korunmalı.")
    doğrula(geri.tam_al("sunucu", "kapi") == 8080, "Sayısal değer gidiş-dönüş korunmalı.")
    doğrula(geri.sil("sunucu", "tek") ve değil geri.var_mı("sunucu", "tek"), "sil anahtarı kaldırmalı.")

işlev test_ini_hatalari()
    doğrula(_hata_verir_mi(() => ay.ini_çöz("[kapanmamis")), "Kapanmamış bölüm başlığı hata vermeli.")
    doğrula(_hata_verir_mi(() => ay.ini_çöz("[]")), "Boş bölüm adı hata vermeli.")
    doğrula(_hata_verir_mi(() => ay.ini_çöz("ayiricisiz_satir")), "Ayırıcısız satır hata vermeli.")
    doğrula(_hata_verir_mi(() => ay.ini_çöz("a = \"kapanmamis")), "Kapanmamış tırnak hata vermeli.")
    a = ay.ini_çöz("[x]\nsayi = abc\nmantik = belki\n")
    doğrula(_hata_verir_mi(() => a.tam_al("x", "sayi")), "Geçersiz tam sayı hata vermeli.")
    doğrula(_hata_verir_mi(() => a.mantık_al("x", "mantik")), "Geçersiz mantıksal değer hata vermeli.")
    doğrula(_hata_verir_mi(() => a.zorunlu_al("x", "eksik")), "Eksik zorunlu anahtar hata vermeli.")

işlev test_env_coz_genislet_ve_yaz()
    kaynak = "# .env dosyası\nexport UYGULAMA=petek\nSURUM=1.2 # sürüm\nURL=\"https://${{UYGULAMA}}.dev/v$SURUM\"\nYEDEK=\"${{ORTAM_AD:-yerel}}\"\nDIS=\"${{DIS_KAPI}}\"\nKACIS=\"fiyat: \\$10\\nyeni\"\nTEK='ham ${{UYGULAMA}}'\nCOK=\"birinci\nikinci\"\n"
    e = ay.env_çöz(kaynak, doğru, {"DIS_KAPI": "9000"})

    doğrula(e["UYGULAMA"] == "petek", "export öneki çözülmeli.")
    doğrula(e["SURUM"] == "1.2", "Satır içi yorum temizlenmeli.")
    doğrula(e["URL"] == "https://petek.dev/v1.2", "${{VAR}} ve $VAR genişletilmeli.")
    doğrula(e["YEDEK"] == "yerel", "${{VAR:-varsayılan}} çalışmalı.")
    doğrula(e["DIS"] == "9000", "Dış ortam sözlüğü kullanılmalı.")
    doğrula(e["KACIS"] == "fiyat: $10\nyeni", "Kaçışlı $ ve \\n korunmalı.")
    doğrula(e["TEK"] == "ham ${{UYGULAMA}}", "Tek tırnak genişletilmemeli.")
    doğrula(e["COK"] == "birinci\nikinci", "Çok satırlı çift tırnak desteklenmeli.")

    # Gidiş-dönüş: $ ve # içeren değerler korunmalı
    yazilan = ay.env_yaz({"AD": "Petek Arı", "FIYAT": "$50 # net", "SATIR": "a\nb"})
    geri = ay.env_çöz(yazilan)
    doğrula(geri["AD"] == "Petek Arı" ve geri["FIYAT"] == "$50 # net" ve geri["SATIR"] == "a\nb", "env_yaz -> env_çöz birebir dönmeli.")

    doğrula(_hata_verir_mi(() => ay.env_çöz("1GECERSIZ=1")), "Rakamla başlayan anahtar reddedilmeli.")
    doğrula(_hata_verir_mi(() => ay.env_çöz("ESITLIK_YOK")), "Eşittirsiz satır reddedilmeli.")
