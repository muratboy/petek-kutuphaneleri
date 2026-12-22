kullan "veri_yapilari" vy olarak

işlev test_yigin_ve_kuyruk()
    y = vy.Yığın()
    doğrula(y.boş_mu(), "Yeni yığın boş olmalı.")
    y.koy("a")
    y.koy("b")
    y.koy("c")
    doğrula(y.bak() == "c" ve y.boyut() == 3, "Yığın üstü 'c' olmalı.")
    doğrula(y.al() == "c" ve y.al() == "b" ve y.al() == "a", "LIFO sırası korunmalı.")

    k = vy.Kuyruk()
    1 .. 40 arası her i için
        k.ekle(i)
    doğrula(k.bak() == 1 ve k.boyut() == 40, "Kuyruk başı 1 olmalı.")
    değişken ilk_bes = [k.al(), k.al(), k.al(), k.al(), k.al()]
    doğrula(ilk_bes == [1, 2, 3, 4, 5], "FIFO sırası korunmalı.")
    # Sıkıştırma eşiğini (32) geçerek bellek küçültme yolunu da sına
    1 .. 30 arası her i için
        k.al()
    doğrula(k.liste() == [36, 37, 38, 39, 40], "Sıkıştırma sonrası kalan öğeler doğru olmalı.")

işlev test_halka_tampon()
    h = vy.HalkaTampon(3)
    h.ekle(10)
    h.ekle(20)
    doğrula(değil h.dolu_mu() ve h.en_eski() == 10 ve h.en_yeni() == 20, "Dolmadan önceki uçlar doğru olmalı.")
    h.ekle(30)
    doğrula(h.dolu_mu() ve h.liste() == [10, 20, 30], "Tam dolunca liste [10, 20, 30] olmalı.")
    h.ekle(40)
    h.ekle(50)
    doğrula(h.liste() == [30, 40, 50], "Taşan öğeler en eskiyi ezmeli.")
    doğrula(h.en_eski() == 30 ve h.en_yeni() == 50, "Döngü sonrası en_eski/en_yeni doğru olmalı.")

işlev test_oncelik_kuyrugu()
    pk = vy.ÖncelikKuyruğu()
    pk.ekle(5.0, "son")
    pk.ekle(1.0, "ilk_a")
    pk.ekle(1.0, "ilk_b")
    pk.ekle(2.5, "orta")
    doğrula(pk.en_küçük_öncelik() == 1.0 ve pk.bak() == "ilk_a", "En küçük öncelikli ve ilk eklenen başta olmalı.")
    sıralı = [pk.al(), pk.al(), pk.al(), pk.al()]
    doğrula(sıralı == ["ilk_a", "ilk_b", "orta", "son"], "Öncelik kuyruğu kararlı (FIFO) artan sırada dönmeli.")

işlev test_onek_agaci_turkce()
    agac = vy.ÖnekAğacı()
    her k içinde ["kedi", "kedicik", "kelebek", "köpek", "köprü", "kedi"]
        agac.ekle(k)
    doğrula(agac.kelime_sayısı() == 5, "Yinelenen kelime iki kez sayılmamalı.")
    doğrula(agac.var_mı("kedi") ve değil agac.var_mı("ked"), "Tam kelime ve önek ayrımı doğru olmalı.")
    doğrula(agac.önek_var_mı("ked") ve değil agac.önek_var_mı("kus"), "önek_var_mı doğru olmalı.")
    doğrula(agac.önekle_başlayanlar("ked") == ["kedi", "kedicik"], "Önek tamamlaması sıralı dönmeli.")
    doğrula(agac.önekle_başlayanlar("k", 2) == ["kedi", "kedicik"], "en_fazla sınırı çalışmalı.")
    doğrula(agac.önekle_başlayanlar("kö") == ["köpek", "köprü"], "Türkçe ö ile başlayanlar doğru dönmeli.")
