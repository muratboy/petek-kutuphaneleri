kullan "url_araclari" ua olarak

işlev _hata_verir_mi(is)
    dene
        is()
    yakala h
        doğrula(değil içerir_mi(h, "Beklenmeyen iç hata"), "İç hata olmamalı: " + h)
        döndür doğru
    döndür yanlış

işlev test_url_ayristir_ve_kur()
    u = ua.url_ayrıştır("HTTPS://ali:sifre%21@API.ORNEK.COM:8443/v1/urunler?ara=t%C3%BCrk%C3%A7e+bal&sayfa=2#sonuc")
    doğrula(u.şema == "https", "Şema ASCII küçük harfe inmeli.")
    doğrula(u.kullanıcı == "ali" ve u.parola == "sifre!", "Kullanıcı bilgisi yüzde çözmeli.")
    doğrula(u.sunucu == "api.ornek.com", "Sunucu ASCII küçük harfe inmeli (I -> i).")
    doğrula(u.kapı == 8443 ve u.etkin_kapı() == 8443, "Kapı okunmalı.")
    doğrula(u.yol == "/v1/urunler", "Yol ayrıştırılmalı.")
    doğrula(u.parça == "sonuc", "Parça ayrıştırılmalı.")
    doğrula(u.köken() == "https://api.ornek.com:8443", "Köken kapıyı korumalı.")
    s = u.sorgu_sözlük()
    doğrula(s["ara"] == "türkçe bal" ve s["sayfa"] == "2", "Sorgu parametreleri çözülmeli.")

    u_vars = ua.url_ayrıştır("https://ornek.com:443/giris")
    doğrula(u_vars.köken() == "https://ornek.com", "Varsayılan kapı kökende gizlenmeli.")
    doğrula(ua.url_ayrıştır("http://ornek.com").etkin_kapı() == 80, "HTTP varsayılan kapısı 80 olmalı.")

    u6 = ua.url_ayrıştır("http://[::1]:8080/test")
    doğrula(u6.sunucu == "[::1]" ve u6.kapı == 8080 ve u6.metne() == "http://[::1]:8080/test", "IPv6 gidiş-dönüş çalışmalı.")

    kurulu = ua.url_kur(şema: "HTTPS", sunucu: "ORNEK.COM", yol: "/api", sorgu: "x=1", parça: "ust")
    doğrula(kurulu == "https://ornek.com/api?x=1#ust", "url_kur düzgün biçimlemeli.")

    doğrula(_hata_verir_mi(() => ua.url_ayrıştır("http://ornek.com:99999/a")), "65535 üstü kapı reddedilmeli.")
    doğrula(_hata_verir_mi(() => ua.url_ayrıştır("http://ornek.com:abc/a")), "Sayısal olmayan kapı reddedilmeli.")
    doğrula(_hata_verir_mi(() => ua.url_ayrıştır("http://[::1/a")), "Kapanmamış IPv6 reddedilmeli.")

işlev test_url_birlestir_rfc3986()
    taban = "https://ornek.com/a/b/c/d;p?q=1"
    doğrula(ua.url_birleştir(taban, "g") == "https://ornek.com/a/b/c/g", "Göreli dosya çözülmeli.")
    doğrula(ua.url_birleştir(taban, "./g") == "https://ornek.com/a/b/c/g", "./ çözülmeli.")
    doğrula(ua.url_birleştir(taban, "../g") == "https://ornek.com/a/b/g", "../ çözülmeli.")
    doğrula(ua.url_birleştir(taban, "../../g") == "https://ornek.com/a/g", "../../ çözülmeli.")
    doğrula(ua.url_birleştir(taban, "/kok") == "https://ornek.com/kok", "Kök göreli yol çözülmeli.")
    doğrula(ua.url_birleştir(taban, "?y=2") == "https://ornek.com/a/b/c/d;p?y=2", "Sorgu değişimi çözülmeli.")
    doğrula(ua.url_birleştir(taban, "#bolum") == "https://ornek.com/a/b/c/d;p?q=1#bolum", "Parça tabanı korumalı.")
    doğrula(ua.url_birleştir(taban, "//baska.com/x") == "https://baska.com/x", "Şema-göreli yetki çözülmeli.")
    doğrula(ua.url_birleştir(taban, "http://yeni.org/z") == "http://yeni.org/z", "Tam URL tabanı değiştirmeli.")

işlev test_sorgu_ve_cerezler()
    coklu = ua.sorgu_tüm_değerler("?etiket=a&etiket=b&bos=")
    doğrula(coklu["etiket"] == ["a", "b"] ve coklu["bos"] == [""], "Çoklu anahtarlar listelenmeli.")
    q = ua.sorgu_kur({"b": "2", "a": "merhaba dünya"})
    doğrula(q == "a=merhaba%20d%C3%BCnya&b=2", "sorgu_kur sıralı ve yüzde kodlamalı olmalı.")
    doğrula(ua.sorgu_sözlük(q)["a"] == "merhaba dünya", "Sorgu gidiş-dönüş tutmalı.")

    c = ua.çerez_çöz("oturum=abc123; tema=\"koyu\"; dil=tr")
    doğrula(c["oturum"] == "abc123" ve c["tema"] == "koyu" ve c["dil"] == "tr", "Çerezler çözülmeli.")
    sc = ua.çerez_başlığı("oturum", "xyz", yol: "/", en_çok_yaş: 3600, sadece_http: doğru, güvenli: doğru, aynı_site: "Strict")
    doğrula(sc == "oturum=xyz; Path=/; Max-Age=3600; HttpOnly; Secure; SameSite=Strict", "Set-Cookie başlığı standart olmalı.")
    doğrula(_hata_verir_mi(() => ua.çerez_başlığı("ad", "x\r\nSet-Cookie: kotu=1")), "CRLF enjeksiyonu engellenmeli.")

işlev test_yonlendirici()
    r = ua.Yönlendirici()
    r.get("/", "ana_sayfa")
    r.get("/kullanicilar/:id", "kullanici_detay")
    r.post("/kullanicilar/:id", "kullanici_guncelle")
    r.get("/dosyalar/*yol", "dosya_indir")
    r.ekle("*", "/saglik", "saglik")

    e1 = r.eşle("get", "/kullanicilar/ali%20veli?detay=1")
    doğrula(e1.bulundu ve e1.ad == "kullanici_detay" ve e1.parametreler["id"] == "ali veli", "Parametreli rota çözülmeli.")

    e2 = r.eşle("GET", "/dosyalar/resimler/2026/logo.png")
    doğrula(e2.bulundu ve e2.ad == "dosya_indir" ve e2.parametreler["yol"] == "resimler/2026/logo.png", "Joker kalıntı eşleşmeli.")

    e3 = r.eşle("DELETE", "/kullanicilar/42")
    doğrula(değil e3.bulundu ve e3.izinli_yöntemler == ["GET", "POST"], "405 için izinli yöntemler bildirilmeli.")

    e4 = r.eşle("POST", "/saglik/")
    doğrula(e4.bulundu ve e4.ad == "saglik", "Joker yöntem ve sondaki '/' eşleşmeli.")

    doğrula(_hata_verir_mi(() => r.get("egiksiz", "h")), "'/' ile başlamayan rota reddedilmeli.")
    doğrula(_hata_verir_mi(() => r.get("/*ortada/son", "h")), "Ortadaki joker reddedilmeli.")
