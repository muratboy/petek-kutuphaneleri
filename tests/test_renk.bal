kullan "renk" rn olarak

işlev test_hex_ve_hsl_donusum()
    altin = rn.onaltılıktan("#FFD700")
    doğrula(altin.r == 255 ve altin.g == 215 ve altin.b == 0 ve altin.a == 255, "RGB kanalları yanlış.")
    doğrula(altin.onaltılık() == "#ffd700", "Onaltılık çıktı yanlış.")

    yari = rn.onaltılıktan("#11223380")
    doğrula(yari.a == 128 ve yari.onaltılık() == "#11223380", "Alfa kanalı korunmalı.")

    hsl = altin.hsl_ye()
    geri = rn.hslden(hsl[0], hsl[1], hsl[2])
    doğrula(geri == altin, "RGB -> HSL -> RGB gidiş-dönüşü eşleşmeli.")

işlev test_karistirma_palet_ve_kontrast()
    siyah = rn.Renk(0, 0, 0)
    beyaz = rn.Renk(255, 255, 255)
    doğrula(yakın_mı(siyah.kontrast(beyaz), 21.0), "Siyah-beyaz kontrastı 21.0 olmalı.")
    doğrula(siyah.okunur_mu(beyaz), "Siyah-beyaz okunur olmalı.")
    doğrula(değil siyah.okunur_mu(rn.Renk(20, 20, 20)), "Koyu üstüne koyu okunur sayılmamalı.")

    orta = siyah.karıştır(beyaz, 0.5)
    doğrula(orta.r == 128 ve orta.g == 128 ve orta.b == 128, "Orta gri (128,128,128) olmalı.")
    doğrula(siyah.ters_çevir() == beyaz, "Siyahın tersi beyaz olmalı.")

    palet = rn.geçiş_paleti(rn.Renk(0, 0, 0), rn.Renk(200, 100, 50), 3)
    doğrula(uzunluk(palet) == 3 ve palet[1] == rn.Renk(100, 50, 25), "3 adımlı geçiş paleti ortası doğru olmalı.")
    doğrula(rn.uyumlu_metin_rengi(beyaz) == siyah ve rn.uyumlu_metin_rengi(siyah) == beyaz, "Uyumlu metin rengi yanlış.")
