# fourier — Her uzunlukta hızlı Fourier dönüşümü (FFT), pencereler, evrişim ve periyodik yeniden örnekleme

işlev _iki_kuvveti_mi(n)
    değişken m = n
    m > 1 ve m % 2 == 0 iken
        m = m // 2
    döndür m == 1

işlev _iki_kuvvetine_yuvarla(n)
    değişken m = 1
    m < n iken
        m *= 2
    döndür m

sabit _BLOK = 4096        # bu uzunluğa kadar olan alt dönüşümler tek parça hesaplanır (işlemci önbelleğine sığar)

işlev _dönme_kosinüsleri(n)
    # Her düzeyin tablosu ardışık: h = 1, 2, 4 .. n/2 için cos(πk/h), k = 0 .. h − 1 (h düzeyi h − 1. sırada başlar)
    değişken c = []
    değişken h = 1
    h < n iken
        değişken k = 0
        k < h iken
            c.ekle(kosinüs(180.0 * k / h) + 0.0)
            k += 1
        h *= 2
    döndür c

işlev _dönme_sinüsleri(n)
    değişken s = []
    değişken h = 1
    h < n iken
        değişken k = 0
        k < h iken
            s.ekle(sinüs(180.0 * k / h) + 0.0)
            k += 1
        h *= 2
    döndür s

işlev _ters_sırala(re, im, n)
    # Bit ters sırası: 2'nin kuvveti uzunlukta kelebeklerden önce öğeleri yerlerine koyar
    değişken j = 0
    değişken i = 1
    i < n iken
        değişken bit = n // 2
        j >= bit ve bit > 0 iken
            j -= bit
            bit = bit // 2
        j += bit
        eğer i < j ise
            değişken g = re[i]
            re[i] = re[j]
            re[j] = g
            g = im[i]
            im[i] = im[j]
            im[j] = g
        i += 1

işlev _kelebek_geçişi(re, im, baş, son, h, kos, sin)
    # [baş, son) aralığındaki 2h uzunluklu grupların kelebekleri
    değişken b = baş
    b < son iken
        değişken p = b
        değişken q = b + h
        değişken t = h - 1
        p < b + h iken
            değişken wr = kos[t]
            değişken wi = sin[t]
            değişken br = re[q]
            değişken bi = im[q]
            değişken xr = br * wr + bi * wi
            değişken xi = bi * wr - br * wi
            değişken ar = re[p]
            değişken ai = im[p]
            re[q] = ar - xr
            im[q] = ai - xi
            re[p] = ar + xr
            im[p] = ai + xi
            p += 1
            q += 1
            t += 1
        b += h * 2

işlev _alt_dönüşüm(re, im, baş, n, kos, sin)
    # Ters sıralanmış [baş, baş + n) parçası; büyük parçayı ikiye bölmek bellek yerine önbellekte çalıştırır
    değişken h = 1
    eğer n > _BLOK ise
        h = n // 2
        _alt_dönüşüm(re, im, baş, h, kos, sin)
        _alt_dönüşüm(re, im, baş + h, h, kos, sin)
    h < n iken
        _kelebek_geçişi(re, im, baş, baş + n, h, kos, sin)
        h *= 2

işlev _kelebekler(re, im, n, kos, sin)
    # Yerinde, iki tabanlı FFT; n 2'nin kuvveti, kos/sin n uzunluğunun dönme tabloları
    _ters_sırala(re, im, n)
    _alt_dönüşüm(re, im, 0, n, kos, sin)

kalıp Fourier:
    # Aynı uzunlukta çok sayıda dönüşüm için tabloları bir kez kuran dönüştürücü. Uzunluk 2'nin kuvveti
    # değilse Bluestein yöntemiyle (evrişim) hesaplar: asal uzunluklarda da işlem sayısı n·log n ile artar.
    n = 0
    m = 0            # iç FFT uzunluğu (2'nin kuvveti)
    kos = []
    sin = []
    cıvıltı_re = []  # e^(-iπk²/n); uzunluk 2'nin kuvvetiyse boş kalır
    cıvıltı_im = []
    süzgeç_re = []
    süzgeç_im = []

    işlev kur(n)
        eğer n < 1 ise
            hata_fırlat("Fourier dönüşümünün uzunluğu pozitif olmalı.")
        bu.n = n
        bu.m = _iki_kuvveti_mi(n) ise n yoksa _iki_kuvvetine_yuvarla(2 * n - 1)
        bu.kos = _dönme_kosinüsleri(bu.m)
        bu.sin = _dönme_sinüsleri(bu.m)
        bu.cıvıltı_re = []
        bu.cıvıltı_im = []
        bu.süzgeç_re = []
        bu.süzgeç_im = []
        eğer bu.m != n ise
            değişken q = 0       # k² mod 2n
            değişken k = 0
            k < n iken
                bu.cıvıltı_re.ekle(kosinüs(180.0 * q / n) + 0.0)
                bu.cıvıltı_im.ekle(-(sinüs(180.0 * q / n) + 0.0))
                q = (q + 2 * k + 1) % (2 * n)
                k += 1
            k = 0
            k < bu.m iken
                eğer k < n ise
                    bu.süzgeç_re.ekle(bu.cıvıltı_re[k])
                    bu.süzgeç_im.ekle(-bu.cıvıltı_im[k])
                değilse eğer bu.m - k < n ise
                    bu.süzgeç_re.ekle(bu.cıvıltı_re[bu.m - k])
                    bu.süzgeç_im.ekle(-bu.cıvıltı_im[bu.m - k])
                değilse
                    bu.süzgeç_re.ekle(0.0)
                    bu.süzgeç_im.ekle(0.0)
                k += 1
            _kelebekler(bu.süzgeç_re, bu.süzgeç_im, bu.m, bu.kos, bu.sin)

    işlev ileri(re, im)
        # Yerinde dönüşüm: X[k] = Σ x[t]·e^(-2πikt/n). Öğeler gerçek sayı olmalı (tam sayı listesi için `gerçek_liste`).
        eğer uzunluk(re) != bu.n veya uzunluk(im) != bu.n ise
            hata_fırlat("Liste uzunluğu dönüşümün uzunluğuna uymuyor: {uzunluk(re)} ve {uzunluk(im)}, beklenen {bu.n}.")
        eğer bu.m == bu.n ise
            _kelebekler(re, im, bu.n, bu.kos, bu.sin)
        değilse
            bu._bluestein(re, im)

    işlev ters(re, im)
        # Yerinde ters dönüşüm (1/n ölçekli): ileri'nin sonucundan özgün listeleri verir
        bu.ileri(im, re)
        değişken i = 0
        i < bu.n iken
            re[i] = re[i] / bu.n
            im[i] = im[i] / bu.n
            i += 1

    işlev _bluestein(re, im)
        değişken cr = bu.cıvıltı_re
        değişken ci = bu.cıvıltı_im
        değişken ar = []
        değişken ai = []
        değişken k = 0
        k < bu.n iken
            ar.ekle(re[k] * cr[k] - im[k] * ci[k])
            ai.ekle(re[k] * ci[k] + im[k] * cr[k])
            k += 1
        k < bu.m iken
            ar.ekle(0.0)
            ai.ekle(0.0)
            k += 1
        _kelebekler(ar, ai, bu.m, bu.kos, bu.sin)
        değişken sr = bu.süzgeç_re
        değişken si = bu.süzgeç_im
        k = 0
        k < bu.m iken
            değişken g = ar[k] * sr[k] - ai[k] * si[k]
            ai[k] = ar[k] * si[k] + ai[k] * sr[k]
            ar[k] = g
            k += 1
        _kelebekler(ai, ar, bu.m, bu.kos, bu.sin)      # gerçek ve sanal kısım yer değiştirince ters dönüşüm
        k = 0
        k < bu.n iken
            değişken xr = ar[k] / bu.m
            değişken xi = ai[k] / bu.m
            re[k] = xr * cr[k] - xi * ci[k]
            im[k] = xr * ci[k] + xi * cr[k]
            k += 1

işlev gerçek_liste(x)
    # Listenin gerçek sayılı kopyası
    değişken y = []
    değişken i = 0
    değişken n = uzunluk(x)
    i < n iken
        y.ekle(x[i] + 0.0)
        i += 1
    döndür y

işlev sıfırlar(n)
    değişken y = []
    değişken i = 0
    i < n iken
        y.ekle(0.0)
        i += 1
    döndür y

işlev fourier(re, im)
    # Karmaşık listenin dönüşümü: [gerçek kısımlar, sanal kısımlar]; girdiler değişmez
    değişken a = gerçek_liste(re)
    değişken b = gerçek_liste(im)
    Fourier(uzunluk(a)).ileri(a, b)
    döndür [a, b]

işlev ters_fourier(re, im)
    değişken a = gerçek_liste(re)
    değişken b = gerçek_liste(im)
    Fourier(uzunluk(a)).ters(a, b)
    döndür [a, b]

işlev gerçek_fourier(x)
    # Gerçek sinyalin 0 .. n/2 frekans kutuları (n // 2 + 1 öğe): [gerçek kısımlar, sanal kısımlar]
    değişken n = uzunluk(x)
    değişken s = fourier(x, sıfırlar(n))
    döndür [s[0][: n // 2 + 1], s[1][: n // 2 + 1]]

işlev genlikler(x)
    # Gerçek sinyalin frekans kutularındaki genlikler: |X[k]|, k = 0 .. n/2. k. kutunun frekansı: k * örnekleme_hızı / n
    değişken s = gerçek_fourier(x)
    değişken re = s[0]
    değişken im = s[1]
    değişken g = []
    değişken k = 0
    k < uzunluk(re) iken
        g.ekle(karekök(re[k] * re[k] + im[k] * im[k]) + 0.0)
        k += 1
    döndür g

işlev hann_penceresi(n, periyodik = yanlış)
    # Simetrik (süzgeç tasarımı, tek pencere) ya da periyodik (örtüşen kareler) Hann penceresi
    değişken p = periyodik ise n yoksa n - 1
    değişken w = []
    değişken i = 0
    i < n iken
        w.ekle(p == 0 ise 1.0 yoksa 0.5 - 0.5 * kosinüs(360.0 * i / p))
        i += 1
    döndür w
örnekler:
    eşle(hann_penceresi(5), v => yuvarla(v, 9)) == [0, 0.5, 1, 0.5, 0]

işlev evrişim(a, b)
    # Doğrusal evrişim: uzunluk(a) + uzunluk(b) − 1 öğe
    değişken na = uzunluk(a)
    değişken nb = uzunluk(b)
    eğer na == 0 veya nb == 0 ise
        hata_fırlat("'evrişim' için iki liste de dolu olmalı.")
    değişken n = na + nb - 1
    değişken m = _iki_kuvvetine_yuvarla(n)
    # İki gerçek liste tek karmaşık dönüşümde: z = a + i·b; Z² yalnız sanal kısımda 2·a*b taşır
    değişken re = gerçek_liste(a)
    değişken im = gerçek_liste(b)
    uzunluk(re) < m iken
        re.ekle(0.0)
    uzunluk(im) < m iken
        im.ekle(0.0)
    değişken f = Fourier(m)
    f.ileri(re, im)
    değişken k = 0
    k < m iken
        değişken g = re[k] * re[k] - im[k] * im[k]
        im[k] = 2.0 * re[k] * im[k]
        re[k] = g
        k += 1
    f.ters(re, im)
    değişken y = []
    k = 0
    k < n iken
        y.ekle(im[k] / 2.0)
        k += 1
    döndür y

işlev _bantları_taşı(re, im, n, m)
    # n kutulu tayfı m kutuya taşır: ortak kutular korunur, tek kalan Nyquist kutusu iki yana paylaştırılır ya da toplanır
    değişken yr = sıfırlar(m)
    değişken yi = sıfırlar(m)
    değişken ortak = en_küçük(n, m)
    değişken k = 0
    k < (ortak + 1) // 2 iken
        yr[k] = re[k]
        yi[k] = im[k]
        eğer k > 0 ise
            yr[m - k] = re[n - k]
            yi[m - k] = im[n - k]
        k += 1
    eğer ortak % 2 == 0 ise
        değişken h = ortak // 2
        eğer m < n ise
            yr[h] = re[h] + re[n - h]
            yi[h] = im[h] + im[n - h]
        değilse eğer m > n ise
            yr[h] = re[h] * 0.5
            yi[h] = im[h] * 0.5
            yr[m - h] = yr[h]
            yi[m - h] = yi[h]
        değilse
            yr[h] = re[h]
            yi[h] = im[h]
    döndür [yr, yi]

işlev ikili_yeniden_örnekle(a, b, m)
    # Eşit uzunlukta iki gerçek sinyali (ör. stereo) tek dönüşümle m örneğe taşır: [a', b']
    değişken n = uzunluk(a)
    eğer n == 0 veya n != uzunluk(b) ise
        hata_fırlat("Yeniden örneklenecek listeler dolu ve eşit uzunlukta olmalı.")
    eğer m < 1 ise
        hata_fırlat("Yeni uzunluk pozitif olmalı.")
    değişken s = fourier(a, b)
    değişken y = _bantları_taşı(s[0], s[1], n, m)
    değişken yr = y[0]
    değişken yi = y[1]
    Fourier(m).ters(yr, yi)
    değişken oran = (m + 0.0) / n
    değişken i = 0
    i < m iken
        yr[i] = yr[i] * oran
        yi[i] = yi[i] * oran
        i += 1
    döndür [yr, yi]

işlev yeniden_örnekle(x, m)
    # Periyodik sayılan sinyali m örneğe taşır (bant sınırlı ara değer): döngünün sonu başına yine süreksizliksiz bağlanır
    döndür ikili_yeniden_örnekle(x, sıfırlar(uzunluk(x)), m)[0]
