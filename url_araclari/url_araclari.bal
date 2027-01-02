# url_araclari — RFC 3986 URL ayrıştırma/kurma/birleştirme, sorgu parametreleri, çerezler ve HTTP yol yönlendiricisi

kullan "sifreleme" sf olarak

sabit _ASCII_BUYUK = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
sabit _ASCII_KUCUK = "abcdefghijklmnopqrstuvwxyz"
sabit _SEMA_ILK = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz"
sabit _SEMA_DEVAM = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+-."
sabit _RAKAMLAR = "0123456789"

işlev _ascii_kucult(m)
    değişken parcalar = []
    her ch içinde m
        değişken idx = bul(_ASCII_BUYUK, ch, 0)
        eğer idx != boş ise
            parcalar.ekle(_ASCII_KUCUK[idx])
        değilse
            parcalar.ekle(ch)
    döndür birleştir(parcalar, "")

işlev _ascii_buyut(m)
    değişken parcalar = []
    her ch içinde m
        değişken idx = bul(_ASCII_KUCUK, ch, 0)
        eğer idx != boş ise
            parcalar.ekle(_ASCII_BUYUK[idx])
        değilse
            parcalar.ekle(ch)
    döndür birleştir(parcalar, "")

işlev _varsayilan_kapi(sema)
    eğer sema == "http" veya sema == "ws" ise
        döndür 80
    eğer sema == "https" veya sema == "wss" ise
        döndür 443
    eğer sema == "ftp" ise
        döndür 21
    döndür 0

işlev _rakam_mi(s)
    eğer uzunluk(s) == 0 ise
        döndür yanlış
    her ch içinde s
        eğer değil içerir_mi(_RAKAMLAR, ch) ise
            döndür yanlış
    döndür doğru

işlev _sema_gecerli_mi(s)
    eğer uzunluk(s) == 0 veya değil içerir_mi(_SEMA_ILK, s[0]) ise
        döndür yanlış
    değişken i = 1
    iken i < uzunluk(s)
        eğer değil içerir_mi(_SEMA_DEVAM, s[i]) ise
            döndür yanlış
        i += 1
    döndür doğru

# --- Sorgu Dizeleri (application/x-www-form-urlencoded & RFC 3986) ---

kalıp SorguÇifti
    anahtar = ""
    değer = ""

işlev sorgu_çöz(sorgu, artı_boşluk = doğru)
    değişken s = sorgu
    eğer başlar_mı(s, "?") ise
        s = s[1:]
    eğer uzunluk(s) == 0 ise
        döndür []
    değişken sonuc = []
    her parca içinde böl(s, "&")
        eğer uzunluk(parca) == 0 ise
            devam
        değişken esit = bul(parca, "=", 0)
        değişken ham_k = ""
        değişken ham_v = ""
        eğer esit == boş ise
            ham_k = parca
            ham_v = ""
        değilse
            ham_k = parca[:esit]
            ham_v = parca[esit + 1:]
        eğer artı_boşluk ise
            ham_k = değiştir(ham_k, "+", " ")
            ham_v = değiştir(ham_v, "+", " ")
        sonuc.ekle(SorguÇifti(anahtar: sf.url_çöz(ham_k), değer: sf.url_çöz(ham_v)))
    döndür sonuc

işlev sorgu_sözlük(sorgu, artı_boşluk = doğru)
    değişken sonuc = {}
    her c içinde sorgu_çöz(sorgu, artı_boşluk)
        sonuc[c.anahtar] = c.değer
    döndür sonuc

işlev sorgu_tüm_değerler(sorgu, artı_boşluk = doğru)
    değişken sonuc = {}
    her c içinde sorgu_çöz(sorgu, artı_boşluk)
        eğer c.anahtar sonuc içinde ise
            sonuc[c.anahtar].ekle(c.değer)
        değilse
            sonuc[c.anahtar] = [c.değer]
    döndür sonuc

işlev _sorgu_parca_kodla(m, bosluk_arti)
    değişken kod = sf.url_kodla(m)
    eğer bosluk_arti ise
        döndür değiştir(kod, "%20", "+")
    döndür kod

işlev sorgu_listeden_kur(çiftler, boşluk_artı = yanlış)
    değişken parcalar = []
    her c içinde çiftler
        parcalar.ekle(_sorgu_parca_kodla(c.anahtar, boşluk_artı) + "=" + _sorgu_parca_kodla(c.değer, boşluk_artı))
    döndür birleştir(parcalar, "&")

işlev sorgu_kur(değerler, sıralı = doğru, boşluk_artı = yanlış)
    değişken adlar = anahtarlar(değerler)
    eğer sıralı ise
        adlar = sırala(adlar)
    değişken ciftler = []
    her k içinde adlar
        ciftler.ekle(SorguÇifti(anahtar: k, değer: değerler[k]))
    döndür sorgu_listeden_kur(ciftler, boşluk_artı)
örnekler:
    sorgu_kur({"b": "2", "a": "merhaba dünya"}) == "a=merhaba%20d%C3%BCnya&b=2"

# --- RFC 3986 URL ---

kalıp Url
    şema = ""
    kullanıcı = ""
    parola = ""
    sunucu = ""
    kapı = 0
    yol = ""
    sorgu = ""
    parça = ""
    yetki_var = yanlış

    işlev varsayılan_kapı()
        döndür _varsayilan_kapi(bu.şema)

    işlev etkin_kapı()
        eğer bu.kapı > 0 ise
            döndür bu.kapı
        döndür _varsayilan_kapi(bu.şema)

    işlev köken()
        eğer uzunluk(bu.şema) == 0 veya uzunluk(bu.sunucu) == 0 ise
            döndür ""
        değişken kapi_eki = ""
        eğer bu.kapı > 0 ve bu.kapı != _varsayilan_kapi(bu.şema) ise
            kapi_eki = ":" + metin(bu.kapı)
        döndür bu.şema + "://" + bu.sunucu + kapi_eki

    işlev sorgu_sözlük()
        döndür sorgu_sözlük(bu.sorgu)

    işlev sorgu_çöz()
        döndür sorgu_çöz(bu.sorgu)

    işlev metne()
        değişken parcalar = []
        eğer uzunluk(bu.şema) > 0 ise
            parcalar.ekle(bu.şema + ":")
        değişken yetki_gerek = bu.yetki_var veya uzunluk(bu.sunucu) > 0 veya uzunluk(bu.kullanıcı) > 0
        eğer yetki_gerek ise
            parcalar.ekle("//")
            eğer uzunluk(bu.kullanıcı) > 0 veya uzunluk(bu.parola) > 0 ise
                parcalar.ekle(sf.url_kodla(bu.kullanıcı))
                eğer uzunluk(bu.parola) > 0 ise
                    parcalar.ekle(":" + sf.url_kodla(bu.parola))
                parcalar.ekle("@")
            parcalar.ekle(bu.sunucu)
            eğer bu.kapı > 0 ise
                parcalar.ekle(":" + metin(bu.kapı))
        eğer uzunluk(bu.yol) > 0 ise
            eğer yetki_gerek ve değil başlar_mı(bu.yol, "/") ise
                parcalar.ekle("/" + bu.yol)
            değilse
                parcalar.ekle(bu.yol)
        eğer uzunluk(bu.sorgu) > 0 ise
            parcalar.ekle("?" + bu.sorgu)
        eğer uzunluk(bu.parça) > 0 ise
            parcalar.ekle("#" + bu.parça)
        döndür birleştir(parcalar, "")

işlev _pozitif_tam_coz(s)
    değişken sonuc = 0
    her ch içinde s
        değişken r = bul(_RAKAMLAR, ch, 0)
        eğer r == boş ise
            hata_fırlat("Geçersiz kapı numarası: " + s)
        sonuc = sonuc * 10 + r
    döndür sonuc

işlev _yetki_coz(yetki, u)
    değişken sunucu_kismi = yetki
    değişken et = bul(yetki, "@", 0)
    eğer et != boş ise
        # Son '@' kullanıcı bilgisini ayırır
        değişken son_et = et
        iken doğru
            değişken baska = bul(yetki, "@", son_et + 1)
            eğer baska == boş ise
                kır
            son_et = baska
        değişken kimlik = yetki[:son_et]
        sunucu_kismi = yetki[son_et + 1:]
        değişken iki = bul(kimlik, ":", 0)
        eğer iki == boş ise
            u.kullanıcı = sf.url_çöz(kimlik)
        değilse
            u.kullanıcı = sf.url_çöz(kimlik[:iki])
            u.parola = sf.url_çöz(kimlik[iki + 1:])

    eğer başlar_mı(sunucu_kismi, "[") ise
        değişken kapan = bul(sunucu_kismi, "]", 1)
        eğer kapan == boş ise
            hata_fırlat("IPv6 adresinde kapanış ']' eksik.")
        u.sunucu = _ascii_kucult(sunucu_kismi[:kapan + 1])
        değişken kalan = sunucu_kismi[kapan + 1:]
        eğer uzunluk(kalan) > 0 ise
            eğer değil başlar_mı(kalan, ":") ise
                hata_fırlat("IPv6 adresinden sonra geçersiz kapı biçimi.")
            değişken k_str = kalan[1:]
            eğer uzunluk(k_str) > 0 ise
                eğer değil _rakam_mi(k_str) ise
                    hata_fırlat("Geçersiz kapı numarası: " + k_str)
                değişken k_no = _pozitif_tam_coz(k_str)
                eğer k_no < 1 veya k_no > 65535 ise
                    hata_fırlat("Kapı numarası 1 ile 65535 arasında olmalı.")
                u.kapı = k_no
    değilse
        değişken iki2 = bul(sunucu_kismi, ":", 0)
        eğer iki2 == boş ise
            u.sunucu = _ascii_kucult(sunucu_kismi)
        değilse
            u.sunucu = _ascii_kucult(sunucu_kismi[:iki2])
            değişken k_str2 = sunucu_kismi[iki2 + 1:]
            eğer uzunluk(k_str2) > 0 ise
                eğer değil _rakam_mi(k_str2) ise
                    hata_fırlat("Geçersiz kapı numarası: " + k_str2)
                değişken k_no2 = _pozitif_tam_coz(k_str2)
                eğer k_no2 < 1 veya k_no2 > 65535 ise
                    hata_fırlat("Kapı numarası 1 ile 65535 arasında olmalı.")
                u.kapı = k_no2

işlev url_ayrıştır(ham)
    değişken s = kırp(ham)
    değişken u = Url()
    eğer uzunluk(s) == 0 ise
        döndür u

    # Parça (#...)
    değişken diyez = bul(s, "#", 0)
    eğer diyez != boş ise
        u.parça = s[diyez + 1:]
        s = s[:diyez]

    # Sorgu (?...)
    değişken soru = bul(s, "?", 0)
    eğer soru != boş ise
        u.sorgu = s[soru + 1:]
        s = s[:soru]

    # Şema (yalnız ilk '/' öncesindeki ':' geçerlidir)
    değişken egik = bul(s, "/", 0)
    değişken iki = bul(s, ":", 0)
    eğer iki != boş ve (egik == boş veya iki < egik) ise
        değişken aday_sema = s[:iki]
        eğer _sema_gecerli_mi(aday_sema) ise
            u.şema = _ascii_kucult(aday_sema)
            s = s[iki + 1:]
        değilse
            hata_fırlat("Geçersiz URL şeması: " + aday_sema)

    # Yetki (//...)
    eğer başlar_mı(s, "//") ise
        u.yetki_var = doğru
        s = s[2:]
        değişken yol_bas = bul(s, "/", 0)
        eğer yol_bas == boş ise
            _yetki_coz(s, u)
            s = ""
        değilse
            _yetki_coz(s[:yol_bas], u)
            s = s[yol_bas:]

    u.yol = s
    döndür u

işlev url_kur(şema = "", sunucu = "", kapı = 0, yol = "", sorgu = "", parça = "", kullanıcı = "", parola = "")
    değişken u = Url(
        şema: _ascii_kucult(şema),
        kullanıcı: kullanıcı,
        parola: parola,
        sunucu: _ascii_kucult(sunucu),
        kapı: kapı,
        yol: yol,
        sorgu: başlar_mı(sorgu, "?") ise sorgu[1:] yoksa sorgu,
        parça: başlar_mı(parça, "#") ise parça[1:] yoksa parça,
        yetki_var: uzunluk(sunucu) > 0 veya uzunluk(kullanıcı) > 0
    )
    döndür u.metne()

işlev url_nokta_temizle(yol)
    # RFC 3986 §5.2.4 remove_dot_segments
    değişken girdi = yol
    değişken cikti = []
    iken uzunluk(girdi) > 0
        eğer başlar_mı(girdi, "../") ise
            girdi = girdi[3:]
        değilse eğer başlar_mı(girdi, "./") ise
            girdi = girdi[2:]
        değilse eğer başlar_mı(girdi, "/./") ise
            girdi = "/" + girdi[3:]
        değilse eğer girdi == "/." ise
            girdi = "/"
        değilse eğer başlar_mı(girdi, "/../") ise
            girdi = "/" + girdi[4:]
            eğer uzunluk(cikti) > 0 ise
                cikti.çıkar()
        değilse eğer girdi == "/.." ise
            girdi = "/"
            eğer uzunluk(cikti) > 0 ise
                cikti.çıkar()
        değilse eğer girdi == "." veya girdi == ".." ise
            girdi = ""
        değilse
            değişken bas = başlar_mı(girdi, "/") ise 1 yoksa 0
            değişken sonraki = bul(girdi, "/", bas)
            eğer sonraki == boş ise
                cikti.ekle(girdi)
                girdi = ""
            değilse
                cikti.ekle(girdi[:sonraki])
                girdi = girdi[sonraki:]
    döndür birleştir(cikti, "")
örnekler:
    url_nokta_temizle("/a/b/c/./../../g") == "/a/g"
    url_nokta_temizle("/a/b/../") == "/a/"

işlev _yol_birlestir_rfc(taban_yetki, taban_yol, goreli_yol)
    eğer taban_yetki ve uzunluk(taban_yol) == 0 ise
        döndür "/" + goreli_yol
    değişken son = -1
    değişken i = uzunluk(taban_yol) - 1
    iken i >= 0
        eğer taban_yol[i] == "/" ise
            son = i
            kır
        i -= 1
    eğer son < 0 ise
        döndür goreli_yol
    döndür taban_yol[:son + 1] + goreli_yol

işlev url_birleştir(taban, göreli)
    # RFC 3986 §5.2.2 görece başvuru çözümleme
    değişken b = url_ayrıştır(taban)
    değişken r = url_ayrıştır(göreli)
    değişken t = Url()

    eğer uzunluk(r.şema) > 0 ise
        t.şema = r.şema
        t.yetki_var = r.yetki_var
        t.kullanıcı = r.kullanıcı
        t.parola = r.parola
        t.sunucu = r.sunucu
        t.kapı = r.kapı
        t.yol = url_nokta_temizle(r.yol)
        t.sorgu = r.sorgu
    değilse
        eğer r.yetki_var ise
            t.yetki_var = doğru
            t.kullanıcı = r.kullanıcı
            t.parola = r.parola
            t.sunucu = r.sunucu
            t.kapı = r.kapı
            t.yol = url_nokta_temizle(r.yol)
            t.sorgu = r.sorgu
        değilse
            eğer uzunluk(r.yol) == 0 ise
                t.yol = b.yol
                eğer uzunluk(r.sorgu) > 0 ise
                    t.sorgu = r.sorgu
                değilse
                    t.sorgu = b.sorgu
            değilse
                eğer başlar_mı(r.yol, "/") ise
                    t.yol = url_nokta_temizle(r.yol)
                değilse
                    t.yol = url_nokta_temizle(_yol_birlestir_rfc(b.yetki_var, b.yol, r.yol))
                t.sorgu = r.sorgu
            t.yetki_var = b.yetki_var
            t.kullanıcı = b.kullanıcı
            t.parola = b.parola
            t.sunucu = b.sunucu
            t.kapı = b.kapı
        t.şema = b.şema
    t.parça = r.parça
    döndür t.metne()
örnekler:
    url_birleştir("https://ornek.com/a/b/c", "../d?x=1") == "https://ornek.com/a/d?x=1"
    url_birleştir("https://ornek.com/a/b", "/kok") == "https://ornek.com/kok"

# --- HTTP Çerezleri (Cookie / Set-Cookie) ---

işlev çerez_çöz(başlık)
    değişken sonuc = {}
    eğer uzunluk(kırp(başlık)) == 0 ise
        döndür sonuc
    her parca içinde böl(başlık, ";")
        değişken s = kırp(parca)
        eğer uzunluk(s) == 0 ise
            devam
        değişken esit = bul(s, "=", 0)
        eğer esit == boş ise
            devam
        değişken ad = kırp(s[:esit])
        değişken deg = kırp(s[esit + 1:])
        eğer uzunluk(deg) >= 2 ve başlar_mı(deg, "\"") ve biter_mi(deg, "\"") ise
            deg = deg[1 : uzunluk(deg) - 1]
        eğer uzunluk(ad) > 0 ise
            sonuc[ad] = deg
    döndür sonuc

işlev _baslik_guvenli_mi(s)
    her ch içinde s
        değişken b = baytlar(ch)
        eğer uzunluk(b) == 1 ve (b[0] < 32 veya b[0] == 127) ise
            döndür yanlış
        eğer ch == ";" ise
            döndür yanlış
    döndür doğru

işlev çerez_başlığı(ad, değer, yol = "/", en_çok_yaş = -1, sadece_http = doğru, güvenli = yanlış, aynı_site = "Lax")
    eğer uzunluk(ad) == 0 veya değil _baslik_guvenli_mi(ad) veya içerir_mi(ad, "=") veya içerir_mi(ad, " ") ise
        hata_fırlat("Geçersiz çerez adı: " + ad)
    eğer değil _baslik_guvenli_mi(değer) ise
        hata_fırlat("Çerez değerinde geçersiz karakter var.")
    eğer değil _baslik_guvenli_mi(yol) ise
        hata_fırlat("Çerez yolunda geçersiz karakter var.")
    değişken parcalar = [ad + "=" + değer]
    eğer uzunluk(yol) > 0 ise
        parcalar.ekle("Path=" + yol)
    eğer en_çok_yaş >= 0 ise
        parcalar.ekle("Max-Age=" + metin(en_çok_yaş))
    eğer sadece_http ise
        parcalar.ekle("HttpOnly")
    eğer güvenli ise
        parcalar.ekle("Secure")
    eğer uzunluk(aynı_site) > 0 ise
        eğer aynı_site != "Strict" ve aynı_site != "Lax" ve aynı_site != "None" ise
            hata_fırlat("aynı_site 'Strict', 'Lax' veya 'None' olmalı.")
        parcalar.ekle("SameSite=" + aynı_site)
    döndür birleştir(parcalar, "; ")

# --- HTTP Yol Yönlendiricisi (Router) ---

kalıp _RotaKural
    yöntem = ""
    desen = ""
    ad = ""
    parçalar = []

kalıp YolEşleşme
    bulundu = yanlış
    ad = ""
    yöntem = ""
    parametreler = {}
    izinli_yöntemler = []

işlev _yol_parcala(yol)
    değişken temiz = yol
    değişken soru = bul(temiz, "?", 0)
    eğer soru != boş ise
        temiz = temiz[:soru]
    değişken diyez = bul(temiz, "#", 0)
    eğer diyez != boş ise
        temiz = temiz[:diyez]
    iken uzunluk(temiz) > 1 ve biter_mi(temiz, "/")
        temiz = temiz[:-1]
    eğer temiz == "" veya temiz == "/" ise
        döndür []
    eğer başlar_mı(temiz, "/") ise
        temiz = temiz[1:]
    döndür böl(temiz, "/")

işlev _desen_esle(kural_parca, yol_parca)
    # Eşleşirse parametre sözlüğü, eşleşmezse boş döndürür.
    değişken kn = uzunluk(kural_parca)
    değişken yn = uzunluk(yol_parca)
    değişken params = {}
    değişken i = 0
    iken i < kn
        değişken kp = kural_parca[i]
        eğer başlar_mı(kp, "*") ise
            değişken ad = kp[1:]
            değişken kalan = []
            değişken j = i
            iken j < yn
                kalan.ekle(sf.url_çöz(yol_parca[j]))
                j += 1
            eğer uzunluk(ad) > 0 ise
                params[ad] = birleştir(kalan, "/")
            döndür params
        eğer i >= yn ise
            döndür boş
        eğer başlar_mı(kp, ":") ise
            params[kp[1:]] = sf.url_çöz(yol_parca[i])
        değilse
            eğer sf.url_çöz(yol_parca[i]) != kp ise
                döndür boş
        i += 1
    eğer kn != yn ise
        döndür boş
    döndür params

kalıp Yönlendirici
    _kurallar = []

    işlev ekle(yöntem, desen, ad)
        değişken y = _ascii_buyut(kırp(yöntem))
        eğer uzunluk(y) == 0 ise
            hata_fırlat("HTTP yöntemi boş olamaz.")
        eğer uzunluk(desen) == 0 veya değil başlar_mı(desen, "/") ise
            hata_fırlat("Rota deseni '/' ile başlamalı: " + desen)
        değişken parcalar = _yol_parcala(desen)
        değişken i = 0
        iken i < uzunluk(parcalar)
            eğer başlar_mı(parcalar[i], "*") ve i != uzunluk(parcalar) - 1 ise
                hata_fırlat("'*' joker parçası yalnız desen sonunda olabilir: " + desen)
            i += 1
        bu._kurallar.ekle(_RotaKural(yöntem: y, desen: desen, ad: ad, parçalar: parcalar))

    işlev get(desen, ad)
        bu.ekle("GET", desen, ad)

    işlev post(desen, ad)
        bu.ekle("POST", desen, ad)

    işlev put(desen, ad)
        bu.ekle("PUT", desen, ad)

    işlev delete(desen, ad)
        bu.ekle("DELETE", desen, ad)

    işlev eşle(yöntem, yol)
        değişken y = _ascii_buyut(kırp(yöntem))
        değişken y_parca = _yol_parcala(yol)
        değişken izinli = []
        her k içinde bu._kurallar
            değişken params = _desen_esle(k.parçalar, y_parca)
            eğer params != boş ise
                eğer k.yöntem == y veya k.yöntem == "*" ise
                    döndür YolEşleşme(bulundu: doğru, ad: k.ad, yöntem: y, parametreler: params, izinli_yöntemler: [y])
                eğer değil (k.yöntem izinli içinde) ise
                    izinli.ekle(k.yöntem)
        döndür YolEşleşme(bulundu: yanlış, ad: "", yöntem: y, parametreler: {}, izinli_yöntemler: izinli)
