# yol_araclari — Dosya yolu işleme, glob desen eşleme, sıralı klasör tarama ve güvenli yazma

işlev _egik_duzelt(yol)
    döndür değiştir(yol, "\\", "/")

işlev mutlak_mı(yol)
    değişken y = _egik_duzelt(yol)
    döndür başlar_mı(y, "/")
örnekler:
    mutlak_mı("/var/log/uygulama.log") == doğru
    mutlak_mı("belgeler/not.txt") == yanlış

işlev normalleştir(yol)
    eğer uzunluk(yol) == 0 ise
        döndür "."
    değişken temiz = _egik_duzelt(yol)
    değişken mutlak = başlar_mı(temiz, "/")
    değişken ham = böl(temiz, "/")
    değişken yigin = []
    her p içinde ham
        eğer p == "" veya p == "." ise
            devam
        eğer p == ".." ise
            eğer uzunluk(yigin) > 0 ve yigin[-1] != ".." ise
                yigin.çıkar()
            değilse eğer değil mutlak ise
                yigin.ekle("..")
        değilse
            yigin.ekle(p)
    eğer mutlak ise
        eğer uzunluk(yigin) == 0 ise
            döndür "/"
        döndür "/" + birleştir(yigin, "/")
    eğer uzunluk(yigin) == 0 ise
        döndür "."
    döndür birleştir(yigin, "/")
örnekler:
    normalleştir("a/b/../c/./d.txt") == "a/c/d.txt"
    normalleştir("/a//b/../../c/") == "/c"
    normalleştir("a/..") == "."
    normalleştir("/") == "/"

işlev yol_birleştir(parçalar)
    eğer uzunluk(parçalar) == 0 ise
        döndür "."
    değişken birikim = ""
    her p içinde parçalar
        eğer uzunluk(p) == 0 ise
            devam
        değişken temiz = _egik_duzelt(p)
        eğer başlar_mı(temiz, "/") ise
            birikim = temiz
        değilse eğer uzunluk(birikim) == 0 ise
            birikim = temiz
        değilse eğer biter_mi(birikim, "/") ise
            birikim = birikim + temiz
        değilse
            birikim = birikim + "/" + temiz
    eğer uzunluk(birikim) == 0 ise
        döndür "."
    döndür normalleştir(birikim)
örnekler:
    yol_birleştir(["proje", "kaynak", "ana.bal"]) == "proje/kaynak/ana.bal"
    yol_birleştir(["/srv", "veri/", "../ayar.ini"]) == "/srv/ayar.ini"
    yol_birleştir(["a/b", "/mutlak/yol"]) == "/mutlak/yol"

işlev _sondan_egik_temizle(yol)
    değişken y = _egik_duzelt(yol)
    iken uzunluk(y) > 1 ve biter_mi(y, "/")
        y = y[:-1]
    döndür y

işlev _son_bul(metin_deger, aranan)
    değişken i = uzunluk(metin_deger) - 1
    iken i >= 0
        eğer metin_deger[i] == aranan ise
            döndür i
        i -= 1
    döndür -1

işlev dizin_adı(yol)
    değişken y = _sondan_egik_temizle(yol)
    eğer uzunluk(y) == 0 ise
        döndür ""
    eğer y == "/" ise
        döndür "/"
    değişken idx = _son_bul(y, "/")
    eğer idx < 0 ise
        döndür ""
    eğer idx == 0 ise
        döndür "/"
    döndür y[:idx]
örnekler:
    dizin_adı("a/b/c.txt") == "a/b"
    dizin_adı("/dosya.txt") == "/"
    dizin_adı("dosya.txt") == ""

işlev dosya_adı(yol)
    değişken y = _sondan_egik_temizle(yol)
    eğer uzunluk(y) == 0 veya y == "/" ise
        döndür ""
    değişken idx = _son_bul(y, "/")
    eğer idx < 0 ise
        döndür y
    döndür y[idx + 1:]
örnekler:
    dosya_adı("a/b/c.txt") == "c.txt"
    dosya_adı("a/b/") == "b"
    dosya_adı("/") == ""

işlev _uzanti_konumu(ad)
    eğer uzunluk(ad) == 0 veya ad == "." veya ad == ".." ise
        döndür -1
    değişken nokta = _son_bul(ad, ".")
    eğer nokta <= 0 ise
        döndür -1
    döndür nokta

işlev uzantı(yol)
    değişken ad = dosya_adı(yol)
    değişken nokta = _uzanti_konumu(ad)
    eğer nokta < 0 ise
        döndür ""
    döndür ad[nokta:]
örnekler:
    uzantı("rapor.tar.gz") == ".gz"
    uzantı(".gitignore") == ""
    uzantı("surum.1/belge") == ""

işlev kök_ad(yol)
    değişken ad = dosya_adı(yol)
    değişken nokta = _uzanti_konumu(ad)
    eğer nokta < 0 ise
        döndür ad
    döndür ad[:nokta]
örnekler:
    kök_ad("a/b/rapor.md") == "rapor"
    kök_ad(".gitignore") == ".gitignore"

işlev uzantısız(yol)
    değişken y = _sondan_egik_temizle(yol)
    değişken ad = dosya_adı(y)
    değişken nokta = _uzanti_konumu(ad)
    eğer nokta < 0 ise
        döndür y
    değişken dizin = dizin_adı(y)
    değişken govde = ad[:nokta]
    eğer dizin == "" ise
        döndür govde
    eğer dizin == "/" ise
        döndür "/" + govde
    döndür dizin + "/" + govde
örnekler:
    uzantısız("a/b/rapor.txt") == "a/b/rapor"
    uzantısız("/not.md") == "/not"
    uzantısız("a/.gizli") == "a/.gizli"

işlev uzantı_değiştir(yol, yeni_uzantı)
    değişken temel = uzantısız(yol)
    eğer uzunluk(yeni_uzantı) == 0 ise
        döndür temel
    eğer başlar_mı(yeni_uzantı, ".") ise
        döndür temel + yeni_uzantı
    döndür temel + "." + yeni_uzantı
örnekler:
    uzantı_değiştir("belge/rapor.md", "html") == "belge/rapor.html"
    uzantı_değiştir("belge/rapor.md", "") == "belge/rapor"

işlev parçala(yol)
    değişken y = normalleştir(yol)
    eğer y == "/" ise
        döndür ["/"]
    eğer y == "." ise
        döndür ["."]
    değişken sonuc = []
    değişken baslangic = 0
    eğer başlar_mı(y, "/") ise
        sonuc.ekle("/")
        baslangic = 1
    her p içinde böl(y[baslangic:], "/")
        eğer uzunluk(p) > 0 ise
            sonuc.ekle(p)
    döndür sonuc
örnekler:
    parçala("/a/b/c") == ["/", "a", "b", "c"]
    parçala("x/y") == ["x", "y"]

işlev göreli_yol(yol, taban)
    değişken hedef = normalleştir(yol)
    değişken kok = normalleştir(taban)
    eğer mutlak_mı(hedef) != mutlak_mı(kok) ise
        hata_fırlat("Mutlak ve göreli yollar arasında göreli yol hesaplanamaz.")
    eğer hedef == kok ise
        döndür "."
    değişken h_parca = hedef == "." ise [] yoksa (başlar_mı(hedef, "/") ise (hedef == "/" ise [] yoksa böl(hedef[1:], "/")) yoksa böl(hedef, "/"))
    değişken k_parca = kok == "." ise [] yoksa (başlar_mı(kok, "/") ise (kok == "/" ise [] yoksa böl(kok[1:], "/")) yoksa böl(kok, "/"))
    değişken ortak = 0
    değişken sinir = uzunluk(h_parca) < uzunluk(k_parca) ise uzunluk(h_parca) yoksa uzunluk(k_parca)
    iken ortak < sinir ve h_parca[ortak] == k_parca[ortak]
        ortak += 1
    değişken sonuc = []
    değişken i = ortak
    iken i < uzunluk(k_parca)
        eğer k_parca[i] == ".." ise
            hata_fırlat("Taban yoldaki üst dizin başvurusu çözülemiyor: " + taban)
        sonuc.ekle("..")
        i += 1
    değişken j = ortak
    iken j < uzunluk(h_parca)
        sonuc.ekle(h_parca[j])
        j += 1
    eğer uzunluk(sonuc) == 0 ise
        döndür "."
    döndür birleştir(sonuc, "/")
örnekler:
    göreli_yol("/a/b/c/d.txt", "/a/b") == "c/d.txt"
    göreli_yol("/a/x.txt", "/a/b/c") == "../../x.txt"
    göreli_yol("a/b", "a/b") == "."

işlev altında_mı(yol, kök)
    eğer (0 baytlar(yol) içinde) veya (0 baytlar(kök) içinde) ise
        döndür yanlış
    değişken hedef = normalleştir(yol)
    değişken taban = normalleştir(kök)
    eğer mutlak_mı(hedef) != mutlak_mı(taban) ise
        döndür yanlış
    eğer hedef == taban ise
        döndür doğru
    eğer taban == "/" ise
        döndür başlar_mı(hedef, "/")
    eğer taban == "." ise
        döndür hedef != ".." ve değil başlar_mı(hedef, "../")
    döndür başlar_mı(hedef, taban + "/")
örnekler:
    altında_mı("/var/www/resim.png", "/var/www") == doğru
    altında_mı("/var/www/../etc/passwd", "/var/www") == yanlış
    altında_mı("/var/www2/a", "/var/www") == yanlış

# --- Glob Desen Eşleme (*, ?, **, [a-z], [!a-z], \) ---

işlev _kod_noktasi(ch)
    değişken b = baytlar(ch)
    değişken n = uzunluk(b)
    eğer n == 1 ise
        döndür b[0]
    eğer n == 2 ise
        döndür (b[0] - 192) * 64 + (b[1] - 128)
    eğer n == 3 ise
        döndür (b[0] - 224) * 4096 + (b[1] - 128) * 64 + (b[2] - 128)
    eğer n == 4 ise
        döndür (b[0] - 240) * 262144 + (b[1] - 128) * 4096 + (b[2] - 128) * 64 + (b[3] - 128)
    döndür 0

işlev _sinif_esle(ch, desen, bas)
    # desen[bas] == '[' varsayılır; [durum, sonraki_indeks] döner (durum: 1=eşleşti, 0=eşleşmedi, -1=kapanmadı).
    değişken n = uzunluk(desen)
    değişken i = bas + 1
    eğer i >= n ise
        döndür [-1, -1]
    değişken ters = yanlış
    eğer desen[i] == "!" veya desen[i] == "^" ise
        ters = doğru
        i += 1
    değişken eslesti = yanlış
    değişken ilk = doğru
    değişken c_kod = _kod_noktasi(ch)
    iken i < n
        eğer desen[i] == "]" ve değil ilk ise
            değişken sonuc_m = ters ise (değil eslesti) yoksa eslesti
            döndür [sonuc_m ise 1 yoksa 0, i + 1]
        ilk = yanlış
        değişken a = desen[i]
        eğer i + 2 < n ve desen[i + 1] == "-" ve desen[i + 2] != "]" ise
            değişken b = desen[i + 2]
            eğer c_kod >= _kod_noktasi(a) ve c_kod <= _kod_noktasi(b) ise
                eslesti = doğru
            i += 3
        değilse
            eğer ch == a ise
                eslesti = doğru
            i += 1
    döndür [-1, -1]

işlev _glob_ic(metin_deger, mi, desen, ki, onbellek)
    değişken m_len = uzunluk(metin_deger)
    değişken k_len = uzunluk(desen)
    değişken anahtar = mi * (k_len + 1) + ki
    eğer anahtar onbellek içinde ise
        döndür onbellek[anahtar]

    değişken sonuc = yanlış
    eğer ki == k_len ise
        sonuc = mi == m_len
    değilse eğer desen[ki] == "*" ise
        eğer ki + 1 < k_len ve desen[ki + 1] == "*" ise
            # "**/" sıfır veya daha fazla dizin katmanı eşler
            değişken sonraki_k = ki + 2
            iken sonraki_k < k_len ve desen[sonraki_k] == "*"
                sonraki_k += 1
            eğer sonraki_k < k_len ve desen[sonraki_k] == "/" ise
                # Sıfır dizin atla
                eğer _glob_ic(metin_deger, mi, desen, sonraki_k + 1, onbellek) ise
                    sonuc = doğru
                # Veya bir karakter tüketerek (eğik çizgi dahil) sürdür
                değilse eğer mi < m_len ise
                    sonuc = _glob_ic(metin_deger, mi + 1, desen, ki, onbellek)
            değilse
                # "**" sonda ya da "/" olmadan: her karakterle eşleşir
                eğer _glob_ic(metin_deger, mi, desen, sonraki_k, onbellek) ise
                    sonuc = doğru
                değilse eğer mi < m_len ise
                    sonuc = _glob_ic(metin_deger, mi + 1, desen, ki, onbellek)
        değilse
            # Tek "*": "/" dışındaki 0+ karakter
            eğer _glob_ic(metin_deger, mi, desen, ki + 1, onbellek) ise
                sonuc = doğru
            değilse eğer mi < m_len ve metin_deger[mi] != "/" ise
                sonuc = _glob_ic(metin_deger, mi + 1, desen, ki, onbellek)
    değilse eğer desen[ki] == "?" ise
        eğer mi < m_len ve metin_deger[mi] != "/" ise
            sonuc = _glob_ic(metin_deger, mi + 1, desen, ki + 1, onbellek)
    değilse eğer desen[ki] == "\\" ise
        eğer ki + 1 < k_len ve mi < m_len ve metin_deger[mi] == desen[ki + 1] ise
            sonuc = _glob_ic(metin_deger, mi + 1, desen, ki + 2, onbellek)
        değilse eğer ki + 1 == k_len ve mi < m_len ve metin_deger[mi] == "\\" ise
            sonuc = _glob_ic(metin_deger, mi + 1, desen, ki + 1, onbellek)
    değilse eğer desen[ki] == "[" ise
        eğer mi < m_len ve metin_deger[mi] != "/" ise
            değişken sinif = _sinif_esle(metin_deger[mi], desen, ki)
            eğer sinif[1] < 0 ise
                # Kapanmamış '[' düz karakter sayılır
                eğer metin_deger[mi] == "[" ise
                    sonuc = _glob_ic(metin_deger, mi + 1, desen, ki + 1, onbellek)
            değilse eğer sinif[0] == 1 ise
                sonuc = _glob_ic(metin_deger, mi + 1, desen, sinif[1], onbellek)
    değilse
        eğer mi < m_len ve metin_deger[mi] == desen[ki] ise
            sonuc = _glob_ic(metin_deger, mi + 1, desen, ki + 1, onbellek)

    onbellek[anahtar] = sonuc
    döndür sonuc

işlev kalıp_eşle(metin_deger, desen)
    değişken m = _egik_duzelt(metin_deger)
    değişken onbellek = {}
    döndür _glob_ic(m, 0, desen, 0, onbellek)
örnekler:
    kalıp_eşle("ana.bal", "*.bal") == doğru
    kalıp_eşle("a/b/ana.bal", "**/*.bal") == doğru
    kalıp_eşle("ana.bal", "**/*.bal") == doğru
    kalıp_eşle("a/b.bal", "*.bal") == yanlış
    kalıp_eşle("dosya3.txt", "dosya[0-9].txt") == doğru

# --- Dosya Sistemi Yardımcıları (yerel / CLI) ---

işlev klasör_mü(yol)
    eğer değil dosya_var_mı(yol) ise
        döndür yanlış
    döndür dosya_bilgisi(yol)["klasör_mü"]

işlev üst_klasör_hazırla(yol)
    değişken dizin = dizin_adı(yol)
    eğer uzunluk(dizin) > 0 ve dizin != "." ve dizin != "/" ise
        klasör_oluştur(dizin)

işlev _dosya_gez_ic(kok, goreli_dizin, desen, alt_klasorler, yalniz_ad, sonuc)
    değişken tam_dizin = uzunluk(goreli_dizin) == 0 ise kok yoksa yol_birleştir([kok, goreli_dizin])
    değişken ogeler = sırala(klasör_listele(tam_dizin))
    her ad içinde ogeler
        değişken goreli = uzunluk(goreli_dizin) == 0 ise ad yoksa goreli_dizin + "/" + ad
        değişken tam = yol_birleştir([kok, goreli])
        eğer klasör_mü(tam) ise
            eğer alt_klasorler ise
                _dosya_gez_ic(kok, goreli, desen, alt_klasorler, yalniz_ad, sonuc)
        değilse
            değişken hedef = yalniz_ad ise ad yoksa goreli
            eğer kalıp_eşle(hedef, desen) ise
                sonuc.ekle(tam)

işlev dosyaları_gez(kök, desen = "**", alt_klasörler = doğru)
    eğer değil dosya_var_mı(kök) veya değil klasör_mü(kök) ise
        hata_fırlat("Klasör bulunamadı: " + kök)
    değişken k = normalleştir(kök)
    değişken yalniz_ad = değil içerir_mi(desen, "/") ve değil içerir_mi(desen, "**")
    değişken sonuc = []
    _dosya_gez_ic(k, "", desen, alt_klasörler, yalniz_ad, sonuc)
    döndür sonuc

işlev _klasor_gez_ic(kok, goreli_dizin, sonuc)
    değişken tam_dizin = uzunluk(goreli_dizin) == 0 ise kok yoksa yol_birleştir([kok, goreli_dizin])
    değişken ogeler = sırala(klasör_listele(tam_dizin))
    her ad içinde ogeler
        değişken goreli = uzunluk(goreli_dizin) == 0 ise ad yoksa goreli_dizin + "/" + ad
        değişken tam = yol_birleştir([kok, goreli])
        eğer klasör_mü(tam) ise
            sonuc.ekle(tam)
            _klasor_gez_ic(kok, goreli, sonuc)

işlev klasörleri_gez(kök)
    eğer değil dosya_var_mı(kök) veya değil klasör_mü(kök) ise
        hata_fırlat("Klasör bulunamadı: " + kök)
    değişken sonuc = []
    _klasor_gez_ic(normalleştir(kök), "", sonuc)
    döndür sonuc

işlev _gecici_yol(hedef)
    değişken damga = taban(zaman_damgası() * 1000000)
    değişken aday = hedef + ".gecici." + metin(damga)
    değişken sayac = 0
    iken dosya_var_mı(aday)
        sayac += 1
        aday = hedef + ".gecici." + metin(damga) + "." + metin(sayac)
    döndür aday

işlev güvenli_yaz(yol, içerik)
    üst_klasör_hazırla(yol)
    değişken gecici = _gecici_yol(yol)
    dene
        dosya_yaz(gecici, içerik)
        dosya_taşı(gecici, yol)
    yakala h
        eğer dosya_var_mı(gecici) ise
            dene
                dosya_sil(gecici)
            yakala _
                boş
        hata_fırlat(h)

işlev güvenli_bayt_yaz(yol, bayt_listesi)
    üst_klasör_hazırla(yol)
    değişken gecici = _gecici_yol(yol)
    dene
        dosya_bayt_yaz(gecici, bayt_listesi)
        dosya_taşı(gecici, yol)
    yakala h
        eğer dosya_var_mı(gecici) ise
            dene
                dosya_sil(gecici)
            yakala _
                boş
        hata_fırlat(h)
