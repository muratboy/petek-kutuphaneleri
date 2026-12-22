kullan "fizik2d" f olarak

işlev test_vektor_islemleri()
    a = f.Vektör(3, 4)
    b = f.Vektör(1, -2)
    doğrula(yakın_mı(a.uzunluk(), 5.0), "3-4-5 üçgeni uzunluğu 5 olmalı.")
    doğrula(a.uzunluk_kare() == 25.0, "uzunluk_kare 25 olmalı.")
    doğrula(a.topla(b) == f.Vektör(4.0, 2.0), "Vektör toplamı yanlış.")
    doğrula(a.çıkar(b) == f.Vektör(2.0, 6.0), "Vektör farkı yanlış.")
    doğrula(a.ölçekle(2.0) == f.Vektör(6.0, 8.0), "Vektör ölçekleme yanlış.")
    doğrula(a.nokta(b) == -5.0, "Nokta çarpım yanlış.")
    doğrula(a.çapraz(b) == -10.0, "2B çapraz çarpım yanlış.")
    doğrula(yakın_mı(a.birim().uzunluk(), 1.0), "Birim vektör uzunluğu 1 olmalı.")
    doğrula(f.Vektör(0, 0).birim() == f.Vektör(0.0, 0.0), "Sıfır vektörün birimi sıfır kalmalı.")

    donmus = f.Vektör(1, 0).döndür_açı(90)
    doğrula(yakın_mı(donmus.x, 0.0) ve yakın_mı(donmus.y, 1.0), "90 derece dönüş (0, 1) vermeli.")

işlev test_kutu_aabb_ve_kil_payi()
    a = f.Kutu(0, 0, 100, 50)
    b = f.Kutu(80, 20, 150, 70)
    c = f.Kutu(110, 0, 160, 50)

    doğrula(a.genişlik() == 100.0 ve a.yükseklik() == 50.0, "Kutu boyutları yanlış.")
    doğrula(a.alan() == 5000.0, "Kutu alanı yanlış.")
    doğrula(a.merkez() == f.Vektör(50.0, 25.0), "Kutu merkezi yanlış.")
    doğrula(a.kesişir_mi(b), "Örtüşen kutular kesişmeli.")
    doğrula(değil a.kesişir_mi(c), "Ayrık kutular kesişmemeli.")
    doğrula(a.kesişim_alanı(b) == 600.0, "Kesişim alanı 20x30 = 600 olmalı.")
    doğrula(a.kesişim_alanı(c) == 0.0, "Ayrık kutuların kesişim alanı 0 olmalı.")
    doğrula(a.içerir_nokta_mı(50, 25), "İç nokta kapsanmalı.")
    doğrula(değil a.içerir_nokta_mı(101, 25), "Dış nokta kapsanmamalı.")
    doğrula(a.kıl_payı_mı(c, 15.0), "10 px uzaktaki kutu 15 px payla kıl payı olmalı.")
    doğrula(değil a.kıl_payı_mı(c, 5.0), "10 px uzaktaki kutu 5 px payla kıl payı olmamalı.")
    doğrula(değil a.kıl_payı_mı(b, 15.0), "Çarpışan kutu kıl payı sayılmamalı.")

işlev test_kosucu_fizik_ve_pencere()
    fizik = f.KoşucuFizik()
    doğrula(yakın_mı(fizik.tepe_yüksekliği(), 340.2777777, 1e-3), "Tepe yüksekliği ~340.28 px olmalı.")
    doğrula(yakın_mı(fizik.havada_süre(), 0.7777777, 1e-3), "Havada süre ~0.778 sn olmalı.")

    # Alçak yer engeli: rahat tek zıplama
    alcak = fizik.engel_kutusu(1000.0, 90.0, 90.0, 0.18, 0.82, 0.12, 1.0)
    doğrula(fizik.zıplama_penceresi_ms(alcak, 660.0) >= 400, "Alçak engelin penceresi geniş olmalı.")

    # Yüksek asılı engel: ayakta çarpar, kayarak geçer
    asili = fizik.engel_kutusu(1000.0, 120.0, 220.0, 0.28, 0.72, 0.55, 0.98, doğru, 690.0)
    doğrula(fizik.kayarak_geçer_mi(asili), "Asılı engelin altından kayılabilmeli.")
    doğrula(fizik.ayakta_çarpar_mı(asili), "Asılı engel ayaktaki koşucuya çarpmalı.")
