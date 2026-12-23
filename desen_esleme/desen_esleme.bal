# desen_esleme — Geri izlemeli düzenli ifade (regex) motoru (derle uyumlu saf Petek)

# Bayt kodu komut türleri
_OP_KAR = 1           # a = kod noktası
_OP_NOKTA = 2         # a = 1 ise \n dahil, 0 ise \n hariç
_OP_OZEL = 3          # a = 1:\d 2:\D 3:\s 4:\S 5:\w 6:\W
_OP_SINIF = 4         # a = karakter sınıfı indeksi
_OP_CAPA = 5          # a = 1:^ 2:$ 3:\b 4:\B 5:\A 6:\Z, b = 1 ise çok_satır
_OP_GIT = 6           # a = hedef komut indeksi
_OP_BOL = 7           # a = birincil hedef, b = geri izleme hedefi
_OP_KAYDET = 8        # a = yakalama yuva indeksi (2*g başlangıç, 2*g+1 bitiş)
_OP_SIFIR_BAS = 9     # a = sıfır genişlik koruma yuvası
_OP_SIFIR_BIT = 10    # a = sıfır genişlik koruma yuvası
_OP_TAMAM = 11        # eşleşme tamamlandı

# Özel sınıf kodları
_OZEL_D = 1
_OZEL_D_DEGIL = 2
_OZEL_S = 3
_OZEL_S_DEGIL = 4
_OZEL_W = 5
_OZEL_W_DEGIL = 6

# Çapa kodları
_CAPA_BAS = 1
_CAPA_SON = 2
_CAPA_KELIME = 3
_CAPA_KELIME_DEGIL = 4
_CAPA_METIN_BAS = 5
_CAPA_METIN_SON = 6

_MAKS_TEKRAR_ACIM = 1000
_MAKS_ADIM = 20000000

işlev _utf8_coz(metin_veri)
    değişken bs = baytlar(metin_veri)
    değişken n = uzunluk(bs)
    değişken kodlar = []
    değişken konumlar = []
    değişken i = 0
    iken i < n
        konumlar.ekle(i)
        değişken b = bs[i]
        eğer b < 128 ise
            kodlar.ekle(b)
            i += 1
        değilse eğer bit_ve(b, 224) == 192 ve i + 1 < n ise
            değişken cp = bit_veya(sola_kaydır(bit_ve(b, 31), 6), bit_ve(bs[i + 1], 63))
            kodlar.ekle(cp)
            i += 2
        değilse eğer bit_ve(b, 240) == 224 ve i + 2 < n ise
            değişken cp = bit_veya(bit_veya(sola_kaydır(bit_ve(b, 15), 12), sola_kaydır(bit_ve(bs[i + 1], 63), 6)), bit_ve(bs[i + 2], 63))
            kodlar.ekle(cp)
            i += 3
        değilse eğer bit_ve(b, 248) == 240 ve i + 3 < n ise
            değişken cp = bit_veya(bit_veya(sola_kaydır(bit_ve(b, 7), 18), sola_kaydır(bit_ve(bs[i + 1], 63), 12)), bit_veya(sola_kaydır(bit_ve(bs[i + 2], 63), 6), bit_ve(bs[i + 3], 63)))
            kodlar.ekle(cp)
            i += 4
        değilse
            kodlar.ekle(b)
            i += 1
    konumlar.ekle(n)
    döndür _MetinGorunumu(bs, kodlar, konumlar)

kalıp _MetinGorunumu:
    bs = []
    kodlar = []
    konumlar = []
    uz = 0

    işlev kur(bs, kodlar, konumlar)
        bu.bs = bs
        bu.kodlar = kodlar
        bu.konumlar = konumlar
        bu.uz = uzunluk(kodlar)

    işlev dilim(bas, bit)
        eğer bas < 0 veya bit <= bas veya bas >= bu.uz ise
            döndür ""
        döndür bayttan_metin(bu.bs[bu.konumlar[bas]:bu.konumlar[bit]])

işlev _rakam_mi(cp)
    döndür cp >= 48 ve cp <= 57

işlev _bosluk_mu(cp)
    döndür cp == 32 veya cp == 9 veya cp == 10 veya cp == 13 veya cp == 12 veya cp == 11

işlev _kelime_mi(cp)
    eğer (cp >= 48 ve cp <= 57) veya (cp >= 65 ve cp <= 90) veya (cp >= 97 ve cp <= 122) veya cp == 95 ise
        döndür doğru
    # Latin-1 ve Latin Genişletilmiş-A/B harfleri (Türkçe çÇğĞıİöÖşŞüÜ dahil)
    eğer (cp >= 192 ve cp <= 214) veya (cp >= 216 ve cp <= 246) veya (cp >= 248 ve cp <= 591) ise
        döndür doğru
    döndür yanlış

işlev _ozel_eslesir_mi(kod, cp)
    eğer kod == _OZEL_D ise
        döndür _rakam_mi(cp)
    eğer kod == _OZEL_D_DEGIL ise
        döndür değil _rakam_mi(cp)
    eğer kod == _OZEL_S ise
        döndür _bosluk_mu(cp)
    eğer kod == _OZEL_S_DEGIL ise
        döndür değil _bosluk_mu(cp)
    eğer kod == _OZEL_W ise
        döndür _kelime_mi(cp)
    eğer kod == _OZEL_W_DEGIL ise
        döndür değil _kelime_mi(cp)
    döndür yanlış

kalıp _KarSinifi:
    olumsuz = yanlış
    aralik_bas = []
    aralik_bit = []
    ozeller = []

    işlev kur(olumsuz = yanlış)
        bu.olumsuz = olumsuz
        bu.aralik_bas = []
        bu.aralik_bit = []
        bu.ozeller = []

    işlev aralik_ekle(a, b)
        bu.aralik_bas.ekle(a)
        bu.aralik_bit.ekle(b)

    işlev ozel_ekle(kod)
        bu.ozeller.ekle(kod)

    işlev eslesir_mi(cp)
        değişken buldu = yanlış
        değişken i = 0
        değişken nr = uzunluk(bu.aralik_bas)
        iken i < nr
            eğer cp >= bu.aralik_bas[i] ve cp <= bu.aralik_bit[i] ise
                buldu = doğru
                kır
            i += 1
        eğer değil buldu ise
            değişken j = 0
            değişken no = uzunluk(bu.ozeller)
            iken j < no
                eğer _ozel_eslesir_mi(bu.ozeller[j], cp) ise
                    buldu = doğru
                    kır
                j += 1
        eğer bu.olumsuz ise
            döndür değil buldu
        döndür buldu

# --- Desen Sözdizim Ağacı (AST) ---

kalıp _Dugum:
    tur = ""         # "bos", "kar", "nokta", "ozel", "sinif", "capa", "dizi", "secim", "tekrar", "grup"
    deger = 0        # kar kodu, ozel kodu, sinif idx, capa kodu, grup no
    alt = 0          # tekrar: en az
    ust = -1         # tekrar: en çok (-1 = sınırsız)
    tembel = yanlış  # tekrar: *? +? ?? {n,m}?
    cocuklar = []

    işlev kur(tur, deger = 0)
        bu.tur = tur
        bu.deger = deger
        bu.alt = 0
        bu.ust = -1
        bu.tembel = yanlış
        bu.cocuklar = []

kalıp _DesenAyristirici:
    kodlar = []
    n = 0
    konum = 0
    grup_sayisi = 0
    siniflar = []

    işlev kur(kodlar)
        bu.kodlar = kodlar
        bu.n = uzunluk(kodlar)
        bu.konum = 0
        bu.grup_sayisi = 0
        bu.siniflar = []

    işlev ayristir()
        değişken kok = bu.secim_oku()
        eğer bu.konum < bu.n ise
            hata_fırlat("Desende beklenmeyen karakter (konum " + metin(bu.konum) + ").")
        döndür kok

    işlev secim_oku()
        değişken dallar = [bu.dizi_oku()]
        iken bu.konum < bu.n ve bu.kodlar[bu.konum] == 124
            bu.konum += 1
            dallar.ekle(bu.dizi_oku())
        eğer uzunluk(dallar) == 1 ise
            döndür dallar[0]
        değişken d = _Dugum("secim")
        d.cocuklar = dallar
        döndür d

    işlev dizi_oku()
        değişken ogeler = []
        iken bu.konum < bu.n
            değişken cp = bu.kodlar[bu.konum]
            eğer cp == 124 veya cp == 41 ise
                kır
            değişken oge = bu.nicelikli_oku()
            ogeler.ekle(oge)
        eğer uzunluk(ogeler) == 0 ise
            döndür _Dugum("bos")
        eğer uzunluk(ogeler) == 1 ise
            döndür ogeler[0]
        değişken d = _Dugum("dizi")
        d.cocuklar = ogeler
        döndür d

    işlev nicelikli_oku()
        değişken grup_mu = bu.kodlar[bu.konum] == 40
        değişken atom = bu.atom_oku()
        değişken nicelendi = yanlış
        iken bu.konum < bu.n
            değişken cp = bu.kodlar[bu.konum]
            değişken alt = 0
            değişken ust = -1
            değişken nicelik_var = yanlış
            eğer cp == 42 ise
                # *
                bu.konum += 1
                alt = 0
                ust = -1
                nicelik_var = doğru
            değilse eğer cp == 43 ise
                # +
                bu.konum += 1
                alt = 1
                ust = -1
                nicelik_var = doğru
            değilse eğer cp == 63 ise
                # ?
                bu.konum += 1
                alt = 0
                ust = 1
                nicelik_var = doğru
            değilse eğer cp == 123 ise
                # {n}, {n,}, {n,m}, {,m}
                değişken kayit = bu.konum
                bu.konum += 1
                değişken n1 = bu.sayi_dene()
                eğer n1 < 0 ve bu.konum < bu.n ve bu.kodlar[bu.konum] == 44 ise
                    n1 = 0
                eğer n1 >= 0 ise
                    eğer bu.konum < bu.n ve bu.kodlar[bu.konum] == 125 ise
                        bu.konum += 1
                        alt = n1
                        ust = n1
                        nicelik_var = doğru
                    değilse eğer bu.konum < bu.n ve bu.kodlar[bu.konum] == 44 ise
                        bu.konum += 1
                        eğer bu.konum < bu.n ve bu.kodlar[bu.konum] == 125 ise
                            bu.konum += 1
                            alt = n1
                            ust = -1
                            nicelik_var = doğru
                        değilse
                            değişken n2 = bu.sayi_dene()
                            eğer n2 >= 0 ve bu.konum < bu.n ve bu.kodlar[bu.konum] == 125 ise
                                eğer n2 < n1 ise
                                    hata_fırlat("Geçersiz tekrar aralığı: üst sınır alt sınırdan küçük.")
                                bu.konum += 1
                                alt = n1
                                ust = n2
                                nicelik_var = doğru
                            değilse
                                bu.konum = kayit
                    değilse
                        bu.konum = kayit
                değilse
                    bu.konum = kayit
            eğer değil nicelik_var ise
                kır
            eğer nicelendi ise
                hata_fırlat("Art arda tekrar nicelikleyicisi kullanılamaz (konum " + metin(bu.konum - 1) + "); iç ifadeyi (?:...) grubuna al.")
            nicelendi = doğru
            eğer atom.tur == "capa" ve değil grup_mu ise
                hata_fırlat("Çapa ifadesine tekrar nicelikleyicisi uygulanamaz.")
            değişken tembel = yanlış
            eğer bu.konum < bu.n ve bu.kodlar[bu.konum] == 63 ise
                bu.konum += 1
                tembel = doğru
            değişken td = _Dugum("tekrar")
            td.alt = alt
            td.ust = ust
            td.tembel = tembel
            td.cocuklar = [atom]
            atom = td
        döndür atom

    işlev sayi_dene()
        değişken bas = bu.konum
        değişken val = 0
        iken bu.konum < bu.n ve _rakam_mi(bu.kodlar[bu.konum])
            val = val * 10 + (bu.kodlar[bu.konum] - 48)
            bu.konum += 1
        eğer bu.konum == bas ise
            döndür -1
        döndür val

    işlev kacis_karakteri(c)
        eğer c == 110 ise
            döndür 10
        eğer c == 114 ise
            döndür 13
        eğer c == 116 ise
            döndür 9
        eğer c == 102 ise
            döndür 12
        eğer c == 118 ise
            döndür 11
        # Tanınmayan harf ve rakam kaçışları (\1, \x41, \p...) harfin kendisi sayılmaz: desen sessizce başka bir şey eşlerdi
        eğer (c >= 48 ve c <= 57) veya (c >= 65 ve c <= 90) veya (c >= 97 ve c <= 122) ise
            hata_fırlat("Desende desteklenmeyen kaçış: '\\" + bayttan_metin([c]) + "' (konum " + metin(bu.konum - 2) + ").")
        döndür c

    işlev atom_oku()
        değişken cp = bu.kodlar[bu.konum]
        eğer cp == 46 ise
            bu.konum += 1
            döndür _Dugum("nokta")
        eğer cp == 94 ise
            bu.konum += 1
            döndür _Dugum("capa", _CAPA_BAS)
        eğer cp == 36 ise
            bu.konum += 1
            döndür _Dugum("capa", _CAPA_SON)
        eğer cp == 40 ise
            bu.konum += 1
            değişken yakalayan = doğru
            değişken gno = 0
            eğer bu.konum + 1 < bu.n ve bu.kodlar[bu.konum] == 63 ve bu.kodlar[bu.konum + 1] == 58 ise
                # Yakalamayan grup (?:...)
                bu.konum += 2
                yakalayan = yanlış
            değilse eğer bu.konum < bu.n ve bu.kodlar[bu.konum] == 63 ise
                hata_fırlat("Desteklenmeyen grup türü (konum " + metin(bu.konum - 1) + "): yalnız (...) ve (?:...) kullanılabilir.")
            değilse
                bu.grup_sayisi += 1
                gno = bu.grup_sayisi
            değişken ic = bu.secim_oku()
            eğer bu.konum >= bu.n veya bu.kodlar[bu.konum] != 41 ise
                hata_fırlat("Kapanmamış '(' grubu.")
            bu.konum += 1
            eğer yakalayan ise
                değişken gd = _Dugum("grup", gno)
                gd.cocuklar = [ic]
                döndür gd
            döndür ic
        eğer cp == 91 ise
            döndür bu.sinif_oku()
        eğer cp == 92 ise
            bu.konum += 1
            eğer bu.konum >= bu.n ise
                hata_fırlat("Desenin sonunda eksik kaçış karakteri ('\\').")
            değişken c = bu.kodlar[bu.konum]
            bu.konum += 1
            eğer c == 100 ise
                döndür _Dugum("ozel", _OZEL_D)
            eğer c == 68 ise
                döndür _Dugum("ozel", _OZEL_D_DEGIL)
            eğer c == 115 ise
                döndür _Dugum("ozel", _OZEL_S)
            eğer c == 83 ise
                döndür _Dugum("ozel", _OZEL_S_DEGIL)
            eğer c == 119 ise
                döndür _Dugum("ozel", _OZEL_W)
            eğer c == 87 ise
                döndür _Dugum("ozel", _OZEL_W_DEGIL)
            eğer c == 98 ise
                döndür _Dugum("capa", _CAPA_KELIME)
            eğer c == 66 ise
                döndür _Dugum("capa", _CAPA_KELIME_DEGIL)
            eğer c == 65 ise
                döndür _Dugum("capa", _CAPA_METIN_BAS)
            eğer c == 90 ise
                döndür _Dugum("capa", _CAPA_METIN_SON)
            döndür _Dugum("kar", bu.kacis_karakteri(c))
        eğer cp == 42 veya cp == 43 veya cp == 63 ise
            hata_fırlat("Tekrarlanacak ifade yok (konum " + metin(bu.konum) + ").")
        bu.konum += 1
        döndür _Dugum("kar", cp)

    işlev sinif_ogesi_oku(sinif)
        değişken cp = bu.kodlar[bu.konum]
        bu.konum += 1
        eğer cp == 92 ise
            eğer bu.konum >= bu.n ise
                hata_fırlat("Karakter sınıfında eksik kaçış karakteri.")
            değişken c = bu.kodlar[bu.konum]
            bu.konum += 1
            eğer c == 100 ise
                sinif.ozel_ekle(_OZEL_D)
                döndür -1
            eğer c == 68 ise
                sinif.ozel_ekle(_OZEL_D_DEGIL)
                döndür -1
            eğer c == 115 ise
                sinif.ozel_ekle(_OZEL_S)
                döndür -1
            eğer c == 83 ise
                sinif.ozel_ekle(_OZEL_S_DEGIL)
                döndür -1
            eğer c == 119 ise
                sinif.ozel_ekle(_OZEL_W)
                döndür -1
            eğer c == 87 ise
                sinif.ozel_ekle(_OZEL_W_DEGIL)
                döndür -1
            eğer c == 98 ise
                # Sınıf içinde \b geri silme karakteridir
                döndür 8
            döndür bu.kacis_karakteri(c)
        döndür cp

    işlev sinif_oku()
        bu.konum += 1
        değişken olumsuz = yanlış
        eğer bu.konum < bu.n ve bu.kodlar[bu.konum] == 94 ise
            olumsuz = doğru
            bu.konum += 1
        değişken sinif = _KarSinifi(olumsuz)
        değişken ilk = doğru
        iken bu.konum < bu.n
            eğer değil ilk ve bu.kodlar[bu.konum] == 93 ise
                bu.konum += 1
                değişken idx = uzunluk(bu.siniflar)
                bu.siniflar.ekle(sinif)
                döndür _Dugum("sinif", idx)
            ilk = yanlış
            değişken c1 = bu.sinif_ogesi_oku(sinif)
            eğer c1 >= 0 ise
                eğer bu.konum + 1 < bu.n ve bu.kodlar[bu.konum] == 45 ve bu.kodlar[bu.konum + 1] != 93 ise
                    bu.konum += 1
                    değişken c2 = bu.sinif_ogesi_oku(sinif)
                    eğer c2 < 0 ise
                        hata_fırlat("Karakter aralığının bitişi özel sınıf olamaz.")
                    eğer c2 < c1 ise
                        hata_fırlat("Geçersiz karakter aralığı: bitiş başlangıçtan küçük.")
                    sinif.aralik_ekle(c1, c2)
                değilse
                    sinif.aralik_ekle(c1, c1)
        hata_fırlat("Kapanmamış '[' karakter sınıfı.")

# --- Bayt Kodu Derleyici ---

kalıp _BaytKoduUretici:
    op = []
    a = []
    b = []
    cok_satir = yanlış
    nokta_tumu = yanlış
    koruma_sayisi = 0

    işlev kur(cok_satir, nokta_tumu)
        bu.op = []
        bu.a = []
        bu.b = []
        bu.cok_satir = cok_satir
        bu.nokta_tumu = nokta_tumu
        bu.koruma_sayisi = 0

    işlev ekle_komut(k_op, k_a = 0, k_b = 0)
        değişken idx = uzunluk(bu.op)
        bu.op.ekle(k_op)
        bu.a.ekle(k_a)
        bu.b.ekle(k_b)
        döndür idx

    işlev derle_dugum(d)
        eğer d.tur == "bos" ise
            döndür
        eğer d.tur == "kar" ise
            bu.ekle_komut(_OP_KAR, d.deger, 0)
            döndür
        eğer d.tur == "nokta" ise
            bu.ekle_komut(_OP_NOKTA, bu.nokta_tumu ise 1 yoksa 0, 0)
            döndür
        eğer d.tur == "ozel" ise
            bu.ekle_komut(_OP_OZEL, d.deger, 0)
            döndür
        eğer d.tur == "sinif" ise
            bu.ekle_komut(_OP_SINIF, d.deger, 0)
            döndür
        eğer d.tur == "capa" ise
            bu.ekle_komut(_OP_CAPA, d.deger, bu.cok_satir ise 1 yoksa 0)
            döndür
        eğer d.tur == "dizi" ise
            değişken i = 0
            değişken n = uzunluk(d.cocuklar)
            iken i < n
                bu.derle_dugum(d.cocuklar[i])
                i += 1
            döndür
        eğer d.tur == "grup" ise
            değişken g = d.deger
            bu.ekle_komut(_OP_KAYDET, g * 2, 0)
            bu.derle_dugum(d.cocuklar[0])
            bu.ekle_komut(_OP_KAYDET, g * 2 + 1, 0)
            döndür
        eğer d.tur == "secim" ise
            değişken n = uzunluk(d.cocuklar)
            değişken cikis_gitleri = []
            değişken i = 0
            iken i < n - 1
                değişken bol_idx = bu.ekle_komut(_OP_BOL, 0, 0)
                değişken dal_bas = uzunluk(bu.op)
                bu.a[bol_idx] = dal_bas
                bu.derle_dugum(d.cocuklar[i])
                değişken git_idx = bu.ekle_komut(_OP_GIT, 0, 0)
                cikis_gitleri.ekle(git_idx)
                bu.b[bol_idx] = uzunluk(bu.op)
                i += 1
            bu.derle_dugum(d.cocuklar[n - 1])
            değişken son_pc = uzunluk(bu.op)
            değişken j = 0
            iken j < uzunluk(cikis_gitleri)
                bu.a[cikis_gitleri[j]] = son_pc
                j += 1
            döndür
        eğer d.tur == "tekrar" ise
            değişken ic = d.cocuklar[0]
            eğer d.alt > _MAKS_TEKRAR_ACIM veya (d.ust >= 0 ve d.ust > _MAKS_TEKRAR_ACIM) ise
                hata_fırlat("Tekrar sayısı sınırı (1000) aşıldı.")
            # Zorunlu alt tekrarlar
            değişken k = 0
            iken k < d.alt
                bu.derle_dugum(ic)
                k += 1
            eğer d.ust < 0 ise
                # Sınırsız devam (* veya + sonrası)
                değişken kslot = bu.koruma_sayisi
                bu.koruma_sayisi += 1
                değişken dongu_bas = uzunluk(bu.op)
                değişken bol_idx = bu.ekle_komut(_OP_BOL, 0, 0)
                değişken govde_bas = uzunluk(bu.op)
                bu.ekle_komut(_OP_SIFIR_BAS, kslot, 0)
                bu.derle_dugum(ic)
                bu.ekle_komut(_OP_SIFIR_BIT, kslot, 0)
                bu.ekle_komut(_OP_GIT, dongu_bas, 0)
                değişken cikis_pc = uzunluk(bu.op)
                eğer d.tembel ise
                    bu.a[bol_idx] = cikis_pc
                    bu.b[bol_idx] = govde_bas
                değilse
                    bu.a[bol_idx] = govde_bas
                    bu.b[bol_idx] = cikis_pc
            değilse
                # Sınırlı isteğe bağlı (ust - alt) kopya
                değişken kalan = d.ust - d.alt
                değişken r = 0
                iken r < kalan
                    değişken bol_idx = bu.ekle_komut(_OP_BOL, 0, 0)
                    değişken govde_bas = uzunluk(bu.op)
                    bu.derle_dugum(ic)
                    değişken cikis_pc = uzunluk(bu.op)
                    eğer d.tembel ise
                        bu.a[bol_idx] = cikis_pc
                        bu.b[bol_idx] = govde_bas
                    değilse
                        bu.a[bol_idx] = govde_bas
                        bu.b[bol_idx] = cikis_pc
                    r += 1
            döndür
        hata_fırlat("Bilinmeyen desen düğümü: " + d.tur)

# --- Eşleşme Sonucu ---

kalıp Eşleşme:
    metin_değer = ""
    başlangıç = 0
    bitiş = 0
    gruplar = []
    grup_var = []
    grup_başlangıçlar = []
    grup_bitişler = []

    işlev kur(metin_değer, başlangıç, bitiş, gruplar, grup_var, grup_başlangıçlar, grup_bitişler)
        bu.metin_değer = metin_değer
        bu.başlangıç = başlangıç
        bu.bitiş = bitiş
        bu.gruplar = gruplar
        bu.grup_var = grup_var
        bu.grup_başlangıçlar = grup_başlangıçlar
        bu.grup_bitişler = grup_bitişler

    işlev grup(no = 0)
        eğer no == 0 ise
            döndür bu.metin_değer
        eğer no < 1 veya no > uzunluk(bu.gruplar) ise
            hata_fırlat("Geçersiz grup numarası: " + metin(no))
        döndür bu.gruplar[no - 1]

    işlev grup_var_mı(no)
        eğer no == 0 ise
            döndür doğru
        eğer no < 1 veya no > uzunluk(bu.grup_var) ise
            hata_fırlat("Geçersiz grup numarası: " + metin(no))
        döndür bu.grup_var[no - 1]

    işlev grup_listesi()
        döndür kopya(bu.gruplar)

    işlev aralık(no = 0)
        eğer no == 0 ise
            döndür [bu.başlangıç, bu.bitiş]
        eğer no < 1 veya no > uzunluk(bu.grup_başlangıçlar) ise
            hata_fırlat("Geçersiz grup numarası: " + metin(no))
        döndür [bu.grup_başlangıçlar[no - 1], bu.grup_bitişler[no - 1]]

# --- Derlenmiş Desen ve Geri İzlemeli Sanal Makine ---

işlev _degistirme_metni_uygula(sablon, eslesme)
    değişken bs = baytlar(sablon)
    değişken n = uzunluk(bs)
    değişken cikti = []
    değişken i = 0
    iken i < n
        değişken b = bs[i]
        eğer b == 92 ve i + 1 < n ise
            değişken c = bs[i + 1]
            eğer c >= 48 ve c <= 57 ise
                değişken gno = c - 48
                değişken gb = baytlar(eslesme.grup(gno))
                değişken j = 0
                iken j < uzunluk(gb)
                    cikti.ekle(gb[j])
                    j += 1
                i += 2
                devam
            eğer c == 103 ve i + 3 < n ve bs[i + 2] == 60 ise
                # \g<N>
                değişken p = i + 3
                değişken gno = 0
                değişken rakam_var = yanlış
                iken p < n ve bs[p] >= 48 ve bs[p] <= 57
                    gno = gno * 10 + (bs[p] - 48)
                    rakam_var = doğru
                    p += 1
                eğer rakam_var ve p < n ve bs[p] == 62 ise
                    değişken gb = baytlar(eslesme.grup(gno))
                    değişken j = 0
                    iken j < uzunluk(gb)
                        cikti.ekle(gb[j])
                        j += 1
                    i = p + 1
                    devam
                hata_fırlat("Geçersiz \\g<...> grup referansı.")
            eğer c == 92 ise
                cikti.ekle(92)
                i += 2
                devam
            eğer c == 110 ise
                cikti.ekle(10)
                i += 2
                devam
            eğer c == 114 ise
                cikti.ekle(13)
                i += 2
                devam
            eğer c == 116 ise
                cikti.ekle(9)
                i += 2
                devam
            cikti.ekle(92)
            cikti.ekle(c)
            i += 2
            devam
        cikti.ekle(b)
        i += 1
    döndür bayttan_metin(cikti)

kalıp DerlenmişDesen:
    desen_metni = ""
    çok_satır = yanlış
    nokta_tümü = yanlış
    grup_sayisi = 0
    koruma_sayisi = 0
    op = []
    a = []
    b = []
    siniflar = []

    işlev kur(desen_metni, çok_satır = yanlış, nokta_tümü = yanlış)
        bu.desen_metni = desen_metni
        bu.çok_satır = çok_satır
        bu.nokta_tümü = nokta_tümü
        değişken gorunum = _utf8_coz(desen_metni)
        değişken ayristirici = _DesenAyristirici(gorunum.kodlar)
        değişken kok = ayristirici.ayristir()
        bu.grup_sayisi = ayristirici.grup_sayisi
        bu.siniflar = ayristirici.siniflar
        değişken uretici = _BaytKoduUretici(çok_satır, nokta_tümü)
        uretici.ekle_komut(_OP_KAYDET, 0, 0)
        uretici.derle_dugum(kok)
        uretici.ekle_komut(_OP_KAYDET, 1, 0)
        uretici.ekle_komut(_OP_TAMAM, 0, 0)
        bu.op = uretici.op
        bu.a = uretici.a
        bu.b = uretici.b
        bu.koruma_sayisi = uretici.koruma_sayisi

    işlev _calistir(gorunum, bas_pos, tam_eslesme, bos_yasak = yanlış)
        değişken kodlar = gorunum.kodlar
        değişken n = gorunum.uz
        değişken yuva_say = (bu.grup_sayisi + 1) * 2
        değişken yuvalar = []
        değişken i = 0
        iken i < yuva_say
            yuvalar.ekle(-1)
            i += 1
        değişken korumalar = []
        i = 0
        iken i < bu.koruma_sayisi
            korumalar.ekle(-1)
            i += 1

        # Geri izleme yığınları (paralel tam sayı dizileri)
        değişken y_pc = []
        değişken y_pos = []
        değişken y_geri_ust = []
        değişken y_kgeri_ust = []

        # Geri alma günlükleri (yuvalar ve korumalar için O(1) geri sarma)
        değişken g_ind = []
        değişken g_esk = []
        değişken kg_ind = []
        değişken kg_esk = []

        değişken pc = 0
        değişken pos = bas_pos
        değişken adim = 0

        iken doğru
            adim += 1
            eğer adim > _MAKS_ADIM ise
                hata_fırlat("Desen eşleme adım sınırı aşıldı (aşırı geri izleme).")
            değişken komut = bu.op[pc]
            değişken basarili = doğru

            eğer komut == _OP_KAR ise
                eğer pos < n ve kodlar[pos] == bu.a[pc] ise
                    pos += 1
                    pc += 1
                değilse
                    basarili = yanlış
            değilse eğer komut == _OP_NOKTA ise
                eğer pos < n ve (bu.a[pc] == 1 veya kodlar[pos] != 10) ise
                    pos += 1
                    pc += 1
                değilse
                    basarili = yanlış
            değilse eğer komut == _OP_OZEL ise
                eğer pos < n ve _ozel_eslesir_mi(bu.a[pc], kodlar[pos]) ise
                    pos += 1
                    pc += 1
                değilse
                    basarili = yanlış
            değilse eğer komut == _OP_SINIF ise
                eğer pos < n ve bu.siniflar[bu.a[pc]].eslesir_mi(kodlar[pos]) ise
                    pos += 1
                    pc += 1
                değilse
                    basarili = yanlış
            değilse eğer komut == _OP_CAPA ise
                değişken ctur = bu.a[pc]
                değişken cok = bu.b[pc] == 1
                değişken uyar = yanlış
                eğer ctur == _CAPA_BAS ise
                    uyar = pos == 0 veya (cok ve kodlar[pos - 1] == 10)
                değilse eğer ctur == _CAPA_SON ise
                    eğer cok ise
                        uyar = pos == n veya kodlar[pos] == 10
                    değilse
                        uyar = pos == n veya (pos == n - 1 ve kodlar[pos] == 10)
                değilse eğer ctur == _CAPA_METIN_BAS ise
                    uyar = pos == 0
                değilse eğer ctur == _CAPA_METIN_SON ise
                    uyar = pos == n
                değilse eğer ctur == _CAPA_KELIME veya ctur == _CAPA_KELIME_DEGIL ise
                    değişken sol_k = pos > 0 ve _kelime_mi(kodlar[pos - 1])
                    değişken sag_k = pos < n ve _kelime_mi(kodlar[pos])
                    değişken sinir = sol_k != sag_k
                    uyar = (ctur == _CAPA_KELIME) ise sinir yoksa (değil sinir)
                eğer uyar ise
                    pc += 1
                değilse
                    basarili = yanlış
            değilse eğer komut == _OP_GIT ise
                pc = bu.a[pc]
            değilse eğer komut == _OP_BOL ise
                y_pc.ekle(bu.b[pc])
                y_pos.ekle(pos)
                y_geri_ust.ekle(uzunluk(g_ind))
                y_kgeri_ust.ekle(uzunluk(kg_ind))
                pc = bu.a[pc]
            değilse eğer komut == _OP_KAYDET ise
                değişken s = bu.a[pc]
                g_ind.ekle(s)
                g_esk.ekle(yuvalar[s])
                yuvalar[s] = pos
                pc += 1
            değilse eğer komut == _OP_SIFIR_BAS ise
                değişken ks = bu.a[pc]
                kg_ind.ekle(ks)
                kg_esk.ekle(korumalar[ks])
                korumalar[ks] = pos
                pc += 1
            değilse eğer komut == _OP_SIFIR_BIT ise
                değişken ks = bu.a[pc]
                eğer korumalar[ks] == pos ise
                    basarili = yanlış
                değilse
                    pc += 1
            değilse eğer komut == _OP_TAMAM ise
                eğer (tam_eslesme ve pos != n) veya (bos_yasak ve pos == bas_pos) ise
                    basarili = yanlış
                değilse
                    # Eşleşme nesnesini oluştur
                    değişken b0 = yuvalar[0]
                    değişken e0 = yuvalar[1]
                    değişken tam_m = gorunum.dilim(b0, e0)
                    değişken grs = []
                    değişken gvar = []
                    değişken gbas = []
                    değişken gbit = []
                    değişken g = 1
                    iken g <= bu.grup_sayisi
                        değişken gb = yuvalar[g * 2]
                        değişken ge = yuvalar[g * 2 + 1]
                        eğer gb >= 0 ve ge >= gb ise
                            grs.ekle(gorunum.dilim(gb, ge))
                            gvar.ekle(doğru)
                            gbas.ekle(gb)
                            gbit.ekle(ge)
                        değilse
                            grs.ekle("")
                            gvar.ekle(yanlış)
                            gbas.ekle(-1)
                            gbit.ekle(-1)
                        g += 1
                    döndür Eşleşme(tam_m, b0, e0, grs, gvar, gbas, gbit)

            eğer değil basarili ise
                eğer uzunluk(y_pc) == 0 ise
                    döndür boş
                pc = çıkar(y_pc)
                pos = çıkar(y_pos)
                değişken hedef_g = çıkar(y_geri_ust)
                iken uzunluk(g_ind) > hedef_g
                    değişken si = çıkar(g_ind)
                    yuvalar[si] = çıkar(g_esk)
                değişken hedef_kg = çıkar(y_kgeri_ust)
                iken uzunluk(kg_ind) > hedef_kg
                    değişken ki = çıkar(kg_ind)
                    korumalar[ki] = çıkar(kg_esk)
        döndür boş

    # p konumundan başlayarak ilk eşleşme; bos_yasak ise tam p konumundaki boş eşleşme sayılmaz
    işlev _sonraki(gorunum, p, bos_yasak)
        değişken konum = p
        değişken yasak = bos_yasak
        iken konum <= gorunum.uz
            değişken es = bu._calistir(gorunum, konum, yanlış, yasak)
            eğer es != boş ise
                döndür es
            yasak = yanlış
            konum += 1
        döndür boş

    işlev baştan_eşle(metin_veri, başlangıç = 0)
        değişken gorunum = _utf8_coz(metin_veri)
        eğer başlangıç < 0 veya başlangıç > gorunum.uz ise
            döndür boş
        döndür bu._calistir(gorunum, başlangıç, yanlış)

    işlev tam_eşle(metin_veri)
        değişken gorunum = _utf8_coz(metin_veri)
        döndür bu._calistir(gorunum, 0, doğru)

    işlev ara(metin_veri, başlangıç = 0)
        döndür bu._sonraki(_utf8_coz(metin_veri), başlangıç < 0 ise 0 yoksa başlangıç, yanlış)

    işlev eşleşmeleri_gez(metin_veri)
        değişken gorunum = _utf8_coz(metin_veri)
        değişken sonuclar = []
        değişken es = bu._sonraki(gorunum, 0, yanlış)
        iken es != boş
            sonuclar.ekle(es)
            es = bu._sonraki(gorunum, es.bitiş, es.bitiş == es.başlangıç)
        döndür sonuclar

    işlev tümünü_bul(metin_veri)
        değişken eslesmeler = bu.eşleşmeleri_gez(metin_veri)
        değişken cikti = []
        değişken i = 0
        değişken n = uzunluk(eslesmeler)
        iken i < n
            eğer bu.grup_sayisi == 1 ise
                cikti.ekle(eslesmeler[i].grup(1))
            değilse
                cikti.ekle(eslesmeler[i].metin_değer)
            i += 1
        döndür cikti

    işlev tüm_grupları_bul(metin_veri)
        değişken eslesmeler = bu.eşleşmeleri_gez(metin_veri)
        değişken cikti = []
        değişken i = 0
        değişken n = uzunluk(eslesmeler)
        iken i < n
            cikti.ekle(eslesmeler[i].grup_listesi())
            i += 1
        döndür cikti

    işlev değiştir(yeni, metin_veri, sınır = 0)
        değişken gorunum = _utf8_coz(metin_veri)
        değişken parcalar = []
        değişken son_yazilan = 0
        değişken adet = 0
        değişken es = bu._sonraki(gorunum, 0, yanlış)
        iken es != boş
            eğer es.başlangıç > son_yazilan ise
                parcalar.ekle(gorunum.dilim(son_yazilan, es.başlangıç))
            parcalar.ekle(_degistirme_metni_uygula(yeni, es))
            son_yazilan = es.bitiş
            adet += 1
            eğer sınır > 0 ve adet >= sınır ise
                kır
            es = bu._sonraki(gorunum, es.bitiş, es.bitiş == es.başlangıç)
        eğer son_yazilan < gorunum.uz ise
            parcalar.ekle(gorunum.dilim(son_yazilan, gorunum.uz))
        döndür birleştir(parcalar, "")

    işlev değiştir_işlevle(işlev_fn, metin_veri, sınır = 0)
        değişken gorunum = _utf8_coz(metin_veri)
        değişken parcalar = []
        değişken son_yazilan = 0
        değişken adet = 0
        değişken es = bu._sonraki(gorunum, 0, yanlış)
        iken es != boş
            eğer es.başlangıç > son_yazilan ise
                parcalar.ekle(gorunum.dilim(son_yazilan, es.başlangıç))
            parcalar.ekle(işlev_fn(es))
            son_yazilan = es.bitiş
            adet += 1
            eğer sınır > 0 ve adet >= sınır ise
                kır
            es = bu._sonraki(gorunum, es.bitiş, es.bitiş == es.başlangıç)
        eğer son_yazilan < gorunum.uz ise
            parcalar.ekle(gorunum.dilim(son_yazilan, gorunum.uz))
        döndür birleştir(parcalar, "")

# --- Üst Düzey Kolaylık İşlevleri ---

işlev derle(desen, çok_satır = yanlış, nokta_tümü = yanlış)
    döndür DerlenmişDesen(desen, çok_satır, nokta_tümü)

işlev ara(desen, metin_veri, çok_satır = yanlış, nokta_tümü = yanlış)
    döndür derle(desen, çok_satır, nokta_tümü).ara(metin_veri)
örnekler:
    ara("\\d+", "kod 420 tamam").grup(0) == "420"

işlev baştan_eşle(desen, metin_veri, çok_satır = yanlış, nokta_tümü = yanlış)
    döndür derle(desen, çok_satır, nokta_tümü).baştan_eşle(metin_veri)
örnekler:
    baştan_eşle("\\w+", "petek 2026").grup(0) == "petek"

işlev tam_eşle(desen, metin_veri, çok_satır = yanlış, nokta_tümü = yanlış)
    döndür derle(desen, çok_satır, nokta_tümü).tam_eşle(metin_veri)
örnekler:
    tam_eşle("[a-z]+\\d+", "abc12") != boş

işlev eşleşmeleri_gez(desen, metin_veri, çok_satır = yanlış, nokta_tümü = yanlış)
    döndür derle(desen, çok_satır, nokta_tümü).eşleşmeleri_gez(metin_veri)

işlev tümünü_bul(desen, metin_veri, çok_satır = yanlış, nokta_tümü = yanlış)
    döndür derle(desen, çok_satır, nokta_tümü).tümünü_bul(metin_veri)
örnekler:
    tümünü_bul("\\d+", "a1 b22 c333") == ["1", "22", "333"]
    tümünü_bul("(\\w+)=", "x=1 y=2") == ["x", "y"]

işlev tüm_grupları_bul(desen, metin_veri, çok_satır = yanlış, nokta_tümü = yanlış)
    döndür derle(desen, çok_satır, nokta_tümü).tüm_grupları_bul(metin_veri)

işlev değiştir(desen, yeni, metin_veri, sınır = 0, çok_satır = yanlış, nokta_tümü = yanlış)
    döndür derle(desen, çok_satır, nokta_tümü).değiştir(yeni, metin_veri, sınır)
örnekler:
    değiştir("(\\w+)=(\\d+)", "\\2:\\1", "a=1 b=2") == "1:a 2:b"

işlev değiştir_işlevle(desen, işlev_fn, metin_veri, sınır = 0, çok_satır = yanlış, nokta_tümü = yanlış)
    döndür derle(desen, çok_satır, nokta_tümü).değiştir_işlevle(işlev_fn, metin_veri, sınır)
