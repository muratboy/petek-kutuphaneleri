# zamanlayici — Geri sayım, bekleme süresi (cooldown), giriş tamponu ve ara değer (tween) eğrileri

işlev _birim_sınırla(t)
    eğer t <= 0.0 ise
        döndür 0.0
    eğer t >= 1.0 ise
        döndür 1.0
    döndür t + 0.0

işlev doğrusal(t)
    döndür _birim_sınırla(t)
örnekler:
    doğrusal(-0.5) == 0.0
    doğrusal(0.5) == 0.5
    doğrusal(1.5) == 1.0

işlev yumuşak_başla(t)
    değişken u = _birim_sınırla(t)
    döndür u * u
örnekler:
    yumuşak_başla(0.0) == 0.0
    yumuşak_başla(0.5) == 0.25
    yumuşak_başla(1.0) == 1.0

işlev yumuşak_bitir(t)
    değişken u = _birim_sınırla(t)
    döndür 1.0 - (1.0 - u) * (1.0 - u)
örnekler:
    yumuşak_bitir(0.0) == 0.0
    yumuşak_bitir(0.5) == 0.75
    yumuşak_bitir(1.0) == 1.0

işlev yumuşak_geçiş(t)
    değişken u = _birim_sınırla(t)
    döndür u * u * (3.0 - 2.0 * u)
örnekler:
    yumuşak_geçiş(0.0) == 0.0
    yumuşak_geçiş(0.5) == 0.5
    yumuşak_geçiş(1.0) == 1.0

işlev yay_çıkış(t)
    değişken u = _birim_sınırla(t) - 1.0
    sabit c1 = 1.70158
    sabit c3 = 2.70158
    döndür 1.0 + c3 * u * u * u + c1 * u * u
örnekler:
    yakın_mı(yay_çıkış(0.0), 0.0)
    yakın_mı(yay_çıkış(1.0), 1.0)
    yay_çıkış(0.7) > 1.0

işlev sekme_çıkış(t)
    değişken u = _birim_sınırla(t)
    sabit n1 = 7.5625
    sabit d1 = 2.75
    eğer u < 1.0 / d1 ise
        döndür n1 * u * u
    değilse eğer u < 2.0 / d1 ise
        değişken x = u - 1.5 / d1
        döndür n1 * x * x + 0.75
    değilse eğer u < 2.5 / d1 ise
        değişken x = u - 2.25 / d1
        döndür n1 * x * x + 0.9375
    değilse
        değişken x = u - 2.625 / d1
        döndür n1 * x * x + 0.984375
örnekler:
    yakın_mı(sekme_çıkış(0.0), 0.0)
    yakın_mı(sekme_çıkış(1.0), 1.0)

işlev eğri_uygula(ad, t)
    eğer ad == "doğrusal" ise
        döndür doğrusal(t)
    eğer ad == "yumuşak_başla" ise
        döndür yumuşak_başla(t)
    eğer ad == "yumuşak_bitir" ise
        döndür yumuşak_bitir(t)
    eğer ad == "yumuşak_geçiş" ise
        döndür yumuşak_geçiş(t)
    eğer ad == "yay_çıkış" ise
        döndür yay_çıkış(t)
    eğer ad == "sekme_çıkış" ise
        döndür sekme_çıkış(t)
    hata_fırlat("Bilinmeyen eğri adı: {ad}")
örnekler:
    eğri_uygula("doğrusal", 0.5) == 0.5
    eğri_uygula("yumuşak_başla", 0.5) == 0.25

kalıp GeriSayım:
    süre = 1.0
    kalan = 1.0
    tekrarlı = yanlış
    etkin = doğru
    tetik_sayısı = 0

    işlev kur(süre, tekrarlı = yanlış, hemen_başla = doğru)
        eğer süre <= 0 ise
            hata_fırlat("GeriSayım süresi sıfırdan büyük olmalı.")
        bu.süre = süre + 0.0
        bu.kalan = süre + 0.0
        bu.tekrarlı = tekrarlı
        bu.etkin = hemen_başla
        bu.tetik_sayısı = 0

    işlev durdur()
        bu.etkin = yanlış

    işlev devam_et()
        bu.etkin = doğru

    işlev sıfırla()
        bu.kalan = bu.süre
        bu.etkin = doğru

    işlev bitti_mi()
        döndür değil bu.tekrarlı ve bu.kalan <= 0.0

    işlev kalan_oran()
        eğer bu.süre <= 0.0 ise
            döndür 0.0
        döndür _birim_sınırla(bu.kalan / bu.süre)

    işlev oran()
        döndür 1.0 - bu.kalan_oran()

    işlev güncelle(dt)
        eğer dt < 0 ise
            hata_fırlat("Zaman adımı (dt) negatif olamaz.")
        eğer değil bu.etkin ise
            döndür 0
        eğer değil bu.tekrarlı ve bu.kalan <= 0.0 ise
            döndür 0
        bu.kalan -= dt
        değişken tetik = 0
        eğer bu.tekrarlı ise
            bu.kalan <= 0.0 iken
                bu.kalan += bu.süre
                tetik += 1
                bu.tetik_sayısı += 1
        değilse eğer bu.kalan <= 0.0 ise
            bu.kalan = 0.0
            bu.etkin = yanlış
            tetik = 1
            bu.tetik_sayısı += 1
        döndür tetik

kalıp BeklemeSüresi:
    süre = 1.0
    kalan = 0.0

    işlev kur(süre)
        eğer süre < 0 ise
            hata_fırlat("Bekleme süresi negatif olamaz.")
        bu.süre = süre + 0.0
        bu.kalan = 0.0

    işlev hazır_mı()
        döndür bu.kalan <= 0.0

    işlev tüket()
        eğer bu.kalan > 0.0 ise
            döndür yanlış
        bu.kalan = bu.süre
        döndür doğru

    işlev tetikle()
        bu.kalan = bu.süre

    işlev güncelle(dt)
        eğer dt < 0 ise
            hata_fırlat("Zaman adımı (dt) negatif olamaz.")
        eğer bu.kalan > 0.0 ise
            bu.kalan -= dt
            eğer bu.kalan < 0.0 ise
                bu.kalan = 0.0

    işlev kalan_süre()
        döndür bu.kalan

    işlev oran()
        eğer bu.süre <= 0.0 ise
            döndür 1.0
        döndür 1.0 - _birim_sınırla(bu.kalan / bu.süre)

    işlev sıfırla()
        bu.kalan = 0.0

kalıp TamponSüre:
    pencere = 0.1
    kalan = 0.0

    işlev kur(pencere)
        eğer pencere <= 0 ise
            hata_fırlat("Tampon penceresi sıfırdan büyük olmalı.")
        bu.pencere = pencere + 0.0
        bu.kalan = 0.0

    işlev işaretle()
        bu.kalan = bu.pencere

    işlev etkin_mi()
        döndür bu.kalan > 0.0

    işlev tüket()
        eğer bu.kalan > 0.0 ise
            bu.kalan = 0.0
            döndür doğru
        döndür yanlış

    işlev güncelle(dt)
        eğer dt < 0 ise
            hata_fırlat("Zaman adımı (dt) negatif olamaz.")
        eğer bu.kalan > 0.0 ise
            bu.kalan -= dt
            eğer bu.kalan < 0.0 ise
                bu.kalan = 0.0

    işlev temizle()
        bu.kalan = 0.0

kalıp AraDeğer:
    başlangıç = 0.0
    hedef = 1.0
    süre = 1.0
    geçen = 0.0
    eğri = "yumuşak_geçiş"

    işlev kur(başlangıç, hedef, süre, eğri = "yumuşak_geçiş")
        eğer süre <= 0 ise
            hata_fırlat("AraDeğer süresi sıfırdan büyük olmalı.")
        # Eğri adını baştan doğrula
        eğri_uygula(eğri, 0.0)
        bu.başlangıç = başlangıç + 0.0
        bu.hedef = hedef + 0.0
        bu.süre = süre + 0.0
        bu.geçen = 0.0
        bu.eğri = eğri

    işlev oran()
        döndür _birim_sınırla(bu.geçen / bu.süre)

    işlev bitti_mi()
        döndür bu.geçen >= bu.süre

    işlev değer()
        değişken k = eğri_uygula(bu.eğri, bu.oran())
        döndür bu.başlangıç + (bu.hedef - bu.başlangıç) * k

    işlev güncelle(dt)
        eğer dt < 0 ise
            hata_fırlat("Zaman adımı (dt) negatif olamaz.")
        bu.geçen += dt
        eğer bu.geçen > bu.süre ise
            bu.geçen = bu.süre
        döndür bu.değer()

    işlev sıfırla()
        bu.geçen = 0.0

    işlev ters_çevir()
        değişken eski_bas = bu.başlangıç
        bu.başlangıç = bu.hedef
        bu.hedef = eski_bas
        bu.geçen = 0.0
