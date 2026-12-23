# tarih_saat — Gregoryen takvim aritmetiği, ISO çözme/biçimleme, Türkçe adlar ve süre biçimleme

_AY_ADLARI = ["Ocak", "Şubat", "Mart", "Nisan", "Mayıs", "Haziran", "Temmuz", "Ağustos", "Eylül", "Ekim", "Kasım", "Aralık"]
_AY_KISA_ADLARI = ["Oca", "Şub", "Mar", "Nis", "May", "Haz", "Tem", "Ağu", "Eyl", "Eki", "Kas", "Ara"]
_GUN_ADLARI = ["Pazartesi", "Salı", "Çarşamba", "Perşembe", "Cuma", "Cumartesi", "Pazar"]
_GUN_KISA_ADLARI = ["Pzt", "Sal", "Çar", "Per", "Cum", "Cmt", "Paz"]
_AY_GUNLERI = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]

işlev _sifirli(deger, genislik)
    değişken s = metin(deger)
    değişken isaret = ""
    eğer uzunluk(s) > 0 ve s[0] == "-" ise
        isaret = "-"
        s = s[1:]
    iken uzunluk(s) < genislik
        s = "0" + s
    döndür isaret + s

işlev _tam_coz(parca, etiket)
    eğer uzunluk(parca) == 0 ise
        hata_fırlat("Geçersiz " + etiket + ": boş değer.")
    değişken sonuc = 0
    her ch içinde parca
        değişken rakam = -1
        eğer ch == "0" ise
            rakam = 0
        yoksa eğer ch == "1" ise
            rakam = 1
        yoksa eğer ch == "2" ise
            rakam = 2
        yoksa eğer ch == "3" ise
            rakam = 3
        yoksa eğer ch == "4" ise
            rakam = 4
        yoksa eğer ch == "5" ise
            rakam = 5
        yoksa eğer ch == "6" ise
            rakam = 6
        yoksa eğer ch == "7" ise
            rakam = 7
        yoksa eğer ch == "8" ise
            rakam = 8
        yoksa eğer ch == "9" ise
            rakam = 9
        eğer rakam < 0 ise
            hata_fırlat("Geçersiz " + etiket + ": '" + parca + "'")
        sonuc = sonuc * 10 + rakam
    döndür sonuc

işlev artık_yıl_mı(yıl)
    eğer yıl % 400 == 0 ise
        döndür doğru
    eğer yıl % 100 == 0 ise
        döndür yanlış
    döndür yıl % 4 == 0
örnekler:
    artık_yıl_mı(2024) == doğru
    artık_yıl_mı(2026) == yanlış
    artık_yıl_mı(1900) == yanlış
    artık_yıl_mı(2000) == doğru

işlev ay_gün_sayısı(yıl, ay)
    eğer ay < 1 veya ay > 12 ise
        hata_fırlat("Ay 1 ile 12 arasında olmalı.")
    eğer ay == 2 ve artık_yıl_mı(yıl) ise
        döndür 29
    döndür _AY_GUNLERI[ay - 1]
örnekler:
    ay_gün_sayısı(2024, 2) == 29
    ay_gün_sayısı(2026, 2) == 28
    ay_gün_sayısı(2026, 12) == 31

işlev geçerli_tarih_mi(yıl, ay, gün)
    eğer yıl < 1 veya ay < 1 veya ay > 12 ise
        döndür yanlış
    döndür gün >= 1 ve gün <= ay_gün_sayısı(yıl, ay)
örnekler:
    geçerli_tarih_mi(2024, 2, 29) == doğru
    geçerli_tarih_mi(2026, 2, 29) == yanlış
    geçerli_tarih_mi(2026, 13, 1) == yanlış

işlev gün_sayısına(yıl, ay, gün)
    eğer değil geçerli_tarih_mi(yıl, ay, gün) ise
        hata_fırlat("Geçersiz tarih: " + metin(yıl) + "-" + metin(ay) + "-" + metin(gün))
    değişken yy = yıl
    eğer ay <= 2 ise
        yy = yy - 1
    değişken era = yy // 400
    değişken yoe = yy - era * 400
    değişken mp = ay - 3
    eğer ay <= 2 ise
        mp = ay + 9
    değişken doy = (153 * mp + 2) // 5 + gün - 1
    değişken doe = yoe * 365 + yoe // 4 - yoe // 100 + doy
    döndür era * 146097 + doe - 719468
örnekler:
    gün_sayısına(1970, 1, 1) == 0
    gün_sayısına(1970, 1, 2) == 1
    gün_sayısına(2000, 2, 29) == 11016

işlev haftanın_günü(yıl, ay, gün)
    değişken z = gün_sayısına(yıl, ay, gün)
    döndür ((z + 3) % 7 + 7) % 7
örnekler:
    haftanın_günü(1970, 1, 1) == 3
    haftanın_günü(2026, 12, 21) == 0

işlev gün_adı(indeks)
    eğer indeks < 0 veya indeks > 6 ise
        hata_fırlat("Gün indeksi 0 (Pazartesi) ile 6 (Pazar) arasında olmalı.")
    döndür _GUN_ADLARI[indeks]
örnekler:
    gün_adı(0) == "Pazartesi"
    gün_adı(6) == "Pazar"

işlev gün_kısa_adı(indeks)
    eğer indeks < 0 veya indeks > 6 ise
        hata_fırlat("Gün indeksi 0 ile 6 arasında olmalı.")
    döndür _GUN_KISA_ADLARI[indeks]
örnekler:
    gün_kısa_adı(0) == "Pzt"
    gün_kısa_adı(6) == "Paz"

işlev ay_adı(ay)
    eğer ay < 1 veya ay > 12 ise
        hata_fırlat("Ay 1 ile 12 arasında olmalı.")
    döndür _AY_ADLARI[ay - 1]
örnekler:
    ay_adı(1) == "Ocak"
    ay_adı(12) == "Aralık"

işlev ay_kısa_adı(ay)
    eğer ay < 1 veya ay > 12 ise
        hata_fırlat("Ay 1 ile 12 arasında olmalı.")
    döndür _AY_KISA_ADLARI[ay - 1]
örnekler:
    ay_kısa_adı(2) == "Şub"
    ay_kısa_adı(12) == "Ara"

kalıp Tarih:
    yıl = 1970
    ay = 1
    gün = 1

    işlev kur(yıl = 1970, ay = 1, gün = 1)
        eğer değil geçerli_tarih_mi(yıl, ay, gün) ise
            hata_fırlat("Geçersiz tarih: " + metin(yıl) + "-" + metin(ay) + "-" + metin(gün))
        bu.yıl = yıl
        bu.ay = ay
        bu.gün = gün

    işlev seri()
        döndür gün_sayısına(bu.yıl, bu.ay, bu.gün)

    işlev iso()
        döndür _sifirli(bu.yıl, 4) + "-" + _sifirli(bu.ay, 2) + "-" + _sifirli(bu.gün, 2)

    işlev türkçe()
        döndür metin(bu.gün) + " " + ay_adı(bu.ay) + " " + metin(bu.yıl)

    işlev uzun_türkçe()
        döndür bu.türkçe() + " " + bu.haftanın_günü_adı()

    işlev gün_ekle(adet)
        döndür gün_sayısından(bu.seri() + adet)

    işlev ay_ekle(adet)
        değişken toplam_ay = (bu.yıl * 12 + (bu.ay - 1)) + adet
        değişken yeni_yil = toplam_ay // 12
        değişken yeni_ay = toplam_ay - yeni_yil * 12 + 1
        eğer yeni_yil < 1 ise
            hata_fırlat("Yıl 1'den küçük olamaz.")
        değişken son_gun = ay_gün_sayısı(yeni_yil, yeni_ay)
        değişken yeni_gun = bu.gün
        eğer yeni_gun > son_gun ise
            yeni_gun = son_gun
        döndür Tarih(yeni_yil, yeni_ay, yeni_gun)

    işlev fark_gün(diğer)
        döndür bu.seri() - diğer.seri()

    işlev haftanın_günü()
        döndür haftanın_günü(bu.yıl, bu.ay, bu.gün)

    işlev haftanın_günü_adı()
        döndür gün_adı(bu.haftanın_günü())

    işlev hafta_sonu_mu()
        döndür bu.haftanın_günü() >= 5

    işlev yılın_günü()
        döndür bu.seri() - gün_sayısına(bu.yıl, 1, 1) + 1

    işlev önce_mi(diğer)
        döndür bu.seri() < diğer.seri()

    işlev sonra_mı(diğer)
        döndür bu.seri() > diğer.seri()

işlev gün_sayısından(seri)
    değişken zz = seri + 719468
    değişken era = zz // 146097
    değişken doe = zz - era * 146097
    değişken yoe = (doe - doe // 1460 + doe // 36524 - doe // 146096) // 365
    değişken yil = yoe + era * 400
    değişken doy = doe - (365 * yoe + yoe // 4 - yoe // 100)
    değişken mp = (5 * doy + 2) // 153
    değişken gun = doy - (153 * mp + 2) // 5 + 1
    değişken ay = mp + 3
    eğer mp >= 10 ise
        ay = mp - 9
    eğer ay <= 2 ise
        yil = yil + 1
    döndür Tarih(yil, ay, gun)

işlev iso_çöz(metin_deger)
    değişken temiz = kırp(metin_deger)
    değişken parcalar = böl(temiz, "-")
    eğer uzunluk(parcalar) != 3 ise
        hata_fırlat("ISO tarih biçimi 'YYYY-AA-GG' olmalı: '" + metin_deger + "'")
    değişken y = _tam_coz(parcalar[0], "yıl")
    değişken a = _tam_coz(parcalar[1], "ay")
    değişken g = _tam_coz(parcalar[2], "gün")
    döndür Tarih(y, a, g)

işlev bugün()
    # zaman() yerel tarih ve saati "YYYY-AA-GG SS:DD:SS" biçiminde verir; ilk 10 karakter bugünün ISO tarihidir
    döndür iso_çöz(zaman()[0:10])

kalıp Saat:
    saat = 0
    dakika = 0
    saniye = 0

    işlev kur(saat = 0, dakika = 0, saniye = 0)
        eğer saat < 0 veya saat > 23 ise
            hata_fırlat("Saat 0 ile 23 arasında olmalı.")
        eğer dakika < 0 veya dakika > 59 ise
            hata_fırlat("Dakika 0 ile 59 arasında olmalı.")
        eğer saniye < 0 veya saniye > 59 ise
            hata_fırlat("Saniye 0 ile 59 arasında olmalı.")
        bu.saat = saat
        bu.dakika = dakika
        bu.saniye = saniye

    işlev toplam_saniye()
        döndür bu.saat * 3600 + bu.dakika * 60 + bu.saniye

    işlev saniye_ekle(adet)
        değişken t = ((bu.toplam_saniye() + adet) % 86400 + 86400) % 86400
        değişken sa = t // 3600
        değişken dk = (t % 3600) // 60
        değişken sn = t % 60
        döndür Saat(sa, dk, sn)

    işlev fark_saniye(diğer)
        döndür bu.toplam_saniye() - diğer.toplam_saniye()

    işlev metne()
        döndür _sifirli(bu.saat, 2) + ":" + _sifirli(bu.dakika, 2) + ":" + _sifirli(bu.saniye, 2)

    işlev kısa_metne()
        döndür _sifirli(bu.saat, 2) + ":" + _sifirli(bu.dakika, 2)

işlev saat_çöz(metin_deger)
    değişken temiz = kırp(metin_deger)
    değişken parcalar = böl(temiz, ":")
    eğer uzunluk(parcalar) != 2 ve uzunluk(parcalar) != 3 ise
        hata_fırlat("Saat biçimi 'SS:DD' veya 'SS:DD:SN' olmalı: '" + metin_deger + "'")
    değişken sa = _tam_coz(parcalar[0], "saat")
    değişken dk = _tam_coz(parcalar[1], "dakika")
    değişken sn = 0
    eğer uzunluk(parcalar) == 3 ise
        sn = _tam_coz(parcalar[2], "saniye")
    döndür Saat(sa, dk, sn)

işlev süre_biçimle(saniye)
    eğer saniye < 0 ise
        hata_fırlat("Süre negatif olamaz.")
    değişken gun = saniye // 86400
    değişken kalan = saniye % 86400
    değişken sa = kalan // 3600
    kalan = kalan % 3600
    değişken dk = kalan // 60
    değişken sn = kalan % 60
    eğer gun > 0 ise
        döndür metin(gun) + " gün " + _sifirli(sa, 2) + " sa " + _sifirli(dk, 2) + " dk"
    eğer sa > 0 ise
        döndür metin(sa) + " sa " + _sifirli(dk, 2) + " dk " + _sifirli(sn, 2) + " sn"
    eğer dk > 0 ise
        döndür metin(dk) + " dk " + _sifirli(sn, 2) + " sn"
    döndür metin(sn) + " sn"
örnekler:
    süre_biçimle(45) == "45 sn"
    süre_biçimle(125) == "2 dk 05 sn"
    süre_biçimle(3665) == "1 sa 01 dk 05 sn"

işlev kronometre_biçimle(saniye)
    eğer saniye < 0 ise
        hata_fırlat("Süre negatif olamaz.")
    değişken sa = saniye // 3600
    değişken dk = (saniye % 3600) // 60
    değişken sn = saniye % 60
    eğer sa > 0 ise
        döndür _sifirli(sa, 2) + ":" + _sifirli(dk, 2) + ":" + _sifirli(sn, 2)
    döndür _sifirli(dk, 2) + ":" + _sifirli(sn, 2)
örnekler:
    kronometre_biçimle(65) == "01:05"
    kronometre_biçimle(3665) == "01:01:05"

işlev ardışık_gün_mü(önceki, sonraki)
    döndür sonraki.fark_gün(önceki) == 1

işlev günlük_seri_güncelle(son_tarih_iso, bugün_iso, mevcut_seri)
    değişken bugun = iso_çöz(bugün_iso)
    eğer uzunluk(kırp(son_tarih_iso)) == 0 ise
        döndür 1
    değişken onceki = iso_çöz(son_tarih_iso)
    değişken fark = bugun.fark_gün(onceki)
    eğer fark <= 0 ise
        döndür mevcut_seri
    eğer fark == 1 ise
        döndür mevcut_seri + 1
    döndür 1
örnekler:
    günlük_seri_güncelle("", "2026-12-21", 0) == 1
    günlük_seri_güncelle("2026-12-20", "2026-12-21", 3) == 4
    günlük_seri_güncelle("2026-12-21", "2026-12-21", 4) == 4
    günlük_seri_güncelle("2026-12-18", "2026-12-21", 5) == 1
