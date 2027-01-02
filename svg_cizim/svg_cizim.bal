# svg_cizim — Bildirimsel 2B SVG vektör tuvali ve sıfır bağımlılıklı veri grafikleri (çubuk, çizgi, pasta)

sabit _VARSAYILAN_PALET = [
    "#2563eb", "#059669", "#d97706", "#dc2626",
    "#7c3aed", "#0891b2", "#db2777", "#65a30d"
]

işlev xml_kaçış(metin_deger)
    değişken s = değiştir(metin_deger, "&", "&amp;")
    s = değiştir(s, "<", "&lt;")
    s = değiştir(s, ">", "&gt;")
    s = değiştir(s, "\"", "&quot;")
    s = değiştir(s, "'", "&#39;")
    döndür s
örnekler:
    xml_kaçış("A & B < C") == "A &amp; B &lt; C"

işlev _s(deger)
    # Sayıyı tüm Petek motorlarında özdeş biçimde en fazla 2 ondalık basamakla metne çevirir.
    değişken tam_olcek = deger >= 0.0 ise taban(deger * 100.0 + 0.5) yoksa -taban((-deger) * 100.0 + 0.5)
    eğer tam_olcek == 0 ise
        döndür "0"
    değişken eksi = tam_olcek < 0
    değişken mut = eksi ise -tam_olcek yoksa tam_olcek
    değişken tam_kisim = mut // 100
    değişken kesir = mut % 100
    değişken on = eksi ise "-" yoksa ""
    eğer kesir == 0 ise
        döndür on + metin(tam_kisim)
    eğer kesir % 10 == 0 ise
        döndür on + metin(tam_kisim) + "." + metin(kesir // 10)
    eğer kesir < 10 ise
        döndür on + metin(tam_kisim) + ".0" + metin(kesir)
    döndür on + metin(tam_kisim) + "." + metin(kesir)

işlev _stil_ekle(parcalar, dolgu, cizgi, kalinlik, saydamlik)
    eğer uzunluk(dolgu) > 0 ise
        parcalar.ekle(" fill=\"" + xml_kaçış(dolgu) + "\"")
    eğer uzunluk(cizgi) > 0 ise
        parcalar.ekle(" stroke=\"" + xml_kaçış(cizgi) + "\"")
        eğer kalinlik != 1.0 ise
            parcalar.ekle(" stroke-width=\"" + _s(kalinlik) + "\"")
    eğer saydamlik < 1.0 ise
        parcalar.ekle(" opacity=\"" + _s(saydamlik) + "\"")

kalıp GeçişDurağı
    konum = 0.0        # 0..100 yüzde
    renk = "#000000"
    saydamlık = 1.0

kalıp SvgTuval
    genişlik = 400.0
    yükseklik = 300.0
    arka_plan = ""
    başlık = ""
    _tanimlar = []
    _ogeler = []
    _acik_grup = 0

    işlev kur(genişlik = 400.0, yükseklik = 300.0, arka_plan = "", başlık = "")
        eğer genişlik <= 0.0 veya yükseklik <= 0.0 ise
            hata_fırlat("SVG tuval genişliği ve yüksekliği sıfırdan büyük olmalı.")
        bu.genişlik = genişlik + 0.0
        bu.yükseklik = yükseklik + 0.0
        bu.arka_plan = arka_plan
        bu.başlık = başlık
        bu._tanimlar = []
        bu._ogeler = []
        bu._acik_grup = 0

    işlev tanım_ekle(ham_svg)
        bu._tanimlar.ekle(ham_svg)

    işlev doğrusal_geçiş(kimlik, duraklar, x1 = 0.0, y1 = 0.0, x2 = 100.0, y2 = 0.0)
        değişken p = ["<linearGradient id=\"" + xml_kaçış(kimlik) + "\" x1=\"" + _s(x1) + "%\" y1=\"" + _s(y1) + "%\" x2=\"" + _s(x2) + "%\" y2=\"" + _s(y2) + "%\">"]
        her d içinde duraklar
            değişken s = "<stop offset=\"" + _s(d.konum) + "%\" stop-color=\"" + xml_kaçış(d.renk) + "\""
            eğer d.saydamlık < 1.0 ise
                s = s + " stop-opacity=\"" + _s(d.saydamlık) + "\""
            p.ekle(s + "/>")
        p.ekle("</linearGradient>")
        bu._tanimlar.ekle(birleştir(p, ""))

    işlev radyal_geçiş(kimlik, duraklar, cx = 50.0, cy = 50.0, r = 50.0)
        değişken p = ["<radialGradient id=\"" + xml_kaçış(kimlik) + "\" cx=\"" + _s(cx) + "%\" cy=\"" + _s(cy) + "%\" r=\"" + _s(r) + "%\">"]
        her d içinde duraklar
            değişken s = "<stop offset=\"" + _s(d.konum) + "%\" stop-color=\"" + xml_kaçış(d.renk) + "\""
            eğer d.saydamlık < 1.0 ise
                s = s + " stop-opacity=\"" + _s(d.saydamlık) + "\""
            p.ekle(s + "/>")
        p.ekle("</radialGradient>")
        bu._tanimlar.ekle(birleştir(p, ""))

    işlev dikdörtgen(x, y, genişlik, yükseklik, dolgu = "#2563eb", çizgi = "", çizgi_kalınlığı = 1.0, köşe = 0.0, saydamlık = 1.0)
        değişken p = ["<rect x=\"" + _s(x) + "\" y=\"" + _s(y) + "\" width=\"" + _s(genişlik) + "\" height=\"" + _s(yükseklik) + "\""]
        eğer köşe > 0.0 ise
            p.ekle(" rx=\"" + _s(köşe) + "\"")
        _stil_ekle(p, dolgu, çizgi, çizgi_kalınlığı + 0.0, saydamlık + 0.0)
        p.ekle("/>")
        bu._ogeler.ekle(birleştir(p, ""))

    işlev daire(cx, cy, r, dolgu = "#2563eb", çizgi = "", çizgi_kalınlığı = 1.0, saydamlık = 1.0)
        değişken p = ["<circle cx=\"" + _s(cx) + "\" cy=\"" + _s(cy) + "\" r=\"" + _s(r) + "\""]
        _stil_ekle(p, dolgu, çizgi, çizgi_kalınlığı + 0.0, saydamlık + 0.0)
        p.ekle("/>")
        bu._ogeler.ekle(birleştir(p, ""))

    işlev elips(cx, cy, rx, ry, dolgu = "#2563eb", çizgi = "", çizgi_kalınlığı = 1.0, saydamlık = 1.0)
        değişken p = ["<ellipse cx=\"" + _s(cx) + "\" cy=\"" + _s(cy) + "\" rx=\"" + _s(rx) + "\" ry=\"" + _s(ry) + "\""]
        _stil_ekle(p, dolgu, çizgi, çizgi_kalınlığı + 0.0, saydamlık + 0.0)
        p.ekle("/>")
        bu._ogeler.ekle(birleştir(p, ""))

    işlev çizgi(x1, y1, x2, y2, çizgi = "#1f2937", kalınlık = 2.0, kesikli = "", saydamlık = 1.0)
        değişken p = ["<line x1=\"" + _s(x1) + "\" y1=\"" + _s(y1) + "\" x2=\"" + _s(x2) + "\" y2=\"" + _s(y2) + "\""]
        _stil_ekle(p, "", çizgi, kalınlık + 0.0, saydamlık + 0.0)
        eğer uzunluk(kesikli) > 0 ise
            p.ekle(" stroke-dasharray=\"" + xml_kaçış(kesikli) + "\"")
        p.ekle("/>")
        bu._ogeler.ekle(birleştir(p, ""))

    işlev çoklu_çizgi(noktalar, çizgi = "#2563eb", kalınlık = 2.0, dolgu = "none", saydamlık = 1.0)
        değişken n_parca = []
        her nk içinde noktalar
            n_parca.ekle(_s(nk[0]) + "," + _s(nk[1]))
        değişken p = ["<polyline points=\"" + birleştir(n_parca, " ") + "\""]
        _stil_ekle(p, dolgu, çizgi, kalınlık + 0.0, saydamlık + 0.0)
        p.ekle("/>")
        bu._ogeler.ekle(birleştir(p, ""))

    işlev çokgen(noktalar, dolgu = "#2563eb", çizgi = "", çizgi_kalınlığı = 1.0, saydamlık = 1.0)
        değişken n_parca = []
        her nk içinde noktalar
            n_parca.ekle(_s(nk[0]) + "," + _s(nk[1]))
        değişken p = ["<polygon points=\"" + birleştir(n_parca, " ") + "\""]
        _stil_ekle(p, dolgu, çizgi, çizgi_kalınlığı + 0.0, saydamlık + 0.0)
        p.ekle("/>")
        bu._ogeler.ekle(birleştir(p, ""))

    işlev yol(d, dolgu = "none", çizgi = "#1f2937", çizgi_kalınlığı = 2.0, saydamlık = 1.0)
        değişken p = ["<path d=\"" + xml_kaçış(d) + "\""]
        _stil_ekle(p, dolgu, çizgi, çizgi_kalınlığı + 0.0, saydamlık + 0.0)
        p.ekle("/>")
        bu._ogeler.ekle(birleştir(p, ""))

    işlev metin(x, y, içerik, boyut = 14.0, renk = "#111827", hiza = "start", kalın = yanlış, aile = "sans-serif")
        değişken p = [
            "<text x=\"" + _s(x) + "\" y=\"" + _s(y) + "\" font-size=\"" + _s(boyut) + "\" fill=\"" + xml_kaçış(renk) + "\" font-family=\"" + xml_kaçış(aile) + "\""
        ]
        eğer hiza != "start" ise
            p.ekle(" text-anchor=\"" + xml_kaçış(hiza) + "\"")
        eğer kalın ise
            p.ekle(" font-weight=\"bold\"")
        p.ekle(">" + xml_kaçış(içerik) + "</text>")
        bu._ogeler.ekle(birleştir(p, ""))

    işlev grup_başlat(dönüşüm = "", saydamlık = 1.0, sınıf = "")
        değişken p = ["<g"]
        eğer uzunluk(dönüşüm) > 0 ise
            p.ekle(" transform=\"" + xml_kaçış(dönüşüm) + "\"")
        eğer saydamlık < 1.0 ise
            p.ekle(" opacity=\"" + _s(saydamlık) + "\"")
        eğer uzunluk(sınıf) > 0 ise
            p.ekle(" class=\"" + xml_kaçış(sınıf) + "\"")
        p.ekle(">")
        bu._ogeler.ekle(birleştir(p, ""))
        bu._acik_grup += 1

    işlev grup_bitir()
        eğer bu._acik_grup <= 0 ise
            hata_fırlat("Kapatılacak açık SVG grubu yok.")
        bu._ogeler.ekle("</g>")
        bu._acik_grup -= 1

    işlev svg_metne()
        eğer bu._acik_grup != 0 ise
            hata_fırlat("Kapatılmamış SVG grubu var ({bu._acik_grup} adet).")
        değişken satirlar = [
            "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 " + _s(bu.genişlik) + " " + _s(bu.yükseklik) + "\" width=\"" + _s(bu.genişlik) + "\" height=\"" + _s(bu.yükseklik) + "\">"
        ]
        eğer uzunluk(bu.başlık) > 0 ise
            satirlar.ekle("  <title>" + xml_kaçış(bu.başlık) + "</title>")
        eğer uzunluk(bu._tanimlar) > 0 ise
            satirlar.ekle("  <defs>")
            her t içinde bu._tanimlar
                satirlar.ekle("    " + t)
            satirlar.ekle("  </defs>")
        eğer uzunluk(bu.arka_plan) > 0 ise
            satirlar.ekle("  <rect x=\"0\" y=\"0\" width=\"" + _s(bu.genişlik) + "\" height=\"" + _s(bu.yükseklik) + "\" fill=\"" + xml_kaçış(bu.arka_plan) + "\"/>")
        her o içinde bu._ogeler
            satirlar.ekle("  " + o)
        satirlar.ekle("</svg>")
        döndür birleştir(satirlar, "\n") + "\n"

    işlev dosyaya_yaz(yol)
        dosya_yaz(yol, bu.svg_metne())

# --- Hazır Veri Grafikleri (Çubuk, Çizgi, Pasta) ---

işlev _veri_denetle(etiketler, degerler)
    eğer uzunluk(etiketler) == 0 veya uzunluk(etiketler) != uzunluk(degerler) ise
        hata_fırlat("Etiketler ve değerler boş olamaz ve aynı uzunlukta olmalı.")

işlev çubuk_grafik(etiketler, değerler, başlık = "", genişlik = 640.0, yükseklik = 360.0, renk = "#2563eb")
    _veri_denetle(etiketler, değerler)
    değişken tuval = SvgTuval(genişlik, yükseklik, arka_plan: "#ffffff", başlık: başlık)
    değişken sol = 56.0
    değişken sag = 24.0
    değişken ust = uzunluk(başlık) > 0 ise 48.0 yoksa 24.0
    değişken alt = 48.0
    değişken ic_g = genişlik - sol - sag
    değişken ic_y = yükseklik - ust - alt

    eğer uzunluk(başlık) > 0 ise
        tuval.metin(genişlik / 2.0, 28.0, başlık, boyut: 16.0, renk: "#111827", hiza: "middle", kalın: doğru)

    değişken en_buyuk = 0.0
    her v içinde değerler
        değişken fv = v + 0.0
        eğer fv < 0.0 ise
            hata_fırlat("Çubuk grafik değerleri negatif olamaz.")
        eğer fv > en_buyuk ise
            en_buyuk = fv
    eğer en_buyuk == 0.0 ise
        en_buyuk = 1.0

    # Yatay ızgara çizgileri (4 aralık)
    değişken k = 0
    iken k <= 4
        değişken oran = k / 4.0
        değişken gy = ust + ic_y * (1.0 - oran)
        tuval.çizgi(sol, gy, sol + ic_g, gy, çizgi: "#e5e7eb", kalınlık: 1.0)
        tuval.metin(sol - 8.0, gy + 4.0, _s(en_buyuk * oran), boyut: 11.0, renk: "#6b7280", hiza: "end")
        k += 1

    # Eksenler
    tuval.çizgi(sol, ust, sol, ust + ic_y, çizgi: "#9ca3af", kalınlık: 1.2)
    tuval.çizgi(sol, ust + ic_y, sol + ic_g, ust + ic_y, çizgi: "#9ca3af", kalınlık: 1.2)

    değişken n = uzunluk(etiketler)
    değişken adim = ic_g / n
    değişken cubuk_g = adim * 0.64
    değişken i = 0
    iken i < n
        değişken fv2 = değerler[i] + 0.0
        değişken h = (fv2 / en_buyuk) * ic_y
        değişken bx = sol + i * adim + (adim - cubuk_g) / 2.0
        değişken by = ust + ic_y - h
        tuval.dikdörtgen(bx, by, cubuk_g, h, dolgu: renk, köşe: 3.0)
        tuval.metin(bx + cubuk_g / 2.0, by - 6.0, _s(fv2), boyut: 11.0, renk: "#1f2937", hiza: "middle")
        tuval.metin(bx + cubuk_g / 2.0, ust + ic_y + 20.0, etiketler[i], boyut: 11.0, renk: "#374151", hiza: "middle")
        i += 1

    döndür tuval.svg_metne()

işlev çizgi_grafik(etiketler, değerler, başlık = "", genişlik = 640.0, yükseklik = 360.0, renk = "#059669", alan_dolgusu = doğru)
    _veri_denetle(etiketler, değerler)
    değişken tuval = SvgTuval(genişlik, yükseklik, arka_plan: "#ffffff", başlık: başlık)
    değişken sol = 56.0
    değişken sag = 24.0
    değişken ust = uzunluk(başlık) > 0 ise 48.0 yoksa 24.0
    değişken alt = 48.0
    değişken ic_g = genişlik - sol - sag
    değişken ic_y = yükseklik - ust - alt

    eğer uzunluk(başlık) > 0 ise
        tuval.metin(genişlik / 2.0, 28.0, başlık, boyut: 16.0, renk: "#111827", hiza: "middle", kalın: doğru)

    değişken en_kucuk = değerler[0] + 0.0
    değişken en_buyuk = değerler[0] + 0.0
    her v içinde değerler
        değişken fv = v + 0.0
        eğer fv < en_kucuk ise
            en_kucuk = fv
        eğer fv > en_buyuk ise
            en_buyuk = fv
    eğer en_kucuk > 0.0 ise
        en_kucuk = 0.0
    değişken aralik = en_buyuk - en_kucuk
    eğer aralik == 0.0 ise
        aralik = 1.0

    değişken k = 0
    iken k <= 4
        değişken oran = k / 4.0
        değişken gy = ust + ic_y * (1.0 - oran)
        tuval.çizgi(sol, gy, sol + ic_g, gy, çizgi: "#e5e7eb", kalınlık: 1.0)
        tuval.metin(sol - 8.0, gy + 4.0, _s(en_kucuk + aralik * oran), boyut: 11.0, renk: "#6b7280", hiza: "end")
        k += 1

    tuval.çizgi(sol, ust, sol, ust + ic_y, çizgi: "#9ca3af", kalınlık: 1.2)
    tuval.çizgi(sol, ust + ic_y, sol + ic_g, ust + ic_y, çizgi: "#9ca3af", kalınlık: 1.2)

    değişken n = uzunluk(etiketler)
    değişken noktalar = []
    değişken i = 0
    iken i < n
        değişken px = n == 1 ise sol + ic_g / 2.0 yoksa sol + (i * ic_g) / (n - 1)
        değişken fv2 = değerler[i] + 0.0
        değişken py = ust + ic_y - ((fv2 - en_kucuk) / aralik) * ic_y
        noktalar.ekle([px, py])
        tuval.metin(px, ust + ic_y + 20.0, etiketler[i], boyut: 11.0, renk: "#374151", hiza: "middle")
        i += 1

    eğer alan_dolgusu ve n >= 2 ise
        değişken alan_n = [[noktalar[0][0], ust + ic_y]]
        her nk içinde noktalar
            alan_n.ekle(nk)
        alan_n.ekle([noktalar[-1][0], ust + ic_y])
        tuval.çokgen(alan_n, dolgu: renk, saydamlık: 0.15)

    eğer n >= 2 ise
        tuval.çoklu_çizgi(noktalar, çizgi: renk, kalınlık: 2.5)
    her nk içinde noktalar
        tuval.daire(nk[0], nk[1], 4.0, dolgu: renk, çizgi: "#ffffff", çizgi_kalınlığı: 1.5)

    döndür tuval.svg_metne()

işlev pasta_grafik(etiketler, değerler, başlık = "", genişlik = 560.0, yükseklik = 360.0, renkler = [])
    _veri_denetle(etiketler, değerler)
    değişken toplam = 0.0
    her v içinde değerler
        değişken fv = v + 0.0
        eğer fv < 0.0 ise
            hata_fırlat("Pasta grafik değerleri negatif olamaz.")
        toplam += fv
    eğer toplam <= 0.0 ise
        hata_fırlat("Pasta grafik değerlerinin toplamı sıfırdan büyük olmalı.")

    değişken palet = uzunluk(renkler) > 0 ise renkler yoksa _VARSAYILAN_PALET
    değişken tuval = SvgTuval(genişlik, yükseklik, arka_plan: "#ffffff", başlık: başlık)
    değişken ust = uzunluk(başlık) > 0 ise 44.0 yoksa 16.0
    eğer uzunluk(başlık) > 0 ise
        tuval.metin(genişlik / 2.0, 26.0, başlık, boyut: 16.0, renk: "#111827", hiza: "middle", kalın: doğru)

    değişken r = (yükseklik - ust - 28.0) / 2.0
    eğer r > (genişlik * 0.30) ise
        r = genişlik * 0.30
    değişken cx = genişlik * 0.33
    değişken cy = ust + (yükseklik - ust) / 2.0

    değişken aci = -90.0
    değişken n = uzunluk(etiketler)
    değişken i = 0
    iken i < n
        değişken fv2 = değerler[i] + 0.0
        değişken pay = fv2 / toplam
        değişken dilim = pay * 360.0
        değişken dolgu_r = palet[i % uzunluk(palet)]
        eğer pay >= 0.9999 ise
            tuval.daire(cx, cy, r, dolgu: dolgu_r, çizgi: "#ffffff", çizgi_kalınlığı: 1.5)
        değilse eğer dilim > 0.0 ise
            değişken bitis = aci + dilim
            değişken x1 = cx + r * kosinüs(aci)
            değişken y1 = cy + r * sinüs(aci)
            değişken x2 = cx + r * kosinüs(bitis)
            değişken y2 = cy + r * sinüs(bitis)
            değişken buyuk_yay = dilim > 180.0 ise "1" yoksa "0"
            değişken d = "M " + _s(cx) + " " + _s(cy) + " L " + _s(x1) + " " + _s(y1) + " A " + _s(r) + " " + _s(r) + " 0 " + buyuk_yay + " 1 " + _s(x2) + " " + _s(y2) + " Z"
            tuval.yol(d, dolgu: dolgu_r, çizgi: "#ffffff", çizgi_kalınlığı: 1.5)
            aci = bitis

        # Açıklama (lejant) satırı
        değişken lx = cx + r + 32.0
        değişken ly = ust + 24.0 + i * 24.0
        tuval.dikdörtgen(lx, ly - 11.0, 12.0, 12.0, dolgu: dolgu_r, köşe: 2.0)
        değişken yuzde = _s(pay * 100.0) + "%"
        tuval.metin(lx + 18.0, ly, etiketler[i] + " (" + yuzde + ")", boyut: 12.0, renk: "#1f2937")
        i += 1

    döndür tuval.svg_metne()
