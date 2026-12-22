kullan "komut_satiri" ks olarak

işlev test_ayristirma_ve_tipler()
    ay = ks.Ayrıştırıcı("rapor", "Veri analizi")
    ay.konumsal_ekle("girdi", zorunlu: doğru, açıklama: "CSV yolu")
    ay.konumsal_ekle("cikti", varsayılan: "rapor.txt", zorunlu: yanlış, açıklama: "Çıktı yolu")
    ay.seçenek_ekle("tohum", kısa: "t", varsayılan: "42", açıklama: "Rastgele tohum")
    ay.seçenek_ekle("hiz", varsayılan: "1.0", açıklama: "Hız çarpanı")
    ay.bayrak_ekle("ayrıntılı", kısa: "v", açıklama: "Ayrıntılı günlük")
    ay.bayrak_ekle("sessiz", kısa: "q", açıklama: "Sessiz kip")

    s = ay.ayrıştır(["-vq", "--tohum=99", "--hiz", "1.5", "veri.csv"])
    doğrula(değil s.yardım_istendi, "Yardım istenmedi.")
    doğrula(s.bayrak_mı("ayrıntılı") ve s.bayrak_mı("sessiz"), "Birleşik kısa bayraklar (-vq) açılmalı.")
    doğrula(s.tam_seçenek("tohum") == 99 ve yakın_mı(s.gerçek_seçenek("hiz"), 1.5), "Sayısal seçenek dönüşümü yanlış.")
    doğrula(s.konumsal_al("girdi") == "veri.csv" ve s.konumsal_al("cikti") == "rapor.txt", "Konumsal argümanlar yanlış.")

    # -- ayracı sonrası tireli değer konumsal sayılmalı
    s2 = ay.ayrıştır(["--", "-garip.csv"])
    doğrula(s2.konumsal_al("girdi") == "-garip.csv", "'--' sonrası tireli ad konumsal olmalı.")

işlev test_yardim_bolme_ve_hatalar()
    ay = ks.Ayrıştırıcı("arac", "Açıklama")
    ay.seçenek_ekle("anahtar", kısa: "k", zorunlu: doğru, açıklama: "Zorunlu anahtar")
    s = ay.ayrıştır(["--yardım"])
    doğrula(s.yardım_istendi, "--yardım bayrağı tanınmalı.")
    yardim = ay.yardım_metni()
    doğrula(içerir_mi(yardim, "Kullanım: arac") ve içerir_mi(yardim, "-k, --anahtar <değer>"), "Yardım metni eksik.")

    değişken eksik_hata = yanlış
    dene:
        ay.ayrıştır([])
    yakala hata:
        eksik_hata = doğru
    doğrula(eksik_hata, "Zorunlu seçenek eksikse hata fırlatmalı.")

    değişken bilinmeyen_hata = yanlış
    dene:
        ay.ayrıştır(["--yok"])
    yakala hata:
        bilinmeyen_hata = doğru
    doğrula(bilinmeyen_hata, "Bilinmeyen seçenek hata fırlatmalı.")

    parcalar = ks.komut_satırını_böl("arac --ad \"İstanbul Raporu\" -t 7")
    doğrula(parcalar == ["arac", "--ad", "İstanbul Raporu", "-t", "7"], "Tırnaklı bölme yanlış.")
