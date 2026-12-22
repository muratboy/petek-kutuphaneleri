# fizik2d — 2B vektör, eksene hizalı çarpışma kutusu (AABB) ve sonsuz koşu fiziği

işlev sınırla(değer, alt, üst)
    eğer alt > üst ise
        hata_fırlat("Alt sınır üst sınırdan büyük olamaz.")
    eğer değer < alt ise
        döndür alt
    eğer değer > üst ise
        döndür üst
    döndür değer
örnekler:
    sınırla(5, 0, 10) == 5
    sınırla(-3, 0, 10) == 0
    sınırla(15, 0, 10) == 10

işlev geçiş(a, b, t)
    döndür a + (b - a) * t
örnekler:
    geçiş(0.0, 100.0, 0.25) == 25.0
    geçiş(10.0, 20.0, 0.5) == 15.0

işlev ters_geçiş(a, b, değer)
    eğer a == b ise
        döndür 0.0
    döndür (değer - a) / (b - a)
örnekler:
    ters_geçiş(10.0, 20.0, 15.0) == 0.5
    ters_geçiş(5.0, 5.0, 5.0) == 0.0

işlev yeniden_eşle(değer, a1, b1, a2, b2)
    değişken t = ters_geçiş(a1, b1, değer)
    döndür geçiş(a2, b2, t)
örnekler:
    yeniden_eşle(5.0, 0.0, 10.0, 100.0, 200.0) == 150.0

işlev yaklaş(mevcut, hedef, en_fazla)
    değişken fark = hedef - mevcut
    eğer mutlak(fark) <= en_fazla ise
        döndür hedef
    eğer fark > 0 ise
        döndür mevcut + en_fazla
    döndür mevcut - en_fazla
örnekler:
    yaklaş(0.0, 10.0, 3.0) == 3.0
    yaklaş(8.0, 10.0, 5.0) == 10.0
    yaklaş(10.0, 2.0, 3.0) == 7.0

kalıp Vektör:
    x = 0.0
    y = 0.0

    işlev kur(x = 0.0, y = 0.0)
        bu.x = x + 0.0
        bu.y = y + 0.0

    işlev topla(diğer)
        döndür Vektör(bu.x + diğer.x, bu.y + diğer.y)

    işlev çıkar(diğer)
        döndür Vektör(bu.x - diğer.x, bu.y - diğer.y)

    işlev ölçekle(k)
        döndür Vektör(bu.x * k, bu.y * k)

    işlev nokta(diğer)
        döndür bu.x * diğer.x + bu.y * diğer.y

    işlev çapraz(diğer)
        döndür bu.x * diğer.y - bu.y * diğer.x

    işlev uzunluk_kare()
        döndür bu.x * bu.x + bu.y * bu.y

    işlev uzunluk()
        döndür karekök(bu.x * bu.x + bu.y * bu.y)

    işlev mesafe(diğer)
        değişken dx = bu.x - diğer.x
        değişken dy = bu.y - diğer.y
        döndür karekök(dx * dx + dy * dy)

    işlev birim()
        değişken u = bu.uzunluk()
        eğer u == 0.0 ise
            döndür Vektör(0.0, 0.0)
        döndür Vektör(bu.x / u, bu.y / u)

    işlev geçiş(hedef, t)
        döndür Vektör(bu.x + (hedef.x - bu.x) * t, bu.y + (hedef.y - bu.y) * t)

    işlev döndür_açı(derece)
        değişken c = kosinüs(derece)
        değişken s = sinüs(derece)
        döndür Vektör(bu.x * c - bu.y * s, bu.x * s + bu.y * c)

kalıp Kutu:
    x0 = 0.0
    y0 = 0.0
    x1 = 0.0
    y1 = 0.0

    işlev kur(x0 = 0.0, y0 = 0.0, x1 = 0.0, y1 = 0.0)
        bu.x0 = x0 + 0.0
        bu.y0 = y0 + 0.0
        bu.x1 = x1 + 0.0
        bu.y1 = y1 + 0.0

    işlev genişlik()
        döndür bu.x1 - bu.x0

    işlev yükseklik()
        döndür bu.y1 - bu.y0

    işlev alan()
        değişken g = bu.x1 - bu.x0
        değişken y = bu.y1 - bu.y0
        eğer g <= 0.0 veya y <= 0.0 ise
            döndür 0.0
        döndür g * y

    işlev merkez_x()
        döndür (bu.x0 + bu.x1) / 2.0

    işlev merkez_y()
        döndür (bu.y0 + bu.y1) / 2.0

    işlev merkez()
        döndür Vektör((bu.x0 + bu.x1) / 2.0, (bu.y0 + bu.y1) / 2.0)

    işlev kesişir_mi(diğer)
        döndür bu.x0 < diğer.x1 ve bu.x1 > diğer.x0 ve bu.y0 < diğer.y1 ve bu.y1 > diğer.y0

    işlev içerir_nokta_mı(x, y)
        döndür x >= bu.x0 ve x <= bu.x1 ve y >= bu.y0 ve y <= bu.y1

    işlev taşı(dx, dy)
        döndür Kutu(bu.x0 + dx, bu.y0 + dy, bu.x1 + dx, bu.y1 + dy)

    işlev genişlet(pay)
        döndür Kutu(bu.x0 - pay, bu.y0 - pay, bu.x1 + pay, bu.y1 + pay)

    işlev kesişim_alanı(diğer)
        değişken ix0 = bu.x0 > diğer.x0 ise bu.x0 yoksa diğer.x0
        değişken iy0 = bu.y0 > diğer.y0 ise bu.y0 yoksa diğer.y0
        değişken ix1 = bu.x1 < diğer.x1 ise bu.x1 yoksa diğer.x1
        değişken iy1 = bu.y1 < diğer.y1 ise bu.y1 yoksa diğer.y1
        eğer ix1 <= ix0 veya iy1 <= iy0 ise
            döndür 0.0
        döndür (ix1 - ix0) * (iy1 - iy0)

    işlev birleşim(diğer)
        değişken bx0 = bu.x0 < diğer.x0 ise bu.x0 yoksa diğer.x0
        değişken by0 = bu.y0 < diğer.y0 ise bu.y0 yoksa diğer.y0
        değişken bx1 = bu.x1 > diğer.x1 ise bu.x1 yoksa diğer.x1
        değişken by1 = bu.y1 > diğer.y1 ise bu.y1 yoksa diğer.y1
        döndür Kutu(bx0, by0, bx1, by1)

    işlev kıl_payı_mı(diğer, pay)
        eğer bu.kesişir_mi(diğer) ise
            döndür yanlış
        döndür bu.genişlet(pay).kesişir_mi(diğer)

kalıp KoşucuFizik:
    zemin_y = 860.0
    yer_payı = 8.0
    yerçekimi = 4500.0
    zıplama_hızı = 1750.0
    çift_zıplama_hızı = 1500.0
    ayakta_x0 = -52.0
    ayakta_x1 = 52.0
    ayakta_y0 = -228.0
    ayakta_y1 = -8.0
    kayma_x0 = -72.0
    kayma_x1 = 72.0
    kayma_y0 = -122.0
    kayma_y1 = -8.0

    işlev ayakta_kutu(x, y = 0.0)
        döndür Kutu(x + bu.ayakta_x0, bu.zemin_y + y + bu.ayakta_y0, x + bu.ayakta_x1, bu.zemin_y + y + bu.ayakta_y1)

    işlev kayma_kutu(x, y = 0.0)
        döndür Kutu(x + bu.kayma_x0, bu.zemin_y + y + bu.kayma_y0, x + bu.kayma_x1, bu.zemin_y + y + bu.kayma_y1)

    işlev tepe_yüksekliği()
        döndür (bu.zıplama_hızı * bu.zıplama_hızı) / (2.0 * bu.yerçekimi)

    işlev havada_süre()
        döndür (2.0 * bu.zıplama_hızı) / bu.yerçekimi

    işlev engel_kutusu(cx, w, h, a, b, c, e, asılı_mı = yanlış, uç_y = 690.0, yükselme = 0.0)
        değişken yük = yükselme > 0.0 ise yükselme yoksa (h + 0.0)
        değişken üst = asılı_mı ise (uç_y - h) yoksa (bu.zemin_y + bu.yer_payı - yük)
        değişken sol = cx - w / 2.0
        döndür Kutu(sol + a * w, üst + c * yük, sol + b * w, üst + e * yük)

    işlev zıplayarak_geçer_mi(engel, hız, mesafe, çift = yanlış, adım = 480)
        değişken x = engel.x0 - mesafe - bu.ayakta_x1
        değişken y = 0.0
        değişken vy = -bu.zıplama_hızı
        değişken kullanıldı = yanlış
        değişken dt = 1.0 / adım
        değişken t = 0.0
        t < 2.5 iken
            eğer çift ve değil kullanıldı ve vy >= 0.0 ise
                vy = -bu.çift_zıplama_hızı
                kullanıldı = doğru
            vy += bu.yerçekimi * dt
            y += vy * dt
            eğer y > 0.0 ise
                y = 0.0
            x += hız * dt
            değişken hx0 = x + bu.ayakta_x0
            değişken hx1 = x + bu.ayakta_x1
            değişken hy0 = bu.zemin_y + y + bu.ayakta_y0
            değişken hy1 = bu.zemin_y + y + bu.ayakta_y1
            eğer hx0 < engel.x1 ve hx1 > engel.x0 ve hy0 < engel.y1 ve hy1 > engel.y0 ise
                döndür yanlış
            eğer hx0 > engel.x1 + 20.0 ise
                döndür doğru
            t += dt
        döndür doğru

    işlev zıplama_penceresi_ms(engel, hız, çift = yanlış, en_fazla_mesafe = 900)
        değişken alt = -1
        değişken üst = -1
        değişken g = 0
        g <= en_fazla_mesafe iken
            eğer bu.zıplayarak_geçer_mi(engel, hız, g + 0.0, çift) ise
                eğer alt < 0 ise
                    alt = g
                üst = g
            g += 1
        eğer alt < 0 ise
            döndür 0
        döndür yuvarla(((üst - alt) / (hız + 0.0)) * 1000.0)

    işlev kayarak_geçer_mi(engel)
        döndür bu.zemin_y + bu.kayma_y0 > engel.y1

    işlev ayakta_çarpar_mı(engel)
        döndür bu.zemin_y + bu.ayakta_y0 < engel.y1
