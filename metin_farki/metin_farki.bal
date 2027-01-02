# metin_farki — Satır, sözcük ve liste farkı (LCS), standart birleşik fark (unified diff) ve yama uygulama

kalıp FarkAdımı
    tür = "eşit"       # "eşit" | "sil" | "ekle"
    değer = ""
    eski_konum = -1
    yeni_konum = -1

kalıp FarkÖzeti
    eşit = 0
    eklenen = 0
    silinen = 0
    değişti_mi = yanlış

işlev _satirlara_bol(m)
    eğer uzunluk(m) == 0 ise
        döndür []
    değişken temiz = değiştir(m, "\r\n", "\n")
    temiz = değiştir(temiz, "\r", "\n")
    değişken parcalar = böl(temiz, "\n")
    eğer uzunluk(parcalar) > 0 ve parcalar[-1] == "" ise
        parcalar.çıkar()
    döndür parcalar

işlev liste_farkı(eski, yeni)
    değişken n = uzunluk(eski)
    değişken m = uzunluk(yeni)

    # Ortak önek ve soneki kırp (büyük listelerde DP tablosunu küçültür)
    değişken bas = 0
    iken bas < n ve bas < m ve eski[bas] == yeni[bas]
        bas += 1
    değişken son_e = n
    değişken son_y = m
    iken son_e > bas ve son_y > bas ve eski[son_e - 1] == yeni[son_y - 1]
        son_e -= 1
        son_y -= 1

    değişken adimlar = []
    değişken p = 0
    iken p < bas
        adimlar.ekle(FarkAdımı(tür: "eşit", değer: eski[p], eski_konum: p, yeni_konum: p))
        p += 1

    # Orta dilimde LCS DP tablosu (sondan başa kurularak baştan sona deterministik okunur)
    değişken an = son_e - bas
    değişken bn = son_y - bas
    değişken sutun = bn + 1
    değişken dp = [0 her _ için 1 .. ((an + 1) * sutun) içinde]

    değişken i = an - 1
    iken i >= 0
        değişken j = bn - 1
        iken j >= 0
            değişken idx = i * sutun + j
            eğer eski[bas + i] == yeni[bas + j] ise
                dp[idx] = dp[(i + 1) * sutun + (j + 1)] + 1
            değilse
                değişken alt = dp[(i + 1) * sutun + j]
                değişken sag = dp[i * sutun + (j + 1)]
                dp[idx] = alt >= sag ise alt yoksa sag
            j -= 1
        i -= 1

    # Yolu geri izle (eşitlik öncelikli, ardından silme, ardından ekleme)
    değişken ii = 0
    değişken jj = 0
    iken ii < an veya jj < bn
        eğer ii < an ve jj < bn ve eski[bas + ii] == yeni[bas + jj] ise
            adimlar.ekle(FarkAdımı(tür: "eşit", değer: eski[bas + ii], eski_konum: bas + ii, yeni_konum: bas + jj))
            ii += 1
            jj += 1
        değilse eğer ii < an ve (jj == bn veya dp[(ii + 1) * sutun + jj] >= dp[ii * sutun + (jj + 1)]) ise
            adimlar.ekle(FarkAdımı(tür: "sil", değer: eski[bas + ii], eski_konum: bas + ii, yeni_konum: -1))
            ii += 1
        değilse
            adimlar.ekle(FarkAdımı(tür: "ekle", değer: yeni[bas + jj], eski_konum: -1, yeni_konum: bas + jj))
            jj += 1

    değişken ke = son_e
    değişken ky = son_y
    iken ke < n
        adimlar.ekle(FarkAdımı(tür: "eşit", değer: eski[ke], eski_konum: ke, yeni_konum: ky))
        ke += 1
        ky += 1

    döndür adimlar

işlev satır_farkı(eski_metin, yeni_metin)
    döndür liste_farkı(_satirlara_bol(eski_metin), _satirlara_bol(yeni_metin))

işlev sözcük_farkı(eski_metin, yeni_metin)
    değişken a = böl(kırp(eski_metin))
    değişken b = böl(kırp(yeni_metin))
    döndür liste_farkı(a, b)

işlev fark_özeti(adımlar)
    değişken esit = 0
    değişken ekle = 0
    değişken sil = 0
    her a içinde adımlar
        eğer a.tür == "eşit" ise
            esit += 1
        değilse eğer a.tür == "ekle" ise
            ekle += 1
        değilse
            sil += 1
    döndür FarkÖzeti(eşit: esit, eklenen: ekle, silinen: sil, değişti_mi: ekle > 0 veya sil > 0)

işlev benzerlik_oranı(eski_metin, yeni_metin)
    değişken a = _satirlara_bol(eski_metin)
    değişken b = _satirlara_bol(yeni_metin)
    değişken toplam = uzunluk(a) + uzunluk(b)
    eğer toplam == 0 ise
        döndür 1.0
    değişken oz = fark_özeti(liste_farkı(a, b))
    döndür (2.0 * oz.eşit) / toplam
örnekler:
    benzerlik_oranı("a\nb\n", "a\nb\n") == 1.0
    benzerlik_oranı("a\nb\n", "a\nc\n") == 0.5

# --- Standart Birleşik Fark (Unified Diff) ---

işlev _blok_baslik(eski_bas, eski_say, yeni_bas, yeni_say)
    değişken e_kisim = eski_say == 1 ise metin(eski_bas) yoksa "{eski_bas},{eski_say}"
    değişken y_kisim = yeni_say == 1 ise metin(yeni_bas) yoksa "{yeni_bas},{yeni_say}"
    döndür "@@ -" + e_kisim + " +" + y_kisim + " @@"

işlev birleşik_fark(eski_metin, yeni_metin, eski_ad = "a", yeni_ad = "b", bağlam = 3)
    eğer bağlam < 0 ise
        hata_fırlat("Bağlam satır sayısı negatif olamaz.")
    değişken a = _satirlara_bol(eski_metin)
    değişken b = _satirlara_bol(yeni_metin)
    değişken adimlar = liste_farkı(a, b)
    değişken n = uzunluk(adimlar)

    # Değişen adımların aralıklarını bul ve bağlamla genişlet
    değişken araliklar = []
    değişken i = 0
    iken i < n
        eğer adimlar[i].tür != "eşit" ise
            değişken bas = i - bağlam
            eğer bas < 0 ise
                bas = 0
            değişken j = i
            iken j < n ve adimlar[j].tür != "eşit"
                j += 1
            değişken son = j + bağlam
            eğer son > n ise
                son = n
            eğer uzunluk(araliklar) > 0 ve bas <= araliklar[-1][1] ise
                araliklar[-1][1] = son
            değilse
                araliklar.ekle([bas, son])
            i = j
        değilse
            i += 1

    eğer uzunluk(araliklar) == 0 ise
        döndür ""

    # Her adımın başındaki (eski_satir, yeni_satir) 0-tabanlı konumlarını hesapla
    değişken e_kon = []
    değişken y_kon = []
    değişken ek = 0
    değişken yk = 0
    her ad içinde adimlar
        e_kon.ekle(ek)
        y_kon.ekle(yk)
        eğer ad.tür == "eşit" ise
            ek += 1
            yk += 1
        değilse eğer ad.tür == "sil" ise
            ek += 1
        değilse
            yk += 1

    değişken cikti = ["--- " + eski_ad, "+++ " + yeni_ad]
    her ar içinde araliklar
        değişken bas = ar[0]
        değişken son = ar[1]
        değişken e_say = 0
        değişken y_say = 0
        değişken govde = []
        değişken k = bas
        iken k < son
            değişken ad = adimlar[k]
            eğer ad.tür == "eşit" ise
                govde.ekle(" " + ad.değer)
                e_say += 1
                y_say += 1
            değilse eğer ad.tür == "sil" ise
                govde.ekle("-" + ad.değer)
                e_say += 1
            değilse
                govde.ekle("+" + ad.değer)
                y_say += 1
            k += 1
        değişken e_bas = e_say == 0 ise e_kon[bas] yoksa e_kon[bas] + 1
        değişken y_bas = y_say == 0 ise y_kon[bas] yoksa y_kon[bas] + 1
        cikti.ekle(_blok_baslik(e_bas, e_say, y_bas, y_say))
        her s içinde govde
            cikti.ekle(s)

    döndür birleştir(cikti, "\n") + "\n"

# --- Birleşik Fark Yaması Uygulama ---

işlev _tam_sayi_oku(s)
    eğer uzunluk(s) == 0 ise
        hata_fırlat("Geçersiz yama bloğu sayısı.")
    değişken sonuc = 0
    her ch içinde s
        değişken r = bul("0123456789", ch, 0)
        eğer r == boş ise
            hata_fırlat("Geçersiz yama bloğu sayısı: " + s)
        sonuc = sonuc * 10 + r
    döndür sonuc

işlev _aralik_coz(parca)
    değişken vir = bul(parca, ",", 0)
    eğer vir == boş ise
        döndür [_tam_sayi_oku(parca), 1]
    döndür [_tam_sayi_oku(parca[:vir]), _tam_sayi_oku(parca[vir + 1:])]

işlev _yama_baslik_coz(satir)
    # "@@ -a,b +c,d @@" -> [e_bas, e_say, y_bas, y_say]
    eğer değil başlar_mı(satir, "@@ -") ise
        hata_fırlat("Geçersiz yama blok başlığı: " + satir)
    değişken kapat = bul(satir, " @@", 4)
    eğer kapat == boş ise
        hata_fırlat("Kapatılmamış yama blok başlığı: " + satir)
    değişken ic = kırp(satir[3 : kapat])
    değişken parcalar = böl(ic, " ")
    eğer uzunluk(parcalar) != 2 veya değil başlar_mı(parcalar[0], "-") veya değil başlar_mı(parcalar[1], "+") ise
        hata_fırlat("Geçersiz yama aralığı: " + satir)
    değişken ea = _aralik_coz(parcalar[0][1:])
    değişken ya = _aralik_coz(parcalar[1][1:])
    döndür [ea[0], ea[1], ya[0], ya[1]]

işlev yama_uygula(metin_deger, yama)
    eğer uzunluk(kırp(yama)) == 0 ise
        döndür metin_deger
    değişken kaynak = _satirlara_bol(metin_deger)
    değişken yama_satirlari = _satirlara_bol(yama)
    değişken sonuc = []
    değişken src_i = 0
    değişken yi = 0
    değişken yn = uzunluk(yama_satirlari)
    değişken blok_sayisi = 0

    iken yi < yn
        değişken s = yama_satirlari[yi]
        eğer başlar_mı(s, "--- ") veya başlar_mı(s, "+++ ") ise
            yi += 1
            devam
        eğer değil başlar_mı(s, "@@ ") ise
            hata_fırlat("Yama satırı beklenmeyen biçimde: " + s)
        blok_sayisi += 1
        değişken ar = _yama_baslik_coz(s)
        değişken e_bas = ar[0]
        değişken e_say = ar[1]
        değişken y_say = ar[3]
        yi += 1

        # Hedef 0-tabanlı başlangıç konumu (eski_say==0 iken e_bas ekleme noktasını gösterir)
        değişken hedef_i = e_say == 0 ise e_bas yoksa e_bas - 1
        eğer hedef_i < src_i veya hedef_i > uzunluk(kaynak) ise
            hata_fırlat("Yama bloğu #{blok_sayisi} kaynak satır sınırları dışında.")
        iken src_i < hedef_i
            sonuc.ekle(kaynak[src_i])
            src_i += 1

        değişken gorulen_e = 0
        değişken gorulen_y = 0
        iken yi < yn ve (gorulen_e < e_say veya gorulen_y < y_say)
            değişken ys = yama_satirlari[yi]
            eğer uzunluk(ys) == 0 ise
                hata_fırlat("Yama bloğu #{blok_sayisi} içinde beklenmeyen boş satır.")
            değişken on = ys[0]
            değişken ic = ys[1:]
            eğer on == " " ise
                eğer src_i >= uzunluk(kaynak) veya kaynak[src_i] != ic ise
                    hata_fırlat("Yama bloğu #{blok_sayisi} bağlam satırı uyuşmuyor.")
                sonuc.ekle(kaynak[src_i])
                src_i += 1
                gorulen_e += 1
                gorulen_y += 1
            değilse eğer on == "-" ise
                eğer src_i >= uzunluk(kaynak) veya kaynak[src_i] != ic ise
                    hata_fırlat("Yama bloğu #{blok_sayisi} silinecek satır uyuşmuyor.")
                src_i += 1
                gorulen_e += 1
            değilse eğer on == "+" ise
                sonuc.ekle(ic)
                gorulen_y += 1
            değilse
                hata_fırlat("Yama bloğu #{blok_sayisi} geçersiz satır öneki: " + on)
            yi += 1

        eğer gorulen_e != e_say veya gorulen_y != y_say ise
            hata_fırlat("Yama bloğu #{blok_sayisi} satır sayısı başlıkla uyuşmuyor.")

    iken src_i < uzunluk(kaynak)
        sonuc.ekle(kaynak[src_i])
        src_i += 1

    eğer uzunluk(sonuc) == 0 ise
        döndür ""
    döndür birleştir(sonuc, "\n") + "\n"
