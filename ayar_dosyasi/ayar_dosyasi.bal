# ayar_dosyasi — INI ve .env yapılandırma dosyası ayrıştırıcı ve yazıcısı

sabit _BOSLUKLAR = " \t\r"
sabit _ANAHTAR_ILK = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz_"
sabit _ANAHTAR_DEVAM = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_"

işlev _bom_temizle(m)
    eğer uzunluk(m) > 0 ve baytlar(m[0]) == [239, 187, 191] ise
        döndür m[1:]
    döndür m

kalıp _KacisSonuc
    değer = ""
    konum = 0

işlev _kacis_coz(m, bas, tirnak, satir_no)
    # m[bas] açılış tırnağıdır; _KacisSonuc döndürür.
    değişken n = uzunluk(m)
    değişken i = bas + 1
    değişken parcalar = []
    iken i < n
        değişken ch = m[i]
        eğer ch == tirnak ise
            döndür _KacisSonuc(değer: birleştir(parcalar, ""), konum: i + 1)
        eğer tirnak == "\"" ve ch == "\\" ise
            eğer i + 1 >= n ise
                hata_fırlat("Satır {satir_no}: Tamamlanmamış kaçış dizisi.")
            değişken son = m[i + 1]
            eğer son == "n" ise
                parcalar.ekle("\n")
            değilse eğer son == "r" ise
                parcalar.ekle("\r")
            değilse eğer son == "t" ise
                parcalar.ekle("\t")
            değilse eğer son == "\"" ise
                parcalar.ekle("\"")
            değilse eğer son == "\\" ise
                parcalar.ekle("\\")
            değilse eğer son == "$" ise
                parcalar.ekle("$")
            değilse
                parcalar.ekle("\\" + son)
            i += 2
        değilse
            parcalar.ekle(ch)
            i += 1
    hata_fırlat("Satır {satir_no}: Kapatılmamış tırnak.")
    döndür _KacisSonuc()

işlev _ini_yorum_kirp(deger)
    # Tırnaksız satır içi # veya ; yorumunu (önünde boşluk varsa veya baştaysa) ayırır.
    değişken n = uzunluk(deger)
    değişken i = 0
    iken i < n
        değişken ch = deger[i]
        eğer (ch == "#" veya ch == ";") ve (i == 0 veya deger[i - 1] == " " veya deger[i - 1] == "\t") ise
            döndür kırp(deger[:i])
        i += 1
    döndür kırp(deger)

işlev _ini_deger_coz(ham, satir_no)
    değişken s = kırp(ham)
    eğer uzunluk(s) == 0 ise
        döndür ""
    eğer s[0] == "\"" veya s[0] == "'" ise
        değişken t = s[0]
        değişken coz = _kacis_coz(s, 0, t, satir_no)
        değişken kalan = kırp(s[coz.konum:])
        eğer uzunluk(kalan) > 0 ve değil başlar_mı(kalan, "#") ve değil başlar_mı(kalan, ";") ise
            hata_fırlat("Satır {satir_no}: Tırnaklı değerden sonra beklenmeyen metin.")
        döndür coz.değer
    döndür _ini_yorum_kirp(s)

işlev _ini_deger_bicimle(deger)
    eğer uzunluk(deger) == 0 ise
        döndür ""
    değişken tirnak_gerek = başlar_mı(deger, " ") veya biter_mi(deger, " ") veya başlar_mı(deger, "\t") veya biter_mi(deger, "\t") veya başlar_mı(deger, "\"") veya başlar_mı(deger, "'") veya içerir_mi(deger, "\n") veya içerir_mi(deger, "\r") veya içerir_mi(deger, "\t") veya içerir_mi(deger, "#") veya içerir_mi(deger, ";")
    eğer değil tirnak_gerek ise
        döndür deger
    değişken k = değiştir(deger, "\\", "\\\\")
    k = değiştir(k, "\"", "\\\"")
    k = değiştir(k, "\n", "\\n")
    k = değiştir(k, "\r", "\\r")
    k = değiştir(k, "\t", "\\t")
    döndür "\"" + k + "\""

işlev _tam_coz(deger, etiket)
    değişken s = kırp(deger)
    eğer uzunluk(s) == 0 ise
        hata_fırlat(etiket + " geçerli bir tam sayı değil: '" + deger + "'")
    değişken isaret = 1
    değişken i = 0
    eğer s[0] == "-" ise
        isaret = -1
        i = 1
    değilse eğer s[0] == "+" ise
        i = 1
    eğer i >= uzunluk(s) ise
        hata_fırlat(etiket + " geçerli bir tam sayı değil: '" + deger + "'")
    değişken sonuc = 0
    iken i < uzunluk(s)
        değişken r = bul("0123456789", s[i], 0)
        eğer r == boş ise
            hata_fırlat(etiket + " geçerli bir tam sayı değil: '" + deger + "'")
        sonuc = sonuc * 10 + r
        i += 1
    döndür isaret * sonuc

işlev _gercek_coz(deger, etiket)
    değişken s = kırp(deger)
    eğer uzunluk(s) == 0 ise
        hata_fırlat(etiket + " geçerli bir sayı değil: '" + deger + "'")
    dene
        döndür sayı(s)
    yakala _
        hata_fırlat(etiket + " geçerli bir sayı değil: '" + deger + "'")
    döndür 0.0

işlev _mantik_coz(deger, etiket)
    değişken k = küçük_harf(kırp(deger))
    eğer k == "true" veya k == "doğru" veya k == "dogru" veya k == "evet" veya k == "on" veya k == "açık" veya k == "acik" veya k == "1" ise
        döndür doğru
    eğer k == "false" veya k == "yanlış" veya k == "yanlis" veya k == "hayır" veya k == "hayir" veya k == "off" veya k == "kapalı" veya k == "kapali" veya k == "0" ise
        döndür yanlış
    hata_fırlat(etiket + " geçerli bir mantıksal değer değil: '" + deger + "'")
    döndür yanlış

kalıp Ayarlar
    _bolum_sirasi = []
    _bolumler = {}
    _anahtar_siralari = {}

    işlev bölüm_ekle(bölüm)
        eğer değil (bölüm bu._bolumler içinde) ise
            bu._bolum_sirasi.ekle(bölüm)
            bu._bolumler[bölüm] = {}
            bu._anahtar_siralari[bölüm] = []

    işlev bölüm_var_mı(bölüm)
        döndür bölüm bu._bolumler içinde

    işlev bölümler()
        değişken sonuc = []
        her b içinde bu._bolum_sirasi
            eğer b != "" ise
                sonuc.ekle(b)
        döndür sonuc

    işlev koy(bölüm, anahtar, değer)
        değişken a = kırp(anahtar)
        eğer uzunluk(a) == 0 ise
            hata_fırlat("Ayar anahtarı boş olamaz.")
        bu.bölüm_ekle(bölüm)
        değişken soz = bu._bolumler[bölüm]
        eğer değil (a soz içinde) ise
            bu._anahtar_siralari[bölüm].ekle(a)
        soz[a] = değer

    işlev var_mı(bölüm, anahtar)
        eğer değil (bölüm bu._bolumler içinde) ise
            döndür yanlış
        döndür anahtar bu._bolumler[bölüm] içinde

    işlev sil(bölüm, anahtar)
        eğer değil bu.var_mı(bölüm, anahtar) ise
            döndür yanlış
        değişken soz = bu._bolumler[bölüm]
        değişken yeni_soz = {}
        değişken yeni_sira = []
        her k içinde bu._anahtar_siralari[bölüm]
            eğer k != anahtar ise
                yeni_sira.ekle(k)
                yeni_soz[k] = soz[k]
        bu._bolumler[bölüm] = yeni_soz
        bu._anahtar_siralari[bölüm] = yeni_sira
        döndür doğru

    işlev anahtarlar_al(bölüm)
        eğer değil (bölüm bu._anahtar_siralari içinde) ise
            döndür []
        döndür bu._anahtar_siralari[bölüm][:]

    işlev bölüm_al(bölüm)
        eğer değil (bölüm bu._bolumler içinde) ise
            döndür {}
        değişken kopya = {}
        her k içinde bu._anahtar_siralari[bölüm]
            kopya[k] = bu._bolumler[bölüm][k]
        döndür kopya

    işlev al(bölüm, anahtar, varsayılan = "")
        eğer bu.var_mı(bölüm, anahtar) ise
            döndür bu._bolumler[bölüm][anahtar]
        döndür varsayılan

    işlev zorunlu_al(bölüm, anahtar)
        eğer bu.var_mı(bölüm, anahtar) ise
            döndür bu._bolumler[bölüm][anahtar]
        değişken yer = bölüm == "" ise anahtar yoksa "[{bölüm}].{anahtar}"
        hata_fırlat("Zorunlu ayar eksik: " + yer)
        döndür ""

    işlev tam_al(bölüm, anahtar, varsayılan = 0)
        eğer değil bu.var_mı(bölüm, anahtar) ise
            döndür varsayılan
        döndür _tam_coz(bu._bolumler[bölüm][anahtar], "[{bölüm}].{anahtar}")

    işlev gerçek_al(bölüm, anahtar, varsayılan = 0.0)
        eğer değil bu.var_mı(bölüm, anahtar) ise
            döndür varsayılan
        döndür _gercek_coz(bu._bolumler[bölüm][anahtar], "[{bölüm}].{anahtar}")

    işlev mantık_al(bölüm, anahtar, varsayılan = yanlış)
        eğer değil bu.var_mı(bölüm, anahtar) ise
            döndür varsayılan
        döndür _mantik_coz(bu._bolumler[bölüm][anahtar], "[{bölüm}].{anahtar}")

    işlev liste_al(bölüm, anahtar, ayraç = ",")
        eğer değil bu.var_mı(bölüm, anahtar) ise
            döndür []
        değişken ham = kırp(bu._bolumler[bölüm][anahtar])
        eğer uzunluk(ham) == 0 ise
            döndür []
        değişken sonuc = []
        her p içinde böl(ham, ayraç)
            değişken t = kırp(p)
            eğer uzunluk(t) > 0 ise
                sonuc.ekle(t)
        döndür sonuc

    işlev ini_metne()
        değişken satirlar = []
        değişken ilk_blok = doğru
        # Önce genel (adsız) bölüm varsa yaz
        eğer "" bu._bolumler içinde ve uzunluk(bu._anahtar_siralari[""]) > 0 ise
            her k içinde bu._anahtar_siralari[""]
                satirlar.ekle(k + " = " + _ini_deger_bicimle(bu._bolumler[""][k]))
            ilk_blok = yanlış
        her b içinde bu._bolum_sirasi
            eğer b == "" ise
                devam
            eğer değil ilk_blok ise
                satirlar.ekle("")
            satirlar.ekle("[" + b + "]")
            her k içinde bu._anahtar_siralari[b]
                satirlar.ekle(k + " = " + _ini_deger_bicimle(bu._bolumler[b][k]))
            ilk_blok = yanlış
        eğer uzunluk(satirlar) == 0 ise
            döndür ""
        döndür birleştir(satirlar, "\n") + "\n"

işlev _ayirici_bul(satir)
    değişken n = uzunluk(satir)
    değişken i = 0
    iken i < n
        eğer satir[i] == "=" veya satir[i] == ":" ise
            döndür i
        i += 1
    döndür -1

işlev ini_çöz(metin_deger)
    değişken temiz = değiştir(_bom_temizle(metin_deger), "\r\n", "\n")
    temiz = değiştir(temiz, "\r", "\n")
    değişken satirlar = böl(temiz, "\n")
    değişken ayarlar = Ayarlar()
    değişken mevcut_bolum = ""
    değişken satir_no = 0
    her ham_satir içinde satirlar
        satir_no += 1
        değişken s = kırp(ham_satir)
        eğer uzunluk(s) == 0 veya başlar_mı(s, "#") veya başlar_mı(s, ";") ise
            devam
        eğer başlar_mı(s, "[") ise
            değişken kapan = bul(s, "]", 1)
            eğer kapan == boş ise
                hata_fırlat("Satır {satir_no}: Kapatılmamış bölüm başlığı.")
            değişken b_ad = kırp(s[1 : kapan])
            eğer uzunluk(b_ad) == 0 ise
                hata_fırlat("Satır {satir_no}: Bölüm adı boş olamaz.")
            değişken kalan = kırp(s[kapan + 1:])
            eğer uzunluk(kalan) > 0 ve değil başlar_mı(kalan, "#") ve değil başlar_mı(kalan, ";") ise
                hata_fırlat("Satır {satir_no}: Bölüm başlığından sonra beklenmeyen metin.")
            mevcut_bolum = b_ad
            ayarlar.bölüm_ekle(mevcut_bolum)
            devam
        değişken ay = _ayirici_bul(s)
        eğer ay < 0 ise
            hata_fırlat("Satır {satir_no}: '=' veya ':' ayırıcısı eksik.")
        değişken anahtar = kırp(s[:ay])
        eğer uzunluk(anahtar) == 0 ise
            hata_fırlat("Satır {satir_no}: Anahtar adı boş olamaz.")
        değişken deger = _ini_deger_coz(s[ay + 1:], satir_no)
        ayarlar.koy(mevcut_bolum, anahtar, deger)
    döndür ayarlar

işlev ini_yaz(ayarlar)
    döndür ayarlar.ini_metne()

işlev ini_oku(yol)
    döndür ini_çöz(dosya_oku(yol))

işlev ini_dosyaya_yaz(yol, ayarlar)
    dosya_yaz(yol, ayarlar.ini_metne())

# --- .env Ayrıştırıcı ve Yazıcı ---

işlev _env_anahtar_gecerli_mi(ad)
    eğer uzunluk(ad) == 0 veya değil içerir_mi(_ANAHTAR_ILK, ad[0]) ise
        döndür yanlış
    değişken i = 1
    iken i < uzunluk(ad)
        eğer değil içerir_mi(_ANAHTAR_DEVAM, ad[i]) ise
            döndür yanlış
        i += 1
    döndür doğru

işlev _env_genislet(ham, tablo, ortam)
    değişken n = uzunluk(ham)
    değişken i = 0
    değişken parcalar = []
    iken i < n
        eğer ham[i] == "\\" ve i + 1 < n ve ham[i + 1] == "$" ise
            parcalar.ekle("$")
            i += 2
            devam
        eğer ham[i] == "$" ise
            eğer i + 1 < n ve ham[i + 1] == "{{" ise
                değişken son = bul(ham, "}}", i + 2)
                eğer son != boş ise
                    değişken ic = ham[i + 2 : son]
                    değişken ad = ic
                    değişken varsayilan = ""
                    değişken vars_var = yanlış
                    değişken ayir = bul(ic, ":-", 0)
                    eğer ayir != boş ise
                        ad = ic[:ayir]
                        varsayilan = ic[ayir + 2:]
                        vars_var = doğru
                    eğer ad tablo içinde ve (değil vars_var veya uzunluk(tablo[ad]) > 0) ise
                        parcalar.ekle(tablo[ad])
                    değilse eğer ad ortam içinde ve (değil vars_var veya uzunluk(ortam[ad]) > 0) ise
                        parcalar.ekle(ortam[ad])
                    değilse
                        parcalar.ekle(varsayilan)
                    i = son + 1
                    devam
            değişken j = i + 1
            eğer j < n ve içerir_mi(_ANAHTAR_ILK, ham[j]) ise
                iken j < n ve içerir_mi(_ANAHTAR_DEVAM, ham[j])
                    j += 1
                değişken ad2 = ham[i + 1 : j]
                eğer ad2 tablo içinde ise
                    parcalar.ekle(tablo[ad2])
                değilse eğer ad2 ortam içinde ise
                    parcalar.ekle(ortam[ad2])
                i = j
                devam
        parcalar.ekle(ham[i])
        i += 1
    döndür birleştir(parcalar, "")

işlev env_çöz(metin_deger, genişlet = doğru, ortam = {})
    değişken temiz = değiştir(_bom_temizle(metin_deger), "\r\n", "\n")
    temiz = değiştir(temiz, "\r", "\n")
    değişken n = uzunluk(temiz)
    değişken i = 0
    değişken satir_no = 1
    değişken sonuc = {}

    iken i < n
        # Satır başı boşlukları atla
        iken i < n ve (temiz[i] == " " veya temiz[i] == "\t")
            i += 1
        eğer i >= n ise
            kır
        eğer temiz[i] == "\n" ise
            satir_no += 1
            i += 1
            devam
        eğer temiz[i] == "#" ise
            iken i < n ve temiz[i] != "\n"
                i += 1
            devam

        # İsteğe bağlı "export " öneki
        eğer i + 7 <= n ve temiz[i : i + 6] == "export" ve (temiz[i + 6] == " " veya temiz[i + 6] == "\t") ise
            i += 6
            iken i < n ve (temiz[i] == " " veya temiz[i] == "\t")
                i += 1

        # Anahtar oku (= karakterine kadar)
        değişken a_bas = i
        iken i < n ve temiz[i] != "=" ve temiz[i] != "\n"
            i += 1
        eğer i >= n veya temiz[i] != "=" ise
            hata_fırlat("Satır {satir_no}: .env satırında '=' eksik.")
        değişken anahtar = kırp(temiz[a_bas : i])
        eğer değil _env_anahtar_gecerli_mi(anahtar) ise
            hata_fırlat("Satır {satir_no}: Geçersiz .env anahtarı: '" + anahtar + "'")
        i += 1

        # '=' sonrası yatay boşlukları atla
        iken i < n ve (temiz[i] == " " veya temiz[i] == "\t")
            i += 1

        değişken deger = ""
        eğer i < n ve (temiz[i] == "\"" veya temiz[i] == "'") ise
            değişken t = temiz[i]
            değişken bas_satir = satir_no
            i += 1
            değişken parcalar = []
            değişken kapandi = yanlış
            iken i < n
                değişken ch = temiz[i]
                eğer ch == t ise
                    i += 1
                    kapandi = doğru
                    kır
                eğer ch == "\n" ise
                    satir_no += 1
                eğer t == "\"" ve ch == "\\" ise
                    eğer i + 1 >= n ise
                        hata_fırlat("Satır {bas_satir}: Tamamlanmamış kaçış dizisi.")
                    değişken son = temiz[i + 1]
                    eğer son == "n" ise
                        parcalar.ekle("\n")
                    değilse eğer son == "r" ise
                        parcalar.ekle("\r")
                    değilse eğer son == "t" ise
                        parcalar.ekle("\t")
                    değilse eğer son == "\"" ise
                        parcalar.ekle("\"")
                    değilse eğer son == "\\" ise
                        parcalar.ekle("\\")
                    değilse eğer son == "$" ise
                        # Genişletme sırasında literal $ kalsın diye koru
                        parcalar.ekle("\\$")
                    değilse
                        parcalar.ekle("\\" + son)
                    i += 2
                değilse
                    parcalar.ekle(ch)
                    i += 1
            eğer değil kapandi ise
                hata_fırlat("Satır {bas_satir}: Kapatılmamış tırnak.")
            değişken ham_deger = birleştir(parcalar, "")
            # Kapanış tırnağı sonrası satır sonuna kadar yalnız boşluk veya # yorumu olabilir
            değişken kalan_bas = i
            iken i < n ve temiz[i] != "\n"
                i += 1
            değişken kalan = kırp(temiz[kalan_bas : i])
            eğer uzunluk(kalan) > 0 ve değil başlar_mı(kalan, "#") ise
                hata_fırlat("Satır {satir_no}: Tırnaklı değerden sonra beklenmeyen metin.")
            eğer t == "\"" ise
                eğer genişlet ise
                    deger = _env_genislet(ham_deger, sonuc, ortam)
                değilse
                    deger = değiştir(ham_deger, "\\$", "$")
            değilse
                deger = ham_deger
        değilse
            # Tırnaksız değer (satır sonuna kadar; boşluk + # yorumu kesilir)
            değişken d_bas = i
            iken i < n ve temiz[i] != "\n"
                i += 1
            değişken ham_satir_d = temiz[d_bas : i]
            değişken yorum = -1
            değişken k = 0
            iken k < uzunluk(ham_satir_d)
                eğer ham_satir_d[k] == "#" ve (k == 0 veya ham_satir_d[k - 1] == " " veya ham_satir_d[k - 1] == "\t") ise
                    yorum = k
                    kır
                k += 1
            değişken kirpik = yorum >= 0 ise kırp(ham_satir_d[:yorum]) yoksa kırp(ham_satir_d)
            eğer genişlet ise
                deger = _env_genislet(kirpik, sonuc, ortam)
            değilse
                deger = kirpik

        sonuc[anahtar] = deger
        eğer i < n ve temiz[i] == "\n" ise
            satir_no += 1
            i += 1

    döndür sonuc

işlev _env_deger_bicimle(deger)
    eğer uzunluk(deger) == 0 ise
        döndür ""
    değişken tirnak_gerek = başlar_mı(deger, " ") veya biter_mi(deger, " ") veya içerir_mi(deger, " ") veya içerir_mi(deger, "\t") veya içerir_mi(deger, "\n") veya içerir_mi(deger, "\r") veya içerir_mi(deger, "#") veya içerir_mi(deger, "\"") veya içerir_mi(deger, "'") veya içerir_mi(deger, "$")
    eğer değil tirnak_gerek ise
        döndür deger
    değişken k = değiştir(deger, "\\", "\\\\")
    k = değiştir(k, "\"", "\\\"")
    k = değiştir(k, "\n", "\\n")
    k = değiştir(k, "\r", "\\r")
    k = değiştir(k, "\t", "\\t")
    k = değiştir(k, "$", "\\$")
    döndür "\"" + k + "\""

işlev env_yaz(değerler)
    değişken satirlar = []
    her k içinde anahtarlar(değerler)
        eğer değil _env_anahtar_gecerli_mi(k) ise
            hata_fırlat("Geçersiz .env anahtarı: '" + k + "'")
        satirlar.ekle(k + "=" + _env_deger_bicimle(değerler[k]))
    eğer uzunluk(satirlar) == 0 ise
        döndür ""
    döndür birleştir(satirlar, "\n") + "\n"

işlev env_oku(yol, genişlet = doğru, ortam = {})
    döndür env_çöz(dosya_oku(yol), genişlet, ortam)

işlev env_dosyaya_yaz(yol, değerler)
    dosya_yaz(yol, env_yaz(değerler))
