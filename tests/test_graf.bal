kullan "graf" gr olarak

işlev test_gezinme_ve_dijkstra()
    g = gr.yönlü_graf()
    g.kenar_ekle("A", "B", 4.0)
    g.kenar_ekle("A", "C", 2.0)
    g.kenar_ekle("C", "B", 1.0)
    g.kenar_ekle("B", "D", 5.0)
    g.kenar_ekle("C", "D", 8.0)
    g.düğüm_ekle("Z")

    doğrula(g.düğüm_sayısı() == 5, "5 düğüm olmalı.")
    doğrula(g.bfs("A") == ["A", "B", "C", "D"], "BFS sırası yanlış.")
    doğrula(g.dfs("A") == ["A", "B", "D", "C"], "DFS sırası yanlış.")

    sonuc = g.en_kısa_yol("A", "D")
    doğrula(sonuc.bulundu ve yakın_mı(sonuc.mesafe, 8.0) ve sonuc.yol == ["A", "C", "B", "D"], "Dijkstra en kısa yol yanlış.")

    ulasilmaz = g.en_kısa_yol("A", "Z")
    doğrula(değil ulasilmaz.bulundu ve uzunluk(ulasilmaz.yol) == 0, "Ulaşılmaz düğüm bulunamadı dönmeli.")

    mesafeler = g.tüm_mesafeler("A")
    doğrula(yakın_mı(mesafeler["B"], 3.0) ve yakın_mı(mesafeler["D"], 8.0), "Tüm mesafeler sözlüğü yanlış.")
    doğrula(değil ("Z" içinde mesafeler), "Ulaşılmaz düğüm mesafeler sözlüğünde olmamalı.")

işlev test_topolojik_ve_dongu()
    # Bağımlılık grafı (DAG)
    dag = gr.kenarlardan_graf([["temel", "fizik"], ["temel", "ses"], ["fizik", "oyun"], ["ses", "oyun"]], yönlü: doğru)
    doğrula(değil dag.döngü_var_mı(), "DAG içinde döngü olmamalı.")
    sira = dag.topolojik_sırala()
    doğrula(sira[0] == "temel" ve sira[-1] == "oyun" ve uzunluk(sira) == 4, "Topolojik sıralama yanlış.")
    doğrula(dag.giriş_derecesi("oyun") == 2 ve dag.derece("temel") == 2, "Derece hesapları yanlış.")

    # Döngülü yönlü graf
    dongulu = gr.kenarlardan_graf([["X", "Y"], ["Y", "Z"], ["Z", "X"]], yönlü: doğru)
    doğrula(dongulu.döngü_var_mı(), "Yönlü döngü algılanmalı.")
    değişken hata_oldu = yanlış
    dene:
        dongulu.topolojik_sırala()
    yakala hata:
        hata_oldu = doğru
    doğrula(hata_oldu, "Döngülü grafta topolojik sıralama hata fırlatmalı.")

işlev test_yonsuz_dongu_ve_bilesenler()
    agac = gr.kenarlardan_graf([["1", "2"], ["1", "3"], ["2", "4"]], yönlü: yanlış)
    agac.kenar_ekle("5", "6", 2.0)
    doğrula(değil agac.döngü_var_mı(), "Ağaç ormanında döngü olmamalı.")
    bilesenler = agac.bağlı_bileşenler()
    doğrula(uzunluk(bilesenler) == 2 ve uzunluk(bilesenler[0]) == 4 ve uzunluk(bilesenler[1]) == 2, "Bağlı bileşenler yanlış.")

    agac.kenar_ekle("3", "4", 1.0)
    doğrula(agac.döngü_var_mı(), "Yönsüz üçgen/çevrim algılanmalı.")
    doğrula(agac.kenar_var_mı("4", "3") ve yakın_mı(agac.kenar_ağırlığı("4", "3"), 1.0), "Yönsüz kenar simetrik olmalı.")
