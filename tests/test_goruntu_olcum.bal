kullan "goruntu_olcum" go olarak

işlev test_mse_ve_psnr()
    a = [10, 20, 30, 40]
    b = [10, 20, 30, 40]
    doğrula(go.mse_kanal(a, b) == 0.0, "Özdeş dizilerde MSE 0 olmalı.")
    doğrula(go.psnr_kanal(a, b) == 999.0, "Özdeş dizilerde PSNR sonsuz_db dönmeli.")

    c = [11, 21, 31, 41]
    doğrula(yakın_mı(go.mse_kanal(a, c), 1.0), "Sabit 1 farkta MSE 1.0 olmalı.")
    # 10 * log10(255^2 / 1) = 48.1308036...
    doğrula(yakın_mı(go.psnr_kanal(a, c), 48.1308036087, 0.0001), "PSNR(MSE=1) ≈ 48.1308 dB olmalı.")

    # RGB24 (adım 3) ile RGBA (adım 4) karşılaştırma
    rgb = [100, 150, 200, 50, 60, 70]
    rgba = [100, 150, 200, 255, 52, 60, 70, 255]
    doğrula(yakın_mı(go.mse_piksel(rgb, rgba, 2, 1, 3, 4, 3), 4.0 / 6.0), "Karma adım MSE yanlış.")
    doğrula(go.psnr_piksel(rgb, rgba, 2, 1, 3, 4, 3) > 49.0, "Karma adım PSNR yanlış.")

işlev test_ssim_ozdes_ve_farkli()
    # 10x10 tek kanal (8x8 tam blok + 3 kısmi kenar bloğu)
    a = []
    b = []
    i = 0
    i < 100 iken
        v = (i * 17) % 256
        a.ekle(v)
        b.ekle(v)
        i += 1
    doğrula(yakın_mı(go.ssim_kanal(a, b, 10, 10), 1.0), "Özdeş görüntüde SSIM 1.0 olmalı.")

    # Küçük gürültü yüksek SSIM vermeli, ters çevrilmiş görüntü düşük SSIM vermeli
    c = []
    d = []
    i = 0
    i < 100 iken
        v = a[i]
        c.ekle(v < 254 ise v + 1 yoksa v - 1)
        d.ekle(255 - v)
        i += 1
    s_yakin = go.ssim_kanal(a, c, 10, 10)
    s_ters = go.ssim_kanal(a, d, 10, 10)
    doğrula(s_yakin > 0.99 ve s_yakin < 1.0, "1 birim farkta SSIM (0.99, 1.0) aralığında olmalı.")
    doğrula(s_ters < 0.2, "Ters görüntüde SSIM düşük olmalı.")

işlev test_ssim_rgba_on_carpim()
    # Tamamen saydam (A=0) piksellerde RGB farkı ön-çarpımlı SSIM'i etkilememeli
    a = [255, 0, 0, 0, 100, 120, 140, 255, 0, 255, 0, 0, 50, 60, 70, 128]
    b = [0, 255, 255, 0, 100, 120, 140, 255, 200, 10, 90, 0, 50, 60, 70, 128]
    s_alfa = go.ssim_piksel(a, b, 2, 2, 4, 4, alfa_ön_çarpım: doğru)
    s_rgb = go.ssim_piksel(a, b, 2, 2, 4, 4, alfa_ön_çarpım: yanlış)
    doğrula(yakın_mı(s_alfa, 1.0), "Saydam piksel RGB farkı ön-çarpımlı SSIM'i değiştirmemeli.")
    doğrula(s_rgb < 0.5, "Ön-çarpımsız RGB SSIM saydam piksel farkını görmeli.")

    # RGB24 (adım 3) vs RGBA (adım 4) opak görüntüde özdeş
    r3 = [10, 20, 30, 40, 50, 60, 70, 80, 90, 100, 110, 120]
    r4 = [10, 20, 30, 255, 40, 50, 60, 255, 70, 80, 90, 255, 100, 110, 120, 255]
    doğrula(yakın_mı(go.ssim_piksel(r3, r4, 2, 2, 3, 4, alfa_ön_çarpım: yanlış), 1.0), "Opak RGB24/RGBA SSIM 1.0 olmalı.")
