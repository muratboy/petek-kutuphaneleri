# metin_araclari — Türkçe uyumlu metin hizalama, sarma, slug, şablon, Levenshtein ve tablo çizimi

işlev tekrarla(parça, adet)
    eğer adet <= 0 veya uzunluk(parça) == 0 ise
        döndür ""
    değişken parçalar = []
    değişken i = 0
    i < adet iken
        parçalar.ekle(parça)
        i += 1
    döndür birleştir(parçalar)
örnekler:
    tekrarla("ab", 3) == "ababab"
    tekrarla("-", 0) == ""

işlev hizala_sol(m, genişlik, dolgu = " ")
    değişken eksik = genişlik - uzunluk(m)
    eğer eksik <= 0 ise
        döndür m
    döndür m + tekrarla(dolgu, eksik)
örnekler:
    hizala_sol("arı", 5) == "arı  "
    hizala_sol("petek", 3) == "petek"

işlev hizala_sağ(m, genişlik, dolgu = " ")
    değişken eksik = genişlik - uzunluk(m)
    eğer eksik <= 0 ise
        döndür m
    döndür tekrarla(dolgu, eksik) + m
örnekler:
    hizala_sağ("42", 5, "0") == "00042"

işlev ortala(m, genişlik, dolgu = " ")
    değişken eksik = genişlik - uzunluk(m)
    eğer eksik <= 0 ise
        döndür m
    değişken sol = eksik // 2
    değişken sag = eksik - sol
    döndür tekrarla(dolgu, sol) + m + tekrarla(dolgu, sag)
örnekler:
    ortala("bal", 7, "-") == "--bal--"

işlev kısalt(m, en_fazla, ek = "...")
    eğer en_fazla < 0 ise
        hata_fırlat("en_fazla negatif olamaz.")
    eğer uzunluk(m) <= en_fazla ise
        döndür m
    eğer en_fazla <= uzunluk(ek) ise
        döndür ek[:en_fazla]
    döndür m[:en_fazla - uzunluk(ek)] + ek
örnekler:
    kısalt("Türkçe Programlama", 10) == "Türkçe ..."
    kısalt("Petek", 10) == "Petek"

işlev sarmala(m, genişlik)
    eğer genişlik <= 0 ise
        hata_fırlat("Sarma genişliği sıfırdan büyük olmalı.")
    değişken temiz = değiştir(m, "\r\n", "\n")
    değişken paragraflar = böl(temiz, "\n")
    değişken sonuç = []
    her paragraf içinde paragraflar
        değişken kelimeler = böl(kırp(paragraf))
        eğer uzunluk(kelimeler) == 0 ise
            sonuç.ekle("")
            devam
        değişken satır = kelimeler[0]
        değişken i = 1
        i < uzunluk(kelimeler) iken
            değişken k = kelimeler[i]
            eğer uzunluk(satır) + 1 + uzunluk(k) <= genişlik ise
                satır = satır + " " + k
            değilse
                sonuç.ekle(satır)
                satır = k
            i += 1
        sonuç.ekle(satır)
    döndür sonuç
örnekler:
    sarmala("bir iki üç dört", 7) == ["bir iki", "üç dört"]

işlev _turkce_ascii_karakter(ch)
    eğer ch == "ç" veya ch == "Ç" ise
        döndür "c"
    eğer ch == "ğ" veya ch == "Ğ" ise
        döndür "g"
    eğer ch == "ı" veya ch == "I" veya ch == "İ" veya ch == "i" ise
        döndür "i"
    eğer ch == "ö" veya ch == "Ö" ise
        döndür "o"
    eğer ch == "ş" veya ch == "Ş" ise
        döndür "s"
    eğer ch == "ü" veya ch == "Ü" ise
        döndür "u"
    döndür küçük_harf(ch)

işlev slugla(m, ayraç = "-")
    sabit IZINLI = "abcdefghijklmnopqrstuvwxyz0123456789"
    değişken parçalar = []
    değişken onceki_ayrac = doğru
    her ch içinde karakterler(m)
        değişken c = _turkce_ascii_karakter(ch)
        eğer c IZINLI içinde ise
            parçalar.ekle(c)
            onceki_ayrac = yanlış
        değilse eğer değil onceki_ayrac ise
            parçalar.ekle(ayraç)
            onceki_ayrac = doğru
    eğer uzunluk(parçalar) > 0 ve parçalar[-1] == ayraç ise
        parçalar.çıkar()
    döndür birleştir(parçalar)
örnekler:
    slugla("İstanbul & İzmir 2026!") == "istanbul-izmir-2026"
    slugla("  İstanbul Şehir İçi  ", "_") == "istanbul_sehir_ici"

işlev şablon_doldur(şablon, değerler)
    değişken sonuç = şablon
    her k içinde anahtarlar(değerler)
        değişken yer = "{{" + k + "}}"
        sonuç = değiştir(sonuç, yer, değerler[k])
    döndür sonuç
örnekler:
    şablon_doldur("Merhaba {{ad}}, puan: {{puan}}", {"ad": "Ada", "puan": "42"}) == "Merhaba Ada, puan: 42"

işlev düzenleme_uzaklığı(a, b)
    değişken ha = karakterler(a)
    değişken hb = karakterler(b)
    değişken na = uzunluk(ha)
    değişken nb = uzunluk(hb)
    eğer na == 0 ise
        döndür nb
    eğer nb == 0 ise
        döndür na
    değişken onceki = []
    değişken j = 0
    j <= nb iken
        onceki.ekle(j)
        j += 1
    değişken i = 1
    i <= na iken
        değişken simdiki = [i]
        j = 1
        j <= nb iken
            değişken maliyet = ha[i - 1] == hb[j - 1] ise 0 yoksa 1
            değişken silme = onceki[j] + 1
            değişken ekleme = simdiki[j - 1] + 1
            değişken degis = onceki[j - 1] + maliyet
            değişken en_az = silme < ekleme ise silme yoksa ekleme
            eğer degis < en_az ise
                en_az = degis
            simdiki.ekle(en_az)
            j += 1
        onceki = simdiki
        i += 1
    döndür onceki[nb]
örnekler:
    düzenleme_uzaklığı("petek", "petek") == 0
    düzenleme_uzaklığı("kedi", "yedi") == 1
    düzenleme_uzaklığı("çay", "çayır") == 2

işlev benzerlik(a, b)
    değişken en_uzun = uzunluk(a) > uzunluk(b) ise uzunluk(a) yoksa uzunluk(b)
    eğer en_uzun == 0 ise
        döndür 1.0
    döndür 1.0 - (düzenleme_uzaklığı(a, b) / (en_uzun + 0.0))
örnekler:
    benzerlik("petek", "petek") == 1.0
    benzerlik("kedi", "yedi") == 0.75

işlev tablo_çiz(başlıklar, satırlar)
    değişken sutun_sayisi = uzunluk(başlıklar)
    eğer sutun_sayisi == 0 ise
        döndür ""
    değişken genislikler = []
    her b içinde başlıklar
        genislikler.ekle(uzunluk(b))
    her s içinde satırlar
        değişken i = 0
        i < sutun_sayisi iken
            değişken hucre = i < uzunluk(s) ise s[i] yoksa ""
            eğer uzunluk(hucre) > genislikler[i] ise
                genislikler[i] = uzunluk(hucre)
            i += 1

    değişken ust_p = []
    değişken orta_p = []
    değişken alt_p = []
    her g içinde genislikler
        değişken cizgi = tekrarla("─", g + 2)
        ust_p.ekle(cizgi)
        orta_p.ekle(cizgi)
        alt_p.ekle(cizgi)

    değişken cikti = ["┌" + birleştir(ust_p, "┬") + "┐"]
    değişken bas_h = []
    değişken i = 0
    i < sutun_sayisi iken
        bas_h.ekle(" " + hizala_sol(başlıklar[i], genislikler[i]) + " ")
        i += 1
    cikti.ekle("│" + birleştir(bas_h, "│") + "│")
    cikti.ekle("├" + birleştir(orta_p, "┼") + "┤")

    her s içinde satırlar
        değişken h_ler = []
        i = 0
        i < sutun_sayisi iken
            değişken hucre = i < uzunluk(s) ise s[i] yoksa ""
            h_ler.ekle(" " + hizala_sol(hucre, genislikler[i]) + " ")
            i += 1
        cikti.ekle("│" + birleştir(h_ler, "│") + "│")

    cikti.ekle("└" + birleştir(alt_p, "┴") + "┘")
    döndür birleştir(cikti, "\n")

işlev kutu_çiz(başlık, satırlar)
    değişken en_genis = uzunluk(başlık)
    her s içinde satırlar
        eğer uzunluk(s) > en_genis ise
            en_genis = uzunluk(s)
    değişken yatay = tekrarla("─", en_genis + 2)
    değişken cikti = ["┌" + yatay + "┐"]
    eğer uzunluk(başlık) > 0 ise
        cikti.ekle("│ " + ortala(başlık, en_genis) + " │")
        cikti.ekle("├" + yatay + "┤")
    her s içinde satırlar
        cikti.ekle("│ " + hizala_sol(s, en_genis) + " │")
    cikti.ekle("└" + yatay + "┘")
    döndür birleştir(cikti, "\n")
