kullan "ifade_cozucu" ic olarak

işlev test_oncelik_ve_birlestirme()
    doğrula(yakın_mı(ic.hesapla("2 + 3 * 4"), 14.0), "Çarpma toplamadan öncelikli olmalı.")
    doğrula(yakın_mı(ic.hesapla("(2 + 3) * 4"), 20.0), "Parantez önceliği yanlış.")
    doğrula(yakın_mı(ic.hesapla("2 ^ 3 ^ 2"), 512.0), "Üs sağdan birleşmeli (2^(3^2)=512).")
    doğrula(yakın_mı(ic.hesapla("-2 ^ 2"), -4.0), "Tekli eksi üsten düşük öncelikli olmalı.")
    doğrula(yakın_mı(ic.hesapla("(-2) ^ 2"), 4.0), "Parantezli eksi karesi +4 olmalı.")
    doğrula(yakın_mı(ic.hesapla("2 ^ -2"), 0.25), "Negatif tam üs 0.25 olmalı.")
    doğrula(yakın_mı(ic.hesapla("17 // 5 + 17 % 5"), 5.0), "Tam bölme ve mod yanlış.")

işlev test_degisken_ve_islevler()
    formul = ic.derle("sınırla(hız + süre * 6, 380, 900) + mutlak(-10)")
    doğrula(formul.değişkenler() == ["hız", "süre"], "Türkçe değişken adları çıkarılmalı.")
    doğrula(yakın_mı(formul.hesapla({"hız": 380.0, "süre": 20.0}), 510.0), "Normal aralık hesabı yanlış.")
    doğrula(yakın_mı(formul.hesapla({"hız": 380.0, "süre": 150.0}), 910.0), "Üst sınır kırpması yanlış.")

    doğrula(yakın_mı(ic.hesapla("karekök(9) + en_büyük(2, 7) + en_küçük(4, 1)"), 11.0), "Yerleşik işlevler yanlış.")
    doğrula(yakın_mı(ic.hesapla("sinüs(90) + kosinüs(0)"), 2.0), "Trigonometrik işlevler derece olmalı.")
    doğrula(yakın_mı(ic.hesapla("pi * 2"), 6.283185307179586), "pi sabiti yanlış.")

işlev test_gecerlilik_ve_hatalar()
    doğrula(ic.geçerli_mi("3 * (x + 1)") ve değil ic.geçerli_mi("3 * (x + 1"), "Parantez kontrolü yanlış.")
    doğrula(değil ic.geçerli_mi("") ve değil ic.geçerli_mi("1 + * 2"), "Hatalı ifadeler reddedilmeli.")

    değişken sifir_hata = yanlış
    dene:
        ic.hesapla("10 / (5 - 5)")
    yakala hata:
        sifir_hata = doğru
    doğrula(sifir_hata, "Sıfıra bölme hata fırlatmalı.")

    değişken tanimsiz_hata = yanlış
    dene:
        ic.hesapla("bilinmeyen + 1")
    yakala hata:
        tanimsiz_hata = doğru
    doğrula(tanimsiz_hata, "Tanımsız değişken hata fırlatmalı.")
