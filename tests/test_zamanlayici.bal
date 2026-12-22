kullan "zamanlayici" z olarak

işlev test_geri_sayim_tek_ve_tekrarli()
    g = z.GeriSayım(2.0)
    doğrula(değil g.bitti_mi(), "Yeni geri sayım bitmemiş olmalı.")
    doğrula(g.güncelle(0.5) == 0, "0.5 sn'de tetiklenmemeli.")
    doğrula(yakın_mı(g.oran(), 0.25), "Oran 0.25 olmalı.")
    doğrula(g.güncelle(1.5) == 1, "2.0 sn dolunca 1 kez tetiklenmeli.")
    doğrula(g.bitti_mi(), "Tek seferlik geri sayım bitmeli.")
    doğrula(g.güncelle(1.0) == 0, "Bitmiş geri sayım tekrar tetiklenmemeli.")

    g.sıfırla()
    doğrula(değil g.bitti_mi() ve yakın_mı(g.kalan_oran(), 1.0), "sıfırla() baştan başlatmalı.")

    t = z.GeriSayım(1.0, tekrarlı: doğru)
    doğrula(t.güncelle(2.5) == 2, "2.5 sn'de 1.0 sn'lik tekrarlı zamanlayıcı 2 kez tetiklenmeli.")
    doğrula(t.tetik_sayısı == 2, "tetik_sayısı 2 olmalı.")
    doğrula(yakın_mı(t.kalan, 0.5), "Kalan süre 0.5 olmalı.")
    t.durdur()
    doğrula(t.güncelle(5.0) == 0, "Durdurulmuş zamanlayıcı ilerlememeli.")
    t.devam_et()
    doğrula(t.güncelle(0.5) == 1, "Devam edince kalan 0.5 sn'de tetiklenmeli.")

işlev test_bekleme_suresi()
    b = z.BeklemeSüresi(1.3)
    doğrula(b.hazır_mı(), "Başlangıçta hazır olmalı.")
    doğrula(b.tüket(), "İlk tüket() doğru dönmeli.")
    doğrula(değil b.hazır_mı() ve değil b.tüket(), "Bekleme süresindeyken tekrar tüketilememeli.")
    b.güncelle(0.65)
    doğrula(yakın_mı(b.oran(), 0.5), "Yarı yolda oran 0.5 olmalı.")
    b.güncelle(1.0)
    doğrula(b.hazır_mı() ve b.kalan_süre() == 0.0, "Süre dolunca hazır olmalı.")
    b.tetikle()
    doğrula(değil b.hazır_mı(), "tetikle() doğrudan beklemeye sokmalı.")
    b.sıfırla()
    doğrula(b.hazır_mı(), "sıfırla() hemen hazır yapmalı.")

işlev test_tampon_sure_coyote_ve_buffer()
    coyote = z.TamponSüre(0.08)
    doğrula(değil coyote.etkin_mi() ve değil coyote.tüket(), "Başlangıçta etkin olmamalı.")
    coyote.işaretle()
    doğrula(coyote.etkin_mi(), "İşaretlenince etkin olmalı.")
    coyote.güncelle(0.05)
    doğrula(coyote.tüket(), "Pencere içindeyken tüket() doğru dönmeli.")
    doğrula(değil coyote.etkin_mi() ve değil coyote.tüket(), "Tüketilince kapanmalı.")

    coyote.işaretle()
    coyote.güncelle(0.10)
    doğrula(değil coyote.etkin_mi(), "Süre dolunca kendiliğinden kapanmalı.")

işlev test_ara_deger_ve_egriler()
    a = z.AraDeğer(10.0, 110.0, 2.0, "yumuşak_bitir")
    doğrula(yakın_mı(a.değer(), 10.0), "Başlangıç değeri 10 olmalı.")
    v = a.güncelle(1.0)
    doğrula(yakın_mı(v, 85.0), "yumuşak_bitir(0.5)=0.75 -> 10 + 75 = 85 olmalı.")
    doğrula(yakın_mı(a.güncelle(5.0), 110.0), "Hedef aşılmamalı.")
    doğrula(a.bitti_mi(), "Bitti bayrağı doğru olmalı.")

    a.ters_çevir()
    doğrula(yakın_mı(a.değer(), 110.0) ve yakın_mı(a.güncelle(2.0), 10.0), "ters_çevir() geri dönmeli.")

    # Bilinmeyen eğri hata vermeli
    değişken yakalandı = yanlış
    dene
        z.AraDeğer(0.0, 1.0, 1.0, "olmayan_egri")
    yakala h
        yakalandı = doğru
    doğrula(yakalandı, "Geçersiz eğri adı hata fırlatmalı.")
