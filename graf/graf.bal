# graf — Yönlü/yönsüz ağırlıklı graf, BFS/DFS, Dijkstra en kısa yol, topolojik sıralama ve döngü analizi

kalıp Kenar:
    hedef = ""
    ağırlık = 1.0

    işlev kur(hedef = "", ağırlık = 1.0)
        bu.hedef = hedef
        bu.ağırlık = ağırlık + 0.0

kalıp YolSonucu:
    bulundu = yanlış
    mesafe = 0.0
    yol = []

    işlev kur(bulundu = yanlış, mesafe = 0.0, yol = [])
        bu.bulundu = bulundu
        bu.mesafe = mesafe + 0.0
        bu.yol = yol

kalıp _HeapÖğe:
    mesafe = 0.0
    düğüm = ""
    sıra = 0

    işlev kur(mesafe = 0.0, düğüm = "", sıra = 0)
        bu.mesafe = mesafe + 0.0
        bu.düğüm = düğüm
        bu.sıra = sıra

işlev _heap_kucuk_mu(a, b)
    eğer a.mesafe < b.mesafe ise
        döndür doğru
    eğer a.mesafe > b.mesafe ise
        döndür yanlış
    döndür a.sıra < b.sıra

işlev _heap_ekle(yigin, oge)
    yigin.ekle(oge)
    değişken i = uzunluk(yigin) - 1
    iken i > 0
        değişken ust = (i - 1) // 2
        eğer _heap_kucuk_mu(yigin[i], yigin[ust]) ise
            değişken gecici = yigin[i]
            yigin[i] = yigin[ust]
            yigin[ust] = gecici
            i = ust
        değilse
            kır

işlev _heap_cikar(yigin)
    değişken kok = yigin[0]
    değişken son = yigin.çıkar()
    değişken n = uzunluk(yigin)
    eğer n > 0 ise
        yigin[0] = son
        değişken i = 0
        iken doğru
            değişken sol = 2 * i + 1
            değişken sag = 2 * i + 2
            değişken en_kucuk = i
            eğer sol < n ve _heap_kucuk_mu(yigin[sol], yigin[en_kucuk]) ise
                en_kucuk = sol
            eğer sag < n ve _heap_kucuk_mu(yigin[sag], yigin[en_kucuk]) ise
                en_kucuk = sag
            eğer en_kucuk != i ise
                değişken gecici = yigin[i]
                yigin[i] = yigin[en_kucuk]
                yigin[en_kucuk] = gecici
                i = en_kucuk
            değilse
                kır
    döndür kok

kalıp Graf:
    yönlü = doğru
    düğüm_listesi = []
    komşuluk = {}

    işlev kur(yönlü = doğru)
        bu.yönlü = yönlü
        bu.düğüm_listesi = []
        bu.komşuluk = {}

    işlev düğüm_ekle(ad)
        eğer değil (ad içinde bu.komşuluk) ise
            bu.komşuluk[ad] = []
            bu.düğüm_listesi.ekle(ad)

    işlev düğüm_var_mı(ad)
        döndür ad içinde bu.komşuluk

    işlev düğüm_sayısı()
        döndür uzunluk(bu.düğüm_listesi)

    işlev düğümler()
        döndür kopya(bu.düğüm_listesi)

    işlev _kenar_ekle_tek(kaynak, hedef, agirlik)
        değişken liste_k = bu.komşuluk[kaynak]
        her k içinde liste_k
            eğer k.hedef == hedef ise
                k.ağırlık = agirlik
                döndür
        liste_k.ekle(Kenar(hedef, agirlik))

    işlev kenar_ekle(kaynak, hedef, ağırlık = 1.0)
        bu.düğüm_ekle(kaynak)
        bu.düğüm_ekle(hedef)
        değişken w = ağırlık + 0.0
        bu._kenar_ekle_tek(kaynak, hedef, w)
        eğer değil bu.yönlü ve kaynak != hedef ise
            bu._kenar_ekle_tek(hedef, kaynak, w)

    işlev kenar_var_mı(kaynak, hedef)
        eğer değil (kaynak içinde bu.komşuluk) ise
            döndür yanlış
        her k içinde bu.komşuluk[kaynak]
            eğer k.hedef == hedef ise
                döndür doğru
        döndür yanlış

    işlev kenar_ağırlığı(kaynak, hedef)
        eğer değil (kaynak içinde bu.komşuluk) ise
            hata_fırlat("Düğüm bulunamadı: '" + kaynak + "'")
        her k içinde bu.komşuluk[kaynak]
            eğer k.hedef == hedef ise
                döndür k.ağırlık
        hata_fırlat("Kenar bulunamadı: '" + kaynak + "' -> '" + hedef + "'")

    işlev komşular(ad)
        eğer değil (ad içinde bu.komşuluk) ise
            hata_fırlat("Düğüm bulunamadı: '" + ad + "'")
        değişken adlar = []
        her k içinde bu.komşuluk[ad]
            adlar.ekle(k.hedef)
        döndür adlar

    işlev komşu_kenarlar(ad)
        eğer değil (ad içinde bu.komşuluk) ise
            hata_fırlat("Düğüm bulunamadı: '" + ad + "'")
        döndür kopya(bu.komşuluk[ad])

    işlev derece(ad)
        eğer değil (ad içinde bu.komşuluk) ise
            hata_fırlat("Düğüm bulunamadı: '" + ad + "'")
        döndür uzunluk(bu.komşuluk[ad])

    işlev giriş_derecesi(ad)
        eğer değil (ad içinde bu.komşuluk) ise
            hata_fırlat("Düğüm bulunamadı: '" + ad + "'")
        değişken sayac = 0
        her u içinde bu.düğüm_listesi
            her k içinde bu.komşuluk[u]
                eğer k.hedef == ad ise
                    sayac += 1
        döndür sayac

    işlev bfs(başlangıç)
        eğer değil (başlangıç içinde bu.komşuluk) ise
            hata_fırlat("Başlangıç düğümü bulunamadı: '" + başlangıç + "'")
        değişken ziyaret = {}
        ziyaret[başlangıç] = doğru
        değişken kuyruk = [başlangıç]
        değişken bas = 0
        değişken sira = []
        iken bas < uzunluk(kuyruk)
            değişken u = kuyruk[bas]
            bas += 1
            sira.ekle(u)
            her k içinde bu.komşuluk[u]
                eğer değil (k.hedef içinde ziyaret) ise
                    ziyaret[k.hedef] = doğru
                    kuyruk.ekle(k.hedef)
        döndür sira

    işlev dfs(başlangıç)
        eğer değil (başlangıç içinde bu.komşuluk) ise
            hata_fırlat("Başlangıç düğümü bulunamadı: '" + başlangıç + "'")
        değişken ziyaret = {}
        değişken yigin = [başlangıç]
        değişken sira = []
        iken uzunluk(yigin) > 0
            değişken u = yigin.çıkar()
            eğer u içinde ziyaret ise
                devam
            ziyaret[u] = doğru
            sira.ekle(u)
            değişken kenarlar = bu.komşuluk[u]
            değişken i = uzunluk(kenarlar) - 1
            iken i >= 0
                değişken v = kenarlar[i].hedef
                eğer değil (v içinde ziyaret) ise
                    yigin.ekle(v)
                i -= 1
        döndür sira

    işlev tüm_mesafeler(başlangıç)
        eğer değil (başlangıç içinde bu.komşuluk) ise
            hata_fırlat("Başlangıç düğümü bulunamadı: '" + başlangıç + "'")
        değişken mesafeler = {}
        mesafeler[başlangıç] = 0.0
        değişken yigin = []
        değişken sayac = 0
        _heap_ekle(yigin, _HeapÖğe(0.0, başlangıç, sayac))
        sayac += 1
        iken uzunluk(yigin) > 0
            değişken mevcut = _heap_cikar(yigin)
            eğer mevcut.mesafe > mesafeler[mevcut.düğüm] ise
                devam
            her k içinde bu.komşuluk[mevcut.düğüm]
                eğer k.ağırlık < 0.0 ise
                    hata_fırlat("Dijkstra negatif kenar ağırlıklarını desteklemez.")
                değişken aday = mevcut.mesafe + k.ağırlık
                eğer değil (k.hedef içinde mesafeler) veya aday < mesafeler[k.hedef] ise
                    mesafeler[k.hedef] = aday
                    _heap_ekle(yigin, _HeapÖğe(aday, k.hedef, sayac))
                    sayac += 1
        döndür mesafeler

    işlev en_kısa_yol(başlangıç, hedef)
        eğer değil (başlangıç içinde bu.komşuluk) ise
            hata_fırlat("Başlangıç düğümü bulunamadı: '" + başlangıç + "'")
        eğer değil (hedef içinde bu.komşuluk) ise
            hata_fırlat("Hedef düğümü bulunamadı: '" + hedef + "'")
        eğer başlangıç == hedef ise
            döndür YolSonucu(doğru, 0.0, [başlangıç])
        değişken mesafeler = {}
        değişken onceki = {}
        mesafeler[başlangıç] = 0.0
        değişken yigin = []
        değişken sayac = 0
        _heap_ekle(yigin, _HeapÖğe(0.0, başlangıç, sayac))
        sayac += 1
        iken uzunluk(yigin) > 0
            değişken mevcut = _heap_cikar(yigin)
            eğer mevcut.düğüm == hedef ise
                kır
            eğer mevcut.mesafe > mesafeler[mevcut.düğüm] ise
                devam
            her k içinde bu.komşuluk[mevcut.düğüm]
                eğer k.ağırlık < 0.0 ise
                    hata_fırlat("Dijkstra negatif kenar ağırlıklarını desteklemez.")
                değişken aday = mevcut.mesafe + k.ağırlık
                eğer değil (k.hedef içinde mesafeler) veya aday < mesafeler[k.hedef] ise
                    mesafeler[k.hedef] = aday
                    onceki[k.hedef] = mevcut.düğüm
                    _heap_ekle(yigin, _HeapÖğe(aday, k.hedef, sayac))
                    sayac += 1
        eğer değil (hedef içinde mesafeler) ise
            döndür YolSonucu(yanlış, -1.0, [])
        değişken ters_yol = []
        değişken imlec = hedef
        iken doğru
            ters_yol.ekle(imlec)
            eğer imlec == başlangıç ise
                kır
            imlec = onceki[imlec]
        değişken yol = []
        değişken i = uzunluk(ters_yol) - 1
        iken i >= 0
            yol.ekle(ters_yol[i])
            i -= 1
        döndür YolSonucu(doğru, mesafeler[hedef], yol)

    işlev topolojik_sırala()
        eğer değil bu.yönlü ise
            hata_fırlat("Topolojik sıralama yalnızca yönlü graflarda uygulanır.")
        değişken giris = {}
        her d içinde bu.düğüm_listesi
            giris[d] = 0
        her u içinde bu.düğüm_listesi
            her k içinde bu.komşuluk[u]
                giris[k.hedef] = giris[k.hedef] + 1
        değişken kuyruk = []
        her d içinde bu.düğüm_listesi
            eğer giris[d] == 0 ise
                kuyruk.ekle(d)
        değişken bas = 0
        değişken sonuc = []
        iken bas < uzunluk(kuyruk)
            değişken u = kuyruk[bas]
            bas += 1
            sonuc.ekle(u)
            her k içinde bu.komşuluk[u]
                giris[k.hedef] = giris[k.hedef] - 1
                eğer giris[k.hedef] == 0 ise
                    kuyruk.ekle(k.hedef)
        eğer uzunluk(sonuc) != uzunluk(bu.düğüm_listesi) ise
            hata_fırlat("Grafta döngü bulunduğu için topolojik sıralama yapılamaz.")
        döndür sonuc

    işlev döngü_var_mı()
        eğer bu.yönlü ise
            değişken giris = {}
            her d içinde bu.düğüm_listesi
                giris[d] = 0
            her u içinde bu.düğüm_listesi
                her k içinde bu.komşuluk[u]
                    giris[k.hedef] = giris[k.hedef] + 1
            değişken kuyruk = []
            her d içinde bu.düğüm_listesi
                eğer giris[d] == 0 ise
                    kuyruk.ekle(d)
            değişken bas = 0
            değişken islenen = 0
            iken bas < uzunluk(kuyruk)
                değişken u = kuyruk[bas]
                bas += 1
                islenen += 1
                her k içinde bu.komşuluk[u]
                    giris[k.hedef] = giris[k.hedef] - 1
                    eğer giris[k.hedef] == 0 ise
                        kuyruk.ekle(k.hedef)
            döndür islenen != uzunluk(bu.düğüm_listesi)

        # Yönsüz graf döngü algılaması
        her u içinde bu.düğüm_listesi
            her k içinde bu.komşuluk[u]
                eğer k.hedef == u ise
                    döndür doğru
        değişken ziyaret = {}
        değişken ebeveyn = {}
        her kok içinde bu.düğüm_listesi
            eğer kok içinde ziyaret ise
                devam
            ziyaret[kok] = doğru
            ebeveyn[kok] = ""
            değişken kuyruk = [kok]
            değişken bas = 0
            iken bas < uzunluk(kuyruk)
                değişken u = kuyruk[bas]
                bas += 1
                her k içinde bu.komşuluk[u]
                    değişken v = k.hedef
                    eğer değil (v içinde ziyaret) ise
                        ziyaret[v] = doğru
                        ebeveyn[v] = u
                        kuyruk.ekle(v)
                    yoksa eğer ebeveyn[u] != v ise
                        döndür doğru
        döndür yanlış

    işlev bağlı_bileşenler()
        değişken simetrik = {}
        her d içinde bu.düğüm_listesi
            simetrik[d] = []
        her u içinde bu.düğüm_listesi
            her k içinde bu.komşuluk[u]
                simetrik[u].ekle(k.hedef)
                eğer bu.yönlü ise
                    simetrik[k.hedef].ekle(u)
        değişken ziyaret = {}
        değişken bilesenler = []
        her kok içinde bu.düğüm_listesi
            eğer kok içinde ziyaret ise
                devam
            ziyaret[kok] = doğru
            değişken kuyruk = [kok]
            değişken bas = 0
            değişken grup = []
            iken bas < uzunluk(kuyruk)
                değişken u = kuyruk[bas]
                bas += 1
                grup.ekle(u)
                her v içinde simetrik[u]
                    eğer değil (v içinde ziyaret) ise
                        ziyaret[v] = doğru
                        kuyruk.ekle(v)
            bilesenler.ekle(grup)
        döndür bilesenler

işlev yönlü_graf()
    döndür Graf(doğru)
örnekler:
    yönlü_graf().yönlü == doğru

işlev yönsüz_graf()
    döndür Graf(yanlış)
örnekler:
    yönsüz_graf().yönlü == yanlış

işlev kenarlardan_graf(kenarlar, yönlü = doğru)
    değişken g = Graf(yönlü)
    her kenar içinde kenarlar
        eğer uzunluk(kenar) != 2 ise
            hata_fırlat("Her kenar [kaynak, hedef] biçiminde 2 düğüm içermeli.")
        g.kenar_ekle(kenar[0], kenar[1], 1.0)
    döndür g
örnekler:
    kenarlardan_graf([["A", "B"], ["B", "C"]]).en_kısa_yol("A", "C").yol == ["A", "B", "C"]
