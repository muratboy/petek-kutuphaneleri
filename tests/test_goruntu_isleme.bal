kullan "goruntu_isleme" gi olarak

# Yeniden boyutlandırma, gri, yapıştırma ve dekupe için beklenen değerler Pillow 11 ile üretilmiştir.

işlev _hata_verir_mi(iş)
    dene
        iş()
    yakala h
        döndür doğru
    döndür yanlış

işlev _alfalar(g)
    döndür [g.veri[i * 4 + 3] her i için 0 .. g.genişlik * g.yükseklik - 1 içinde]

işlev _rgb()
    döndür gi.görüntü(4, 3, 3, [139, 74, 229, 241, 169, 65, 6, 160, 149, 106, 38, 175,
        188, 205, 175, 229, 98, 249, 10, 148, 95, 86, 147, 198,
        66, 39, 106, 213, 171, 45, 167, 57, 69, 81, 55, 14])

işlev _rgba()
    döndür gi.görüntü(3, 3, 4, [153, 178, 215, 0, 52, 39, 250, 72, 215, 50, 161, 223,
        112, 172, 161, 233, 38, 17, 89, 255, 221, 6, 242, 127,
        143, 6, 60, 0, 94, 25, 166, 33, 249, 189, 12, 204])

işlev _çizim()
    # 9×8: beyaz zemin (B), koyu kontur (K), turuncu iç (T), kapalı beyaz delik, gri yer gölgesi (G), yumuşak kenar (Y)
    satırlar = ["BBBBBBBBB", "BBYKKKYBB", "BYKTTTKBB", "BKTBBTKYB", "BKTBBTKBB", "BYKTTKYBB", "BGKKKKGGB", "BBGGGGGBB"]
    renkler = {"B": [255, 255, 255], "K": [58, 30, 17], "T": [230, 120, 60], "G": [200, 196, 190], "Y": [180, 170, 160]}
    veri = []
    her satır içinde satırlar
        her harf içinde satır
            her değer içinde renkler[harf]
                veri.ekle(değer)
    döndür gi.görüntü(9, 8, 3, veri)

işlev test_kurucu_denetler()
    g = gi.görüntü(2, 1, 3, [1, 2, 3, 4, 5, 6])
    doğrula(g.piksel(1, 0) == [4, 5, 6], "piksel(x, y) kanalları sırayla vermeli.")
    doğrula(_hata_verir_mi(() => gi.görüntü(2, 1, 3, [1, 2, 3])), "Kısa tampon reddedilmeli.")
    doğrula(_hata_verir_mi(() => gi.görüntü(0, 1, 3, [])), "Sıfır genişlik reddedilmeli.")
    doğrula(_hata_verir_mi(() => gi.görüntü(1, 1, 2, [1, 2])), "İki kanallı görüntü reddedilmeli.")
    doğrula(gi.dolu_görüntü(2, 2, [7, 8, 9, 10]).veri == [7, 8, 9, 10, 7, 8, 9, 10, 7, 8, 9, 10, 7, 8, 9, 10], "Dolu görüntü rengi yinelemeli.")

işlev test_kanal_donusumleri()
    g = gi.görüntü(2, 1, 3, [1, 2, 3, 4, 5, 6])
    a = gi.kanal_dönüştür(g, 4)
    doğrula(a.veri == [1, 2, 3, 255, 4, 5, 6, 255], "RGB → RGBA alfayı 255 yapmalı.")
    doğrula(gi.kanal_dönüştür(a, 3).veri == g.veri, "RGBA → RGB alfayı atmalı.")
    doğrula(gi.kanal_dönüştür(gi.görüntü(2, 1, 1, [9, 8]), 3).veri == [9, 9, 9, 8, 8, 8], "Gri → RGB değeri üç kanala yazmalı.")
    kopya = gi.kanal_dönüştür(g, 3)
    kopya.veri[0] = 99
    doğrula(g.veri[0] == 1, "Dönüşüm özgün tamponu paylaşmamalı.")
    m = gi.alfa_koy(g, gi.görüntü(2, 1, 1, [0, 128]))
    doğrula(m.veri == [1, 2, 3, 0, 4, 5, 6, 128], "Maske alfa kanalına yazılmalı.")
    doğrula(_hata_verir_mi(() => gi.alfa_koy(g, gi.görüntü(1, 1, 1, [0]))), "Boyutu uymayan maske reddedilmeli.")

işlev test_gri()
    doğrula(gi.gri_yap(_rgb()).veri == [111, 179, 113, 74, 196, 154, 101, 135, 55, 169, 91, 58], "Parlaklık Pillow'un L dönüşümüyle aynı olmalı.")

işlev test_ustune_koy()
    zemin = gi.dolu_görüntü(4, 3, [200, 100, 50])
    gi.üstüne_koy(zemin, _rgba(), 2, -1)
    doğrula(zemin.veri == [200, 100, 50, 200, 100, 50, 120, 166, 151, 38, 17, 89,
        200, 100, 50, 200, 100, 50, 200, 100, 50, 186, 90, 65,
        200, 100, 50, 200, 100, 50, 200, 100, 50, 200, 100, 50], "Alfalı görüntü taşan yanları atlanarak karıştırılmalı.")

işlev test_sinir_kutusu_ve_kes()
    veri = [0 her i için 1 .. 5 * 4 * 4 içinde]
    veri[(1 * 5 + 2) * 4 + 3] = 1
    veri[(2 * 5 + 3) * 4 + 3] = 255
    veri[0] = 77
    g = gi.görüntü(5, 4, 4, veri)
    doğrula(gi.sınır_kutusu(g) == [2, 1, 4, 3], "RGBA'da sınır kutusu yalnız alfaya bakmalı.")
    k = gi.boşluğu_kes(g)
    doğrula(k.genişlik == 2 ve k.yükseklik == 2 ve k.veri[3] == 1 ve k.veri[15] == 255, "Boşluk kırpılmalı.")
    boş_g = gi.dolu_görüntü(3, 2, [5, 5, 5, 0])
    doğrula(gi.sınır_kutusu(boş_g) == [] ve gi.boşluğu_kes(boş_g).genişlik == 3, "Tümüyle saydam görüntü kırpılmadan dönmeli.")
    p = gi.kes(_rgb(), 1, 1, 3, 3)
    doğrula(p.veri == [229, 98, 249, 10, 148, 95, 213, 171, 45, 167, 57, 69], "kes verilen dikdörtgeni almalı.")
    doğrula(_hata_verir_mi(() => gi.kes(_rgb(), 0, 0, 5, 1)), "Taşan dikdörtgen reddedilmeli.")

işlev test_yeniden_boyutla_rgb()
    g = _rgb()
    doğrula(gi.yeniden_boyutla(g, 2, 2).veri == [180, 143, 171, 66, 125, 158, 163, 120, 123, 113, 97, 81], "Lanczos küçültme Pillow ile aynı olmalı.")
    doğrula(gi.yeniden_boyutla(g, 2, 2, "bikübik").veri == [179, 139, 169, 68, 122, 156, 161, 119, 122, 111, 95, 82], "Bikübik küçültme Pillow ile aynı olmalı.")
    doğrula(gi.yeniden_boyutla(g, 2, 2, süzgeç: "doğrusal").veri == [170, 136, 165, 79, 121, 153, 157, 118, 120, 113, 98, 87], "Doğrusal küçültme Pillow ile aynı olmalı.")
    b = gi.yeniden_boyutla(g, 5, 4)
    doğrula(b.genişlik == 5 ve b.yükseklik == 4 ve b.kanal == 3, "Yeni boyut doğru olmalı.")
    doğrula(b.veri == [122, 54, 244, 234, 138, 95, 127, 202, 71, 13, 113, 174, 117, 21, 168,
        177, 178, 206, 249, 128, 214, 104, 141, 147, 0, 156, 142, 106, 111, 221,
        138, 156, 134, 212, 131, 187, 159, 106, 134, 60, 114, 78, 84, 125, 130,
        47, 13, 107, 164, 142, 44, 231, 137, 46, 140, 32, 54, 76, 48, 0], "Lanczos büyütme Pillow ile aynı olmalı.")
    aynı = gi.yeniden_boyutla(g, 4, 3)
    aynı.veri[0] = 0
    doğrula(g.veri[0] == 139, "Aynı boyutta kopya dönmeli.")
    doğrula(_hata_verir_mi(() => gi.yeniden_boyutla(_rgb(), 2, 2, "kutup")), "Bilinmeyen süzgeç reddedilmeli.")
    doğrula(_hata_verir_mi(() => gi.yeniden_boyutla(_rgb(), 0, 2)), "Sıfır boyut reddedilmeli.")

işlev test_yeniden_boyutla_rgba_ve_gri()
    # Saydam piksellerin rengi kenara sızmamalı: RGB, alfa ile çarpılarak süzülür
    doğrula(gi.yeniden_boyutla(_rgba(), 2, 2).veri == [69, 105, 145, 114, 155, 20, 177, 177, 76, 112, 137, 104, 183, 102, 73, 156], "RGBA küçültme Pillow ile aynı olmalı.")
    doğrula(gi.yeniden_boyutla(_rgba(), 5, 2, "bikübik").veri == [119, 187, 167, 90, 71, 104, 150, 107, 42, 24, 140, 145, 161, 26, 174, 174, 225, 32, 192, 189,
        119, 187, 167, 90, 78, 109, 137, 98, 47, 17, 99, 118, 187, 105, 77, 155, 252, 149, 69, 177], "RGBA yalnız enine büyütme Pillow ile aynı olmalı.")
    doğrula(gi.yeniden_boyutla(gi.görüntü(6, 1, 1, [33, 57, 124, 30, 199, 149]), 3, 1).veri == [54, 89, 159], "Gri küçültme Pillow ile aynı olmalı.")

işlev test_maskeler()
    # Kenara bağlı bölge: köşegen komşuluk sayılmaz
    m = [1, 1, 0, 0, 0,
         0, 1, 0, 1, 0,
         0, 0, 0, 1, 0,
         0, 0, 0, 0, 1]
    doğrula(gi.kenar_dolgusu(m, 5, 4) == [1, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1], "Yalnız kenara bağlı alan dolmalı.")
    doğrula(gi.büyük_bölgeler(m, 5, 4, 3) == [1, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0], "Yalnız en az üç pikselli bölge kalmalı.")
    n = [0, 0, 0, 0, 0,
         0, 0, 1, 0, 0,
         0, 0, 0, 0, 0,
         0, 0, 0, 0, 0]
    doğrula(gi.genişlet(n, 5, 4, 2) == [0, 1, 1, 1, 0, 1, 1, 1, 1, 1, 0, 1, 1, 1, 0, 0, 0, 1, 0, 0], "İki kez genişletme baklava biçimi vermeli.")
    doğrula(n[6] == 0, "genişlet verilen maskeyi değiştirmemeli.")

işlev test_beyaz_zemini_kaldir()
    g = gi.beyaz_zemini_kaldır(_çizim())
    doğrula(g.genişlik == 7 ve g.yükseklik == 7 ve g.kanal == 4, "Dekupe zemine göre kırpılmalı.")
    doğrula(_alfalar(g) == [0, 130, 255, 255, 255, 130, 0, 130, 255, 255, 255, 255, 255, 0,
        255, 255, 255, 255, 255, 255, 130, 255, 255, 255, 255, 255, 255, 0,
        130, 255, 255, 255, 255, 130, 0, 89, 255, 255, 255, 255, 89, 89,
        0, 89, 89, 255, 89, 89, 0], "Kenar yumuşak alfa almalı, kapalı beyaz alan dolu kalmalı.")
    doğrula(g.piksel(1, 0) == [108, 89, 69, 130], "Kenar rengindeki beyaz payı çıkarılmalı.")

    s = gi.beyaz_zemini_kaldır(_çizim(), gölge: doğru)
    doğrula(s.yükseklik == 6 ve _alfalar(s)[35:] == [0, 255, 255, 255, 255, 0, 0], "gölge: doğru yer gölgesini silmeli.")

    t = gi.beyaz_zemini_kaldır(_çizim(), bant: 1, kırp: yanlış)
    doğrula(t.genişlik == 9 ve t.yükseklik == 8 ve t.piksel(0, 0)[3] == 0 ve t.piksel(4, 6)[3] == 255, "kırp: yanlış tuvali korumalı.")

işlev test_delik()
    # Kapalı beyaz alan 4 piksel; 72 pikselin 0,05'i 3,6 ve 0,06'sı 4,32 piksel eder
    delikli = gi.beyaz_zemini_kaldır(_çizim(), delik: 0.05, kırp: yanlış)
    deliksiz = gi.beyaz_zemini_kaldır(_çizim(), delik: 0.06, kırp: yanlış)
    doğrula(delikli.piksel(3, 3)[3] == 0 ve delikli.piksel(4, 4)[3] == 0, "Orandan büyük kapalı alan delinmeli.")
    doğrula(deliksiz.piksel(3, 3)[3] == 255 ve deliksiz.piksel(4, 4)[3] == 255, "Orandan küçük kapalı alan dolu kalmalı.")

# Aşağıdaki beklenen değerler Pillow 13 ile üretilmiştir (GaussianBlur, rotate, ImageEnhance, alpha_composite, crop).

işlev _desen()
    döndür gi.görüntü(4, 3, 4, [(i * 37 + i * i * 11) % 256 her i için 0 .. 47 içinde])

işlev test_cevirme()
    g = gi.görüntü(3, 2, 1, [1, 2, 3, 4, 5, 6])
    doğrula(gi.yatay_çevir(g).veri == [3, 2, 1, 6, 5, 4], "yatay_çevir satırları ters çevirmeli.")
    doğrula(gi.dikey_çevir(g).veri == [4, 5, 6, 1, 2, 3], "dikey_çevir satırların sırasını ters çevirmeli.")
    t = gi.çeyrek_döndür(g)
    doğrula(t.genişlik == 2 ve t.yükseklik == 3 ve t.veri == [3, 6, 2, 5, 1, 4], "Bir çeyrek saat yönünün tersine olmalı.")
    doğrula(gi.çeyrek_döndür(g, 2).veri == [6, 5, 4, 3, 2, 1], "İki çeyrek 180 derece etmeli.")
    doğrula(gi.çeyrek_döndür(g, -1).veri == [4, 1, 5, 2, 6, 3], "Eksi çeyrek saat yönünde olmalı.")
    doğrula(gi.çeyrek_döndür(g, 4).veri == g.veri, "Dört çeyrek görüntüyü geri vermeli.")
    p = gi.yatay_çevir(gi.görüntü(2, 1, 3, [1, 2, 3, 4, 5, 6]))
    doğrula(p.veri == [4, 5, 6, 1, 2, 3], "Kanal sırası korunmalı.")

işlev test_aciyla_dondur()
    doğrula(gi.açıyla_döndür(_desen(), 30).veri == [0, 0, 0, 0, 255, 255, 208, 115, 217, 124, 127, 186, 201, 69, 0, 221,
        0, 65, 115, 133, 0, 13, 0, 0, 17, 21, 255, 58, 141, 109, 122, 173, 125, 255, 140, 69, 214, 96, 137, 150, 207, 22, 166, 246,
        0, 0, 0, 0], "RGBA döndürme Pillow ile aynı olmalı.")
    r = gi.kanal_dönüştür(_desen(), 3)
    doğrula(gi.açıyla_döndür(r, -45, 1, 1).veri == [31, 131, 115, 9, 109, 89, 0, 0, 0, 0, 0, 0, 82, 238, 196, 37, 254, 206,
        240, 223, 183, 0, 0, 0, 199, 44, 166, 41, 102, 228, 196, 90, 99, 240, 2, 119], "Verilen merkez çevresinde dönmeli.")
    doğrula(gi.açıyla_döndür(r, 360).veri == r.veri, "Tam tur görüntüyü değiştirmemeli.")
    doğrula(gi.açıyla_döndür(r, 180).veri == gi.çeyrek_döndür(r, 2).veri, "180 derece piksel kaybettirmemeli.")

işlev test_bulaniklastir()
    doğrula(gi.bulanıklaştır(_desen(), 0.8).veri == [37, 120, 130, 144, 83, 172, 146, 98, 167, 152, 156, 152, 211, 83, 115, 194,
        81, 171, 149, 113, 89, 169, 177, 97, 123, 128, 167, 127, 168, 95, 97, 176, 145, 143, 152, 162, 155, 105, 168, 173,
        140, 85, 180, 164, 147, 105, 138, 178], "Bulanıklık Pillow ile aynı olmalı.")
    doğrula(gi.bulanıklaştır(_desen(), 0).veri == _desen().veri, "Sıfır yarıçap görüntüyü değiştirmemeli.")
    doğrula(gi.bulanıklaştır(gi.görüntü(1, 1, 1, [77]), 50).veri == [77], "Yarıçap görüntüden büyük olabilir.")
    doğrula(_hata_verir_mi(() => gi.bulanıklaştır(_rgb(), -1)), "Eksi yarıçap reddedilmeli.")

işlev test_renk_ayari()
    r = gi.kanal_dönüştür(_desen(), 3)
    doğrula(gi.parlaklık_ayarla(r, 1.3).veri == [0, 62, 153, 88, 255, 137, 255, 255, 246, 255, 46, 148, 104, 255, 174, 26, 255, 255,
        72, 156, 255, 244, 109, 2, 208, 187, 195, 255, 57, 179, 176, 52, 255, 182, 171, 189], "Parlaklık Pillow ile aynı olmalı.")
    doğrula(gi.doygunluk_ayarla(_desen(), 1.7).veri == [0, 52, 171, 210, 9, 240, 73, 30, 248, 194, 177, 202, 255, 0, 120, 214,
        16, 255, 108, 66, 0, 255, 255, 14, 17, 126, 255, 58, 245, 68, 0, 198, 167, 140, 150, 178, 255, 0, 157, 254,
        168, 5, 255, 170, 142, 129, 153, 182], "Doygunluk Pillow ile aynı olmalı, alfa değişmemeli.")
    doğrula(gi.parlaklık_ayarla(_rgba(), 1).veri == _rgba().veri, "Oran 1 görüntüyü değiştirmemeli.")
    doğrula(_hata_verir_mi(() => gi.parlaklık_ayarla(r, -0.5)), "Eksi oran reddedilmeli.")

işlev test_rgba_zemine_koy()
    z = _desen()
    gi.üstüne_koy(z, _desen(), 1, -1)
    doğrula(z.veri == [0, 48, 118, 210, 77, 219, 127, 88, 218, 204, 194, 205, 189, 58, 138, 223, 80, 224, 134, 66, 157, 147, 152, 182,
        228, 44, 138, 254, 151, 52, 160, 236, 160, 144, 150, 178, 228, 44, 138, 254, 136, 40, 222, 170, 140, 132, 146, 182],
        "RGBA zeminde iki alfa Pillow gibi birleşmeli.")
    b = gi.dolu_görüntü(2, 1, [0, 0, 0, 0])
    gi.üstüne_koy(b, gi.görüntü(1, 1, 3, [7, 8, 9]), 1, 0)
    doğrula(b.veri == [0, 0, 0, 0, 7, 8, 9, 255], "RGB görüntü opak sayılmalı.")

işlev test_yapistir_ve_tasan_kesim()
    z = gi.dolu_görüntü(3, 1, [1, 1, 1, 255])
    gi.yapıştır(z, gi.görüntü(2, 1, 4, [5, 6, 7, 0, 8, 9, 10, 20]), 2, 0)
    doğrula(z.veri == [1, 1, 1, 255, 1, 1, 1, 255, 5, 6, 7, 0], "yapıştır karıştırmadan yazmalı, taşanı atlamalı.")
    gi.yapıştır(z, z, 50, 50)
    doğrula(_hata_verir_mi(() => gi.yapıştır(_rgb(), _rgba(), 0, 0)), "Farklı kanal sayısı reddedilmeli.")
    r = gi.kanal_dönüştür(_desen(), 3)
    k = gi.kes(r, 2, 1, 6, 4, taşabilir: doğru)
    doğrula(k.genişlik == 4 ve k.yükseklik == 3 ve k.veri == [56, 120, 206, 188, 84, 2, 0, 0, 0, 0, 0, 0, 136, 40, 222, 140, 132, 146,
        0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0], "Taşan bölüm sıfır olmalı.")
    doğrula(_hata_verir_mi(() => gi.kes(r, 2, 1, 6, 4)), "Taşma istenmedikçe reddedilmeli.")

işlev test_esikli_kutu()
    g = gi.görüntü(4, 1, 4, [9, 9, 9, 3, 9, 9, 9, 200, 9, 9, 9, 5, 9, 9, 9, 4])
    doğrula(gi.sınır_kutusu(g) == [0, 0, 4, 1], "Eşik verilmezse sıfırdan büyük her alfa sayılmalı.")
    doğrula(gi.sınır_kutusu(g, 4) == [1, 0, 3, 1], "Eşik ve altı boş sayılmalı.")
    doğrula(gi.boşluğu_kes(g, 4).genişlik == 2 ve gi.sınır_kutusu(g, 200) == [], "Eşikli kırpma kutuya uymalı.")

işlev test_bagli_bolge()
    m = [1, 1, 0,
         0, 1, 0,
         1, 0, 0]
    doğrula(gi.bağlı_bölge(m, 3, 3, 0, 0) == [1, 1, 0, 0, 1, 0, 0, 0, 0], "Köşegen komşuluk sayılmamalı.")
    doğrula(gi.bağlı_bölge(m, 3, 3, 2, 0) == [0, 0, 1, 0, 0, 1, 0, 1, 1], "Sıfır değerli bölge de bulunmalı.")
    doğrula(gi.bağlı_bölge(m, 3, 3, 3, 0) == [0, 0, 0, 0, 0, 0, 0, 0, 0], "Dışarıdaki nokta boş maske vermeli.")
