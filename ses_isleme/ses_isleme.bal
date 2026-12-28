# ses_isleme — WAV okuma/yazma, ses yüksekliği (LUFS), gerçek tepe, örnekleme hızı, tempo ve dikişsiz döngü

kullan "fourier" fr olarak

sabit _LN2 = 0.6931471805599453
sabit _LN10 = 2.302585092994046

# ---------------------------------------------------------------- sayı yardımcıları

işlev _ln(x)
    eğer x <= 0.0 ise
        hata_fırlat("Logaritma yalnızca pozitif sayılar için tanımlıdır.")
    değişken y = x + 0.0
    değişken k = 0
    y > 1.4142135623730951 iken
        y = y * 0.5
        k += 1
    y < 0.7071067811865476 iken
        y = y * 2.0
        k -= 1
    değişken t = (y - 1.0) / (y + 1.0)
    değişken t2 = t * t
    değişken terim = t
    değişken top = 0.0
    değişken n = 1
    n <= 21 iken
        top += terim / n
        terim = terim * t2
        n += 2
    döndür 2.0 * top + k * _LN2

işlev _log10(x)
    döndür _ln(x) / _LN10

işlev _log2(x)
    döndür _ln(x) / _LN2

işlev _çifte_yuvarla(x)
    # En yakın tam sayı; tam yarımlar çift sayıya
    değişken t = taban(x)
    değişken k = x - t
    eğer k > 0.5 veya (k == 0.5 ve t % 2 != 0) ise
        döndür t + 1
    döndür t

işlev db_oran(db)
    # Desibelden genlik oranına: 6,02 dB ≈ 2 kat
    döndür 10.0 ** (db / 20.0) + 0.0

işlev oran_db(oran)
    # Genlik oranından desibele; sıfır ve altı −240 dB sayılır
    eğer oran < 0.000000000001 ise
        döndür -240.0
    döndür 20.0 * _log10(oran)

# ---------------------------------------------------------------- ses nesnesi

kalıp Ses:
    # Her kanal kendi listesinde; örnekler −1.0 .. 1.0 arası gerçek sayı (dışına taşabilir, yazarken kırpılır)
    kanallar = []
    hız = 44100

    işlev kur(kanallar, hız)
        bu.kanallar = kanallar
        bu.hız = hız

    işlev kanal_sayısı()
        döndür uzunluk(bu.kanallar)

    işlev örnek_sayısı()
        döndür uzunluk(bu.kanallar[0])

    işlev süre()
        # Saniye
        döndür (uzunluk(bu.kanallar[0]) + 0.0) / bu.hız

işlev ses(kanallar, hız)
    eğer uzunluk(kanallar) == 0 ise
        hata_fırlat("Sesin en az bir kanalı olmalı.")
    eğer hız <= 0 ise
        hata_fırlat("Örnekleme hızı pozitif olmalı.")
    değişken c = 1
    c < uzunluk(kanallar) iken
        eğer uzunluk(kanallar[c]) != uzunluk(kanallar[0]) ise
            hata_fırlat("Kanalların uzunluğu eşit olmalı: {uzunluk(kanallar[0])} ve {uzunluk(kanallar[c])}.")
        c += 1
    döndür Ses(kanallar, hız)

işlev sinüs_dalgası(frekans, saniye, hız = 44100, genlik = 1.0)
    # Tek kanallı sinüs tonu
    değişken x = []
    değişken n = _çifte_yuvarla(saniye * hız + 0.0)
    değişken i = 0
    i < n iken
        x.ekle(genlik * sinüs(360.0 * ((i * frekans + 0.0) % hız) / hız) + 0.0)
        i += 1
    döndür ses([x], hız)

işlev tek_kanal(s)
    # Kanalların ortalaması (liste)
    değişken k = s.kanal_sayısı()
    değişken n = s.örnek_sayısı()
    değişken y = s.kanallar[0][:]
    eğer k == 1 ise
        döndür y
    değişken c = 1
    c < k iken
        değişken x = s.kanallar[c]
        değişken i = 0
        i < n iken
            y[i] = y[i] + x[i]
            i += 1
        c += 1
    değişken j = 0
    j < n iken
        y[j] = y[j] / k
        j += 1
    döndür y

işlev kes(s, baş, son)
    # [baş, son) örnek aralığı
    değişken n = s.örnek_sayısı()
    eğer baş < 0 veya son > n veya baş >= son ise
        hata_fırlat("Kesim aralığı sesin dışında ya da boş: {baş} .. {son}, ses {n} örnek.")
    değişken y = []
    her x içinde s.kanallar
        y.ekle(x[baş:son])
    döndür Ses(y, s.hız)

işlev kazanç_uygula(s, db)
    değişken g = db_oran(db + 0.0)
    değişken y = []
    her x içinde s.kanallar
        değişken k = []
        değişken i = 0
        değişken n = uzunluk(x)
        i < n iken
            k.ekle(x[i] * g)
            i += 1
        y.ekle(k)
    döndür Ses(y, s.hız)

# ---------------------------------------------------------------- WAV

işlev _u16(b, p)
    döndür b[p] + b[p + 1] * 256

işlev _u32(b, p)
    döndür b[p] + b[p + 1] * 256 + b[p + 2] * 65536 + b[p + 3] * 16777216

işlev _etiket(b, p)
    değişken s = ""
    değişken i = 0
    i < 4 iken
        eğer b[p + i] < 32 veya b[p + i] > 126 ise
            döndür "????"
        s = s + bayttan_metin([b[p + i]])
        i += 1
    döndür s

işlev _iki_üsleri(ilk, adet)
    değişken t = []
    değişken i = 0
    i < adet iken
        t.ekle(2.0 ** (ilk + i) + 0.0)
        i += 1
    döndür t

işlev _tam_örnek(b, p, bayt)
    # Küçük uçlu işaretli tam sayı; 8 bitlik WAV işaretsizdir
    eğer bayt == 1 ise
        döndür b[p] - 128
    değişken v = 0
    değişken k = bayt - 1
    k >= 0 iken
        v = v * 256 + b[p + k]
        k -= 1
    değişken yarı = bayt == 2 ise 32768 yoksa (bayt == 3 ise 8388608 yoksa 2147483648)
    döndür v >= yarı ise v - 2 * yarı yoksa v

işlev _kanal_çöz(b, baş, kare, adım, bayt, kayan)
    # Bir kanalın örnekleri: baş ilk örneğin yeri, adım iki kare arası bayt
    değişken x = []
    değişken p = baş
    değişken i = 0
    eğer kayan ve bayt == 4 ise
        değişken üs4 = _iki_üsleri(-150, 256)
        i < kare iken
            değişken e = (b[p + 3] % 128) * 2 + b[p + 2] // 128
            değişken m = (b[p + 2] % 128) * 65536 + b[p + 1] * 256 + b[p]
            eğer e == 255 ise
                hata_fırlat("WAV verisinde sayı olmayan ya da sonsuz örnek var ({i}. kare).")
            değişken v = e == 0 ise m * üs4[1] yoksa (m + 8388608) * üs4[e]
            x.ekle(b[p + 3] >= 128 ise 0.0 - v yoksa v + 0.0)
            p += adım
            i += 1
    değilse eğer kayan ise
        değişken üs8 = _iki_üsleri(-150, 256)
        i < kare iken
            değişken e = (b[p + 7] % 128) * 16 + b[p + 6] // 16
            değişken m = 0
            değişken k = 5
            m = b[p + 6] % 16
            k >= 0 iken
                m = m * 256 + b[p + k]
                k -= 1
            eğer e == 2047 ise
                hata_fırlat("WAV verisinde sayı olmayan ya da sonsuz örnek var ({i}. kare).")
            # Ses için anlamsız büyüklükler dışında kalan üsler: 2^-120'den küçükler sıfırdır
            değişken v = 0.0
            eğer e > 1143 ise
                hata_fırlat("WAV örneği çok büyük ({i}. kare).")
            eğer e >= 903 ise
                v = (m / 4503599627370496.0 + 1.0) * üs8[e - 1023 + 150]
            x.ekle(b[p + 7] >= 128 ise 0.0 - v yoksa v + 0.0)
            p += adım
            i += 1
    değilse
        değişken ölçek = bayt == 1 ise 128.0 yoksa (bayt == 2 ise 32768.0 yoksa (bayt == 3 ise 8388608.0 yoksa 2147483648.0))
        i < kare iken
            x.ekle(_tam_örnek(b, p, bayt) / ölçek + 0.0)
            p += adım
            i += 1
    döndür x

işlev wav_çöz(b)
    # WAV baytlarından Ses: PCM 8/16/24/32 bit ve 32/64 bit kayan noktalı, istenen sayıda kanal
    değişken n = uzunluk(b)
    eğer n < 12 veya _etiket(b, 0) != "RIFF" veya _etiket(b, 8) != "WAVE" ise
        hata_fırlat("Bu bir WAV dosyası değil (RIFF/WAVE imzası yok).")
    değişken tür_no = 0
    değişken kanal = 0
    değişken hız = 0
    değişken bit = 0
    değişken blok = 0
    değişken veri_baş = -1
    değişken veri_uz = 0
    değişken p = 12
    p + 8 <= n ve veri_baş < 0 iken
        değişken ad = _etiket(b, p)
        değişken uz = _u32(b, p + 4)
        eğer ad == "fmt " ise
            eğer uz < 16 veya p + 8 + uz > n ise
                hata_fırlat("WAV biçim bölümü ('fmt ') bozuk.")
            tür_no = _u16(b, p + 8)
            kanal = _u16(b, p + 10)
            hız = _u32(b, p + 12)
            blok = _u16(b, p + 20)
            bit = _u16(b, p + 22)
            eğer tür_no == 65534 ve uz >= 26 ise
                tür_no = _u16(b, p + 32)      # genişletilmiş biçimde asıl tür, alt biçim kimliğinin ilk iki baytı
        değilse eğer ad == "data" ise
            veri_baş = p + 8
            veri_uz = en_küçük(uz, n - veri_baş)      # boruya yazan programlar gerçek uzunluğu yazamaz
        p += 8 + uz + uz % 2
    eğer bit == 0 veya kanal == 0 veya hız == 0 ise
        hata_fırlat("WAV biçim bölümü ('fmt ') yok ya da boş.")
    eğer veri_baş < 0 ise
        hata_fırlat("WAV veri bölümü ('data') yok.")
    değişken kayan = tür_no == 3
    eğer (tür_no != 1 ve tür_no != 3) veya (kayan ve bit != 32 ve bit != 64) veya (kayan == yanlış ve bit != 8 ve bit != 16 ve bit != 24 ve bit != 32) ise
        hata_fırlat("Desteklenmeyen WAV biçimi: tür {tür_no}, {bit} bit.")
    değişken bayt = bit // 8
    eğer blok != kanal * bayt ise
        hata_fırlat("WAV kare boyutu tutarsız: {blok} bayt, beklenen {kanal * bayt}.")
    değişken kanallar = []
    değişken c = 0
    c < kanal iken
        kanallar.ekle(_kanal_çöz(b, veri_baş + c * bayt, veri_uz // blok, blok, bayt, kayan))
        c += 1
    döndür Ses(kanallar, hız)

işlev _u16_yaz(b, v)
    b.ekle(v % 256)
    b.ekle(v // 256 % 256)

işlev _u32_yaz(b, v)
    _u16_yaz(b, v % 65536)
    _u16_yaz(b, v // 65536)

işlev _kayan32_yaz(b, x, üs)
    # Gerçek sayının 32 bitlik IEEE 754 baytları (küçük uçlu); yarımlar çift sayıya yuvarlanır
    değişken eksi = x < 0.0 ise 128 yoksa 0
    değişken a = mutlak(x) + 0.0
    eğer a < üs[1] ise                     # 2^-149'un altı
        a = 0.0
    eğer a >= üs[255] * 16777216.0 ise
        hata_fırlat("Örnek 32 bitlik kayan noktaya sığmıyor.")
    değişken e = 127
    değişken m = 0
    eğer a > 0.0 ise
        # e: a < 2^(e − 126) sağlayan en küçük üs
        a >= 1.0 ve e < 254 ve a >= üs[e] * 16777216.0 iken
            e += 1
        e > 1 ve a < üs[e] * 8388608.0 iken
            e -= 1
        m = _çifte_yuvarla(a / üs[e])
        eğer m >= 16777216 ise
            m = m // 2
            e += 1
        eğer m >= 8388608 ise
            m -= 8388608
        değilse
            e = 0
    değilse
        e = 0
    b.ekle(m % 256)
    b.ekle(m // 256 % 256)
    b.ekle(m // 65536 + (e % 2) * 128)
    b.ekle(eksi + e // 2)

işlev wav_kodla(s, biçim = "s16")
    # WAV baytları; biçim: "s16", "s24" (tam sayı, taşan örnek kırpılır) ya da "f32" (kayan noktalı)
    eğer biçim != "s16" ve biçim != "s24" ve biçim != "f32" ise
        hata_fırlat("Bilinmeyen WAV biçimi: '{biçim}' ('s16', 's24' ya da 'f32' olmalı).")
    değişken bayt = biçim == "s16" ise 2 yoksa (biçim == "s24" ise 3 yoksa 4)
    değişken kanal = s.kanal_sayısı()
    değişken n = s.örnek_sayısı()
    değişken veri_uz = n * kanal * bayt
    eğer veri_uz > 4294967000 ise
        hata_fırlat("Ses WAV'a sığmıyor (4 GB sınırı).")
    değişken b = baytlar("RIFF")
    _u32_yaz(b, 36 + veri_uz + veri_uz % 2)
    her v içinde baytlar("WAVEfmt ")
        b.ekle(v)
    _u32_yaz(b, 16)
    _u16_yaz(b, biçim == "f32" ise 3 yoksa 1)
    _u16_yaz(b, kanal)
    _u32_yaz(b, s.hız)
    _u32_yaz(b, s.hız * kanal * bayt)
    _u16_yaz(b, kanal * bayt)
    _u16_yaz(b, bayt * 8)
    her v içinde baytlar("data")
        b.ekle(v)
    _u32_yaz(b, veri_uz)
    değişken üs = _iki_üsleri(-150, 256)
    değişken yarı = biçim == "s16" ise 32768 yoksa 8388608
    değişken i = 0
    i < n iken
        değişken c = 0
        c < kanal iken
            değişken x = s.kanallar[c][i] + 0.0
            eğer bayt == 4 ise
                _kayan32_yaz(b, x, üs)
            değilse
                değişken v = yarı - 1
                eğer x <= -1.0 ise
                    v = -yarı
                değilse eğer x < 1.0 ise
                    v = en_küçük(_çifte_yuvarla(x * yarı), yarı - 1)
                eğer v < 0 ise
                    v += 2 * yarı
                b.ekle(v % 256)
                b.ekle(v // 256 % 256)
                eğer bayt == 3 ise
                    b.ekle(v // 65536)
            c += 1
        i += 1
    eğer veri_uz % 2 == 1 ise
        b.ekle(0)
    döndür b

işlev wav_oku(yol)
    döndür wav_çöz(dosya_bayt_oku(yol))

işlev wav_yaz(yol, s, biçim = "s16")
    dosya_bayt_yaz(yol, wav_kodla(s, biçim))

# ---------------------------------------------------------------- süzme ve örnekleme hızı

işlev süz_iir(x, b, a)
    # Özyinelemeli süzgeç: a[0]·y[n] = Σ b[k]·x[n−k] − Σ a[k]·y[n−k] (başlangıç durumu sıfır)
    değişken d = en_büyük(uzunluk(a), uzunluk(b))
    eğer uzunluk(a) == 0 veya uzunluk(b) == 0 veya a[0] == 0 ise
        hata_fırlat("Süzgeç katsayıları boş olamaz ve a[0] sıfırdan farklı olmalı.")
    değişken bk = []
    değişken ak = []
    değişken z = []
    değişken k = 0
    k < d iken
        bk.ekle(k < uzunluk(b) ise (b[k] + 0.0) / a[0] yoksa 0.0)
        ak.ekle(k < uzunluk(a) ise (a[k] + 0.0) / a[0] yoksa 0.0)
        z.ekle(0.0)
        k += 1
    z.ekle(0.0)
    değişken y = []
    değişken n = uzunluk(x)
    değişken i = 0
    i < n iken
        değişken v = x[i] * bk[0] + z[0]
        k = 1
        k < d iken
            z[k - 1] = x[i] * bk[k] - v * ak[k] + z[k]
            k += 1
        y.ekle(v)
        i += 1
    döndür y

işlev _bessel_i0(x)
    değişken q = x * x / 4.0
    değişken terim = 1.0
    değişken top = 1.0
    değişken k = 1
    k < 60 ve terim > top * 0.0000000000000001 iken
        terim = terim * q / (k * k)
        top += terim
        k += 1
    döndür top

işlev _ortak_bölen(a, b)
    değişken x = a
    değişken y = b
    y != 0 iken
        değişken t = x % y
        x = y
        y = t
    döndür x

işlev oranla_örnekle(x, yukarı, aşağı)
    # Örnekleme hızını yukarı/aşağı oranıyla değiştirir (Kaiser pencereli, β = 5, çok fazlı süzgeç)
    eğer yukarı < 1 veya aşağı < 1 ise
        hata_fırlat("Örnekleme oranının payı ve paydası pozitif olmalı.")
    değişken böl_ = _ortak_bölen(yukarı, aşağı)
    değişken u = yukarı // böl_
    değişken d = aşağı // böl_
    eğer u == 1 ve d == 1 ise
        döndür fr.gerçek_liste(x)
    değişken geniş = en_büyük(u, d)
    değişken yarı = 10 * geniş
    değişken h = []
    değişken top = 0.0
    değişken payda0 = _bessel_i0(5.0)
    değişken i = 0
    i <= 2 * yarı iken
        değişken t = i - yarı
        değişken r = (t + 0.0) / yarı
        değişken w = _bessel_i0(5.0 * karekök(en_büyük(0.0, 1.0 - r * r))) / payda0
        değişken açı = 180.0 * t / geniş
        değişken sinc = t == 0 ise 1.0 yoksa sinüs(açı) / (PI * t / geniş)
        h.ekle(w * sinc + 0.0)
        top += h[i]
        i += 1
    i = 0
    i <= 2 * yarı iken
        h[i] = h[i] / top * u
        i += 1
    değişken n = uzunluk(x)
    değişken m = (n * u + d - 1) // d
    değişken y = []
    değişken j = 0
    j < m iken
        # y[j] = Σ x[i]·h[yarı + j·d − i·u]
        değişken orta = yarı + j * d
        değişken ilk = en_büyük(0, (orta - 2 * yarı + u - 1) // u)
        değişken son = en_küçük(n - 1, orta // u)
        değişken s = 0.0
        değişken p = orta - ilk * u
        i = ilk
        i <= son iken
            s += x[i] * h[p]
            p -= u
            i += 1
        y.ekle(s)
        j += 1
    döndür y

işlev hızı_değiştir(s, hız)
    # Aynı sesi başka örnekleme hızına çevirir
    eğer hız <= 0 ise
        hata_fırlat("Örnekleme hızı pozitif olmalı.")
    değişken y = []
    her x içinde s.kanallar
        y.ekle(oranla_örnekle(x, hız, s.hız))
    döndür Ses(y, hız)

işlev döngüyü_esnet(s, n)
    # Döngüyü n örneğe esnetir; periyodik saydığından son → baş sarması kesintisiz kalır (ton uzunlukla birlikte kayar)
    değişken y = []
    değişken k = s.kanal_sayısı()
    değişken c = 0
    c < k iken
        eğer c + 1 < k ise
            değişken ikili = fr.ikili_yeniden_örnekle(s.kanallar[c], s.kanallar[c + 1], n)
            y.ekle(ikili[0])
            y.ekle(ikili[1])
        değilse
            y.ekle(fr.yeniden_örnekle(s.kanallar[c], n))
        c += 2
    döndür Ses(y, s.hız)

# ---------------------------------------------------------------- tepe ve ses yüksekliği (ITU-R BS.1770-4)

işlev _en_büyük_genlik(x)
    değişken e = 0.0
    değişken i = 0
    değişken n = uzunluk(x)
    i < n iken
        değişken v = x[i] + 0.0
        eğer v < 0.0 ise
            v = 0.0 - v
        eğer v > e ise
            e = v
        i += 1
    döndür e

işlev tepe_db(s)
    # Örnek tepesi (dBFS)
    değişken e = 0.0
    her x içinde s.kanallar
        e = en_büyük(e, _en_büyük_genlik(x))
    döndür oran_db(e)

işlev gerçek_tepe_db(s)
    # Örneklerin arasında kalan tepeyi de gören ölçüm (dBTP): 4 kat sıklaştırılmış sinyalin tepesi
    değişken e = 0.0
    her x içinde s.kanallar
        e = en_büyük(e, _en_büyük_genlik(oranla_örnekle(x, 4, 1)))
    döndür oran_db(e)

işlev _k_ağırlıkla(x, hız)
    # Başın etkisi (yüksek raf) ve düşük frekans eğrisi (yüksek geçiren); katsayılar örnekleme hızına göre
    değişken k = tanjant(180.0 * 1681.974450955533 / hız) + 0.0
    değişken q = 0.7071752369554196
    değişken vh = 10.0 ** (3.999843853973347 / 20.0) + 0.0
    değişken vb = vh ** 0.4996667741545416 + 0.0
    değişken a0 = 1.0 + k / q + k * k
    değişken y = süz_iir(x, [(vh + vb * k / q + k * k) / a0, 2.0 * (k * k - vh) / a0, (vh - vb * k / q + k * k) / a0], [1.0, 2.0 * (k * k - 1.0) / a0, (1.0 - k / q + k * k) / a0])
    k = tanjant(180.0 * 38.13547087602444 / hız) + 0.0
    q = 0.5003270373238773
    a0 = 1.0 + k / q + k * k
    döndür süz_iir(y, [1.0, -2.0, 1.0], [1.0, 2.0 * (k * k - 1.0) / a0, (1.0 - k / q + k * k) / a0])

işlev _yükseklik(güç)
    döndür 10.0 * _log10(güç + 0.000000000001) - 0.691

işlev ses_yüksekliği(s)
    # Bütünleşik ses yüksekliği (LUFS): 400 ms'lik bloklar, −70 LUFS mutlak ve −10 LU göreli eşik.
    # Bütün kanallar eşit ağırlıklıdır (mono ve stereo için ölçüye uygundur). 0,4 sn'den kısa ses −70 verir.
    değişken blok = taban(0.4 * s.hız)
    değişken adım = taban(0.1 * s.hız)
    değişken n = s.örnek_sayısı()
    eğer n < blok veya adım < 1 ise
        döndür -70.0
    değişken adet = 1 + (n - blok) // adım
    değişken güç = fr.sıfırlar(adet)
    her x içinde s.kanallar
        değişken y = _k_ağırlıkla(x, s.hız)
        değişken birikim = [0.0]
        değişken t = 0.0
        değişken i = 0
        i < n iken
            t += y[i] * y[i]
            birikim.ekle(t)
            i += 1
        değişken j = 0
        j < adet iken
            güç[j] = güç[j] + (birikim[j * adım + blok] - birikim[j * adım]) / blok
            j += 1
    değişken top = 0.0
    değişken say_ = 0
    her g içinde güç
        eğer _yükseklik(g) > -70.0 ise
            top += g
            say_ += 1
    eğer say_ == 0 ise
        döndür -70.0
    değişken eşik = _yükseklik(top / say_) - 10.0
    top = 0.0
    say_ = 0
    her g içinde güç
        değişken l = _yükseklik(g)
        eğer l > -70.0 ve l > eşik ise
            top += g
            say_ += 1
    döndür _yükseklik(top / say_)

işlev yükseklik_kazancı(s, hedef = -16.0, tepe_sınırı = -1.0)
    # Sesi hedef LUFS'a getiren kazanç (dB); gerçek tepe sınırı aşılacaksa kısılır, sıkıştırma yapılmaz
    değişken g = hedef - ses_yüksekliği(s)
    döndür en_küçük(g, tepe_sınırı - gerçek_tepe_db(s)) + 0.0

# ---------------------------------------------------------------- mel tayfı, başlangıç zarfı, tempo

kalıp Çözümleme:
    # Sesin kare kare görünümü: mel[kare * bant_sayısı + bant] sıkıştırılmış enerji, zarf[kare] nota/vuruş başlangıcı (0..1)
    mel = []
    zarf = []
    kare_sayısı = 0
    bant_sayısı = 0
    kare_hızı = 0.0      # saniyedeki kare

    işlev kur(mel, zarf, bant_sayısı, kare_hızı)
        bu.mel = mel
        bu.zarf = zarf
        bu.kare_sayısı = uzunluk(zarf)
        bu.bant_sayısı = bant_sayısı
        bu.kare_hızı = kare_hızı + 0.0

işlev mel(frekans)
    döndür 2595.0 * _log10(1.0 + frekans / 700.0)

işlev melden(m)
    döndür 700.0 * (10.0 ** (m / 2595.0) - 1.0)

işlev _ortanca_süzgeci(x, pencere)
    # Kayan ortanca; kenarların dışı sıfır sayılır
    değişken yarı = pencere // 2
    değişken n = uzunluk(x)
    değişken y = []
    değişken i = 0
    i < n iken
        değişken p = []
        değişken k = i - yarı
        k <= i + yarı iken
            değişken v = k >= 0 ve k < n ise x[k] yoksa 0.0
            p.ekle(v)
            değişken j = uzunluk(p) - 1
            j > 0 ve p[j - 1] > v iken
                p[j] = p[j - 1]
                j -= 1
            p[j] = v
            k += 1
        y.ekle(p[yarı])
        i += 1
    döndür y

işlev başlangıç_zarfı(mel_, bant)
    # Kareler arası enerji artışının yerel ortancayı aşan kısmı, en büyüğü 1 olacak biçimde
    değişken kare = uzunluk(mel_) // bant
    değişken akı = []
    değişken i = 0
    i < kare iken
        değişken t = 0.0
        eğer i > 0 ise
            değişken b = 0
            b < bant iken
                değişken fark = mel_[i * bant + b] - mel_[(i - 1) * bant + b]
                eğer fark > 0.0 ise
                    t += fark
                b += 1
        akı.ekle(t)
        i += 1
    değişken orta = _ortanca_süzgeci(akı, 31)
    değişken en = 0.0
    i = 0
    i < kare iken
        akı[i] = en_büyük(0.0, akı[i] - orta[i]) + 0.0
        en = en_büyük(en, akı[i]) + 0.0
        i += 1
    i = 0
    i < kare iken
        akı[i] = akı[i] / (en + 0.000000001)
        i += 1
    döndür akı

işlev çözümle(s, pencere = 2048, adım = 441, bant = 96, en_az_hz = 30.0, en_çok_hz = 16000.0)
    # Tempo ve döngü aramasının girdisi. adım 441 → 44,1 kHz'de saniyede 100 kare
    değişken x = tek_kanal(s)
    değişken n = uzunluk(x)
    eğer pencere < 2 veya adım < 1 veya bant < 1 ise
        hata_fırlat("'çözümle' için pencere en az 2, adım ve bant en az 1 olmalı.")
    eğer n < pencere ise
        hata_fırlat("Ses çözümleme penceresinden kısa: {n} örnek, pencere {pencere}.")
    değişken w = fr.hann_penceresi(pencere)
    değişken kutu = pencere // 2 + 1
    # Üçgen mel süzgeçleri: yalnız sıfırdan farklı kutular (bant başına ilk kutu, adet ve ağırlıklar)
    değişken uç = []
    değişken i = 0
    değişken m0 = mel(en_az_hz)
    değişken m1 = mel(en_çok_hz)
    i < bant + 2 iken
        uç.ekle(melden(m0 + (m1 - m0) * i / (bant + 1)))
        i += 1
    değişken ilk = []
    değişken yer = [0]
    değişken ağırlık = []
    i = 0
    i < bant iken
        değişken başladı = -1
        değişken k = 0
        k < kutu iken
            değişken f = (k * s.hız + 0.0) / pencere
            değişken v = en_küçük((f - uç[i]) / (uç[i + 1] - uç[i]), (uç[i + 2] - f) / (uç[i + 2] - uç[i + 1])) + 0.0
            eğer v > 0.0 ise
                eğer başladı < 0 ise
                    başladı = k
                ağırlık.ekle(v)
            k += 1
        ilk.ekle(en_büyük(başladı, 0))
        yer.ekle(uzunluk(ağırlık))
        i += 1
    değişken kare = 1 + (n - pencere) // adım
    değişken dönüştürücü = fr.Fourier(pencere)
    değişken re = fr.sıfırlar(pencere)
    değişken im = fr.sıfırlar(pencere)
    değişken g1 = fr.sıfırlar(kutu)
    değişken g2 = fr.sıfırlar(kutu)
    değişken sonuç = []
    değişken q = 0
    q < kare iken
        # Ardışık iki gerçek kare tek karmaşık dönüşümde
        değişken iki = q + 1 < kare
        değişken p = q * adım
        değişken k = 0
        k < pencere iken
            re[k] = x[p + k] * w[k]
            im[k] = iki ise x[p + adım + k] * w[k] yoksa 0.0
            k += 1
        dönüştürücü.ileri(re, im)
        k = 0
        k < kutu iken
            değişken e = k == 0 ise 0 yoksa pencere - k
            değişken ar = (re[k] + re[e]) * 0.5
            değişken ai = (im[k] - im[e]) * 0.5
            değişken br = (im[k] + im[e]) * 0.5
            değişken bi = (re[e] - re[k]) * 0.5
            g1[k] = karekök(ar * ar + ai * ai) + 0.0
            g2[k] = karekök(br * br + bi * bi) + 0.0
            k += 1
        değişken tur = 0
        tur < (iki ise 2 yoksa 1) iken
            değişken g = tur == 0 ise g1 yoksa g2
            i = 0
            i < bant iken
                değişken t = 0.0
                değişken j = yer[i]
                değişken u = ilk[i]
                j < yer[i + 1] iken
                    t += g[u] * ağırlık[j]
                    j += 1
                    u += 1
                sonuç.ekle(_ln(1.0 + 10.0 * t))
                i += 1
            tur += 1
        q += 2
    döndür Çözümleme(sonuç, başlangıç_zarfı(sonuç, bant), bant, (s.hız + 0.0) / adım)

kalıp Tempo:
    vuruş_dk = 0.0       # dakikadaki vuruş (BPM)
    güven = 0.0          # o gecikmedeki özilinti (0..1)

    işlev kur(vuruş_dk, güven)
        bu.vuruş_dk = vuruş_dk
        bu.güven = güven

işlev _özilinti(e, gecikme)
    değişken t = 0.0
    değişken n = uzunluk(e)
    değişken i = gecikme
    i < n iken
        t += e[i] * e[i - gecikme]
        i += 1
    döndür t

işlev tempo_bul(ç, beklenen = 125.0, en_az = 70, en_çok = 200)
    # Başlangıç zarfının özilintisi, beklenen tempo çevresinde ağırlıklı; tepe parabolle inceltilir
    değişken n = ç.kare_sayısı
    değişken fps = ç.kare_hızı
    değişken ilk = taban(fps * 60 / en_çok)
    değişken son = taban(fps * 60 / en_az)
    eğer ilk < 1 veya son + 1 >= n ise
        hata_fırlat("Tempo ölçümü için ses çok kısa ya da kare hızı düşük.")
    değişken ort = toplam(ç.zarf) / n + 0.0
    değişken e = []
    her v içinde ç.zarf
        e.ekle(v - ort)
    değişken payda0 = _özilinti(e, 0) + 0.000000001
    değişken en_iyi = 0.0
    değişken yer = -1
    değişken g = ilk
    g <= son iken
        değişken sapma = _log2(60.0 * fps / g / beklenen) / 0.9
        değişken puan = _özilinti(e, g) / payda0 * 2.718281828459045 ** (-0.5 * sapma * sapma)
        eğer yer < 0 veya puan > en_iyi ise
            en_iyi = puan + 0.0
            yer = g
        g += 1
    değişken b = _özilinti(e, yer) / payda0
    değişken kayma = 0.0
    eğer yer > ilk ve yer < son ise
        değişken a = _özilinti(e, yer - 1) / payda0
        değişken c = _özilinti(e, yer + 1) / payda0
        kayma = 0.5 * (a - c) / (a - 2.0 * b + c + 0.000000000001)
    döndür Tempo(60.0 * fps / (yer + kayma), b + 0.0)

işlev vuruş_fazı(ç, vuruş_dk)
    # Vuruş ızgarasının başlangıcı (kare, kesirli): zarfın ızgara üzerindeki ortalamasını en büyük yapan kayma
    değişken adım = 60.0 * ç.kare_hızı / vuruş_dk
    değişken en_iyi = -1.0
    değişken faz = 0.0
    değişken k = 0
    k < 64 iken
        değişken p = adım / 64.0 * k
        değişken t = 0.0
        değişken say_ = 0
        değişken yer = p
        yer < ç.kare_sayısı - 1 iken
            t += ç.zarf[_çifte_yuvarla(yer)]
            say_ += 1
            yer = p + say_ * adım
        eğer say_ > 0 ve t / say_ > en_iyi ise
            en_iyi = t / say_
            faz = p + 0.0
        k += 1
    döndür faz

işlev ölçü_başı(ç, vuruş_dk, faz, ölçü = 4)
    # Ölçünün ilk vuruşu hangisi (0 .. ölçü − 1): bas/davul bantlarında enerji artışı en güçlü olan
    değişken adım = 60.0 * ç.kare_hızı / vuruş_dk
    değişken alt = []
    değişken önceki = 0.0
    değişken i = 0
    i < ç.kare_sayısı iken
        değişken t = 0.0
        değişken b = 0
        b < en_küçük(18, ç.bant_sayısı) iken
            t += ç.mel[i * ç.bant_sayısı + b]
            b += 1
        alt.ekle(i == 0 ise 0.0 yoksa en_büyük(0.0, t - önceki) + 0.0)
        önceki = t
        i += 1
    değişken en_iyi = -1.0
    değişken sıra = 0
    değişken k = 0
    k < ölçü iken
        değişken t = 0.0
        değişken say_ = 0
        değişken yer = faz + k * adım
        yer < ç.kare_sayısı - 1 iken
            değişken f = _çifte_yuvarla(yer)
            t += alt[f] + ç.zarf[f]
            say_ += 1
            yer = faz + (k + say_ * ölçü) * adım
        eğer say_ > 0 ve t / say_ > en_iyi ise
            en_iyi = t / say_
            sıra = k
        k += 1
    döndür sıra

# ---------------------------------------------------------------- dikişsiz döngü

kalıp Döngü:
    baş = 0              # ilk örnek
    son = 0              # döngünün bittiği örnek (hariç)
    saniye = 0.0
    vuruş_dk = 0.0
    benzerlik = 0.0      # baş ve son çevresindeki ikişer ölçünün benzerliği (0..1)
    kuyruk = 0.0         # son iki ölçünün gücü / döngünün gücü: 1'in çok altı "parça sönüyor" demektir
    puan = 0.0
    tempo_güveni = 0.0

    işlev kur(baş, son, saniye, vuruş_dk, benzerlik, kuyruk, puan, tempo_güveni)
        bu.baş = baş
        bu.son = son
        bu.saniye = saniye
        bu.vuruş_dk = vuruş_dk
        bu.benzerlik = benzerlik
        bu.kuyruk = kuyruk
        bu.puan = puan
        bu.tempo_güveni = tempo_güveni

işlev _bağlam_benzerliği(ç, a, b, yarı)
    # a ve b karelerinin çevresindeki ±yarı karelik mel parçalarının kosinüs benzerliği
    değişken a0 = en_büyük(0, a - yarı)
    değişken b0 = en_büyük(0, b - yarı)
    değişken m = en_küçük(en_küçük(ç.kare_sayısı, a + yarı) - a0, en_küçük(ç.kare_sayısı, b + yarı) - b0)
    değişken p = a0 * ç.bant_sayısı
    değişken q = b0 * ç.bant_sayısı
    değişken kalan = m * ç.bant_sayısı
    değişken ab = 0.0
    değişken aa = 0.0
    değişken bb = 0.0
    değişken v = ç.mel
    kalan > 0 iken
        değişken x = v[p]
        değişken y = v[q]
        ab += x * y
        aa += x * x
        bb += y * y
        p += 1
        q += 1
        kalan -= 1
    döndür ab / (karekök(aa) * karekök(bb) + 0.000000001)

işlev döngü_bul(ç, hız, vuruş_dk = 0.0, ölçü = 4, ölçü_katı = 4, en_az_sn = 48.0, en_çok_sn = 96.0, baştan_atla = 2.0, sondan_atla = 4.0, ses_süresi = 0.0)
    # Baş ve sonu ölçü başında, uzunluğu `ölçü_katı` ölçünün katı olan en iyi döngü; yoksa `boş`.
    # vuruş_dk: bilinen tempo (0: ölçülür). ses_süresi: sondan_atla'nın sayıldığı uzunluk (0: çözümlenen kareler)
    değişken t = tempo_bul(ç, vuruş_dk > 0 ise vuruş_dk + 0.0 yoksa 125.0)
    değişken fps = ç.kare_hızı
    değişken bpm = vuruş_dk + 0.0
    eğer bpm <= 0.0 veya mutlak(_log2(t.vuruş_dk / bpm)) < 0.03 ise
        bpm = t.vuruş_dk            # verilen tempoya yakınsa ölçülen daha incedir
    değişken adım = 60.0 * fps / bpm
    değişken faz = vuruş_fazı(ç, bpm)
    değişken ilk = faz + ölçü_başı(ç, bpm, faz, ölçü) * adım
    değişken ölçü_adımı = adım * ölçü
    değişken süre = ses_süresi > 0 ise ses_süresi + 0.0 yoksa ç.kare_sayısı / fps
    # Kare gücü (mel karelerinin karekök ortalaması) ve birikimli toplamı
    değişken birikim = [0.0]
    değişken top = 0.0
    değişken i = 0
    i < ç.kare_sayısı iken
        değişken g = 0.0
        değişken b = 0
        b < ç.bant_sayısı iken
            değişken v = ç.mel[i * ç.bant_sayısı + b]
            g += v * v
            b += 1
        top += karekök(g / ç.bant_sayısı)
        birikim.ekle(top)
        i += 1
    değişken ölçüler = []
    i = 0
    ilk + i * ölçü_adımı < ç.kare_sayısı iken
        ölçüler.ekle(ilk + i * ölçü_adımı)
        i += 1
    değişken bağlam = taban(ölçü_adımı * 2)
    değişken bulunan = yanlış
    değişken en_iyi = 0.0
    değişken b_baş = 0.0
    değişken b_son = 0.0
    değişken b_benzerlik = 0.0
    değişken b_kuyruk = 0.0
    i = 0
    i < uzunluk(ölçüler) iken
        değişken s = ölçüler[i]
        değişken j = i + ölçü_katı
        s / fps >= baştan_atla ve j < uzunluk(ölçüler) iken
            değişken e = ölçüler[j]
            değişken sn = (e - s) / fps
            eğer sn > en_çok_sn veya e / fps > süre - sondan_atla ise
                j = uzunluk(ölçüler)
            değilse
                eğer sn >= en_az_sn ise
                    değişken s0 = taban(s)
                    değişken e0 = taban(e)
                    değişken k0 = taban(e - ölçü_adımı * 2)
                    değişken benzerlik = _bağlam_benzerliği(ç, s0, e0, bağlam)
                    değişken kuyruk = (birikim[e0] - birikim[k0]) / (e0 - k0) / ((birikim[e0] - birikim[s0]) / (e0 - s0) + 0.000000001)
                    değişken puan = benzerlik + 0.15 * en_küçük(kuyruk, 1.0) + 0.02 * (sn / en_çok_sn)
                    eğer bulunan == yanlış veya puan > en_iyi ise
                        bulunan = doğru
                        en_iyi = puan + 0.0
                        b_baş = s + 0.0
                        b_son = e + 0.0
                        b_benzerlik = benzerlik + 0.0
                        b_kuyruk = kuyruk + 0.0
                j += ölçü_katı
        i += 1
    eğer bulunan == yanlış ise
        döndür boş
    değişken örnek = hız / fps
    döndür Döngü(_çifte_yuvarla(b_baş * örnek), _çifte_yuvarla(b_son * örnek), (b_son - b_baş) / fps, bpm, b_benzerlik, b_kuyruk, en_iyi, t.güven)

kalıp KurulanDöngü:
    ses = boş
    kayma = 0            # hizalama için sonun kaydırıldığı örnek sayısı

    işlev kur(ses, kayma)
        bu.ses = ses
        bu.kayma = kayma

işlev döngü_kur(s, baş, son, geçiş, arama = 0)
    # [baş, son) gövdesi; son `geçiş` örnek, baştan hemen önceki malzemeyle eş güçte harmanlanır: son → baş kesintisiz akar.
    # `son`, dalgalar en iyi örtüşsün diye ±arama örnek kaydırılabilir.
    değişken n = s.örnek_sayısı()
    eğer baş < 0 veya son > n veya baş >= son ise
        hata_fırlat("Döngü aralığı sesin dışında ya da boş: {baş} .. {son}, ses {n} örnek.")
    değişken g = en_küçük(geçiş, baş)
    eğer g < 1 veya g > son - baş ise
        hata_fırlat("Geçiş için yer yok: baştan önce {baş} örnek var, döngü {son - baş} örnek.")
    değişken tek = tek_kanal(s)
    değişken en_iyi = 0.0
    değişken kayma = 0
    değişken bulundu = yanlış
    değişken d = -arama
    d <= arama iken
        değişken e = son + d
        eğer e <= n ve e - g >= baş ise
            değişken t = 0.0
            değişken i = 0
            i < g iken
                t += tek[baş - g + i] * tek[e - g + i]
                i += 1
            eğer bulundu == yanlış veya t > en_iyi ise
                bulundu = doğru
                en_iyi = t + 0.0
                kayma = d
        d += 1
    değişken bitiş = son + kayma
    değişken y = []
    her x içinde s.kanallar
        değişken k = x[baş:bitiş]
        değişken uz = bitiş - baş
        değişken i = 0
        i < g iken
            değişken açı = g == 1 ise 0.0 yoksa 90.0 * i / (g - 1)
            k[uz - g + i] = k[uz - g + i] * kosinüs(açı) + x[baş - g + i] * sinüs(açı)
            i += 1
        y.ekle(k)
    döndür KurulanDöngü(Ses(y, s.hız), kayma)

işlev sarma_oranı(s)
    # Son → ilk örnek basamağı / sarmanın ±50 ms çevresindeki örnek farklarının 99. yüzdeliği.
    # 1'in altı: basamak çevredeki olağan farklar kadar (tık duyulmaz)
    değişken x = tek_kanal(s)
    değişken n = uzunluk(x)
    değişken p = en_küçük(taban(0.05 * s.hız), n)
    eğer p < 1 ise
        hata_fırlat("Sarma ölçümü için ses çok kısa.")
    değişken çevre = x[n - p :]
    her v içinde x[:p]
        çevre.ekle(v)
    değişken fark = []
    değişken i = 1
    i < uzunluk(çevre) iken
        fark.ekle(mutlak(çevre[i] - çevre[i - 1]) + 0.0)
        i += 1
    fark = sırala(fark)
    değişken yer = 0.99 * (uzunluk(fark) - 1)
    değişken alt = taban(yer)
    değişken p99 = fark[alt] + 0.0
    eğer alt + 1 < uzunluk(fark) ise
        p99 += (fark[alt + 1] - fark[alt]) * (yer - alt)
    döndür mutlak(x[0] - x[n - 1]) / en_büyük(p99, 0.000000001)

işlev dikiş_hatası(s, ms = 20)
    # [örnek sıçraması, tayf farkı]: sonun ve başın kısa pencereleri birbirine ne kadar benziyor (küçük = iyi)
    değişken x = tek_kanal(s)
    değişken n = uzunluk(x)
    değişken p = taban(s.hız * ms / 1000)
    eğer p < 2 veya p > n ise
        hata_fırlat("Dikiş ölçümü için ses çok kısa.")
    değişken w = fr.hann_penceresi(p)
    değişken a = []
    değişken b = []
    değişken i = 0
    i < p iken
        a.ekle(x[n - p + i] * w[i])
        b.ekle(x[i] * w[i])
        i += 1
    değişken ga = fr.genlikler(a)
    değişken gb = fr.genlikler(b)
    değişken t = 0.0
    i = 0
    i < uzunluk(ga) iken
        t += mutlak(_ln(1.0 + ga[i]) - _ln(1.0 + gb[i]))
        i += 1
    döndür [mutlak(x[n - 1] - x[0]) + 0.0, t / uzunluk(ga)]
