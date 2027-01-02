kullan "svg_cizim" svg olarak

işlev _hata_verir_mi(is)
    dene
        is()
    yakala h
        doğrula(değil içerir_mi(h, "Beklenmeyen iç hata"), "İç hata olmamalı: " + h)
        döndür doğru
    döndür yanlış

işlev test_svg_tuval_ve_sekiller()
    t = svg.SvgTuval(300, 200, arka_plan: "#f8fafc", başlık: "Örnek & <Test>")
    t.doğrusal_geçiş("g1", [svg.GeçişDurağı(0, "#2563eb"), svg.GeçişDurağı(100, "#7c3aed", 0.8)])
    t.radyal_geçiş("g2", [svg.GeçişDurağı(0, "#fff"), svg.GeçişDurağı(100, "#000")])
    t.dikdörtgen(10, 10, 120.5, 60, dolgu: "url(#g1)", köşe: 8)
    t.grup_başlat(dönüşüm: "translate(20, 20)", sınıf: "katman")
    t.daire(50, 50, 25, dolgu: "#059669", çizgi: "#ffffff", çizgi_kalınlığı: 2)
    t.elips(100, 50, 20, 10, dolgu: "#d97706")
    t.çizgi(0, 0, 100, 100, çizgi: "#111827", kalınlık: 1.5, kesikli: "4,2")
    t.çoklu_çizgi([[0, 10], [20, 30], [40, 15]])
    t.çokgen([[0, 0], [10, 0], [5, 10]], dolgu: "#dc2626")
    t.yol("M 0 0 L 10 10", çizgi: "#000")
    t.metin(150, 180, "A < B & C", boyut: 14, hiza: "middle", kalın: doğru)
    t.grup_bitir()

    cikti = t.svg_metne()
    doğrula(başlar_mı(cikti, "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 300 200\""), "SVG başlığı standart olmalı.")
    doğrula(içerir_mi(cikti, "<title>Örnek &amp; &lt;Test&gt;</title>"), "Başlık XML kaçışlı olmalı.")
    doğrula(içerir_mi(cikti, "<linearGradient id=\"g1\"") ve içerir_mi(cikti, "<radialGradient id=\"g2\""), "Geçişler <defs> içinde olmalı.")
    doğrula(içerir_mi(cikti, "width=\"120.5\"") ve içerir_mi(cikti, "rx=\"8\""), "Sayılar temiz biçimlenmeli.")
    doğrula(içerir_mi(cikti, "A &lt; B &amp; C"), "Metin XML kaçışlı olmalı.")
    doğrula(içerir_mi(cikti, "</g>") ve biter_mi(cikti, "</svg>\n"), "Grup ve kök etiket düzgün kapanmalı.")

    # Hata durumları
    doğrula(_hata_verir_mi(() => svg.SvgTuval(0, 100)), "Sıfır genişlik reddedilmeli.")
    t2 = svg.SvgTuval(100, 100)
    t2.grup_başlat()
    doğrula(_hata_verir_mi(() => t2.svg_metne()), "Kapatılmamış grup hata vermeli.")
    t3 = svg.SvgTuval(100, 100)
    doğrula(_hata_verir_mi(() => t3.grup_bitir()), "Açılmamış grubu kapatmak hata vermeli.")

işlev test_veri_grafikleri()
    cubuk = svg.çubuk_grafik(["Oca", "Şub", "Mar"], [120, 185.5, 90], başlık: "Aylık Satış")
    doğrula(içerir_mi(cubuk, "Aylık Satış") ve içerir_mi(cubuk, "185.5") ve içerir_mi(cubuk, "<rect "), "Çubuk grafik üretilmeli.")

    cizgi = svg.çizgi_grafik(["Pzt", "Sal", "Çar", "Per"], [-10, 5, 22, 18], başlık: "Sıcaklık")
    doğrula(içerir_mi(cizgi, "<polyline ") ve içerir_mi(cizgi, "<polygon ") ve içerir_mi(cizgi, "-10"), "Çizgi grafik negatif değerlerle çalışmalı.")

    tek_nokta = svg.çizgi_grafik(["Tek"], [42])
    doğrula(içerir_mi(tek_nokta, "<circle "), "Tek noktalı çizgi grafik çalışmalı.")

    pasta = svg.pasta_grafik(["A", "B", "C"], [60, 25, 15], başlık: "Dağılım")
    doğrula(içerir_mi(pasta, "A (60%)") ve içerir_mi(pasta, "<path "), "Pasta grafik dilimleri ve yüzdeleri içermeli.")

    tam_pasta = svg.pasta_grafik(["Tek"], [100])
    doğrula(içerir_mi(tam_pasta, "<circle ") ve içerir_mi(tam_pasta, "Tek (100%)"), "Tek dilimli %100 pasta daire çizmeli.")

    doğrula(_hata_verir_mi(() => svg.çubuk_grafik(["A"], [1, 2])), "Eşleşmeyen boyut reddedilmeli.")
    doğrula(_hata_verir_mi(() => svg.çubuk_grafik(["A"], [-5])), "Negatif çubuk reddedilmeli.")
    doğrula(_hata_verir_mi(() => svg.pasta_grafik(["A"], [0])), "Toplamı sıfır pasta reddedilmeli.")
