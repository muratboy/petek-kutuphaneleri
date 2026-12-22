# renk — RGB / HSL / Hex dönüşümü, renk karıştırma, WCAG kontrastı ve palet üretimi

sabit _HEX = "0123456789abcdef"

işlev _kanal_sınırla(v)
    değişken t = yuvarla(v)
    eğer t < 0 ise
        döndür 0
    eğer t > 255 ise
        döndür 255
    döndür t

işlev _birim_sınırla(t)
    eğer t < 0.0 ise
        döndür 0.0
    eğer t > 1.0 ise
        döndür 1.0
    döndür t + 0.0

işlev _hex2(n)
    değişken v = _kanal_sınırla(n)
    döndür _HEX[v // 16] + _HEX[v % 16]

işlev _hex_rakam(ch)
    değişken k = küçük_harf(ch)
    değişken i = 0
    i < 16 iken
        eğer _HEX[i] == k ise
            döndür i
        i += 1
    hata_fırlat("Geçersiz onaltılık renk karakteri: '{ch}'")

işlev _srgb_dogrusal(kanal)
    değişken c = kanal / 255.0
    eğer c <= 0.04045 ise
        döndür c / 12.92
    # sRGB ((c + 0.055) / 1.055)^2.4 eğrisinin [0.04045, 1] aralığında yüksek duyarlıklı polinom karşılığı
    döndür c * (0.01253 + c * (0.68217 + c * 0.30530))

kalıp Renk:
    r = 0
    g = 0
    b = 0
    a = 255

    işlev kur(r = 0, g = 0, b = 0, a = 255)
        bu.r = _kanal_sınırla(r)
        bu.g = _kanal_sınırla(g)
        bu.b = _kanal_sınırla(b)
        bu.a = _kanal_sınırla(a)

    işlev onaltılık()
        değişken temel = "#" + _hex2(bu.r) + _hex2(bu.g) + _hex2(bu.b)
        eğer bu.a < 255 ise
            döndür temel + _hex2(bu.a)
        döndür temel

    işlev karıştır(diğer, t)
        değişken u = _birim_sınırla(t)
        değişken nr = bu.r + (diğer.r - bu.r) * u
        değişken ng = bu.g + (diğer.g - bu.g) * u
        değişken nb = bu.b + (diğer.b - bu.b) * u
        değişken na = bu.a + (diğer.a - bu.a) * u
        döndür Renk(nr, ng, nb, na)

    işlev açıklaştır(oran)
        döndür bu.karıştır(Renk(255, 255, 255, bu.a), oran)

    işlev koyulaştır(oran)
        döndür bu.karıştır(Renk(0, 0, 0, bu.a), oran)

    işlev ters_çevir()
        döndür Renk(255 - bu.r, 255 - bu.g, 255 - bu.b, bu.a)

    işlev gri_ton()
        değişken y = yuvarla(0.2126 * bu.r + 0.7152 * bu.g + 0.0722 * bu.b)
        döndür Renk(y, y, y, bu.a)

    işlev parlaklık()
        değişken rl = _srgb_dogrusal(bu.r)
        değişken gl = _srgb_dogrusal(bu.g)
        değişken bl = _srgb_dogrusal(bu.b)
        döndür 0.2126 * rl + 0.7152 * gl + 0.0722 * bl

    işlev kontrast(diğer)
        değişken l1 = bu.parlaklık()
        değişken l2 = diğer.parlaklık()
        değişken acik = l1 > l2 ise l1 yoksa l2
        değişken koyu = l1 < l2 ise l1 yoksa l2
        döndür (acik + 0.05) / (koyu + 0.05)

    işlev okunur_mu(diğer, eşik = 4.5)
        döndür bu.kontrast(diğer) >= eşik

    işlev hsl_ye()
        değişken rf = bu.r / 255.0
        değişken gf = bu.g / 255.0
        değişken bf = bu.b / 255.0
        değişken en_b = rf > gf ise rf yoksa gf
        eğer bf > en_b ise
            en_b = bf
        değişken en_k = rf < gf ise rf yoksa gf
        eğer bf < en_k ise
            en_k = bf
        değişken l = (en_b + en_k) / 2.0
        değişken d = en_b - en_k
        eğer d == 0.0 ise
            döndür [0.0, 0.0, l]
        değişken s = l > 0.5 ise (d / (2.0 - en_b - en_k)) yoksa (d / (en_b + en_k))
        değişken h = 0.0
        eğer en_b == rf ise
            h = (gf - bf) / d + (gf < bf ise 6.0 yoksa 0.0)
        değilse eğer en_b == gf ise
            h = (bf - rf) / d + 2.0
        değilse
            h = (rf - gf) / d + 4.0
        h = h * 60.0
        döndür [h, s, l]

işlev onaltılıktan(kod)
    değişken s = kırp(kod)
    eğer başlar_mı(s, "#") ise
        s = s[1:]
    değişken harfler = karakterler(s)
    değişken n = uzunluk(harfler)
    eğer n == 3 ise
        değişken r = _hex_rakam(harfler[0]) * 17
        değişken g = _hex_rakam(harfler[1]) * 17
        değişken b = _hex_rakam(harfler[2]) * 17
        döndür Renk(r, g, b, 255)
    eğer n == 6 veya n == 8 ise
        değişken r = _hex_rakam(harfler[0]) * 16 + _hex_rakam(harfler[1])
        değişken g = _hex_rakam(harfler[2]) * 16 + _hex_rakam(harfler[3])
        değişken b = _hex_rakam(harfler[4]) * 16 + _hex_rakam(harfler[5])
        değişken a = n == 8 ise (_hex_rakam(harfler[6]) * 16 + _hex_rakam(harfler[7])) yoksa 255
        döndür Renk(r, g, b, a)
    hata_fırlat("Onaltılık renk 3, 6 veya 8 basamaklı olmalı: '{kod}'")
örnekler:
    onaltılıktan("#FFD700").onaltılık() == "#ffd700"
    onaltılıktan("#0f8").onaltılık() == "#00ff88"

işlev _hsl_kanal(p, q, t_ham)
    değişken t = t_ham
    eğer t < 0.0 ise
        t += 1.0
    eğer t > 1.0 ise
        t -= 1.0
    eğer t < 1.0 / 6.0 ise
        döndür p + (q - p) * 6.0 * t
    eğer t < 0.5 ise
        döndür q
    eğer t < 2.0 / 3.0 ise
        döndür p + (q - p) * (2.0 / 3.0 - t) * 6.0
    döndür p

işlev hslden(h, s, l, a = 255)
    değişken hn = (((h + 0.0) % 360.0) + 360.0) % 360.0 / 360.0
    değişken sn = _birim_sınırla(s)
    değişken ln = _birim_sınırla(l)
    eğer sn == 0.0 ise
        değişken gri = yuvarla(ln * 255.0)
        döndür Renk(gri, gri, gri, a)
    değişken q = ln < 0.5 ise (ln * (1.0 + sn)) yoksa (ln + sn - ln * sn)
    değişken p = 2.0 * ln - q
    değişken r = _hsl_kanal(p, q, hn + 1.0 / 3.0) * 255.0
    değişken g = _hsl_kanal(p, q, hn) * 255.0
    değişken b = _hsl_kanal(p, q, hn - 1.0 / 3.0) * 255.0
    döndür Renk(r, g, b, a)
örnekler:
    hslden(0, 1.0, 0.5).onaltılık() == "#ff0000"
    hslden(120, 1.0, 0.5).onaltılık() == "#00ff00"

işlev geçiş_paleti(renk1, renk2, adet)
    eğer adet <= 0 ise
        döndür []
    eğer adet == 1 ise
        döndür [renk1]
    değişken palet = []
    değişken i = 0
    i < adet iken
        değişken t = i / ((adet - 1) + 0.0)
        palet.ekle(renk1.karıştır(renk2, t))
        i += 1
    döndür palet

işlev uyumlu_metin_rengi(arka_plan)
    değişken siyah = Renk(0, 0, 0)
    değişken beyaz = Renk(255, 255, 255)
    eğer arka_plan.kontrast(siyah) >= arka_plan.kontrast(beyaz) ise
        döndür siyah
    döndür beyaz
örnekler:
    uyumlu_metin_rengi(Renk(255, 215, 0)).onaltılık() == "#000000"
    uyumlu_metin_rengi(Renk(20, 20, 40)).onaltılık() == "#ffffff"
