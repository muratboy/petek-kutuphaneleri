# kayit — Sürümlü, Adler-32 sağlama kodlu, tür güvenli kayıt ve ayar kütüphanesi

sabit _ADLER_MOD = 65521
sabit _ONALTILIK = "0123456789abcdef"

işlev _onaltılık8(n)
    değişken kalan = n
    değişken basamaklar = []
    1 .. 8 arası her i için
        basamaklar.ekle(_ONALTILIK[kalan % 16])
        kalan = kalan // 16
    döndür birleştir(ters(basamaklar))

işlev sağlama_kodu(metin_veri)
    değişken a = 1
    değişken b = 0
    her bayt içinde baytlar(metin_veri)
        a = (a + bayt) % _ADLER_MOD
        b = (b + a) % _ADLER_MOD
    döndür _onaltılık8(b * 65536 + a)
örnekler:
    sağlama_kodu("") == "00000001"
    sağlama_kodu("Wikipedia") == "11e60398"
    sağlama_kodu("Petek") == sağlama_kodu("Petek")

işlev _anahtar_doğrula(anahtar)
    eğer uzunluk(anahtar) == 0 ise
        hata_fırlat("Kayıt anahtarı boş olamaz.")
    eğer "=" anahtar içinde veya "\n" anahtar içinde veya "\r" anahtar içinde ise
        hata_fırlat("Kayıt anahtarında '=', satır sonu bulunamaz: '{anahtar}'")
    eğer başlar_mı(anahtar, "#") ise
        hata_fırlat("Kayıt anahtarı '#' ile başlayamaz: '{anahtar}'")

işlev _kaçışla(değer)
    değişken parçalar = []
    her ch içinde karakterler(değer)
        eğer ch == "\\" ise
            parçalar.ekle("\\\\")
        değilse eğer ch == "\n" ise
            parçalar.ekle("\\n")
        değilse eğer ch == "\r" ise
            parçalar.ekle("\\r")
        değilse eğer ch == "=" ise
            parçalar.ekle("\\=")
        değilse
            parçalar.ekle(ch)
    döndür birleştir(parçalar)

işlev _kaçış_çöz(değer)
    değişken harfler = karakterler(değer)
    değişken n = uzunluk(harfler)
    değişken parçalar = []
    değişken i = 0
    i < n iken
        değişken ch = harfler[i]
        eğer ch == "\\" ve i + 1 < n ise
            değişken sonraki = harfler[i + 1]
            eğer sonraki == "n" ise
                parçalar.ekle("\n")
            değilse eğer sonraki == "r" ise
                parçalar.ekle("\r")
            değilse eğer sonraki == "=" ise
                parçalar.ekle("=")
            değilse eğer sonraki == "\\" ise
                parçalar.ekle("\\")
            değilse
                parçalar.ekle(sonraki)
            i += 2
        değilse
            parçalar.ekle(ch)
            i += 1
    döndür birleştir(parçalar)

işlev _liste_kodla(öğeler)
    eğer uzunluk(öğeler) == 0 ise
        döndür ""
    değişken kodlu = []
    her öğe içinde öğeler
        değişken p = []
        her ch içinde karakterler(öğe)
            eğer ch == "\\" ise
                p.ekle("\\\\")
            değilse eğer ch == "|" ise
                p.ekle("\\|")
            değilse
                p.ekle(ch)
        kodlu.ekle(birleştir(p))
    döndür "|" + birleştir(kodlu, "|")

işlev _liste_çöz(kod)
    eğer uzunluk(kod) == 0 ise
        döndür []
    eğer değil başlar_mı(kod, "|") ise
        hata_fırlat("Geçersiz liste kaydı biçimi.")
    değişken harfler = karakterler(kod)
    değişken n = uzunluk(harfler)
    değişken sonuç = []
    değişken parça = []
    değişken i = 1
    i < n iken
        değişken ch = harfler[i]
        eğer ch == "\\" ve i + 1 < n ise
            parça.ekle(harfler[i + 1])
            i += 2
        değilse eğer ch == "|" ise
            sonuç.ekle(birleştir(parça))
            parça = []
            i += 1
        değilse
            parça.ekle(ch)
            i += 1
    sonuç.ekle(birleştir(parça))
    döndür sonuç

işlev _ilk_esittir_indeksi(satır)
    değişken harfler = karakterler(satır)
    değişken n = uzunluk(harfler)
    değişken i = 0
    i < n iken
        eğer harfler[i] == "=" ise
            döndür i
        i += 1
    döndür -1

kalıp Kayıt:
    sürüm = 1
    veriler = {}

    işlev kur(sürüm = 1)
        eğer sürüm < 1 ise
            hata_fırlat("Kayıt sürümü en az 1 olmalı.")
        bu.sürüm = sürüm
        bu.veriler = {}

    işlev koy_metin(anahtar, değer)
        _anahtar_doğrula(anahtar)
        bu.veriler[anahtar] = değer

    işlev koy_tam(anahtar, değer)
        _anahtar_doğrula(anahtar)
        bu.veriler[anahtar] = metin(değer)

    işlev koy_gerçek(anahtar, değer)
        _anahtar_doğrula(anahtar)
        bu.veriler[anahtar] = metin(değer + 0.0)

    işlev koy_mantık(anahtar, değer)
        _anahtar_doğrula(anahtar)
        bu.veriler[anahtar] = değer ise "doğru" yoksa "yanlış"

    işlev koy_liste(anahtar, öğeler)
        _anahtar_doğrula(anahtar)
        bu.veriler[anahtar] = _liste_kodla(öğeler)

    işlev var_mı(anahtar)
        döndür anahtar bu.veriler içinde

    işlev sil(anahtar)
        eğer anahtar bu.veriler içinde ise
            sil(bu.veriler, anahtar)
            döndür doğru
        döndür yanlış

    işlev anahtarlar_sıralı()
        döndür sırala(anahtarlar(bu.veriler))

    işlev metin_al(anahtar, varsayılan = "")
        eğer değil (anahtar bu.veriler içinde) ise
            döndür varsayılan
        döndür bu.veriler[anahtar]

    işlev tam_al(anahtar, varsayılan = 0)
        eğer değil (anahtar bu.veriler içinde) ise
            döndür varsayılan
        değişken s = sayı(bu.veriler[anahtar]) olmazsa (varsayılan + 0.0)
        eğer değil tam_mı(s) ise
            döndür varsayılan
        döndür taban(s)

    işlev gerçek_al(anahtar, varsayılan = 0.0)
        eğer değil (anahtar bu.veriler içinde) ise
            döndür varsayılan + 0.0
        döndür sayı(bu.veriler[anahtar]) olmazsa (varsayılan + 0.0)

    işlev mantık_al(anahtar, varsayılan = yanlış)
        eğer değil (anahtar bu.veriler içinde) ise
            döndür varsayılan
        değişken ham = küçük_harf(kırp(bu.veriler[anahtar]))
        eğer ham == "doğru" veya ham == "dogru" veya ham == "1" veya ham == "evet" ise
            döndür doğru
        eğer ham == "yanlış" veya ham == "yanlis" veya ham == "0" veya ham == "hayır" veya ham == "hayir" ise
            döndür yanlış
        döndür varsayılan

    işlev liste_al(anahtar)
        eğer değil (anahtar bu.veriler içinde) ise
            döndür []
        döndür _liste_çöz(bu.veriler[anahtar])

    işlev sayı_ekle(anahtar, fark, varsayılan = 0)
        değişken yeni = bu.tam_al(anahtar, varsayılan) + fark
        bu.koy_tam(anahtar, yeni)
        döndür yeni

    işlev en_büyük_güncelle(anahtar, yeni_değer)
        değişken mevcut = bu.tam_al(anahtar, 0)
        eğer değil (anahtar bu.veriler içinde) veya yeni_değer > mevcut ise
            bu.koy_tam(anahtar, yeni_değer)
            döndür doğru
        döndür yanlış

    işlev kopyala()
        değişken yeni = Kayıt(bu.sürüm)
        yeni.veriler = kopya(bu.veriler)
        döndür yeni

    işlev metne_dök(sağlamalı = doğru)
        değişken satırlar = ["# petek-kayit v1", "surum=" + metin(bu.sürüm)]
        her k içinde sırala(anahtarlar(bu.veriler))
            satırlar.ekle("v." + k + "=" + _kaçışla(bu.veriler[k]))
        değişken gövde = birleştir(satırlar, "\n")
        eğer sağlamalı ise
            döndür gövde + "\n# saglama=" + sağlama_kodu(gövde) + "\n"
        döndür gövde + "\n"

    işlev dosyaya_kaydet(yol, sağlamalı = doğru)
        dosya_yaz(yol, bu.metne_dök(sağlamalı))

işlev metinden_yükle(metin_veri, sağlama_zorunlu = yanlış)
    değişken temiz = değiştir(metin_veri, "\r\n", "\n")
    değişken ham_satırlar = böl(temiz, "\n")
    değişken son_dolu = uzunluk(ham_satırlar) - 1
    son_dolu >= 0 ve uzunluk(kırp(ham_satırlar[son_dolu])) == 0 iken
        son_dolu -= 1
    eğer son_dolu < 0 ise
        hata_fırlat("Kayıt içeriği boş.")
    değişken satırlar = ham_satırlar[:son_dolu + 1]
    değişken son_satır = satırlar[-1]
    eğer başlar_mı(son_satır, "# saglama=") ise
        değişken beklenen = kırp(son_satır[10:])
        değişken gövde_satırlar = satırlar[:-1]
        değişken gövde = birleştir(gövde_satırlar, "\n")
        değişken hesaplanan = sağlama_kodu(gövde)
        eğer hesaplanan != beklenen ise
            hata_fırlat("Kayıt sağlama kodu uyuşmuyor; veri bozulmuş ya da değiştirilmiş olabilir.")
        satırlar = gövde_satırlar
    değilse eğer sağlama_zorunlu ise
        hata_fırlat("Kayıtta beklenen sağlama kodu bulunamadı.")

    değişken kayıt = Kayıt(1)
    her satır içinde satırlar
        değişken s = kırp(satır)
        eğer uzunluk(s) == 0 veya başlar_mı(s, "#") ise
            devam
        değişken eq = _ilk_esittir_indeksi(satır)
        eğer eq < 1 ise
            hata_fırlat("Geçersiz kayıt satırı: '{satır}'")
        değişken sol = satır[:eq]
        değişken sağ = satır[eq + 1:]
        eğer sol == "surum" ise
            değişken sv = sayı(sağ)
            eğer değil tam_mı(sv) veya sv < 1 ise
                hata_fırlat("Geçersiz kayıt sürümü: '{sağ}'")
            kayıt.sürüm = taban(sv)
        değilse eğer başlar_mı(sol, "v.") ise
            değişken anahtar = sol[2:]
            _anahtar_doğrula(anahtar)
            kayıt.veriler[anahtar] = _kaçış_çöz(sağ)
        değilse
            hata_fırlat("Bilinmeyen kayıt alanı: '{sol}'")
    döndür kayıt

işlev dosyadan_yükle(yol, sağlama_zorunlu = yanlış)
    döndür metinden_yükle(dosya_oku(yol), sağlama_zorunlu)

işlev güvenli_dosyadan_yükle(yol, varsayılan_sürüm = 1)
    eğer değil dosya_var_mı(yol) ise
        döndür Kayıt(varsayılan_sürüm)
    dene
        döndür dosyadan_yükle(yol, doğru)
    yakala h
        döndür Kayıt(varsayılan_sürüm)

işlev sürüm_yükselt(kayıt, hedef_sürüm, yükseltici)
    eğer kayıt.sürüm > hedef_sürüm ise
        hata_fırlat("Kayıt sürümü ({kayıt.sürüm}) hedef sürümden ({hedef_sürüm}) daha yeni.")
    kayıt.sürüm < hedef_sürüm iken
        yükseltici(kayıt, kayıt.sürüm)
        kayıt.sürüm += 1
    döndür kayıt
