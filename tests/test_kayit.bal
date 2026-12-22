kullan "kayit" ky olarak

işlev test_kayit_gidis_donus_ve_kacis()
    k = ky.Kayıt(2)
    k.koy_metin("kullanici", "Ada=Yılmaz\nSatır2\\Son")
    k.koy_metin("surum", "kullanici_alani")
    k.koy_tam("puan", 1450)
    k.koy_tam("eksi", -25)
    k.koy_gerçek("ses_duzeyi", 0.75)
    k.koy_mantık("muzik", doğru)
    k.koy_mantık("titresim", yanlış)
    k.koy_liste("etiketler", ["ilk_tur", "a|b", "c\\d", ""])
    k.koy_liste("bos_liste", [])

    döküm = k.metne_dök()
    geri = ky.metinden_yükle(döküm, sağlama_zorunlu: doğru)

    doğrula(geri.sürüm == 2, "Sürüm 2 korunmalı.")
    doğrula(geri.metin_al("kullanici") == "Ada=Yılmaz\nSatır2\\Son", "Kaçış karakterleri korunmalı.")
    doğrula(geri.metin_al("surum") == "kullanici_alani", "surum adlı kullanıcı anahtarı çakışmamalı.")
    doğrula(geri.tam_al("puan") == 1450 ve geri.tam_al("eksi") == -25, "Tam sayılar korunmalı.")
    doğrula(yakın_mı(geri.gerçek_al("ses_duzeyi"), 0.75), "Gerçek sayı korunmalı.")
    doğrula(geri.mantık_al("muzik") == doğru ve geri.mantık_al("titresim") == yanlış, "Mantık değerleri korunmalı.")
    doğrula(geri.liste_al("etiketler") == ["ilk_tur", "a|b", "c\\d", ""], "Liste kaçışları korunmalı.")
    doğrula(geri.liste_al("bos_liste") == [], "Boş liste korunmalı.")
    doğrula(geri.tam_al("olmayan", 99) == 99, "Varsayılan değer dönmeli.")

işlev test_saglama_bozulma_tespiti()
    k = ky.Kayıt(1)
    k.koy_tam("seviye", 5)
    döküm = k.metne_dök(doğru)
    bozuk = değiştir(döküm, "v.seviye=5", "v.seviye=999")

    değişken yakalandı = yanlış
    dene
        ky.metinden_yükle(bozuk, doğru)
    yakala h
        yakalandı = doğru
    doğrula(yakalandı, "Değiştirilmiş kayıt sağlama kodu hatası vermeli.")

    saglamasiz = k.metne_dök(yanlış)
    yakalandı = yanlış
    dene
        ky.metinden_yükle(saglamasiz, doğru)
    yakala h
        yakalandı = doğru
    doğrula(yakalandı, "sağlama_zorunlu iken sağlama kodu eksikse hata vermeli.")

işlev test_sayac_rekor_ve_surum_yukseltme()
    k = ky.Kayıt(1)
    k.koy_tam("puan", 350)
    doğrula(k.sayı_ekle("puan", 150) == 500, "sayı_ekle toplamı 500 olmalı.")
    doğrula(k.en_büyük_güncelle("rekor", 1200) == doğru, "İlk rekor güncellenmeli.")
    doğrula(k.en_büyük_güncelle("rekor", 900) == yanlış, "Daha düşük değer rekoru değiştirmemeli.")
    doğrula(k.en_büyük_güncelle("rekor", 1800) == doğru, "Daha yüksek değer rekoru güncellemeli.")
    doğrula(k.tam_al("rekor") == 1800, "Son rekor 1800 olmalı.")

    işlev yukselt(hedef, mevcut_surum)
        eğer mevcut_surum == 1 ise
            # v1 -> v2: her 100 puan için 1 seviye hesapla
            hedef.koy_tam("seviye", hedef.tam_al("puan") // 100)
        değilse eğer mevcut_surum == 2 ise
            # v2 -> v3: varsayılan tema ekle
            hedef.koy_metin("tema", "koyu")

    ky.sürüm_yükselt(k, 3, yukselt)
    doğrula(k.sürüm == 3, "Sürüm 3 olmalı.")
    doğrula(k.tam_al("seviye") == 5, "v1->v2 dönüşümü 5 seviye üretmeli.")
    doğrula(k.metin_al("tema") == "koyu", "v2->v3 dönüşümü tema eklemeli.")

    doğrula(k.sil("tema") ve değil k.var_mı("tema"), "sil() anahtarı kaldırmalı.")

işlev test_dosya_kaydet_ve_guvenli_yukle()
    yol = ".petek_kayit_sinav.gecici"
    k = ky.Kayıt(1)
    k.koy_tam("puan", 4200)
    k.koy_metin("ad", "Kuzey Yıldızı")
    k.dosyaya_kaydet(yol)

    okunan = ky.dosyadan_yükle(yol, doğru)
    doğrula(okunan.tam_al("puan") == 4200 ve okunan.metin_al("ad") == "Kuzey Yıldızı", "Dosyadan yükleme eşleşmeli.")

    # Dosya bozulursa güvenli_dosyadan_yükle temiz kayıt döndürmeli
    dosya_yaz(yol, "bozuk içerik")
    temiz = ky.güvenli_dosyadan_yükle(yol, 2)
    doğrula(temiz.sürüm == 2 ve temiz.tam_al("puan", 0) == 0, "Bozuk dosyada güvenli yükleme temiz kayıt vermeli.")

    dosya_sil(yol)
    yok_temiz = ky.güvenli_dosyadan_yükle(yol, 3)
    doğrula(yok_temiz.sürüm == 3, "Olmayan dosyada güvenli yükleme temiz kayıt vermeli.")
