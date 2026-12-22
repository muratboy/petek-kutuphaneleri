kullan "durum_makinesi" dm olarak

işlev test_durum_makinesi_akisi()
    m = dm.DurumMakinesi("menu", 4)
    m.olay_ekle("menu", "basla", "oyun")
    m.olay_ekle("oyun", "uyar", "uyari")
    m.olay_ekle("uyari", "toparla", "oyun")
    m.olay_ekle("uyari", "bitir", "oyun_sonu")
    m.olay_ekle_çoklu(["oyun", "uyari"], "duraklat", "duraklat")
    m.olay_ekle("duraklat", "devam", "oyun")
    m.olay_ekle("oyun_sonu", "yeniden", "oyun")

    doğrula(m.durumda_mı("menu"), "Başlangıç durumu menu olmalı.")
    doğrula(değil m.tetikle("uyar"), "Menüde uyar olayı geçersiz olmalı.")
    doğrula(m.tetikle("basla") ve m.durumda_mı("oyun"), "basla olayı oyun durumuna geçirmeli.")
    m.güncelle(1.25)
    doğrula(yakın_mı(m.durum_süresi, 1.25), "durum_süresi 1.25 olmalı.")

    m.tetikle_zorunlu("uyar")
    doğrula(m.durumda_mı("uyari") ve m.önceki == "oyun", "Önceki durum oyun olmalı.")
    doğrula(m.durum_süresi == 0.0, "Geçişte durum_süresi sıfırlanmalı.")
    doğrula(m.durumlardan_biri_mi(["oyun", "uyari"]), "uyari listede olmalı.")
    doğrula(m.izinli_olaylar() == ["bitir", "duraklat", "toparla"], "İzinli olaylar sıralı gelmeli.")

    m.tetikle_zorunlu("toparla")
    m.tetikle_zorunlu("duraklat")
    m.tetikle_zorunlu("devam")
    doğrula(uzunluk(m.geçmiş) == 4, "Geçmiş 4 ile sınırlı kalmalı.")
    doğrula(m.geçmiş == ["uyari", "oyun", "duraklat", "oyun"], "Son 4 durum geçmişte olmalı.")
    doğrula(m.geçiş_sayısı == 5, "5 geçiş sayılmalı.")

    doğrula(sırala(m.erişilebilir()) == ["duraklat", "menu", "oyun", "oyun_sonu", "uyari"], "Tüm durumlar erişilebilir olmalı.")
    doğrula(m.çıkmazlar() == [], "Döngülü akışta çıkmaz olmamalı.")

    m.sıfırla()
    doğrula(m.durumda_mı("menu") ve m.geçiş_sayısı == 0 ve m.geçmiş == ["menu"], "sıfırla() başa döndürmeli.")

işlev test_dogrudan_gecis_ve_hata()
    m = dm.DurumMakinesi("bekle")
    m.izin_ekle("bekle", "saldiri")
    m.izin_ekle("saldiri", "yenildi")
    doğrula(m.geçebilir_mi("saldiri") ve değil m.geçebilir_mi("yenildi"), "Yalnız izinli hedefe geçilebilmeli.")
    doğrula(m.geç("saldiri") ve m.durumda_mı("saldiri"), "Doğrudan geçiş çalışmalı.")
    doğrula(m.çıkmazlar() == ["yenildi"], "yenildi çıkmaz (bitiş) durumu olmalı.")

    değişken yakalandı = yanlış
    dene
        m.geç_zorunlu("bekle")
    yakala h
        yakalandı = doğru
    doğrula(yakalandı, "İzinsiz geç_zorunlu hata fırlatmalı.")

    yakalandı = yanlış
    dene
        m.tetikle_zorunlu("yok")
    yakala h
        yakalandı = doğru
    doğrula(yakalandı, "Geçersiz tetikle_zorunlu hata fırlatmalı.")

işlev test_durum_yigini()
    y = dm.DurumYığını("ana_menu")
    doğrula(y.üst() == "ana_menu" ve y.derinlik() == 1, "Başlangıç elemanı üstte olmalı.")
    y.aç("oyun")
    y.aç("ayarlar")
    doğrula(y.üst() == "ayarlar" ve y.içeriyor_mu("oyun"), "Üst eleman ayarlar olmalı.")
    doğrula(y.kapat() == "ayarlar" ve y.üst() == "oyun", "kapat() üst ekranı döndürmeli.")
    y.değiştir("magaza")
    doğrula(y.liste() == ["ana_menu", "magaza"], "değiştir() üst elemanı yenilemeli.")
    y.temizle()
    doğrula(y.boş_mu() ve y.üst() == "", "temizle() yığını boşaltmalı.")
