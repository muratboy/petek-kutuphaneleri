# markdown — Markdown -> güvenli HTML dönüştürücü, GFM tabloları, içindekiler çıkarımı ve güvenli HTML yardımcıları

kullan "metin_araclari" ma olarak

sabit _ASCII_BUYUK = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
sabit _ASCII_KUCUK = "abcdefghijklmnopqrstuvwxyz"

işlev _ascii_kucult(m)
    değişken parcalar = []
    her ch içinde m
        değişken idx = bul(_ASCII_BUYUK, ch, 0)
        eğer idx != boş ise
            parcalar.ekle(_ASCII_KUCUK[idx])
        değilse
            parcalar.ekle(ch)
    döndür birleştir(parcalar, "")

# --- Güvenli HTML Yardımcıları ---

işlev html_kaçış(metin_deger)
    değişken s = değiştir(metin_deger, "&", "&amp;")
    s = değiştir(s, "<", "&lt;")
    s = değiştir(s, ">", "&gt;")
    s = değiştir(s, "\"", "&quot;")
    s = değiştir(s, "'", "&#39;")
    döndür s
örnekler:
    html_kaçış("<script>\"a\" & 'b'</script>") == "&lt;script&gt;&quot;a&quot; &amp; &#39;b&#39;&lt;/script&gt;"

işlev öznitelik_kaçış(metin_deger)
    döndür html_kaçış(metin_deger)

işlev url_güvenli_mi(url)
    değişken temiz_p = []
    her ch içinde url
        değişken b = baytlar(ch)
        eğer uzunluk(b) > 1 veya (b[0] > 32 ve b[0] != 127) ise
            temiz_p.ekle(ch)
    değişken temiz = _ascii_kucult(birleştir(temiz_p, ""))
    eğer uzunluk(temiz) == 0 ise
        döndür doğru
    değişken iki = bul(temiz, ":", 0)
    değişken egik = bul(temiz, "/", 0)
    değişken soru = bul(temiz, "?", 0)
    değişken diyez = bul(temiz, "#", 0)
    eğer iki == boş ise
        döndür doğru
    eğer (egik != boş ve egik < iki) veya (soru != boş ve soru < iki) veya (diyez != boş ve diyez < iki) ise
        döndür doğru
    değişken sema = temiz[:iki]
    döndür sema == "http" veya sema == "https" veya sema == "mailto" veya sema == "tel"
örnekler:
    url_güvenli_mi("https://ornek.com/sayfa") == doğru
    url_güvenli_mi("/belgeler/giris.html") == doğru
    url_güvenli_mi("javascript:alert(1)") == yanlış
    url_güvenli_mi("data:text/html,<b>x</b>") == yanlış

işlev etiket(ad, içerik = "", öznitelikler = {}, kendiliğinden_kapanır = yanlış)
    değişken oz_parca = []
    her k içinde sırala(anahtarlar(öznitelikler))
        oz_parca.ekle(" " + k + "=\"" + öznitelik_kaçış(öznitelikler[k]) + "\"")
    değişken oz = birleştir(oz_parca, "")
    eğer kendiliğinden_kapanır ise
        döndür "<" + ad + oz + ">"
    döndür "<" + ad + oz + ">" + içerik + "</" + ad + ">"
örnekler:
    etiket("a", "Petek", {"href": "https://petek.dev"}) == "<a href=\"https://petek.dev\">Petek</a>"
    etiket("br", "", {}, doğru) == "<br>"

işlev metin_etiketi(ad, metin_deger, öznitelikler = {})
    döndür etiket(ad, html_kaçış(metin_deger), öznitelikler, yanlış)
örnekler:
    metin_etiketi("p", "1 < 2 & 3 > 1") == "<p>1 &lt; 2 &amp; 3 &gt; 1</p>"

# --- Markdown Yapıları ---

kalıp Başlık
    seviye = 1
    metin = ""
    kimlik = ""

kalıp Bağlantı
    metin = ""
    hedef = ""

kalıp MarkdownBelge
    html = ""
    başlıklar = []
    bağlantılar = []

# --- Satır İçi (Inline) Biçimlendirme ---

işlev _sade_metin_cikar(ham)
    # Başlık kimliği ve düz başlık metni için temel satır içi işaretleri temizler
    değişken s = ham
    değişken cikti = []
    değişken n = uzunluk(s)
    değişken i = 0
    iken i < n
        değişken ch = s[i]
        eğer ch == "\\" ve i + 1 < n ise
            cikti.ekle(s[i + 1])
            i += 2
            devam
        eğer ch == "`" veya ch == "*" veya ch == "_" veya ch == "~" ise
            i += 1
            devam
        eğer ch == "[" ise
            değişken kapan = bul(s, "](", i + 1)
            eğer kapan != boş ise
                değişken par_son = bul(s, ")", kapan + 2)
                eğer par_son != boş ise
                    cikti.ekle(s[i + 1 : kapan])
                    i = par_son + 1
                    devam
        cikti.ekle(ch)
        i += 1
    döndür kırp(birleştir(cikti, ""))

işlev _satir_ici_donustur(ham, guvenli_url, baglantilar)
    değişken n = uzunluk(ham)
    değişken i = 0
    değişken cikti = []

    iken i < n
        değişken ch = ham[i]

        # Ters eğik çizgi kaçışı
        eğer ch == "\\" ve i + 1 < n ve içerir_mi("\\`*_{{}}[]()#+-.!~|", ham[i + 1]) ise
            cikti.ekle(html_kaçış(ham[i + 1]))
            i += 2
            devam

        # Satır içi kod: `...`
        eğer ch == "`" ise
            değişken son_kod = bul(ham, "`", i + 1)
            eğer son_kod != boş ise
                cikti.ekle("<code>" + html_kaçış(ham[i + 1 : son_kod]) + "</code>")
                i = son_kod + 1
                devam

        # Görsel: ![alt](url)
        eğer ch == "!" ve i + 1 < n ve ham[i + 1] == "[" ise
            değişken kapan_g = bul(ham, "](", i + 2)
            eğer kapan_g != boş ise
                değişken son_g = bul(ham, ")", kapan_g + 2)
                eğer son_g != boş ise
                    değişken alt_m = ham[i + 2 : kapan_g]
                    değişken url_g = kırp(ham[kapan_g + 2 : son_g])
                    eğer guvenli_url ve değil url_güvenli_mi(url_g) ise
                        cikti.ekle(html_kaçış(alt_m))
                    değilse
                        cikti.ekle(etiket("img", "", {"alt": alt_m, "src": url_g}, doğru))
                    i = son_g + 1
                    devam

        # Bağlantı: [metin](url)
        eğer ch == "[" ise
            değişken kapan_b = bul(ham, "](", i + 1)
            eğer kapan_b != boş ise
                değişken son_b = bul(ham, ")", kapan_b + 2)
                eğer son_b != boş ise
                    değişken etiket_m = ham[i + 1 : kapan_b]
                    değişken url_b = kırp(ham[kapan_b + 2 : son_b])
                    değişken ic_html = _satir_ici_donustur(etiket_m, guvenli_url, baglantilar)
                    eğer guvenli_url ve değil url_güvenli_mi(url_b) ise
                        cikti.ekle(ic_html)
                    değilse
                        baglantilar.ekle(Bağlantı(metin: _sade_metin_cikar(etiket_m), hedef: url_b))
                        cikti.ekle("<a href=\"" + öznitelik_kaçış(url_b) + "\">" + ic_html + "</a>")
                    i = son_b + 1
                    devam

        # Kalın: **...** veya __...__
        eğer i + 1 < n ve ((ch == "*" ve ham[i + 1] == "*") veya (ch == "_" ve ham[i + 1] == "_")) ise
            değişken isaret = ham[i : i + 2]
            değişken kapan_k = bul(ham, isaret, i + 2)
            eğer kapan_k != boş ve kapan_k > i + 2 ise
                cikti.ekle("<strong>" + _satir_ici_donustur(ham[i + 2 : kapan_k], guvenli_url, baglantilar) + "</strong>")
                i = kapan_k + 2
                devam

        # Üstü çizili: ~~...~~
        eğer i + 1 < n ve ch == "~" ve ham[i + 1] == "~" ise
            değişken kapan_u = bul(ham, "~~", i + 2)
            eğer kapan_u != boş ve kapan_u > i + 2 ise
                cikti.ekle("<del>" + _satir_ici_donustur(ham[i + 2 : kapan_u], guvenli_url, baglantilar) + "</del>")
                i = kapan_u + 2
                devam

        # Eğik: *...* veya _..._
        eğer ch == "*" veya ch == "_" ise
            değişken kapan_e = bul(ham, ch, i + 1)
            eğer kapan_e != boş ve kapan_e > i + 1 ise
                cikti.ekle("<em>" + _satir_ici_donustur(ham[i + 1 : kapan_e], guvenli_url, baglantilar) + "</em>")
                i = kapan_e + 1
                devam

        cikti.ekle(html_kaçış(ch))
        i += 1

    döndür birleştir(cikti, "")

# --- Blok Düzeyi Ayrıştırma Yardımcıları ---

işlev _yatay_cizgi_mi(s)
    değişken t = değiştir(değiştir(kırp(s), " ", ""), "\t", "")
    eğer uzunluk(t) < 3 ise
        döndür yanlış
    değişken c = t[0]
    eğer c != "-" ve c != "*" ve c != "_" ise
        döndür yanlış
    her ch içinde t
        eğer ch != c ise
            döndür yanlış
    döndür doğru

işlev _baslik_seviyesi(s)
    değişken n = uzunluk(s)
    değişken k = 0
    iken k < n ve k < 6 ve s[k] == "#"
        k += 1
    eğer k > 0 ve k < n ve (s[k] == " " veya s[k] == "\t") ise
        döndür k
    döndür 0

işlev _sirasiz_liste_mi(s)
    değişken t = kırp(s)
    döndür uzunluk(t) >= 2 ve (t[0] == "-" veya t[0] == "*" veya t[0] == "+") ve (t[1] == " " veya t[1] == "\t")

işlev _sirali_liste_icerik(s)
    # Sıralı liste satırıysa metin başlangıç indeksini, değilse -1 döndürür.
    değişken t = kırp(s)
    değişken n = uzunluk(t)
    değişken i = 0
    iken i < n ve içerir_mi("0123456789", t[i])
        i += 1
    eğer i > 0 ve i + 1 < n ve (t[i] == "." veya t[i] == ")") ve (t[i + 1] == " " veya t[i + 1] == "\t") ise
        döndür i + 2
    döndür -1

işlev _tablo_satiri_bol(satir)
    değişken t = kırp(satir)
    eğer başlar_mı(t, "|") ise
        t = t[1:]
    eğer biter_mi(t, "|") ise
        t = t[:-1]
    değişken hucreler = []
    her h içinde böl(t, "|")
        hucreler.ekle(kırp(h))
    döndür hucreler

işlev _tablo_ayirici_hizalar(satir)
    # Geçerli GFM tablo ayırıcı satırıysa hiza listesi ("", "left", "center", "right"), değilse [] döndürür.
    eğer değil içerir_mi(satir, "-") veya değil içerir_mi(satir, "|") ise
        döndür []
    değişken hucreler = _tablo_satiri_bol(satir)
    eğer uzunluk(hucreler) == 0 ise
        döndür []
    değişken hizalar = []
    her h içinde hucreler
        eğer uzunluk(h) < 1 ise
            döndür []
        değişken sol = başlar_mı(h, ":")
        değişken sag = biter_mi(h, ":")
        değişken ic = h
        eğer sol ise
            ic = ic[1:]
        eğer sag ve uzunluk(ic) > 0 ise
            ic = ic[:-1]
        eğer uzunluk(ic) < 1 ise
            döndür []
        her ch içinde ic
            eğer ch != "-" ise
                döndür []
        eğer sol ve sag ise
            hizalar.ekle("center")
        değilse eğer sag ise
            hizalar.ekle("right")
        değilse eğer sol ise
            hizalar.ekle("left")
        değilse
            hizalar.ekle("")
    döndür hizalar

işlev _blok_basi_mi(satirlar, idx)
    değişken s = satirlar[idx]
    değişken t = kırp(s)
    eğer uzunluk(t) == 0 ise
        döndür doğru
    eğer başlar_mı(t, "```") veya başlar_mı(t, "~~~") ise
        döndür doğru
    eğer _baslik_seviyesi(t) > 0 veya _yatay_cizgi_mi(t) ise
        döndür doğru
    eğer başlar_mı(t, ">") veya _sirasiz_liste_mi(t) veya _sirali_liste_icerik(t) >= 0 ise
        döndür doğru
    eğer içerir_mi(t, "|") ve idx + 1 < uzunluk(satirlar) ve uzunluk(_tablo_ayirici_hizalar(satirlar[idx + 1])) > 0 ise
        döndür doğru
    döndür yanlış

işlev _bloklari_donustur(satirlar, guvenli_url, baslik_kimligi, basliklar, kimlik_sayac, baglantilar)
    değişken n = uzunluk(satirlar)
    değişken i = 0
    değişken bloklar = []

    iken i < n
        değişken s = satirlar[i]
        değişken t = kırp(s)

        # Boş satır
        eğer uzunluk(t) == 0 ise
            i += 1
            devam

        # Çitli kod bloğu (``` veya ~~~)
        eğer başlar_mı(t, "```") veya başlar_mı(t, "~~~") ise
            değişken cit = t[:3]
            değişken dil = kırp(t[3:])
            i += 1
            değişken kod_satirlari = []
            iken i < n ve değil başlar_mı(kırp(satirlar[i]), cit)
                kod_satirlari.ekle(satirlar[i])
                i += 1
            eğer i < n ise
                i += 1
            değişken ic = html_kaçış(birleştir(kod_satirlari, "\n"))
            eğer uzunluk(dil) > 0 ise
                bloklar.ekle("<pre><code class=\"language-" + öznitelik_kaçış(dil) + "\">" + ic + "</code></pre>")
            değilse
                bloklar.ekle("<pre><code>" + ic + "</code></pre>")
            devam

        # Başlık (# .. ######)
        değişken sev = _baslik_seviyesi(t)
        eğer sev > 0 ise
            değişken ham_b = kırp(t[sev + 1:])
            değişken duz_b = _sade_metin_cikar(ham_b)
            değişken temel_id = ma.slugla(duz_b)
            eğer uzunluk(temel_id) == 0 ise
                temel_id = "bolum"
            değişken kimlik = temel_id
            eğer temel_id kimlik_sayac içinde ise
                kimlik_sayac[temel_id] = kimlik_sayac[temel_id] + 1
                kimlik = temel_id + "-" + metin(kimlik_sayac[temel_id])
            değilse
                kimlik_sayac[temel_id] = 1
            basliklar.ekle(Başlık(seviye: sev, metin: duz_b, kimlik: kimlik))
            değişken ic_b = _satir_ici_donustur(ham_b, guvenli_url, baglantilar)
            değişken etiket_ad = "h" + metin(sev)
            eğer baslik_kimligi ise
                bloklar.ekle("<" + etiket_ad + " id=\"" + öznitelik_kaçış(kimlik) + "\">" + ic_b + "</" + etiket_ad + ">")
            değilse
                bloklar.ekle("<" + etiket_ad + ">" + ic_b + "</" + etiket_ad + ">")
            i += 1
            devam

        # Yatay çizgi
        eğer _yatay_cizgi_mi(t) ise
            bloklar.ekle("<hr>")
            i += 1
            devam

        # Alıntı bloğu (> ...)
        eğer başlar_mı(t, ">") ise
            değişken alinti_satirlari = []
            iken i < n ve başlar_mı(kırp(satirlar[i]), ">")
                değişken st = kırp(satirlar[i])[1:]
                eğer başlar_mı(st, " ") ise
                    st = st[1:]
                alinti_satirlari.ekle(st)
                i += 1
            değişken ic_a = _bloklari_donustur(alinti_satirlari, guvenli_url, baslik_kimligi, basliklar, kimlik_sayac, baglantilar)
            bloklar.ekle("<blockquote>\n" + ic_a + "\n</blockquote>")
            devam

        # GFM Tablosu
        eğer içerir_mi(t, "|") ve i + 1 < n ise
            değişken hizalar = _tablo_ayirici_hizalar(satirlar[i + 1])
            eğer uzunluk(hizalar) > 0 ise
                değişken baslik_h = _tablo_satiri_bol(t)
                değişken sutun_say = uzunluk(hizalar)
                değişken th_parca = []
                değişken c = 0
                iken c < sutun_say
                    değişken metin_h = c < uzunluk(baslik_h) ise baslik_h[c] yoksa ""
                    değişken h_oz = uzunluk(hizalar[c]) > 0 ise " style=\"text-align:" + hizalar[c] + "\"" yoksa ""
                    th_parca.ekle("<th" + h_oz + ">" + _satir_ici_donustur(metin_h, guvenli_url, baglantilar) + "</th>")
                    c += 1
                değişken satir_html = ["<thead><tr>" + birleştir(th_parca, "") + "</tr></thead>"]
                i += 2
                değişken govde_satirlar = []
                iken i < n ve uzunluk(kırp(satirlar[i])) > 0 ve içerir_mi(satirlar[i], "|")
                    değişken huc = _tablo_satiri_bol(satirlar[i])
                    değişken td_parca = []
                    değişken c2 = 0
                    iken c2 < sutun_say
                        değişken metin_v = c2 < uzunluk(huc) ise huc[c2] yoksa ""
                        değişken h_oz2 = uzunluk(hizalar[c2]) > 0 ise " style=\"text-align:" + hizalar[c2] + "\"" yoksa ""
                        td_parca.ekle("<td" + h_oz2 + ">" + _satir_ici_donustur(metin_v, guvenli_url, baglantilar) + "</td>")
                        c2 += 1
                    govde_satirlar.ekle("<tr>" + birleştir(td_parca, "") + "</tr>")
                    i += 1
                eğer uzunluk(govde_satirlar) > 0 ise
                    satir_html.ekle("<tbody>" + birleştir(govde_satirlar, "") + "</tbody>")
                bloklar.ekle("<table>" + birleştir(satir_html, "") + "</table>")
                devam

        # Sırasız liste
        eğer _sirasiz_liste_mi(t) ise
            değişken maddeler = []
            iken i < n ve _sirasiz_liste_mi(satirlar[i])
                değişken mt = kırp(kırp(satirlar[i])[2:])
                maddeler.ekle("<li>" + _satir_ici_donustur(mt, guvenli_url, baglantilar) + "</li>")
                i += 1
            bloklar.ekle("<ul>\n" + birleştir(maddeler, "\n") + "\n</ul>")
            devam

        # Sıralı liste
        eğer _sirali_liste_icerik(t) >= 0 ise
            değişken maddeler2 = []
            iken i < n
                değişken bas_idx = _sirali_liste_icerik(satirlar[i])
                eğer bas_idx < 0 ise
                    kır
                değişken mt2 = kırp(kırp(satirlar[i])[bas_idx:])
                maddeler2.ekle("<li>" + _satir_ici_donustur(mt2, guvenli_url, baglantilar) + "</li>")
                i += 1
            bloklar.ekle("<ol>\n" + birleştir(maddeler2, "\n") + "\n</ol>")
            devam

        # Paragraf
        değişken p_satirlari = [t]
        i += 1
        iken i < n ve değil _blok_basi_mi(satirlar, i)
            p_satirlari.ekle(kırp(satirlar[i]))
            i += 1
        değişken p_ic = _satir_ici_donustur(birleştir(p_satirlari, " "), guvenli_url, baglantilar)
        bloklar.ekle("<p>" + p_ic + "</p>")

    döndür birleştir(bloklar, "\n")

işlev belge_çöz(kaynak, güvenli_url = doğru, başlık_kimliği = doğru)
    değişken temiz = değiştir(kaynak, "\r\n", "\n")
    temiz = değiştir(temiz, "\r", "\n")
    değişken satirlar = böl(temiz, "\n")
    değişken basliklar = []
    değişken kimlik_sayac = {}
    değişken baglantilar = []
    değişken html = _bloklari_donustur(satirlar, güvenli_url, başlık_kimliği, basliklar, kimlik_sayac, baglantilar)
    döndür MarkdownBelge(html: html, başlıklar: basliklar, bağlantılar: baglantilar)

işlev markdown_html(kaynak, güvenli_url = doğru, başlık_kimliği = doğru)
    döndür belge_çöz(kaynak, güvenli_url, başlık_kimliği).html

işlev içindekiler_html(başlıklar)
    eğer uzunluk(başlıklar) == 0 ise
        döndür ""
    değişken maddeler = []
    her b içinde başlıklar
        değişken sinif = "toc-" + metin(b.seviye)
        maddeler.ekle("<li class=\"" + sinif + "\"><a href=\"#" + öznitelik_kaçış(b.kimlik) + "\">" + html_kaçış(b.metin) + "</a></li>")
    döndür "<nav class=\"icindekiler\"><ul>\n" + birleştir(maddeler, "\n") + "\n</ul></nav>"
