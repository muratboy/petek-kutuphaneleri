kullan "tarih_saat" ts olarak

işlev test_takvim_ve_artik_yil()
    doğrula(ts.artık_yıl_mı(2000) ve ts.artık_yıl_mı(2024), "2000 ve 2024 artık yıl olmalı.")
    doğrula(değil ts.artık_yıl_mı(1900) ve değil ts.artık_yıl_mı(2026), "1900 ve 2026 artık yıl olmamalı.")
    doğrula(ts.ay_gün_sayısı(2024, 2) == 29 ve ts.ay_gün_sayısı(2026, 2) == 28, "Şubat gün sayıları yanlış.")
    doğrula(ts.geçerli_tarih_mi(2024, 2, 29) ve değil ts.geçerli_tarih_mi(2025, 2, 29), "Artık gün doğrulaması yanlış.")

    t0 = ts.Tarih(1970, 1, 1)
    doğrula(t0.seri() == 0 ve t0.haftanın_günü() == 3 ve t0.haftanın_günü_adı() == "Perşembe", "Epoch 1970-01-01 Perşembe olmalı.")

    artik = ts.Tarih(2000, 2, 29)
    doğrula(ts.gün_sayısından(artik.seri()) == artik, "Seri -> Tarih gidiş dönüşü bozuk.")
    doğrula(artik.yılın_günü() == 60, "2000-02-29 yılın 60. günü olmalı.")

işlev test_tarih_aritmetigi_ve_turkce()
    t = ts.iso_çöz("2026-12-21")
    doğrula(t.iso() == "2026-12-21", "ISO biçimleme yanlış.")
    doğrula(t.türkçe() == "21 Aralık 2026", "Türkçe tarih yanlış.")
    doğrula(t.uzun_türkçe() == "21 Aralık 2026 Pazartesi", "Uzun Türkçe tarih yanlış.")
    doğrula(değil t.hafta_sonu_mu(), "Pazartesi hafta sonu olmamalı.")
    doğrula(t.gün_ekle(5).hafta_sonu_mu(), "Cumartesi hafta sonu olmalı.")

    yilbasi = t.gün_ekle(11)
    doğrula(yilbasi == ts.Tarih(2027, 1, 1), "Yıl sonu geçişi yanlış.")
    doğrula(yilbasi.fark_gün(t) == 11 ve t.önce_mi(yilbasi) ve yilbasi.sonra_mı(t), "Gün farkı/sıralama yanlış.")

    ocak31 = ts.Tarih(2026, 1, 31)
    doğrula(ocak31.ay_ekle(1) == ts.Tarih(2026, 2, 28), "Ay sonu kırpma (artık olmayan yıl) yanlış.")
    doğrula(ts.Tarih(2024, 1, 31).ay_ekle(1) == ts.Tarih(2024, 2, 29), "Ay sonu kırpma (artık yıl) yanlış.")
    doğrula(ts.Tarih(2026, 3, 15).ay_ekle(-4) == ts.Tarih(2025, 11, 15), "Geri ay ekleme yanlış.")

işlev test_saat_sure_ve_gunluk_seri()
    s1 = ts.saat_çöz("23:50:30")
    s2 = s1.saniye_ekle(900)
    doğrula(s1.metne() == "23:50:30" ve s1.kısa_metne() == "23:50", "Saat biçimleme yanlış.")
    doğrula(s2 == ts.Saat(0, 5, 30), "Gece yarısı sarması yanlış.")
    doğrula(ts.Saat(0, 1, 0).saniye_ekle(-90) == ts.Saat(23, 59, 30), "Negatif saniye ekleme yanlış.")
    doğrula(ts.saat_çöz("08:15").fark_saniye(ts.saat_çöz("08:00")) == 900, "Saat farkı 900 sn olmalı.")

    doğrula(ts.süre_biçimle(45) == "45 sn", "Saniye biçimi yanlış.")
    doğrula(ts.süre_biçimle(125) == "2 dk 05 sn", "Dakika biçimi yanlış.")
    doğrula(ts.süre_biçimle(3665) == "1 sa 01 dk 05 sn", "Saat biçimi yanlış.")
    doğrula(ts.süre_biçimle(90060) == "1 gün 01 sa 01 dk", "Gün biçimi yanlış.")
    doğrula(ts.kronometre_biçimle(65) == "01:05" ve ts.kronometre_biçimle(3665) == "01:01:05", "Kronometre biçimi yanlış.")

    d1 = ts.iso_çöz("2026-12-20")
    d2 = ts.iso_çöz("2026-12-21")
    doğrula(ts.ardışık_gün_mü(d1, d2) ve değil ts.ardışık_gün_mü(d2, d1), "Ardışık gün algısı yanlış.")
    doğrula(ts.günlük_seri_güncelle("", "2026-12-21", 0) == 1, "İlk gün serisi 1 olmalı.")
    doğrula(ts.günlük_seri_güncelle("2026-12-20", "2026-12-21", 6) == 7, "Ardışık gün seriyi artırmalı.")
    doğrula(ts.günlük_seri_güncelle("2026-12-21", "2026-12-21", 7) == 7, "Aynı gün seriyi korumalı.")
    doğrula(ts.günlük_seri_güncelle("2026-12-18", "2026-12-21", 7) == 1, "Atlanan gün seriyi sıfırlamalı.")

işlev test_bugun()
    # Ölçümler arasında gece yarısı geçebilir: bugün() iki ölçümden birinin tarihine eşit olmalı
    değişken once = zaman()[0:10]
    değişken b = ts.bugün()
    değişken sonra = zaman()[0:10]
    doğrula(b.iso() == once veya b.iso() == sonra, "bugün() yerel tarihi vermeli: " + b.iso())
    doğrula(ts.geçerli_tarih_mi(b.yıl, b.ay, b.gün), "bugün() geçerli bir tarih olmalı.")
    doğrula(ts.günlük_seri_güncelle(b.gün_ekle(-1).iso(), b.iso(), 3) == 4, "Dünden bugüne seri artmalı.")

işlev test_gecersiz_tarih_hata()
    değişken yakalandi = yanlış
    dene:
        ts.iso_çöz("2026-02-29")
    yakala hata:
        yakalandi = doğru
    doğrula(yakalandi, "Geçersiz tarih (2026-02-29) hata fırlatmalı.")
