kullan "olay_veriyolu" ov olarak

değişken _kayitlar = []

işlev _ekle_a(veri)
    _kayitlar.ekle("A:" + veri)

işlev _ekle_b(veri)
    _kayitlar.ekle("B:" + veri)

işlev _ekle_joker(veri)
    _kayitlar.ekle("*:" + veri)

işlev test_abone_ol_yayinla_ve_iptal()
    temizlen(_kayitlar)
    hat = ov.OlayVeriyolu(4)
    id_a = hat.abone_ol("puan", _ekle_a)
    id_b = hat.bir_kez("puan", _ekle_b)
    hat.abone_ol("*", _ekle_joker)

    doğrula(hat.dinleyici_sayısı("puan") == 3, "puan için 3 dinleyici (2 doğrudan + 1 joker) olmalı.")
    c1 = hat.yayınla("puan", "10")
    doğrula(c1 == 3, "İlk yayında 3 dinleyici çağrılmalı.")
    doğrula(_kayitlar == ["A:10", "B:10", "*:10"], "Sıra ve içerik doğru olmalı.")

    # Tek seferlik dinleyici (B) ikinci yayında düşmüş olmalı
    c2 = hat.yayınla("puan", "20")
    doğrula(c2 == 2, "İkinci yayında 2 dinleyici çağrılmalı.")
    doğrula(_kayitlar == ["A:10", "B:10", "*:10", "A:20", "*:20"], "B tekrar çağrılmamalı.")

    doğrula(hat.abonelik_iptal(id_a), "id_a iptali doğru dönmeli.")
    doğrula(değil hat.abonelik_iptal(id_b), "Zaten düşmüş tek seferlik id_b iptali yanlış dönmeli.")
    doğrula(hat.yayınla("puan", "30") == 1, "Yalnız joker dinleyici kalmalı.")
    doğrula(hat.yayın_sayısı == 3, "3 yayın sayılmalı.")

işlev test_kuyruk_ve_gecmis_siniri()
    temizlen(_kayitlar)
    hat = ov.OlayVeriyolu(2)
    hat.abone_ol("adim", _ekle_a)
    hat.kuyruğa_al("adim", "1")
    hat.kuyruğa_al("adim", "2")
    hat.kuyruğa_al("adim", "3")
    doğrula(hat.bekleyen_sayısı() == 3, "Kuyrukta 3 olay beklemeli.")
    doğrula(hat.kuyruğu_işle() == 3, "3 olay işlenmeli.")
    doğrula(hat.bekleyen_sayısı() == 0, "Kuyruk boşalmalı.")
    doğrula(_kayitlar == ["A:1", "A:2", "A:3"], "Kuyruk FIFO sırasıyla işlenmeli.")
    doğrula(hat.geçmiş == [["adim", "2"], ["adim", "3"]], "Geçmiş son 2 olayla sınırlı kalmalı.")

    hat.tümünü_temizle()
    doğrula(hat.dinleyici_sayısı("adim") == 0, "tümünü_temizle() tüm dinleyicileri kaldırmalı.")
