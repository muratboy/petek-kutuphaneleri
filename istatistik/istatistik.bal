# istatistik — Betimsel istatistik, yüzdelikler, hareketli ortalama, korelasyon ve doğrusal regresyon

işlev _bos_denetle(liste, ad)
    eğer uzunluk(liste) == 0 ise
        hata_fırlat("'{ad}' için liste boş olamaz.")

işlev medyan(sayılar)
    _bos_denetle(sayılar, "medyan")
    değişken sirali = sırala(sayılar)
    değişken n = uzunluk(sirali)
    değişken orta = n // 2
    eğer n % 2 == 1 ise
        döndür sirali[orta] + 0.0
    döndür (sirali[orta - 1] + sirali[orta]) / 2.0
örnekler:
    medyan([3, 1, 2]) == 2.0
    medyan([1, 2, 3, 4]) == 2.5

işlev yüzdelik(sayılar, p)
    _bos_denetle(sayılar, "yüzdelik")
    eğer p < 0 veya p > 100 ise
        hata_fırlat("Yüzdelik (p) 0 ile 100 arasında olmalı.")
    değişken sirali = sırala(sayılar)
    değişken n = uzunluk(sirali)
    eğer n == 1 ise
        döndür sirali[0] + 0.0
    değişken konum = (p / 100.0) * (n - 1)
    değişken alt = taban(konum)
    değişken ust = tavan(konum)
    eğer alt == ust ise
        döndür sirali[alt] + 0.0
    değişken kesir_pay = konum - alt
    döndür sirali[alt] + (sirali[ust] - sirali[alt]) * kesir_pay
örnekler:
    yüzdelik([10, 20, 30, 40], 0) == 10.0
    yüzdelik([10, 20, 30, 40], 50) == 25.0
    yüzdelik([10, 20, 30, 40], 100) == 40.0

işlev çeyrekler(sayılar)
    döndür [yüzdelik(sayılar, 25), yüzdelik(sayılar, 50), yüzdelik(sayılar, 75)]
örnekler:
    çeyrekler([10, 20, 30, 40, 50]) == [20.0, 30.0, 40.0]

işlev varyans(sayılar, örneklem = yanlış)
    _bos_denetle(sayılar, "varyans")
    değişken n = uzunluk(sayılar)
    eğer örneklem ve n < 2 ise
        hata_fırlat("Örneklem varyansı için en az 2 değer gerekir.")
    değişken ort = ortalama(sayılar) + 0.0
    değişken kare_toplam = 0.0
    her x içinde sayılar
        değişken fark = (x + 0.0) - ort
        kare_toplam += fark * fark
    değişken bolen = örneklem ise ((n - 1) + 0.0) yoksa (n + 0.0)
    döndür kare_toplam / bolen
örnekler:
    varyans([2, 4, 4, 4, 5, 5, 7, 9]) == 4.0

işlev standart_sapma(sayılar, örneklem = yanlış)
    döndür karekök(varyans(sayılar, örneklem))
örnekler:
    standart_sapma([2, 4, 4, 4, 5, 5, 7, 9]) == 2.0

işlev z_puanı(değer, ort, sapma)
    eğer sapma == 0 ise
        hata_fırlat("Standart sapma sıfır iken z_puanı hesaplanamaz.")
    döndür ((değer + 0.0) - (ort + 0.0)) / (sapma + 0.0)
örnekler:
    z_puanı(15, 10, 2.5) == 2.0

işlev hareketli_ortalama(sayılar, pencere)
    eğer pencere <= 0 ise
        hata_fırlat("Pencere boyutu sıfırdan büyük olmalı.")
    değişken n = uzunluk(sayılar)
    eğer pencere > n ise
        döndür []
    değişken sonuç = []
    değişken pencere_toplam = 0.0
    değişken i = 0
    i < pencere iken
        pencere_toplam += sayılar[i] + 0.0
        i += 1
    sonuç.ekle(pencere_toplam / (pencere + 0.0))
    i < n iken
        pencere_toplam += (sayılar[i] + 0.0) - (sayılar[i - pencere] + 0.0)
        sonuç.ekle(pencere_toplam / (pencere + 0.0))
        i += 1
    döndür sonuç
örnekler:
    hareketli_ortalama([10, 20, 30, 40], 2) == [15.0, 25.0, 35.0]

işlev frekans_tablosu(öğeler)
    değişken tablo = {}
    her o içinde öğeler
        eğer o tablo içinde ise
            tablo[o] += 1
        değilse
            tablo[o] = 1
    döndür tablo
örnekler:
    frekans_tablosu(["a", "b", "a"]) == {"a": 2, "b": 1}

işlev mod(öğeler)
    _bos_denetle(öğeler, "mod")
    değişken tablo = frekans_tablosu(öğeler)
    değişken en_cok_oge = öğeler[0]
    değişken en_cok_sayi = -1
    her o içinde öğeler
        değişken adet = tablo[o]
        eğer adet > en_cok_sayi ise
            en_cok_sayi = adet
            en_cok_oge = o
    döndür en_cok_oge
örnekler:
    mod([1, 2, 2, 3, 2]) == 2
    mod(["elma", "armut", "elma"]) == "elma"

işlev korelasyon(xs, ys)
    değişken n = uzunluk(xs)
    eğer n != uzunluk(ys) ise
        hata_fırlat("Korelasyon için iki listenin uzunluğu eşit olmalı.")
    eğer n < 2 ise
        hata_fırlat("Korelasyon için en az 2 çift gerekir.")
    değişken ox = ortalama(xs) + 0.0
    değişken oy = ortalama(ys) + 0.0
    değişken pay = 0.0
    değişken sx = 0.0
    değişken sy = 0.0
    değişken i = 0
    i < n iken
        değişken dx = (xs[i] + 0.0) - ox
        değişken dy = (ys[i] + 0.0) - oy
        pay += dx * dy
        sx += dx * dx
        sy += dy * dy
        i += 1
    eğer sx == 0.0 veya sy == 0.0 ise
        döndür 0.0
    döndür pay / karekök(sx * sy)
örnekler:
    yakın_mı(korelasyon([1, 2, 3, 4], [2, 4, 6, 8]), 1.0)
    yakın_mı(korelasyon([1, 2, 3], [6, 4, 2]), -1.0)

kalıp DoğruModeli:
    eğim = 0.0
    kesişim = 0.0
    r_kare = 0.0

    işlev kur(eğim = 0.0, kesişim = 0.0, r_kare = 0.0)
        bu.eğim = eğim + 0.0
        bu.kesişim = kesişim + 0.0
        bu.r_kare = r_kare + 0.0

    işlev tahmin(x)
        döndür bu.eğim * (x + 0.0) + bu.kesişim

işlev doğrusal_regresyon(xs, ys)
    değişken n = uzunluk(xs)
    eğer n != uzunluk(ys) ise
        hata_fırlat("Regresyon için iki listenin uzunluğu eşit olmalı.")
    eğer n < 2 ise
        hata_fırlat("Regresyon için en az 2 nokta gerekir.")
    değişken ox = ortalama(xs) + 0.0
    değişken oy = ortalama(ys) + 0.0
    değişken pay = 0.0
    değişken payda = 0.0
    değişken i = 0
    i < n iken
        değişken dx = (xs[i] + 0.0) - ox
        değişken dy = (ys[i] + 0.0) - oy
        pay += dx * dy
        payda += dx * dx
        i += 1
    eğer payda == 0.0 ise
        hata_fırlat("Tüm x değerleri aynı iken doğrusal regresyon kurulamaz.")
    değişken egim = pay / payda
    değişken kesisim = oy - egim * ox
    değişken r = korelasyon(xs, ys)
    döndür DoğruModeli(egim, kesisim, r * r)

kalıp Kova:
    alt = 0.0
    üst = 0.0
    adet = 0

    işlev kur(alt = 0.0, üst = 0.0, adet = 0)
        bu.alt = alt + 0.0
        bu.üst = üst + 0.0
        bu.adet = adet

işlev aralık_dağılımı(sayılar, kova_sayısı)
    _bos_denetle(sayılar, "aralık_dağılımı")
    eğer kova_sayısı <= 0 ise
        hata_fırlat("Kova sayısı sıfırdan büyük olmalı.")
    değişken en_k = en_küçük(sayılar) + 0.0
    değişken en_b = en_büyük(sayılar) + 0.0
    değişken genislik = en_b > en_k ise ((en_b - en_k) / (kova_sayısı + 0.0)) yoksa 1.0
    değişken kovalar = []
    değişken i = 0
    i < kova_sayısı iken
        değişken alt = en_k + i * genislik
        değişken ust = i == kova_sayısı - 1 ise (en_b > en_k ise en_b yoksa (en_k + genislik)) yoksa (en_k + (i + 1) * genislik)
        kovalar.ekle(Kova(alt, ust, 0))
        i += 1
    her x içinde sayılar
        değişken idx = en_b > en_k ise taban(((x + 0.0) - en_k) / genislik) yoksa 0
        eğer idx >= kova_sayısı ise
            idx = kova_sayısı - 1
        eğer idx < 0 ise
            idx = 0
        kovalar[idx].adet += 1
    döndür kovalar

kalıp Özet:
    adet = 0
    en_küçük = 0.0
    en_büyük = 0.0
    ortalama = 0.0
    medyan = 0.0
    sapma = 0.0

    işlev kur(adet = 0, en_küçük = 0.0, en_büyük = 0.0, ortalama = 0.0, medyan = 0.0, sapma = 0.0)
        bu.adet = adet
        bu.en_küçük = en_küçük + 0.0
        bu.en_büyük = en_büyük + 0.0
        bu.ortalama = ortalama + 0.0
        bu.medyan = medyan + 0.0
        bu.sapma = sapma + 0.0

işlev özet(sayılar)
    _bos_denetle(sayılar, "özet")
    döndür Özet(
        uzunluk(sayılar),
        en_küçük(sayılar) + 0.0,
        en_büyük(sayılar) + 0.0,
        ortalama(sayılar) + 0.0,
        medyan(sayılar),
        standart_sapma(sayılar),
    )
