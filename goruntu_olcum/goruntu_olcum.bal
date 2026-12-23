# goruntu_olcum — Düz piksel tamponları üzerinde MSE, PSNR ve blok tabanlı SSIM görüntü kalite ölçümleri

sabit _LN2 = 0.6931471805599453
sabit _LN10 = 2.302585092994046

işlev _ln(x)
    eğer x <= 0.0 ise
        hata_fırlat("Logaritma yalnızca pozitif sayılar için tanımlıdır.")
    değişken y = x + 0.0
    değişken k = 0
    y >= 2.0 iken
        y = y * 0.5
        k += 1
    y < 0.5 iken
        y = y * 2.0
        k -= 1
    değişken t = (y - 1.0) / (y + 1.0)
    değişken t2 = t * t
    değişken terim = t
    değişken toplam_deger = 0.0
    değişken n = 1
    n <= 31 iken
        toplam_deger += terim / (n + 0.0)
        terim = terim * t2
        n += 2
    döndür 2.0 * toplam_deger + (k + 0.0) * _LN2

işlev _log10(x)
    döndür _ln(x) / _LN10

işlev _boyut_denetle(a, b, genislik, yukseklik, adim_a, adim_b, ad)
    eğer genislik <= 0 veya yukseklik <= 0 ise
        hata_fırlat("'{ad}' için genişlik ve yükseklik pozitif olmalı.")
    eğer adim_a <= 0 veya adim_b <= 0 ise
        hata_fırlat("'{ad}' için piksel adımı pozitif olmalı.")
    değişken px = genislik * yukseklik
    eğer uzunluk(a) < px * adim_a veya uzunluk(b) < px * adim_b ise
        hata_fırlat("'{ad}' için tampon uzunluğu görüntü boyutundan küçük.")

işlev mse_kanal(a, b)
    değişken n = uzunluk(a)
    eğer n == 0 veya n != uzunluk(b) ise
        hata_fırlat("'mse_kanal' için iki liste boş olmamalı ve eşit uzunlukta olmalı.")
    değişken top = 0.0
    değişken i = 0
    i < n iken
        değişken d = (a[i] + 0.0) - (b[i] + 0.0)
        top += d * d
        i += 1
    döndür top / (n + 0.0)
örnekler:
    mse_kanal([10, 20, 30], [10, 20, 30]) == 0.0
    mse_kanal([10, 20], [12, 24]) == 10.0

işlev psnr_kanal(a, b, tavan_değer = 255.0, sonsuz_db = 999.0)
    değişken m = mse_kanal(a, b)
    eğer m <= 0.0 ise
        döndür sonsuz_db + 0.0
    değişken t = tavan_değer + 0.0
    döndür 10.0 * _log10((t * t) / m)
örnekler:
    psnr_kanal([100, 100], [100, 100]) == 999.0

işlev mse_piksel(a, b, genişlik, yükseklik, adım_a = 4, adım_b = 4, kanal_sayısı = 3)
    _boyut_denetle(a, b, genişlik, yükseklik, adım_a, adım_b, "mse_piksel")
    eğer kanal_sayısı <= 0 veya kanal_sayısı > adım_a veya kanal_sayısı > adım_b ise
        hata_fırlat("'mse_piksel' için kanal_sayısı geçersiz.")
    değişken px = genişlik * yükseklik
    değişken top = 0.0
    değişken ia = 0
    değişken ib = 0
    değişken i = 0
    i < px iken
        değişken c = 0
        c < kanal_sayısı iken
            değişken d = (a[ia + c] + 0.0) - (b[ib + c] + 0.0)
            top += d * d
            c += 1
        ia += adım_a
        ib += adım_b
        i += 1
    döndür top / ((px * kanal_sayısı) + 0.0)

işlev psnr_piksel(a, b, genişlik, yükseklik, adım_a = 4, adım_b = 4, kanal_sayısı = 3, tavan_değer = 255.0, sonsuz_db = 999.0)
    değişken m = mse_piksel(a, b, genişlik, yükseklik, adım_a, adım_b, kanal_sayısı)
    eğer m <= 0.0 ise
        döndür sonsuz_db + 0.0
    değişken t = tavan_değer + 0.0
    döndür 10.0 * _log10((t * t) / m)

işlev _blok_ssim_deger(sa, sb, saa, sbb, sab, inv_n, c1, c2)
    değişken ma = sa * inv_n
    değişken mb = sb * inv_n
    değişken va = saa * inv_n - ma * ma
    eğer va < 0.0 ise
        va = 0.0
    değişken vb = sbb * inv_n - mb * mb
    eğer vb < 0.0 ise
        vb = 0.0
    değişken vab = sab * inv_n - ma * mb
    döndür ((2.0 * ma * mb + c1) * (2.0 * vab + c2)) / ((ma * ma + mb * mb + c1) * (va + vb + c2))

işlev ssim_kanal(a, b, genişlik, yükseklik, blok = 8, c1 = 6.5025, c2 = 58.5225)
    _boyut_denetle(a, b, genişlik, yükseklik, 1, 1, "ssim_kanal")
    eğer blok <= 0 ise
        hata_fırlat("'ssim_kanal' için blok boyutu pozitif olmalı.")
    değişken fh = (yükseklik // blok) * blok
    değişken fw = (genişlik // blok) * blok
    değişken toplam_ssim = 0.0
    değişken blok_sayisi = 0
    değişken tam_inv = 1.0 / ((blok * blok) + 0.0)

    # Tam bloklar
    değişken y = 0
    y < fh iken
        değişken x = 0
        x < fw iken
            değişken sa = 0.0
            değişken sb = 0.0
            değişken saa = 0.0
            değişken sbb = 0.0
            değişken sab = 0.0
            değişken py = y
            değişken y2 = y + blok
            değişken x2 = x + blok
            py < y2 iken
                değişken satir = py * genişlik
                değişken px = x
                px < x2 iken
                    değişken idx = satir + px
                    değişken va = a[idx] + 0.0
                    değişken vb = b[idx] + 0.0
                    sa += va
                    sb += vb
                    saa += va * va
                    sbb += vb * vb
                    sab += va * vb
                    px += 1
                py += 1
            toplam_ssim += _blok_ssim_deger(sa, sb, saa, sbb, sab, tam_inv, c1, c2)
            blok_sayisi += 1
            x += blok
        y += blok

    # Kenar (kısmi) bloklar
    eğer fh < yükseklik veya fw < genişlik ise
        y = 0
        y < yükseklik iken
            değişken y2 = y + blok
            eğer y2 > yükseklik ise
                y2 = yükseklik
            değişken x = 0
            x < genişlik iken
                eğer y < fh ve x < fw ise
                    x += blok
                    devam
                değişken x2 = x + blok
                eğer x2 > genişlik ise
                    x2 = genişlik
                değişken sa = 0.0
                değişken sb = 0.0
                değişken saa = 0.0
                değişken sbb = 0.0
                değişken sab = 0.0
                değişken py = y
                py < y2 iken
                    değişken satir = py * genişlik
                    değişken px = x
                    px < x2 iken
                        değişken idx = satir + px
                        değişken va = a[idx] + 0.0
                        değişken vb = b[idx] + 0.0
                        sa += va
                        sb += vb
                        saa += va * va
                        sbb += vb * vb
                        sab += va * vb
                        px += 1
                    py += 1
                değişken inv_n = 1.0 / (((y2 - y) * (x2 - x)) + 0.0)
                toplam_ssim += _blok_ssim_deger(sa, sb, saa, sbb, sab, inv_n, c1, c2)
                blok_sayisi += 1
                x += blok
            y += blok

    döndür toplam_ssim / (blok_sayisi + 0.0)

işlev ssim_piksel(a, b, genişlik, yükseklik, adım_a = 4, adım_b = 4, alfa_ön_çarpım = yanlış, blok = 8, c1 = 6.5025, c2 = 58.5225)
    _boyut_denetle(a, b, genişlik, yükseklik, adım_a, adım_b, "ssim_piksel")
    eğer blok <= 0 ise
        hata_fırlat("'ssim_piksel' için blok boyutu pozitif olmalı.")
    eğer alfa_ön_çarpım ise
        eğer adım_a < 4 veya adım_b < 4 ise
            hata_fırlat("'ssim_piksel' alfa_ön_çarpım için en az 4 kanallı (RGBA) tampon gerektirir.")
    değilse
        eğer adım_a < 3 veya adım_b < 3 ise
            hata_fırlat("'ssim_piksel' için en az 3 kanallı (RGB) tampon gerektirir.")

    değişken fh = (yükseklik // blok) * blok
    değişken fw = (genişlik // blok) * blok
    değişken inv255 = 1.0 / 255.0
    değişken satir_a = genişlik * adım_a
    değişken satir_b = genişlik * adım_b

    değişken top0 = 0.0
    değişken top1 = 0.0
    değişken top2 = 0.0
    değişken top3 = 0.0
    değişken blok_sayisi = 0

    eğer alfa_ön_çarpım ise
        # 4 kanal: ön-çarpımlı R, G, B ve A
        değişken faz = 0
        faz < 2 iken
            eğer faz == 1 ve fh == yükseklik ve fw == genişlik ise
                kır
            değişken y_son = faz == 0 ise fh yoksa yükseklik
            değişken x_son = faz == 0 ise fw yoksa genişlik
            değişken y = 0
            y < y_son iken
                değişken y2 = y + blok
                eğer y2 > yükseklik ise
                    y2 = yükseklik
                değişken x = 0
                x < x_son iken
                    eğer faz == 1 ve y < fh ve x < fw ise
                        x += blok
                        devam
                    değişken x2 = x + blok
                    eğer x2 > genişlik ise
                        x2 = genişlik
                    değişken sa0 = 0.0
                    değişken sb0 = 0.0
                    değişken saa0 = 0.0
                    değişken sbb0 = 0.0
                    değişken sab0 = 0.0
                    değişken sa1 = 0.0
                    değişken sb1 = 0.0
                    değişken saa1 = 0.0
                    değişken sbb1 = 0.0
                    değişken sab1 = 0.0
                    değişken sa2 = 0.0
                    değişken sb2 = 0.0
                    değişken saa2 = 0.0
                    değişken sbb2 = 0.0
                    değişken sab2 = 0.0
                    değişken sa3 = 0.0
                    değişken sb3 = 0.0
                    değişken saa3 = 0.0
                    değişken sbb3 = 0.0
                    değişken sab3 = 0.0
                    değişken py = y
                    py < y2 iken
                        değişken ia = py * satir_a + x * adım_a
                        değişken ib = py * satir_b + x * adım_b
                        değişken px = x
                        px < x2 iken
                            değişken aa = a[ia + 3] + 0.0
                            değişken ba = b[ib + 3] + 0.0
                            değişken fa = aa * inv255
                            değişken fb = ba * inv255

                            değişken a0 = (a[ia] + 0.0) * fa
                            değişken b0 = (b[ib] + 0.0) * fb
                            sa0 += a0
                            sb0 += b0
                            saa0 += a0 * a0
                            sbb0 += b0 * b0
                            sab0 += a0 * b0

                            değişken a1 = (a[ia + 1] + 0.0) * fa
                            değişken b1 = (b[ib + 1] + 0.0) * fb
                            sa1 += a1
                            sb1 += b1
                            saa1 += a1 * a1
                            sbb1 += b1 * b1
                            sab1 += a1 * b1

                            değişken a2 = (a[ia + 2] + 0.0) * fa
                            değişken b2 = (b[ib + 2] + 0.0) * fb
                            sa2 += a2
                            sb2 += b2
                            saa2 += a2 * a2
                            sbb2 += b2 * b2
                            sab2 += a2 * b2

                            sa3 += aa
                            sb3 += ba
                            saa3 += aa * aa
                            sbb3 += ba * ba
                            sab3 += aa * ba

                            ia += adım_a
                            ib += adım_b
                            px += 1
                        py += 1
                    değişken inv_n = 1.0 / (((y2 - y) * (x2 - x)) + 0.0)
                    top0 += _blok_ssim_deger(sa0, sb0, saa0, sbb0, sab0, inv_n, c1, c2)
                    top1 += _blok_ssim_deger(sa1, sb1, saa1, sbb1, sab1, inv_n, c1, c2)
                    top2 += _blok_ssim_deger(sa2, sb2, saa2, sbb2, sab2, inv_n, c1, c2)
                    top3 += _blok_ssim_deger(sa3, sb3, saa3, sbb3, sab3, inv_n, c1, c2)
                    blok_sayisi += 1
                    x += blok
                y += blok
            faz += 1
        değişken bsf = blok_sayisi + 0.0
        döndür (top0 / bsf + top1 / bsf + top2 / bsf + top3 / bsf) / 4.0

    # 3 kanal: R, G, B
    değişken faz = 0
    faz < 2 iken
        eğer faz == 1 ve fh == yükseklik ve fw == genişlik ise
            kır
        değişken y_son = faz == 0 ise fh yoksa yükseklik
        değişken x_son = faz == 0 ise fw yoksa genişlik
        değişken y = 0
        y < y_son iken
            değişken y2 = y + blok
            eğer y2 > yükseklik ise
                y2 = yükseklik
            değişken x = 0
            x < x_son iken
                eğer faz == 1 ve y < fh ve x < fw ise
                    x += blok
                    devam
                değişken x2 = x + blok
                eğer x2 > genişlik ise
                    x2 = genişlik
                değişken sa0 = 0.0
                değişken sb0 = 0.0
                değişken saa0 = 0.0
                değişken sbb0 = 0.0
                değişken sab0 = 0.0
                değişken sa1 = 0.0
                değişken sb1 = 0.0
                değişken saa1 = 0.0
                değişken sbb1 = 0.0
                değişken sab1 = 0.0
                değişken sa2 = 0.0
                değişken sb2 = 0.0
                değişken saa2 = 0.0
                değişken sbb2 = 0.0
                değişken sab2 = 0.0
                değişken py = y
                py < y2 iken
                    değişken ia = py * satir_a + x * adım_a
                    değişken ib = py * satir_b + x * adım_b
                    değişken px = x
                    px < x2 iken
                        değişken a0 = a[ia] + 0.0
                        değişken b0 = b[ib] + 0.0
                        sa0 += a0
                        sb0 += b0
                        saa0 += a0 * a0
                        sbb0 += b0 * b0
                        sab0 += a0 * b0

                        değişken a1 = a[ia + 1] + 0.0
                        değişken b1 = b[ib + 1] + 0.0
                        sa1 += a1
                        sb1 += b1
                        saa1 += a1 * a1
                        sbb1 += b1 * b1
                        sab1 += a1 * b1

                        değişken a2 = a[ia + 2] + 0.0
                        değişken b2 = b[ib + 2] + 0.0
                        sa2 += a2
                        sb2 += b2
                        saa2 += a2 * a2
                        sbb2 += b2 * b2
                        sab2 += a2 * b2

                        ia += adım_a
                        ib += adım_b
                        px += 1
                    py += 1
                değişken inv_n = 1.0 / (((y2 - y) * (x2 - x)) + 0.0)
                top0 += _blok_ssim_deger(sa0, sb0, saa0, sbb0, sab0, inv_n, c1, c2)
                top1 += _blok_ssim_deger(sa1, sb1, saa1, sbb1, sab1, inv_n, c1, c2)
                top2 += _blok_ssim_deger(sa2, sb2, saa2, sbb2, sab2, inv_n, c1, c2)
                blok_sayisi += 1
                x += blok
            y += blok
        faz += 1
    değişken bsf = blok_sayisi + 0.0
    döndür (top0 / bsf + top1 / bsf + top2 / bsf) / 3.0
