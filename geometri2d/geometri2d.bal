# geometri2d — 2B hesaplamalı geometri: nokta, çember, doğru parçası kesişimi, çokgen alanı/içerme ve dışbükey zarf

_PI = 3.141592653589793
_EPS = 0.000000001

kalıp Nokta:
    x = 0.0
    y = 0.0

    işlev kur(x = 0.0, y = 0.0)
        bu.x = x + 0.0
        bu.y = y + 0.0

    işlev topla(diğer)
        döndür Nokta(bu.x + diğer.x, bu.y + diğer.y)

    işlev çıkar(diğer)
        döndür Nokta(bu.x - diğer.x, bu.y - diğer.y)

    işlev uzaklık_kare(diğer)
        değişken dx = bu.x - diğer.x
        değişken dy = bu.y - diğer.y
        döndür dx * dx + dy * dy

    işlev uzaklık(diğer)
        döndür karekök(bu.uzaklık_kare(diğer))

    işlev yakın_mı(diğer, tol = 0.000001)
        döndür mutlak(bu.x - diğer.x) <= tol ve mutlak(bu.y - diğer.y) <= tol

kalıp KesişimSonucu:
    kesişir = yanlış
    nokta = Nokta(0.0, 0.0)

    işlev kur(kesişir = yanlış, nokta = Nokta(0.0, 0.0))
        bu.kesişir = kesişir
        bu.nokta = nokta

kalıp Çember:
    x = 0.0
    y = 0.0
    yarıçap = 0.0

    işlev kur(x = 0.0, y = 0.0, yarıçap = 1.0)
        eğer yarıçap < 0.0 ise
            hata_fırlat("Çember yarıçapı negatif olamaz.")
        bu.x = x + 0.0
        bu.y = y + 0.0
        bu.yarıçap = yarıçap + 0.0

    işlev merkez()
        döndür Nokta(bu.x, bu.y)

    işlev alan()
        döndür _PI * bu.yarıçap * bu.yarıçap

    işlev çevre()
        döndür 2.0 * _PI * bu.yarıçap

    işlev nokta_içerir_mi(p)
        değişken dx = p.x - bu.x
        değişken dy = p.y - bu.y
        döndür dx * dx + dy * dy <= bu.yarıçap * bu.yarıçap + _EPS

    işlev çemberle_kesişir_mi(diğer)
        değişken dx = bu.x - diğer.x
        değişken dy = bu.y - diğer.y
        değişken r_top = bu.yarıçap + diğer.yarıçap
        döndür dx * dx + dy * dy <= r_top * r_top + _EPS

    işlev kutuyla_kesişir_mi(x0, y0, x1, y1)
        değişken en_yakin_x = bu.x
        eğer en_yakin_x < x0 + 0.0 ise
            en_yakin_x = x0 + 0.0
        yoksa eğer en_yakin_x > x1 + 0.0 ise
            en_yakin_x = x1 + 0.0
        değişken en_yakin_y = bu.y
        eğer en_yakin_y < y0 + 0.0 ise
            en_yakin_y = y0 + 0.0
        yoksa eğer en_yakin_y > y1 + 0.0 ise
            en_yakin_y = y1 + 0.0
        değişken dx = bu.x - en_yakin_x
        değişken dy = bu.y - en_yakin_y
        döndür dx * dx + dy * dy <= bu.yarıçap * bu.yarıçap + _EPS

işlev yönelim(a, b, c)
    döndür (b.x - a.x) * (c.y - a.y) - (b.y - a.y) * (c.x - a.x)
örnekler:
    yönelim(Nokta(0.0, 0.0), Nokta(1.0, 0.0), Nokta(1.0, 1.0)) == 1.0
    yönelim(Nokta(0.0, 0.0), Nokta(1.0, 0.0), Nokta(2.0, 0.0)) == 0.0

işlev _nokta_parca_ustunde_mi(p, a, b)
    eğer mutlak(yönelim(a, b, p)) > _EPS ise
        döndür yanlış
    değişken min_x = a.x < b.x ise a.x yoksa b.x
    değişken maks_x = a.x > b.x ise a.x yoksa b.x
    değişken min_y = a.y < b.y ise a.y yoksa b.y
    değişken maks_y = a.y > b.y ise a.y yoksa b.y
    döndür p.x >= min_x - _EPS ve p.x <= maks_x + _EPS ve p.y >= min_y - _EPS ve p.y <= maks_y + _EPS

kalıp DoğruParçası:
    a = Nokta(0.0, 0.0)
    b = Nokta(0.0, 0.0)

    işlev kur(a, b)
        bu.a = a
        bu.b = b

    işlev uzunluk()
        döndür bu.a.uzaklık(bu.b)

    işlev orta_nokta()
        döndür Nokta((bu.a.x + bu.b.x) / 2.0, (bu.a.y + bu.b.y) / 2.0)

    işlev nokta_uzaklığı(p)
        değişken dx = bu.b.x - bu.a.x
        değişken dy = bu.b.y - bu.a.y
        değişken u2 = dx * dx + dy * dy
        eğer u2 <= _EPS ise
            döndür p.uzaklık(bu.a)
        değişken t = ((p.x - bu.a.x) * dx + (p.y - bu.a.y) * dy) / u2
        eğer t < 0.0 ise
            t = 0.0
        yoksa eğer t > 1.0 ise
            t = 1.0
        değişken izdusum = Nokta(bu.a.x + t * dx, bu.a.y + t * dy)
        döndür p.uzaklık(izdusum)

    işlev kesişir_mi(diğer)
        değişken o1 = yönelim(bu.a, bu.b, diğer.a)
        değişken o2 = yönelim(bu.a, bu.b, diğer.b)
        değişken o3 = yönelim(diğer.a, diğer.b, bu.a)
        değişken o4 = yönelim(diğer.a, diğer.b, bu.b)
        eğer ((o1 > _EPS ve o2 < -_EPS) veya (o1 < -_EPS ve o2 > _EPS)) ve ((o3 > _EPS ve o4 < -_EPS) veya (o3 < -_EPS ve o4 > _EPS)) ise
            döndür doğru
        eğer _nokta_parca_ustunde_mi(diğer.a, bu.a, bu.b) veya _nokta_parca_ustunde_mi(diğer.b, bu.a, bu.b) ise
            döndür doğru
        eğer _nokta_parca_ustunde_mi(bu.a, diğer.a, diğer.b) veya _nokta_parca_ustunde_mi(bu.b, diğer.a, diğer.b) ise
            döndür doğru
        döndür yanlış

    işlev kesişim_noktası(diğer)
        değişken r_x = bu.b.x - bu.a.x
        değişken r_y = bu.b.y - bu.a.y
        değişken s_x = diğer.b.x - diğer.a.x
        değişken s_y = diğer.b.y - diğer.a.y
        değişken payda = r_x * s_y - r_y * s_x
        eğer mutlak(payda) <= _EPS ise
            döndür KesişimSonucu(yanlış, Nokta(0.0, 0.0))
        değişken qp_x = diğer.a.x - bu.a.x
        değişken qp_y = diğer.a.y - bu.a.y
        değişken t = (qp_x * s_y - qp_y * s_x) / payda
        değişken u = (qp_x * r_y - qp_y * r_x) / payda
        eğer t >= -_EPS ve t <= 1.0 + _EPS ve u >= -_EPS ve u <= 1.0 + _EPS ise
            döndür KesişimSonucu(doğru, Nokta(bu.a.x + t * r_x, bu.a.y + t * r_y))
        döndür KesişimSonucu(yanlış, Nokta(0.0, 0.0))

işlev çokgen_alanı(noktalar)
    değişken n = uzunluk(noktalar)
    eğer n < 3 ise
        döndür 0.0
    değişken toplam = 0.0
    değişken i = 0
    iken i < n
        değişken j = (i + 1) % n
        toplam += noktalar[i].x * noktalar[j].y - noktalar[j].x * noktalar[i].y
        i += 1
    döndür mutlak(toplam) / 2.0
örnekler:
    çokgen_alanı([Nokta(0.0, 0.0), Nokta(4.0, 0.0), Nokta(4.0, 3.0), Nokta(0.0, 3.0)]) == 12.0
    çokgen_alanı([Nokta(0.0, 0.0), Nokta(4.0, 0.0), Nokta(0.0, 3.0)]) == 6.0

işlev çokgen_çevresi(noktalar)
    değişken n = uzunluk(noktalar)
    eğer n < 2 ise
        döndür 0.0
    değişken toplam = 0.0
    değişken i = 0
    iken i < n
        değişken j = (i + 1) % n
        toplam += noktalar[i].uzaklık(noktalar[j])
        i += 1
    döndür toplam
örnekler:
    çokgen_çevresi([Nokta(0.0, 0.0), Nokta(4.0, 0.0), Nokta(4.0, 3.0), Nokta(0.0, 3.0)]) == 14.0

işlev çokgen_ağırlık_merkezi(noktalar)
    değişken n = uzunluk(noktalar)
    eğer n < 3 ise
        hata_fırlat("Ağırlık merkezi için en az 3 köşe gerekir.")
    değişken iki_alan = 0.0
    değişken cx = 0.0
    değişken cy = 0.0
    değişken i = 0
    iken i < n
        değişken j = (i + 1) % n
        değişken capraz = noktalar[i].x * noktalar[j].y - noktalar[j].x * noktalar[i].y
        iki_alan += capraz
        cx += (noktalar[i].x + noktalar[j].x) * capraz
        cy += (noktalar[i].y + noktalar[j].y) * capraz
        i += 1
    eğer mutlak(iki_alan) <= _EPS ise
        hata_fırlat("Alanı sıfır olan çokgenin ağırlık merkezi hesaplanamaz.")
    döndür Nokta(cx / (3.0 * iki_alan), cy / (3.0 * iki_alan))

işlev nokta_çokgende_mi(nokta, noktalar)
    değişken n = uzunluk(noktalar)
    eğer n < 3 ise
        döndür yanlış
    değişken icerde = yanlış
    değişken i = 0
    değişken j = n - 1
    iken i < n
        değişken a = noktalar[j]
        değişken b = noktalar[i]
        eğer _nokta_parca_ustunde_mi(nokta, a, b) ise
            döndür doğru
        değişken y_kes = (a.y > nokta.y) != (b.y > nokta.y)
        eğer y_kes ise
            değişken x_kes = (b.x - a.x) * (nokta.y - a.y) / (b.y - a.y) + a.x
            eğer nokta.x < x_kes ise
                icerde = değil icerde
        j = i
        i += 1
    döndür icerde
örnekler:
    nokta_çokgende_mi(Nokta(2.0, 1.5), [Nokta(0.0, 0.0), Nokta(4.0, 0.0), Nokta(4.0, 3.0), Nokta(0.0, 3.0)]) == doğru
    nokta_çokgende_mi(Nokta(5.0, 1.5), [Nokta(0.0, 0.0), Nokta(4.0, 0.0), Nokta(4.0, 3.0), Nokta(0.0, 3.0)]) == yanlış

işlev _nokta_kucuk_mu(a, b)
    eğer a.x < b.x ise
        döndür doğru
    eğer a.x > b.x ise
        döndür yanlış
    döndür a.y < b.y

işlev _noktalari_sirala(noktalar)
    değişken n = uzunluk(noktalar)
    eğer n <= 1 ise
        döndür kopya(noktalar)
    değişken orta = n // 2
    değişken sol = _noktalari_sirala(noktalar[:orta])
    değişken sag = _noktalari_sirala(noktalar[orta:])
    değişken sonuc = []
    değişken i = 0
    değişken j = 0
    iken i < uzunluk(sol) ve j < uzunluk(sag)
        eğer _nokta_kucuk_mu(sol[i], sag[j]) ise
            sonuc.ekle(sol[i])
            i += 1
        değilse
            sonuc.ekle(sag[j])
            j += 1
    iken i < uzunluk(sol)
        sonuc.ekle(sol[i])
        i += 1
    iken j < uzunluk(sag)
        sonuc.ekle(sag[j])
        j += 1
    döndür sonuc

işlev dışbükey_zarf(noktalar)
    değişken sirali = _noktalari_sirala(noktalar)
    değişken tekil_n = []
    her p içinde sirali
        eğer uzunluk(tekil_n) == 0 veya değil tekil_n[-1].yakın_mı(p, _EPS) ise
            tekil_n.ekle(p)
    değişken n = uzunluk(tekil_n)
    eğer n <= 2 ise
        döndür tekil_n
    değişken alt = []
    her p içinde tekil_n
        iken uzunluk(alt) >= 2 ve yönelim(alt[-2], alt[-1], p) <= _EPS
            alt.çıkar()
        alt.ekle(p)
    değişken ust = []
    değişken i = n - 1
    iken i >= 0
        değişken p = tekil_n[i]
        iken uzunluk(ust) >= 2 ve yönelim(ust[-2], ust[-1], p) <= _EPS
            ust.çıkar()
        ust.ekle(p)
        i -= 1
    alt.çıkar()
    ust.çıkar()
    her p içinde ust
        alt.ekle(p)
    döndür alt

işlev sınır_kutusu(noktalar)
    eğer uzunluk(noktalar) == 0 ise
        hata_fırlat("Sınır kutusu için en az bir nokta gerekir.")
    değişken min_x = noktalar[0].x
    değişken maks_x = noktalar[0].x
    değişken min_y = noktalar[0].y
    değişken maks_y = noktalar[0].y
    her p içinde noktalar
        eğer p.x < min_x ise
            min_x = p.x
        eğer p.x > maks_x ise
            maks_x = p.x
        eğer p.y < min_y ise
            min_y = p.y
        eğer p.y > maks_y ise
            maks_y = p.y
    döndür [min_x, min_y, maks_x, maks_y]
örnekler:
    sınır_kutusu([Nokta(1.0, 5.0), Nokta(-2.0, 3.0), Nokta(4.0, -1.0)]) == [-2.0, -1.0, 4.0, 5.0]
