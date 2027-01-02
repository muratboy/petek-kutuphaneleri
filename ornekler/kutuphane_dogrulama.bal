# Tüm 35 kütüphanenin (rastgele, fizik2d, zamanlayici, durum_makinesi, kayit, izgara2d,
# olay_veriyolu, metin_araclari, istatistik, veri_yapilari, renk, tarih_saat, matris,
# graf, geometri2d, ifade_cozucu, dogrulama, komut_satiri, sifreleme, csv_araclari,
# json_araclari, desen_esleme, goruntu_olcum, goruntu_isleme, sikistirma, png,
# fourier, ses_isleme, yol_araclari, ayar_dosyasi, url_araclari, zip, metin_farki,
# markdown, svg_cizim)
# Petek motorlarında eşlik doğrulaması
kullan "rastgele" r olarak
kullan "fizik2d" f olarak
kullan "zamanlayici" z olarak
kullan "durum_makinesi" dm olarak
kullan "kayit" ky olarak
kullan "izgara2d" iz olarak
kullan "olay_veriyolu" ov olarak
kullan "metin_araclari" ma olarak
kullan "istatistik" ist olarak
kullan "veri_yapilari" vy olarak
kullan "renk" rn olarak
kullan "tarih_saat" ts olarak
kullan "matris" mt olarak
kullan "graf" gr olarak
kullan "geometri2d" geo olarak
kullan "ifade_cozucu" ic olarak
kullan "dogrulama" dg olarak
kullan "komut_satiri" ks olarak
kullan "sifreleme" sf olarak
kullan "csv_araclari" csv olarak
kullan "json_araclari" js olarak
kullan "desen_esleme" de olarak
kullan "goruntu_olcum" go olarak
kullan "goruntu_isleme" gi olarak
kullan "sikistirma" sk olarak
kullan "png" pg olarak
kullan "fourier" fr olarak
kullan "ses_isleme" si olarak
kullan "yol_araclari" yl olarak
kullan "ayar_dosyasi" ay olarak
kullan "url_araclari" ua olarak
kullan "zip" zp olarak
kullan "metin_farki" mf olarak
kullan "markdown" md olarak
kullan "svg_cizim" svg olarak

# 1. rastgele
u0 = r.Üreteç()
u = r.Üreteç(42)
yaz("u0:", u0.sonraki())
yaz("tam:", u.tam(1, 6), u.tam(7, 7))
yaz("gercek:", yuvarla(u.gerçek(), 6), yuvarla(u.aralık_gerçek(-5.0, 5.0), 6))
yaz("olasilik:", u.olasılık(0.0), u.olasılık(1.0), u.olasılık(0.5))
yaz("sec:", u.seç([10, 20, 30, 40]), u.seç(["elma", "armut", "kiraz"]))
yaz("karisik:", u.karışık([1, 2, 3, 4, 5]))
yaz("orneklem:", u.örneklem(["a", "b", "c", "d", "e"], 3))
yaz("agirlikli:", u.ağırlıklı_seç(["az", "çok"], [1, 9]), u.ağırlıklı_indeks([1, 2, 7]))

t = r.Torba(2026, ["kırmızı", "mavi", "yeşil"])
yaz("torba:", t.kalan(), t.çek(), t.çek(), t.çek(), t.kalan(), t.çek())
t.sıfırla()
yaz("torba_sifirla:", t.çek())

it = r.İndeksTorbası(55, 4)
yaz("indeks_torba:", it.çek(), it.çek(), it.çek(), it.çek())

# 2. fizik2d
yaz("yardimcilar:", f.sınırla(15, 0, 10), f.geçiş(0.0, 100.0, 0.25), f.ters_geçiş(10.0, 20.0, 15.0), f.yeniden_eşle(5.0, 0.0, 10.0, 100.0, 200.0), f.yaklaş(0.0, 10.0, 3.0))
v1 = f.Vektör(3, 4)
v2 = f.Vektör(1, -2)
yaz("vektor:", v1.uzunluk(), v1.uzunluk_kare(), v1.topla(v2) == f.Vektör(4.0, 2.0), v1.çıkar(v2), v1.ölçekle(2.0), v1.nokta(v2), v1.çapraz(v2))
donmus = f.Vektör(1, 0).döndür_açı(90)
yaz("dondur:", yakın_mı(donmus.x, 0.0), yakın_mı(donmus.y, 1.0))

k1 = f.Kutu(0, 0, 100, 50)
k2 = f.Kutu(80, 20, 150, 70)
k3 = f.Kutu(110, 0, 160, 50)
yaz("kutu:", k1.genişlik(), k1.yükseklik(), k1.alan(), k1.merkez(), k1.kesişir_mi(k2), k1.kesişir_mi(k3), k1.kesişim_alanı(k2), k1.kıl_payı_mı(k3, 15.0))

fizik = f.KoşucuFizik()
alcak = fizik.engel_kutusu(1000.0, 90.0, 90.0, 0.18, 0.82, 0.12, 1.0)
asili = fizik.engel_kutusu(1000.0, 120.0, 220.0, 0.28, 0.72, 0.55, 0.98, asılı_mı: doğru, uç_y: 690.0)
yaz("kosucu:", fizik.zıplama_penceresi_ms(alcak, 660.0), fizik.kayarak_geçer_mi(asili), fizik.ayakta_çarpar_mı(asili))

# 3. zamanlayici
gs = z.GeriSayım(1.0, tekrarlı: doğru)
bk = z.BeklemeSüresi(1.5)
tp = z.TamponSüre(0.13)
ad = z.AraDeğer(0.0, 100.0, 2.0, "yumuşak_bitir")
tp.işaretle()
tp.güncelle(0.05)
yaz("zaman:", gs.güncelle(2.5), bk.tüket(), bk.tüket(), tp.tüket(), yuvarla(ad.güncelle(1.0), 4), yuvarla(z.yay_çıkış(0.7), 4), yuvarla(z.sekme_çıkış(0.5), 4))

# 4. durum_makinesi
mak = dm.DurumMakinesi("menu")
mak.olay_ekle("menu", "basla", "oyun")
mak.olay_ekle("oyun", "uyar", "uyari")
mak.olay_ekle("uyari", "toparla", "oyun")
mak.olay_ekle_çoklu(["oyun", "uyari"], "duraklat", "duraklat")
mak.olay_ekle("duraklat", "devam", "oyun")
mak.tetikle_zorunlu("basla")
mak.güncelle(0.5)
mak.tetikle_zorunlu("uyar")
yig = dm.DurumYığını("ana")
yig.aç("oyun")
yig.aç("ayarlar")
yaz("dm:", mak.mevcut, mak.önceki, mak.izinli_olaylar(), sırala(mak.erişilebilir()), yig.kapat(), yig.üst())

# 5. kayit
kay = ky.Kayıt(1)
kay.koy_metin("ad", "Ada=Yılmaz\n2026")
kay.koy_tam("puan", 350)
kay.koy_gerçek("ses", 0.75)
kay.koy_mantık("muzik", doğru)
kay.koy_liste("etiketler", ["ilk", "a|b", "c\\d"])

işlev yukselt_adim(hedef, surum)
    eğer surum == 1 ise
        hedef.koy_tam("seviye", hedef.tam_al("puan") // 100)

ky.sürüm_yükselt(kay, 2, yukselt_adim)
dokum = kay.metne_dök(doğru)
geri = ky.metinden_yükle(dokum, doğru)
yaz("kayit:", geri.sürüm, geri.tam_al("seviye"), geri.tam_al("puan"), geri.gerçek_al("ses"), geri.mantık_al("muzik"), geri.liste_al("etiketler"), ky.sağlama_kodu("Wikipedia"))

# 6. izgara2d
har = iz.haritadan_izgara([".....", ".###.", "...#.", ".#..."])
yol = har.en_kısa_yol(0, 0, 4, 3)
yaz("izgara:", uzunluk(yol), yol[0], yol[-1], uzunluk(har.bölge_bul(0, 0)), har.görüş_açık_mı(0, 0, 4, 0), har.görüş_açık_mı(0, 0, 4, 3))

# 7. olay_veriyolu
değişken ov_iz = []
işlev _ov_yakala(v)
    ov_iz.ekle("N:" + v)
işlev _ov_tek(v)
    ov_iz.ekle("T:" + v)

hat = ov.OlayVeriyolu(8)
hat.abone_ol("puan", _ov_yakala)
hat.bir_kez("puan", _ov_tek)
hat.kuyruğa_al("puan", "10")
hat.kuyruğa_al("puan", "25")
hat.kuyruğu_işle()
yaz("olay:", ov_iz, hat.yayın_sayısı, hat.geçmiş)

# 8. metin_araclari
yaz("metin:", ma.slugla("İstanbul & İzmir 2026!"), ma.kısalt("Türkçe Programlama", 10), ma.düzenleme_uzaklığı("kalem", "kelam"), ma.benzerlik("kalem", "kelam"), ma.şablon_doldur("{{a}}={{b}}", {"a": "x", "b": "7"}))
yaz("sarma:", ma.sarmala("bir iki üç dört", 7))

# 9. istatistik
oz = ist.özet([2, 4, 4, 4, 5, 5, 7, 9])
modl = ist.doğrusal_regresyon([1, 2, 3, 4], [3, 5, 7, 9])
yaz("ist:", oz.ortalama, oz.medyan, oz.sapma, ist.çeyrekler([10, 20, 30, 40, 50]), modl.tahmin(10), ist.hareketli_ortalama([10, 20, 30, 40], 2))

# 10. veri_yapilari
pk = vy.ÖncelikKuyruğu()
pk.ekle(3.0, "c")
pk.ekle(1.0, "a")
pk.ekle(2.0, "b")
ht = vy.HalkaTampon(3)
her x içinde [10, 20, 30, 40]
    ht.ekle(x)
ag = vy.ÖnekAğacı()
her w içinde ["kedi", "kedicik", "kelebek", "köpek"]
    ag.ekle(w)
yaz("vy:", pk.al(), pk.al(), ht.liste(), ag.önekle_başlayanlar("ked"), vy.ikili_ara([10, 20, 30, 40], 30))

# 11. renk
altin = rn.onaltılıktan("#FFD700")
hsl = altin.hsl_ye()
geri_r = rn.hslden(hsl[0], hsl[1], hsl[2])
yaz("renk:", altin.onaltılık(), geri_r == altin, yuvarla(rn.Renk(0, 0, 0).kontrast(rn.Renk(255, 255, 255)), 2), rn.uyumlu_metin_rengi(altin).onaltılık())

# 12. tarih_saat
bugun = ts.iso_çöz("2026-12-21")
saat1 = ts.saat_çöz("23:50:30")
yaz("tarih:", bugun.uzun_türkçe(), bugun.gün_ekle(11).iso(), ts.Tarih(2024, 1, 31).ay_ekle(1).iso(), saat1.saniye_ekle(900).metne(), ts.süre_biçimle(3665), ts.günlük_seri_güncelle("2026-12-20", "2026-12-21", 6))
# bugün() saate bağlı: motorlar farklı anlarda çalıştığından yalnız saatten bağımsız özellikleri yazılır
bugun_yerel = ts.bugün()
yaz("bugün:", ts.geçerli_tarih_mi(bugun_yerel.yıl, bugun_yerel.ay, bugun_yerel.gün), uzunluk(bugun_yerel.iso()))

# 13. matris
mat_a = mt.listeden_matris([[2.0, 1.0, -1.0], [-3.0, -1.0, 2.0], [-2.0, 1.0, 2.0]])
mat_x = mt.sistem_çöz(mat_a, [8.0, -11.0, -3.0])
mat_rot = mt.vektör_çarp(mt.döndürme_matrisi_2b(90.0), [1.0, 0.0])
yaz("matris:", yuvarla(mat_a.determinant(), 4), mat_a.çarp(mat_a.ters()).yakın_eşit_mi(mt.birim_matris(3)), yuvarla(mat_x[0], 4), yuvarla(mat_x[1], 4), yuvarla(mat_x[2], 4), yakın_mı(mat_rot[0], 0.0), yakın_mı(mat_rot[1], 1.0), mt.birim_matris(2).metne(1) == "[1.0, 0.0]\n[0.0, 1.0]")

# 14. graf
gr_yol = gr.yönlü_graf()
gr_yol.kenar_ekle("İstanbul", "Ankara", 4.5)
gr_yol.kenar_ekle("İstanbul", "Eskişehir", 2.5)
gr_yol.kenar_ekle("Eskişehir", "Ankara", 1.5)
gr_yol.kenar_ekle("Ankara", "Konya", 3.0)
gr_son = gr_yol.en_kısa_yol("İstanbul", "Konya")
gr_mes = gr_yol.tüm_mesafeler("İstanbul")
gr_agac = gr.kenarlardan_graf([["1", "2"], ["2", "3"], ["4", "5"]], yönlü: yanlış)
yaz("graf:", gr_son.bulundu, gr_son.mesafe, gr_son.yol, gr_mes["Ankara"], gr_yol.topolojik_sırala(), gr_yol.döngü_var_mı(), gr_agac.döngü_var_mı(), gr_agac.bağlı_bileşenler())

# 15. geometri2d
geo_d1 = geo.DoğruParçası(geo.Nokta(0.0, 0.0), geo.Nokta(4.0, 4.0))
geo_d2 = geo.DoğruParçası(geo.Nokta(0.0, 4.0), geo.Nokta(4.0, 0.0))
geo_kes = geo_d1.kesişim_noktası(geo_d2)
geo_bulut = [geo.Nokta(0.0, 0.0), geo.Nokta(4.0, 0.0), geo.Nokta(4.0, 4.0), geo.Nokta(0.0, 4.0), geo.Nokta(2.0, 2.0)]
geo_zarf = geo.dışbükey_zarf(geo_bulut)
geo_c = geo.Çember(0.0, 0.0, 5.0)
yaz("geo:", geo_kes.kesişir, geo_kes.nokta.x, geo_kes.nokta.y, uzunluk(geo_zarf), geo.çokgen_alanı(geo_zarf), geo.nokta_çokgende_mi(geo.Nokta(2.0, 2.0), geo_zarf), geo_c.kutuyla_kesişir_mi(4.0, -1.0, 8.0, 1.0))

# 16. ifade_cozucu
ic_f = ic.derle("sınırla(taban + süre * 2.5, 0, 100) + mutlak(-10)")
yaz("ifade:", ic.hesapla("2 + 3 * 4 ^ 2"), ic.hesapla("2 ^ 3 ^ 2"), ic_f.değişkenler(), ic_f.hesapla({"taban": 20.0, "süre": 10.0}), ic.geçerli_mi("1 + * 2"))

# 17. dogrulama
dg_v = dg.Doğrulayıcı()
dg_v.zorunlu_metin("ad", "Ada")
dg_v.eposta("eposta", "ornek@petek.dev")
dg_v.tckn("kimlik", "10000000146")
dg_v.iban_tr("iban", "TR33 0006 1005 1978 6457 8413 26")
dg_v.tam_aralık("seviye", 12, 1, 100)
dg_h = dg.Doğrulayıcı()
dg_h.eposta("eposta", "bozuk")
dg_h.tckn("kimlik", "10000000147")
yaz("dogrulama:", dg_v.geçerli_mi(), dg_h.hata_sayısı(), dg.url_mi("https://petek.dev"), dg.iban_tr_mi("TR33 0006 1005 1978 6457 8413 27"))

# 18. komut_satiri
ks_ay = ks.Ayrıştırıcı("rapor", "Test")
ks_ay.konumsal_ekle("dosya")
ks_ay.seçenek_ekle("limit", kısa: "n", varsayılan: "10")
ks_ay.bayrak_ekle("ayrıntılı", kısa: "v")
ks_s = ks_ay.ayrıştır(ks.komut_satırını_böl("-v --limit=25 \"veriler.csv\""))
yaz("cli:", ks_s.bayrak_mı("ayrıntılı"), ks_s.tam_seçenek("limit"), ks_s.konumsal_al("dosya"))

# 19. sifreleme
sf_b64 = sf.base64_kodla("Petek & Arı")
sf_b64u = sf.base64url_bayt_kodla([251, 255, 191])
sf_vig = sf.vigenere_şifrele("Merhaba", "Petek")
yaz("sifre:", sf.crc32("123456789"), sf.fnv1a("foobar"), sf.sha256("abc"), sf_b64, sf_b64u, sf.base64_çöz(sf_b64) == "Petek & Arı", sf.url_çöz(sf.url_kodla("İstanbul 2026")), sf.vigenere_çöz(sf_vig, "Petek"))

# 20. csv_araclari
işlev _csv_filtre(satir)
    döndür sayı(satir["puan"]) >= 80.0
csv_t = csv.tablo_çöz("ad,sehir,puan\n\"Yılmaz, Ali\",Ankara,95\nEce,Ankara,70\nCan,İzmir,85")
csv_s = csv_t.süz(_csv_filtre).sırala_sütun("puan", sayısal: doğru, ters: doğru)
yaz("csv:", csv_s.satır_sayısı(), csv_s.al(0, "ad"), csv_t.sayım_grupla("sehir")["Ankara"], csv_t.toplam_grupla("sehir", "puan")["Ankara"])

# 21. json_araclari
js_kok = js.json_ayrıştır("{{\"sehir\":\"İstanbul\",\"puanlar\":[10,20],\"bos\":{{}}}}")
yaz("json:", js.yol_al(js_kok, "sehir").metin_al(), js.yol_al(js_kok, "puanlar.1").tam_al(), js.json_yaz(js_kok, doğru, -1, ",", ":"), js.json_yaz(js_kok, yanlış, 0))
yaz("json sayı:", js.json_ayrıştır("0.3").sayı_al() == 0.3, js.json_ayrıştır("-123.456").sayı_al() == -123.456, js.json_ayrıştır("1.5e-7").sayı_al() == 0.00000015, js.json_yaz(js_kok, öğe_ayracı: ","))

# 22. desen_esleme
de_d = de.derle("^export\\s+(const|function)\\s+(\\w+)", doğru)
de_src = "export const A = 1;\nexport function f() {{}}"
yaz("desen:", de_d.tüm_grupları_bul(de_src), de_d.değiştir("\\1 \\2", de_src), de.tümünü_bul("<.*?>", "<a><b>"))
yaz("desen boş eşleşme:", de.değiştir("^|,", "<\\0>", ",a,b"), de.tümünü_bul("\\b|\\w+", "ab"))

# 23. goruntu_olcum
go_a = [100, 120, 140, 255, 50, 60, 70, 255]
go_b = [101, 120, 139, 255, 50, 61, 70, 255]
yaz("goruntu:", yuvarla(go.mse_piksel(go_a, go_b, 2, 1), 4), yuvarla(go.psnr_piksel(go_a, go_b, 2, 1), 2), yuvarla(go.ssim_piksel(go_a, go_b, 2, 1, 4, 4, doğru), 6))

# 24. goruntu_isleme
gi_g = gi.görüntü(3, 2, 3, [255, 255, 255, 200, 40, 20, 255, 255, 255, 180, 60, 30, 90, 30, 10, 255, 255, 255])
gi_b = gi.yeniden_boyutla(gi_g, 5, 3)
gi_s = gi.beyaz_zemini_kaldır(gi_g)
yaz("goruntu isleme:", gi_b.veri[0 : 6], gi.gri_yap(gi_g).veri, gi_s.genişlik, gi_s.yükseklik, gi_s.piksel(1, 0), gi.sınır_kutusu(gi_s))
gi_t = gi.dolu_görüntü(4, 3, [10, 20, 30, 0])
gi.üstüne_koy(gi_t, gi_s, 1, 0)
gi.yapıştır(gi_t, gi_s, 2, 2)
yaz("goruntu dondurme:", gi.açıyla_döndür(gi_g, 20).veri, gi.çeyrek_döndür(gi_g).veri[0 : 6], gi.yatay_çevir(gi_t).piksel(0, 2), gi.dikey_çevir(gi_t).piksel(2, 0))
yaz("goruntu bulanik:", gi.bulanıklaştır(gi_g, 0.7).veri, gi.parlaklık_ayarla(gi_g, 1.25).veri[3 : 6], gi.doygunluk_ayarla(gi_g, 0.4).veri[3 : 6])

# 25. sikistirma
sk_ham = baytlar("Petek sıkıştırma doğrulaması! " * 6)
sk_z = sk.sıkıştır(sk_ham, 6, "zlib")
sk_g = sk.sıkıştır(sk_ham, 6, "gzip")
sk_h = sk.sıkıştır(sk_ham, 6, "ham")
yaz("sikistirma:", sk.adler32(baytlar("Wikipedia")), uzunluk(sk_z), sf.crc32_bayt(sk_z), sf.crc32_bayt(sk_g), sk.aç(sk_z) == sk_ham, sk.aç(sk_g) == sk_ham, sk.aç(sk_h, "ham") == sk_ham)

# 26. png
pg_kod = pg.png_kodla(gi_s, 6, {"yazar": "Petek", "not": "Türkçe"})
pg_geri = pg.png_çöz(pg_kod)
pg_b = pg.png_bilgi(pg_kod)
yaz("png:", uzunluk(pg_kod), sf.crc32_bayt(pg_kod), pg_geri.genişlik, pg_geri.yükseklik, pg_geri.kanal, pg_geri.veri == gi_s.veri, pg_b.bit_derinliği, pg_b.renk_türü, pg_b.geçişli, pg_b.metinler["yazar"], pg_b.metinler["not"])

# 27. fourier
fr_s = fr.fourier([1, 2, 3, 4, 5, 6, 7], [0, 1, 0, -1, 0, 1, 0])
yaz("fourier:", eşle(fr_s[0], v => yuvarla(v, 9)), eşle(fr_s[1], v => yuvarla(v, 9)))
yaz("fourier evrisim:", eşle(fr.evrişim([1, 2, 3], [0.5, -1, 4, 2]), v => yuvarla(v, 9)), eşle(fr.yeniden_örnekle([0, 1, 4, 2, 1], 8), v => yuvarla(v, 9)))

# 28. ses_isleme
si_s = si.sinüs_dalgası(500, 0.45, 4000, 0.1)
si_g = si.yükseklik_kazancı(si_s, -16.0, -1.0)
si_y = si.kazanç_uygula(si_s, si_g)
si_b = si.wav_kodla(si_y, "s24")
yaz("ses:", yuvarla(si.ses_yüksekliği(si_s), 6), yuvarla(si_g, 6), yuvarla(si.tepe_db(si_y), 6), uzunluk(si_b), sf.crc32_bayt(si_b), si.wav_çöz(si_b).örnek_sayısı())
si_d = si.döngü_kur(si_s, 400, 1203, 100, 5)
yaz("ses dongu:", si_d.kayma, si_d.ses.örnek_sayısı(), yuvarla(si.sarma_oranı(si_d.ses), 6), yuvarla(si.dikiş_hatası(si_d.ses)[1], 6), sf.crc32_bayt(si.wav_kodla(si.döngüyü_esnet(si_d.ses, 810), "s16")))

# 29. yol_araclari
yaz("yol:", yl.yol_birleştir(["proje", "alt", "../rapor.md"]), yl.uzantı_değiştir("a/not.md", "html"), yl.göreli_yol("/a/b/c.txt", "/a/x"), yl.altında_mı("/var/www/../etc", "/var/www"), yl.kalıp_eşle("a/b/ana.bal", "**/*.bal"))

# 30. ayar_dosyasi
ay_ini = ay.ini_çöz("[sunucu]\nkapi = 8080\netkin = evet\netiketler = web, api\n")
ay_env = ay.env_çöz("AD=petek\nURL=\"https://${{AD}}.dev/${{MOD:-canli}}\"\n")
yaz("ayar:", ay_ini.tam_al("sunucu", "kapi"), ay_ini.mantık_al("sunucu", "etkin"), ay_ini.liste_al("sunucu", "etiketler"), ay_env["URL"])

# 31. url_araclari
ua_u = ua.url_ayrıştır("HTTPS://API.ORNEK.COM:8443/v1/ara?q=t%C3%BCrk%C3%A7e+bal&s=2#ust")
ua_r = ua.Yönlendirici()
ua_r.get("/urun/:id", "detay")
ua_r.get("/dosya/*yol", "indir")
ua_e = ua_r.eşle("GET", "/urun/42")
yaz("url:", ua_u.köken(), ua_u.sorgu_sözlük()["q"], ua.url_birleştir("https://ornek.com/a/b/c", "../d"), ua_e.bulundu, ua_e.ad, ua_e.parametreler["id"])

# 32. zip
zp_a = zp.ZipArşiv()
zp_a.açıklama = "Doğrulama"
zp_a.ekle_metin("belgeler/not.txt", "Petek ZIP testi! " * 6)
zp_a.ekle_bayt("veri.bin", [10, 20, 30, 40], düzey: 0)
zp_bayt = zp_a.kodla()
zp_geri = zp.zip_çöz(zp_bayt)
yaz("zip:", uzunluk(zp_bayt), sf.crc32_bayt(zp_bayt), zp_geri.listele(), zp_geri.oku_metin("belgeler/not.txt") == "Petek ZIP testi! " * 6, zp_geri.oku_bayt("veri.bin"))

# 33. metin_farki
mf_eski = "bir\niki\nüç\ndört\n"
mf_yeni = "bir\nİKİ\nüç\nbeş\n"
mf_yama = mf.birleşik_fark(mf_eski, mf_yeni, bağlam: 1)
yaz("fark:", yuvarla(mf.benzerlik_oranı(mf_eski, mf_yeni), 4), mf.yama_uygula(mf_eski, mf_yama) == mf_yeni)

# 34. markdown
md_b = md.belge_çöz("# Başlık\n\n**Kalın** ve [bağlantı](https://petek.dev) ve [x](javascript:alert(1)).\n")
yaz("markdown:", md_b.başlıklar[0].kimlik, uzunluk(md_b.bağlantılar), sf.crc32(md_b.html), değil içerir_mi(md_b.html, "javascript:"))

# 35. svg_cizim
svg_c = svg.çubuk_grafik(["Oca", "Şub", "Mar"], [10, 25, 18], başlık: "Özet")
svg_p = svg.pasta_grafik(["A", "B"], [70, 30])
yaz("svg:", uzunluk(svg_c), sf.crc32(svg_c), uzunluk(svg_p), sf.crc32(svg_p))
