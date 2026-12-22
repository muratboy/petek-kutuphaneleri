# csv_araclari — RFC 4180 uyumlu CSV ayrıştırıcı/yazıcı ve yapılandırılmış Tablo sorgu motoru

işlev csv_ayrıştır(metin_veri, ayraç = ",")
    eğer uzunluk(ayraç) != 1 ise
        hata_fırlat("CSV ayracı tek karakter olmalı.")
    değişken satirlar = []
    değişken n = uzunluk(metin_veri)
    eğer n == 0 ise
        döndür satirlar
    değişken satir = []
    değişken alan = []
    değişken tirnakta = yanlış
    değişken i = 0
    iken i < n
        değişken ch = metin_veri[i]
        eğer tirnakta ise
            eğer ch == "\"" ise
                eğer i + 1 < n ve metin_veri[i + 1] == "\"" ise
                    alan.ekle("\"")
                    i += 2
                    devam
                tirnakta = yanlış
                i += 1
                devam
            alan.ekle(ch)
            i += 1
            devam
        eğer ch == "\"" ve uzunluk(alan) == 0 ise
            tirnakta = doğru
            i += 1
            devam
        eğer ch == ayraç ise
            satir.ekle(birleştir(alan, ""))
            alan = []
            i += 1
            devam
        eğer ch == "\r" ise
            satir.ekle(birleştir(alan, ""))
            satirlar.ekle(satir)
            satir = []
            alan = []
            eğer i + 1 < n ve metin_veri[i + 1] == "\n" ise
                i += 2
            değilse
                i += 1
            devam
        eğer ch == "\n" ise
            satir.ekle(birleştir(alan, ""))
            satirlar.ekle(satir)
            satir = []
            alan = []
            i += 1
            devam
        alan.ekle(ch)
        i += 1
    eğer tirnakta ise
        hata_fırlat("Kapanmamış CSV tırnak işareti.")
    eğer uzunluk(alan) > 0 veya uzunluk(satir) > 0 ise
        satir.ekle(birleştir(alan, ""))
        satirlar.ekle(satir)
    döndür satirlar
örnekler:
    csv_ayrıştır("ad,puan\nAli,10\n\"Can, E.\",20") == [["ad", "puan"], ["Ali", "10"], ["Can, E.", "20"]]

işlev _hucre_kacir(deger, ayrac)
    değişken gerek = içerir_mi(deger, ayrac) veya içerir_mi(deger, "\"") veya içerir_mi(deger, "\n") veya içerir_mi(deger, "\r")
    eğer değil gerek ise
        döndür deger
    döndür "\"" + değiştir(deger, "\"", "\"\"") + "\""

işlev csv_yaz(satırlar, ayraç = ",")
    eğer uzunluk(ayraç) != 1 ise
        hata_fırlat("CSV ayracı tek karakter olmalı.")
    değişken cikti = []
    her satir içinde satırlar
        değişken hucreler = []
        her h içinde satir
            hucreler.ekle(_hucre_kacir(h, ayraç))
        cikti.ekle(birleştir(hucreler, ayraç))
    döndür birleştir(cikti, "\n")
örnekler:
    csv_yaz([["ad", "not"], ["Ayşe, K.", "95"]]) == "ad,not\n\"Ayşe, K.\",95"

işlev _satir_kucuk_mu(a, b, idx, sayisal, ters)
    değişken kucuk = yanlış
    eğer sayisal ise
        değişken sa = sayı(a[idx]) + 0.0
        değişken sb = sayı(b[idx]) + 0.0
        eğer ters ise
            kucuk = sa > sb
        değilse
            kucuk = sa < sb
    değilse
        eğer ters ise
            kucuk = a[idx] > b[idx]
        değilse
            kucuk = a[idx] < b[idx]
    döndür kucuk

işlev _satirlari_sirala(satirlar, idx, sayisal, ters)
    değişken n = uzunluk(satirlar)
    eğer n <= 1 ise
        döndür kopya(satirlar)
    değişken orta = n // 2
    değişken sol = _satirlari_sirala(satirlar[:orta], idx, sayisal, ters)
    değişken sag = _satirlari_sirala(satirlar[orta:], idx, sayisal, ters)
    değişken sonuc = []
    değişken i = 0
    değişken j = 0
    iken i < uzunluk(sol) ve j < uzunluk(sag)
        eğer _satir_kucuk_mu(sag[j], sol[i], idx, sayisal, ters) ise
            sonuc.ekle(sag[j])
            j += 1
        değilse
            sonuc.ekle(sol[i])
            i += 1
    iken i < uzunluk(sol)
        sonuc.ekle(sol[i])
        i += 1
    iken j < uzunluk(sag)
        sonuc.ekle(sag[j])
        j += 1
    döndür sonuc

kalıp Tablo:
    başlıklar = []
    satırlar = []
    sütun_indeks = {}

    işlev kur(başlıklar, satırlar = [])
        eğer uzunluk(başlıklar) == 0 ise
            hata_fırlat("Tablo en az bir başlık sütunu içermeli.")
        bu.başlıklar = kopya(başlıklar)
        bu.sütun_indeks = {}
        değişken i = 0
        iken i < uzunluk(bu.başlıklar)
            bu.sütun_indeks[bu.başlıklar[i]] = i
            i += 1
        bu.satırlar = []
        değişken beklenen = uzunluk(bu.başlıklar)
        her s içinde satırlar
            değişken kopya_s = kopya(s)
            iken uzunluk(kopya_s) < beklenen
                kopya_s.ekle("")
            bu.satırlar.ekle(kopya_s[:beklenen])

    işlev satır_sayısı()
        döndür uzunluk(bu.satırlar)

    işlev sütun_sayısı()
        döndür uzunluk(bu.başlıklar)

    işlev sütun_indeksi(ad)
        eğer değil (ad içinde bu.sütun_indeks) ise
            hata_fırlat("Sütun bulunamadı: '" + ad + "'")
        döndür bu.sütun_indeks[ad]

    işlev al(satır_idx, sütun_ad)
        eğer satır_idx < 0 veya satır_idx >= uzunluk(bu.satırlar) ise
            hata_fırlat("Satır indeksi sınır dışında.")
        döndür bu.satırlar[satır_idx][bu.sütun_indeksi(sütun_ad)]

    işlev sütun(ad)
        değişken idx = bu.sütun_indeksi(ad)
        değişken sonuc = []
        her s içinde bu.satırlar
            sonuc.ekle(s[idx])
        döndür sonuc

    işlev sayı_sütunu(ad)
        değişken idx = bu.sütun_indeksi(ad)
        değişken sonuc = []
        her s içinde bu.satırlar
            sonuc.ekle(sayı(s[idx]) + 0.0)
        döndür sonuc

    işlev satır_sözlük(satır_idx)
        eğer satır_idx < 0 veya satır_idx >= uzunluk(bu.satırlar) ise
            hata_fırlat("Satır indeksi sınır dışında.")
        değişken soz = {}
        değişken s = bu.satırlar[satır_idx]
        değişken i = 0
        iken i < uzunluk(bu.başlıklar)
            soz[bu.başlıklar[i]] = s[i]
            i += 1
        döndür soz

    işlev sütun_seç(adlar)
        değişken indeksler = []
        her ad içinde adlar
            indeksler.ekle(bu.sütun_indeksi(ad))
        değişken yeni_satirlar = []
        her s içinde bu.satırlar
            değişken ns = []
            her idx içinde indeksler
                ns.ekle(s[idx])
            yeni_satirlar.ekle(ns)
        döndür Tablo(adlar, yeni_satirlar)

    işlev süz_eşit(sütun_ad, değer)
        değişken idx = bu.sütun_indeksi(sütun_ad)
        değişken kalan = []
        her s içinde bu.satırlar
            eğer s[idx] == değer ise
                kalan.ekle(s)
        döndür Tablo(bu.başlıklar, kalan)

    işlev süz_sayı_büyük(sütun_ad, eşik)
        değişken idx = bu.sütun_indeksi(sütun_ad)
        değişken e = eşik + 0.0
        değişken kalan = []
        her s içinde bu.satırlar
            eğer sayı(s[idx]) + 0.0 > e ise
                kalan.ekle(s)
        döndür Tablo(bu.başlıklar, kalan)

    işlev süz_sayı_küçük(sütun_ad, eşik)
        değişken idx = bu.sütun_indeksi(sütun_ad)
        değişken e = eşik + 0.0
        değişken kalan = []
        her s içinde bu.satırlar
            eğer sayı(s[idx]) + 0.0 < e ise
                kalan.ekle(s)
        döndür Tablo(bu.başlıklar, kalan)

    işlev süz(koşul)
        değişken kalan = []
        değişken i = 0
        iken i < uzunluk(bu.satırlar)
            eğer koşul(bu.satır_sözlük(i)) ise
                kalan.ekle(bu.satırlar[i])
            i += 1
        döndür Tablo(bu.başlıklar, kalan)

    işlev sırala_sütun(sütun_ad, sayısal = yanlış, ters = yanlış)
        değişken idx = bu.sütun_indeksi(sütun_ad)
        döndür Tablo(bu.başlıklar, _satirlari_sirala(bu.satırlar, idx, sayısal, ters))

    işlev sayım_grupla(sütun_ad)
        değişken idx = bu.sütun_indeksi(sütun_ad)
        değişken sayac = {}
        her s içinde bu.satırlar
            değişken anahtar = s[idx]
            eğer anahtar içinde sayac ise
                sayac[anahtar] = sayac[anahtar] + 1
            değilse
                sayac[anahtar] = 1
        döndür sayac

    işlev toplam_grupla(grup_sütun, değer_sütun)
        değişken gi = bu.sütun_indeksi(grup_sütun)
        değişken di = bu.sütun_indeksi(değer_sütun)
        değişken toplamlar = {}
        her s içinde bu.satırlar
            değişken anahtar = s[gi]
            değişken v = sayı(s[di]) + 0.0
            eğer anahtar içinde toplamlar ise
                toplamlar[anahtar] = toplamlar[anahtar] + v
            değilse
                toplamlar[anahtar] = v
        döndür toplamlar

    işlev ilk(adet)
        eğer adet <= 0 ise
            döndür Tablo(bu.başlıklar, [])
        döndür Tablo(bu.başlıklar, bu.satırlar[:adet])

    işlev csv_metne(ayraç = ",")
        değişken tum = [bu.başlıklar]
        her s içinde bu.satırlar
            tum.ekle(s)
        döndür csv_yaz(tum, ayraç)

işlev tablo_çöz(metin_veri, ayraç = ",")
    değişken satirlar = csv_ayrıştır(metin_veri, ayraç)
    eğer uzunluk(satirlar) == 0 ise
        hata_fırlat("Boş CSV verisinden tablo oluşturulamaz.")
    döndür Tablo(satirlar[0], satirlar[1:])
örnekler:
    tablo_çöz("ad,puan\nAli,10\nEce,25").satır_sayısı() == 2
