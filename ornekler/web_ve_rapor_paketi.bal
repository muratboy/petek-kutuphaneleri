# Web, belge, fark, grafik ve ZIP paketleme akışını birleştiren uçtan uca örnek
# Kullanılan kütüphaneler: yol_araclari, ayar_dosyasi, url_araclari, markdown, svg_cizim, metin_farki, zip, sifreleme

kullan "yol_araclari" yl olarak
kullan "ayar_dosyasi" ay olarak
kullan "url_araclari" ua olarak
kullan "markdown" md olarak
kullan "svg_cizim" svg olarak
kullan "metin_farki" mf olarak
kullan "zip" zp olarak
kullan "sifreleme" sf olarak

# 1. Yapılandırma (.ini + .env)
ini_metni = "[site]\nad = Petek Rapor Merkezi\ntaban_url = https://rapor.ornek.com/v1/\n[yayin]\nkapi = 8080\netiketler = ozet, grafik, arsiv\n"
ayarlar = ay.ini_çöz(ini_metni)
env = ay.env_çöz("ORTAM=uretim\nSURUM=2.1\nHEDEF=\"paket-${{ORTAM}}-v$SURUM.zip\"\n")

# 2. URL birleştirme ve HTTP yönlendirici
yayin_url = ua.url_birleştir(ayarlar.al("site", "taban_url"), "raporlar/2026?dil=tr&bicim=html")
ayrik = ua.url_ayrıştır(yayin_url)
rota = ua.Yönlendirici()
rota.get("/v1/raporlar/:yil", "rapor_goster")
es = rota.eşle("GET", ayrik.yol)

# 3. Markdown belge + SVG veri grafiği
md_eski = "# Rapor\n\n- Toplam: 120\n- Durum: Taslak\n"
md_yeni = "# Rapor\n\n- Toplam: 185\n- Durum: Yayında\n- Kaynak: [Petek](https://petek.dev)\n"
belge = md.belge_çöz(md_yeni)
grafik = svg.çubuk_grafik(["Oca", "Şub", "Mar"], [120, 150, 185], başlık: "Çeyrek Özeti")
yama = mf.birleşik_fark(md_eski, md_yeni, eski_ad: "rapor_v1.md", yeni_ad: "rapor_v2.md")

# 4. Yol güvenliği ve ZIP sürüm paketi oluşturma
dosya_yolu = yl.yol_birleştir(["raporlar", "2026", "index.html"])
guvenli = yl.altında_mı(dosya_yolu, "raporlar")

arsiv = zp.ZipArşiv()
arsiv.açıklama = ayarlar.al("site", "ad")
arsiv.ekle_metin(dosya_yolu, belge.html)
arsiv.ekle_metin(yl.uzantı_değiştir(dosya_yolu, "svg"), grafik)
arsiv.ekle_metin("degisiklikler.diff", yama)
paket = arsiv.kodla()
geri = zp.zip_çöz(paket)

yaz("Paket:", env["HEDEF"], "| Rota:", es.ad, es.parametreler["yil"], "| Güvenli:", guvenli)
yaz("Yama doğrulama:", mf.yama_uygula(md_eski, geri.oku_metin("degisiklikler.diff")) == md_yeni)
yaz("ZIP girdileri:", geri.listele(), "| Boyut:", uzunluk(paket), "bayt | CRC32:", sf.crc32_bayt(paket))
