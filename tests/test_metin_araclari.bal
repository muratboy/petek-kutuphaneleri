kullan "metin_araclari" ma olarak

işlev test_hizalama_ve_kisaltma()
    doğrula(ma.tekrarla("=", 4) == "====", "tekrarla yanlış.")
    doğrula(ma.hizala_sol("çay", 5) == "çay  ", "Türkçe karakterli sol hizalama yanlış.")
    doğrula(ma.hizala_sağ("7", 3, "0") == "007", "Sağ hizalama yanlış.")
    doğrula(ma.ortala("arı", 7, ".") == "..arı..", "Ortalama yanlış.")
    doğrula(ma.kısalt("Programlama", 8) == "Progr...", "Kısaltma yanlış.")
    doğrula(ma.kısalt("Ankara", 8) == "Ankara", "Sığan metin kısalmamalı.")

işlev test_sarma_slug_ve_sablon()
    satirlar = ma.sarmala("Türkçe metin sarma örneği\nYeni satır", 15)
    doğrula(satirlar == ["Türkçe metin", "sarma örneği", "Yeni satır"], "Paragraflı sarma yanlış.")

    doğrula(ma.slugla("Çiçek & Böcek — Şehir İçi!") == "cicek-bocek-sehir-ici", "Türkçe slug yanlış.")
    doğrula(ma.slugla("ÇIĞ ÖŞÜ", "_") == "cig_osu", "Büyük Türkçe harf slug yanlış.")

    sonuc = ma.şablon_doldur("{{sehir}}: {{sicaklik}} derece", {"sehir": "Antalya", "sicaklik": "24"})
    doğrula(sonuc == "Antalya: 24 derece", "Şablon doldurma yanlış.")

işlev test_levenshtein_ve_tablo()
    doğrula(ma.düzenleme_uzaklığı("petek", "petek") == 0, "Eşit metinlerde uzaklık 0 olmalı.")
    doğrula(ma.düzenleme_uzaklığı("kalem", "kelam") == 2, "kalem->kelam uzaklığı 2 olmalı.")
    doğrula(yakın_mı(ma.benzerlik("kalem", "kelam"), 0.6), "Benzerlik 0.6 olmalı.")
    doğrula(ma.benzerlik("", "") == 1.0, "İki boş metnin benzerliği 1.0 olmalı.")

    tablo = ma.tablo_çiz(["Ad", "Puan"], [["Ankara", "100"], ["İzmir", "250"]])
    doğrula(başlar_mı(tablo, "┌"), "Tablo üst çizgiyle başlamalı.")
    doğrula("│ Ankara │ 100  │" tablo içinde, "Tablo hücreleri düzgün hizalanmalı.")

    kutu = ma.kutu_çiz("Özet", ["Toplam: 8"])
    doğrula("│   Özet    │" kutu içinde ve "│ Toplam: 8 │" kutu içinde, "Kutu çizimi yanlış.")
