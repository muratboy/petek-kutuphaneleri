# zip — Saf .bal PKWARE ZIP arşiv okuyucu ve yazıcı (STORE + DEFLATE, UTF-8, yol kaçışı ve zip-bombası korumalı)

kullan "sikistirma" sk olarak
kullan "sifreleme" sf olarak

sabit _IMZA_YEREL = 67324752        # 0x04034b50 (PK\x03\x04)
sabit _IMZA_MERKEZ = 33639248       # 0x02014b50 (PK\x01\x02)
sabit _IMZA_EOCD = 101010256        # 0x06054b50 (PK\x05\x06)
sabit _BAYRAK_SIFRELI = 1           # bit 0
sabit _BAYRAK_UTF8 = 2048           # bit 11
sabit _YONTEM_DEPOLA = 0            # STORE
sabit _YONTEM_DEFLATE = 8           # DEFLATE
sabit _VARSAYILAN_EN_COK = 67108864 # 64 MiB

# --- Küçük Uçlu (Little-Endian) Bayt Okuma / Yazma ---

işlev _u16_oku(b, p)
    döndür b[p] + b[p + 1] * 256

işlev _u32_oku(b, p)
    döndür b[p] + b[p + 1] * 256 + b[p + 2] * 65536 + b[p + 3] * 16777216

işlev _u16_ekle(hedef, v)
    hedef.ekle(bit_ve(v, 255))
    hedef.ekle(bit_ve(sağa_kaydır(v, 8), 255))

işlev _u32_ekle(hedef, v)
    hedef.ekle(bit_ve(v, 255))
    hedef.ekle(bit_ve(sağa_kaydır(v, 8), 255))
    hedef.ekle(bit_ve(sağa_kaydır(v, 16), 255))
    hedef.ekle(bit_ve(sağa_kaydır(v, 24), 255))

işlev _bayt_ekle(hedef, kaynak)
    her x içinde kaynak
        hedef.ekle(x)

işlev _bayt_denetle(veri)
    değişken n = uzunluk(veri)
    değişken i = 0
    iken i < n
        değişken b = veri[i]
        eğer b < 0 veya b > 255 ise
            hata_fırlat("Bayt değeri 0 ile 255 arasında olmalı ({i}. konumda {b} verildi).")
        i += 1

# --- DOS Tarih / Saat Kodlama ---

işlev _dos_zaman_kodla(tarih)
    eğer uzunluk(tarih) != 6 ise
        hata_fırlat("ZIP tarihi 6 öğeli [yıl, ay, gün, saat, dakika, saniye] listesi olmalı.")
    değişken yil = tarih[0]
    değişken ay = tarih[1]
    değişken gun = tarih[2]
    değişken saat = tarih[3]
    değişken dak = tarih[4]
    değişken san = tarih[5]
    eğer yil < 1980 veya yil > 2107 veya ay < 1 veya ay > 12 veya gun < 1 veya gun > 31 veya saat < 0 veya saat > 23 veya dak < 0 veya dak > 59 veya san < 0 veya san > 59 ise
        hata_fırlat("Geçersiz DOS tarih/saat değeri.")
    değişken dz = bit_veya(bit_veya(sola_kaydır(saat, 11), sola_kaydır(dak, 5)), san // 2)
    değişken dt = bit_veya(bit_veya(sola_kaydır(yil - 1980, 9), sola_kaydır(ay, 5)), gun)
    döndür [dz, dt]

işlev _dos_zaman_coz(dz, dt)
    değişken yil = sağa_kaydır(dt, 9) + 1980
    değişken ay = bit_ve(sağa_kaydır(dt, 5), 15)
    değişken gun = bit_ve(dt, 31)
    değişken saat = sağa_kaydır(dz, 11)
    değişken dak = bit_ve(sağa_kaydır(dz, 5), 63)
    değişken san = bit_ve(dz, 31) * 2
    eğer ay == 0 ise
        ay = 1
    eğer gun == 0 ise
        gun = 1
    döndür [yil, ay, gun, saat, dak, san]

# --- Yol Güvenliği ---

işlev _girdi_adi_temizle(ad, klasor_mu)
    eğer uzunluk(ad) == 0 ise
        hata_fırlat("ZIP girdi adı boş olamaz.")
    eğer 0 baytlar(ad) içinde ise
        hata_fırlat("ZIP girdi adında NUL karakteri olamaz.")
    değişken temiz = değiştir(ad, "\\", "/")
    eğer başlar_mı(temiz, "/") ise
        hata_fırlat("ZIP girdi adı mutlak yol olamaz: " + ad)
    eğer uzunluk(temiz) >= 2 ve temiz[1] == ":" ise
        hata_fırlat("ZIP girdi adı sürücü öneki içeremez: " + ad)
    değişken parcalar = []
    her p içinde böl(temiz, "/")
        eğer p == "" veya p == "." ise
            devam
        eğer p == ".." ise
            hata_fırlat("ZIP girdi adı üst dizin ('..') içeremez: " + ad)
        parcalar.ekle(p)
    eğer uzunluk(parcalar) == 0 ise
        hata_fırlat("Geçersiz ZIP girdi adı: " + ad)
    değişken birlesik = birleştir(parcalar, "/")
    eğer klasor_mu ise
        döndür birlesik + "/"
    döndür birlesik

işlev _cikarma_yolu_guvenli_mi(ad)
    eğer uzunluk(ad) == 0 veya (0 baytlar(ad) içinde) ise
        döndür yanlış
    değişken temiz = değiştir(ad, "\\", "/")
    eğer başlar_mı(temiz, "/") ise
        döndür yanlış
    eğer uzunluk(temiz) >= 2 ve temiz[1] == ":" ise
        döndür yanlış
    her p içinde böl(temiz, "/")
        eğer p == ".." ise
            döndür yanlış
    döndür doğru

# --- Veri Yapıları ---

kalıp ZipGirdi
    ad = ""
    klasör_mü = yanlış
    yöntem = 0
    crc32 = 0
    sıkıştırılmış_boyut = 0
    gerçek_boyut = 0
    tarih = [2026, 1, 1, 0, 0, 0]
    açıklama = ""
    _sikistirilmis = []

işlev _dizin_adi_zip(yol)
    değişken i = uzunluk(yol) - 1
    iken i >= 0
        eğer yol[i] == "/" ise
            döndür yol[:i]
        i -= 1
    döndür ""

kalıp ZipArşiv
    _sira = []
    _girdiler = {}
    açıklama = ""

    işlev ekle_bayt(ad, veri, düzey = 6, tarih = [2026, 1, 1, 0, 0, 0], açıklama = "")
        eğer düzey < 0 veya düzey > 9 ise
            hata_fırlat("Sıkıştırma düzeyi 0 ile 9 arasında olmalı.")
        _bayt_denetle(veri)
        _dos_zaman_kodla(tarih)
        değişken temiz_ad = _girdi_adi_temizle(ad, yanlış)
        değişken gercek_boy = uzunluk(veri)
        değişken crc = sf.crc32_bayt_sayı(veri)
        değişken yontem = _YONTEM_DEPOLA
        değişken paket = veri[:]
        eğer düzey > 0 ve gercek_boy > 0 ise
            değişken sik = sk.sıkıştır(veri, düzey, "ham")
            eğer uzunluk(sik) < gercek_boy ise
                yontem = _YONTEM_DEFLATE
                paket = sik
        değişken girdi = ZipGirdi(
            ad: temiz_ad,
            klasör_mü: yanlış,
            yöntem: yontem,
            crc32: crc,
            sıkıştırılmış_boyut: uzunluk(paket),
            gerçek_boyut: gercek_boy,
            tarih: tarih[:],
            açıklama: açıklama,
            _sikistirilmis: paket
        )
        eğer değil (temiz_ad bu._girdiler içinde) ise
            bu._sira.ekle(temiz_ad)
        bu._girdiler[temiz_ad] = girdi

    işlev ekle_metin(ad, metin_deger, düzey = 6, tarih = [2026, 1, 1, 0, 0, 0], açıklama = "")
        bu.ekle_bayt(ad, baytlar(metin_deger), düzey, tarih, açıklama)

    işlev ekle_klasör(ad, tarih = [2026, 1, 1, 0, 0, 0])
        _dos_zaman_kodla(tarih)
        değişken temiz_ad = _girdi_adi_temizle(ad, doğru)
        değişken girdi = ZipGirdi(
            ad: temiz_ad,
            klasör_mü: doğru,
            yöntem: _YONTEM_DEPOLA,
            crc32: 0,
            sıkıştırılmış_boyut: 0,
            gerçek_boyut: 0,
            tarih: tarih[:],
            açıklama: "",
            _sikistirilmis: []
        )
        eğer değil (temiz_ad bu._girdiler içinde) ise
            bu._sira.ekle(temiz_ad)
        bu._girdiler[temiz_ad] = girdi

    işlev listele()
        döndür bu._sira[:]

    işlev girdiler()
        değişken sonuc = []
        her ad içinde bu._sira
            sonuc.ekle(bu._girdiler[ad])
        döndür sonuc

    işlev var_mı(ad)
        döndür ad bu._girdiler içinde

    işlev bilgi_al(ad)
        eğer değil (ad bu._girdiler içinde) ise
            hata_fırlat("ZIP arşivinde bulunamadı: " + ad)
        döndür bu._girdiler[ad]

    işlev sil(ad)
        eğer değil (ad bu._girdiler içinde) ise
            döndür yanlış
        değişken yeni_sira = []
        değişken yeni_soz = {}
        her k içinde bu._sira
            eğer k != ad ise
                yeni_sira.ekle(k)
                yeni_soz[k] = bu._girdiler[k]
        bu._sira = yeni_sira
        bu._girdiler = yeni_soz
        döndür doğru

    işlev oku_bayt(ad, en_çok = _VARSAYILAN_EN_COK)
        değişken g = bu.bilgi_al(ad)
        eğer g.klasör_mü ise
            döndür []
        eğer g.gerçek_boyut > en_çok ise
            hata_fırlat("ZIP girdisi izin verilen boyut sınırını aşıyor: " + ad)
        değişken acik = []
        eğer g.yöntem == _YONTEM_DEPOLA ise
            acik = g._sikistirilmis[:]
        değilse eğer g.yöntem == _YONTEM_DEFLATE ise
            acik = sk.aç(g._sikistirilmis, "ham", en_çok)
        değilse
            hata_fırlat("Desteklenmeyen ZIP sıkıştırma yöntemi: {g.yöntem}")
        eğer uzunluk(acik) != g.gerçek_boyut ise
            hata_fırlat("ZIP girdi boyutu uyuşmuyor: " + ad)
        eğer sf.crc32_bayt_sayı(acik) != g.crc32 ise
            hata_fırlat("ZIP girdi CRC32 sağlama kodu uyuşmuyor: " + ad)
        döndür acik

    işlev oku_metin(ad, en_çok = _VARSAYILAN_EN_COK)
        döndür bayttan_metin(bu.oku_bayt(ad, en_çok))

    işlev kodla()
        değişken cikti = []
        değişken merkez = []
        değişken adet = uzunluk(bu._sira)
        eğer adet > 65535 ise
            hata_fırlat("Standart ZIP en fazla 65535 girdi destekler.")

        her ad içinde bu._sira
            değişken g = bu._girdiler[ad]
            değişken yerel_konum = uzunluk(cikti)
            değişken ad_bayt = baytlar(g.ad)
            değişken acik_bayt = baytlar(g.açıklama)
            değişken dos = _dos_zaman_kodla(g.tarih)
            değişken surum = g.yöntem == _YONTEM_DEFLATE ise 20 yoksa 10

            # Yerel Dosya Başlığı (30 bayt + ad + sıkıştırılmış veri)
            _u32_ekle(cikti, _IMZA_YEREL)
            _u16_ekle(cikti, surum)
            _u16_ekle(cikti, _BAYRAK_UTF8)
            _u16_ekle(cikti, g.yöntem)
            _u16_ekle(cikti, dos[0])
            _u16_ekle(cikti, dos[1])
            _u32_ekle(cikti, g.crc32)
            _u32_ekle(cikti, g.sıkıştırılmış_boyut)
            _u32_ekle(cikti, g.gerçek_boyut)
            _u16_ekle(cikti, uzunluk(ad_bayt))
            _u16_ekle(cikti, 0)
            _bayt_ekle(cikti, ad_bayt)
            _bayt_ekle(cikti, g._sikistirilmis)

            # Merkez Dizin Başlığı (46 bayt + ad + açıklama)
            _u32_ekle(merkez, _IMZA_MERKEZ)
            _u16_ekle(merkez, 788)          # Unix (3) + sürüm 2.0 (20)
            _u16_ekle(merkez, surum)
            _u16_ekle(merkez, _BAYRAK_UTF8)
            _u16_ekle(merkez, g.yöntem)
            _u16_ekle(merkez, dos[0])
            _u16_ekle(merkez, dos[1])
            _u32_ekle(merkez, g.crc32)
            _u32_ekle(merkez, g.sıkıştırılmış_boyut)
            _u32_ekle(merkez, g.gerçek_boyut)
            _u16_ekle(merkez, uzunluk(ad_bayt))
            _u16_ekle(merkez, 0)            # ek alan uzunluğu
            _u16_ekle(merkez, uzunluk(acik_bayt))
            _u16_ekle(merkez, 0)            # disk no
            _u16_ekle(merkez, 0)            # iç öznitelik
            değişken dis_oz = g.klasör_mü ise 1106051088 yoksa 2175008768
            _u32_ekle(merkez, dis_oz)       # Unix izinleri (0755 / 0644)
            _u32_ekle(merkez, yerel_konum)
            _bayt_ekle(merkez, ad_bayt)
            _bayt_ekle(merkez, acik_bayt)

        değişken merkez_konum = uzunluk(cikti)
        değişken merkez_boyut = uzunluk(merkez)
        _bayt_ekle(cikti, merkez)

        # Merkez Dizin Sonu (EOCD, 22 bayt + arşiv açıklaması)
        değişken arsiv_acik = baytlar(bu.açıklama)
        _u32_ekle(cikti, _IMZA_EOCD)
        _u16_ekle(cikti, 0)
        _u16_ekle(cikti, 0)
        _u16_ekle(cikti, adet)
        _u16_ekle(cikti, adet)
        _u32_ekle(cikti, merkez_boyut)
        _u32_ekle(cikti, merkez_konum)
        _u16_ekle(cikti, uzunluk(arsiv_acik))
        _bayt_ekle(cikti, arsiv_acik)
        döndür cikti

    işlev dosyaya_yaz(yol)
        değişken baytlar_ = bu.kodla()
        değişken gecici = yol + ".gecici." + metin(taban(zaman_damgası() * 1000000))
        dene
            dosya_bayt_yaz(gecici, baytlar_)
            dosya_taşı(gecici, yol)
        yakala h
            eğer dosya_var_mı(gecici) ise
                dene
                    dosya_sil(gecici)
                yakala _
                    boş
            hata_fırlat(h)

    işlev çıkar(hedef_klasör, en_çok = _VARSAYILAN_EN_COK)
        klasör_oluştur(hedef_klasör)
        değişken toplam = 0
        değişken cikanlar = []
        her ad içinde bu._sira
            eğer değil _cikarma_yolu_guvenli_mi(ad) ise
                hata_fırlat("Güvensiz ZIP çıkarma yolu reddedildi: " + ad)
            değişken g = bu._girdiler[ad]
            değişken hedef = biter_mi(hedef_klasör, "/") ise hedef_klasör + ad yoksa hedef_klasör + "/" + ad
            eğer g.klasör_mü ise
                klasör_oluştur(hedef)
            değilse
                değişken ust = _dizin_adi_zip(hedef)
                eğer uzunluk(ust) > 0 ise
                    klasör_oluştur(ust)
                değişken kalan = en_çok - toplam
                eğer kalan < 0 ise
                    hata_fırlat("Toplam ZIP çıkarma boyutu sınırı aşıldı.")
                değişken veri = bu.oku_bayt(ad, kalan)
                toplam += uzunluk(veri)
                dosya_bayt_yaz(hedef, veri)
                cikanlar.ekle(hedef)
        döndür cikanlar

# --- ZIP Çözme ---

işlev _eocd_bul(veri)
    değişken n = uzunluk(veri)
    eğer n < 22 ise
        hata_fırlat("Geçersiz ZIP verisi: dosya çok kısa.")
    değişken alt_sinir = n - 65557
    eğer alt_sinir < 0 ise
        alt_sinir = 0
    değişken i = n - 22
    iken i >= alt_sinir
        eğer veri[i] == 80 ve veri[i + 1] == 75 ve veri[i + 2] == 5 ve veri[i + 3] == 6 ise
            değişken acik_uz = _u16_oku(veri, i + 20)
            eğer i + 22 + acik_uz == n ise
                döndür i
        i -= 1
    hata_fırlat("Geçersiz ZIP verisi: merkez dizin sonu (EOCD) bulunamadı.")
    döndür -1

işlev zip_çöz(veri)
    _bayt_denetle(veri)
    değişken n = uzunluk(veri)
    değişken eocd = _eocd_bul(veri)
    değişken disk_no = _u16_oku(veri, eocd + 4)
    değişken cd_disk = _u16_oku(veri, eocd + 6)
    eğer disk_no != 0 veya cd_disk != 0 ise
        hata_fırlat("Çok diskli ZIP arşivleri desteklenmiyor.")
    değişken girdi_sayisi = _u16_oku(veri, eocd + 10)
    değişken cd_boyut = _u32_oku(veri, eocd + 12)
    değişken cd_konum = _u32_oku(veri, eocd + 16)
    değişken arsiv_acik_uz = _u16_oku(veri, eocd + 20)
    eğer cd_konum + cd_boyut > eocd ise
        hata_fırlat("Bozuk ZIP: merkez dizin sınır dışı.")

    değişken arsiv = ZipArşiv()
    eğer arsiv_acik_uz > 0 ise
        arsiv.açıklama = bayttan_metin(veri[eocd + 22 : eocd + 22 + arsiv_acik_uz])

    değişken p = cd_konum
    değişken cd_son = cd_konum + cd_boyut
    değişken idx = 0
    iken idx < girdi_sayisi
        eğer p + 46 > cd_son ise
            hata_fırlat("Bozuk ZIP: merkez dizin başlığı yarım.")
        eğer _u32_oku(veri, p) != _IMZA_MERKEZ ise
            hata_fırlat("Bozuk ZIP: merkez dizin başlık imzası geçersiz.")
        değişken bayrak = _u16_oku(veri, p + 8)
        eğer bit_ve(bayrak, _BAYRAK_SIFRELI) != 0 ise
            hata_fırlat("Şifreli ZIP girdisi desteklenmiyor.")
        değişken yontem = _u16_oku(veri, p + 10)
        eğer yontem != _YONTEM_DEPOLA ve yontem != _YONTEM_DEFLATE ise
            hata_fırlat("Desteklenmeyen ZIP sıkıştırma yöntemi: {yontem}")
        değişken dos_z = _u16_oku(veri, p + 12)
        değişken dos_t = _u16_oku(veri, p + 14)
        değişken crc = _u32_oku(veri, p + 16)
        değişken sik_boy = _u32_oku(veri, p + 20)
        değişken ger_boy = _u32_oku(veri, p + 24)
        değişken ad_uz = _u16_oku(veri, p + 28)
        değişken ek_uz = _u16_oku(veri, p + 30)
        değişken acik_uz = _u16_oku(veri, p + 32)
        değişken yerel_konum = _u32_oku(veri, p + 42)

        eğer p + 46 + ad_uz + ek_uz + acik_uz > cd_son ise
            hata_fırlat("Bozuk ZIP: merkez dizin alanı sınır dışı.")
        değişken ad_metin = bayttan_metin(veri[p + 46 : p + 46 + ad_uz])
        değişken acik_metin = acik_uz > 0 ise bayttan_metin(veri[p + 46 + ad_uz + ek_uz : p + 46 + ad_uz + ek_uz + acik_uz]) yoksa ""
        p += 46 + ad_uz + ek_uz + acik_uz

        # Yerel dosya başlığını doğrula ve sıkıştırılmış gövdeyi al
        eğer yerel_konum + 30 > cd_konum ise
            hata_fırlat("Bozuk ZIP: yerel dosya başlığı sınır dışı.")
        eğer _u32_oku(veri, yerel_konum) != _IMZA_YEREL ise
            hata_fırlat("Bozuk ZIP: yerel dosya başlık imzası geçersiz.")
        değişken yerel_ad_uz = _u16_oku(veri, yerel_konum + 26)
        değişken yerel_ek_uz = _u16_oku(veri, yerel_konum + 28)
        değişken veri_bas = yerel_konum + 30 + yerel_ad_uz + yerel_ek_uz
        eğer veri_bas + sik_boy > cd_konum ise
            hata_fırlat("Bozuk ZIP: girdi verisi sınır dışı.")

        değişken klasor_mu = biter_mi(ad_metin, "/")
        değişken girdi = ZipGirdi(
            ad: ad_metin,
            klasör_mü: klasor_mu,
            yöntem: yontem,
            crc32: crc,
            sıkıştırılmış_boyut: sik_boy,
            gerçek_boyut: ger_boy,
            tarih: _dos_zaman_coz(dos_z, dos_t),
            açıklama: acik_metin,
            _sikistirilmis: veri[veri_bas : veri_bas + sik_boy]
        )
        eğer değil (ad_metin arsiv._girdiler içinde) ise
            arsiv._sira.ekle(ad_metin)
        arsiv._girdiler[ad_metin] = girdi
        idx += 1

    döndür arsiv

işlev zip_oku(yol)
    döndür zip_çöz(dosya_bayt_oku(yol))

işlev zip_oluştur(metin_dosyaları, düzey = 6)
    değişken arsiv = ZipArşiv()
    her ad içinde sırala(anahtarlar(metin_dosyaları))
        arsiv.ekle_metin(ad, metin_dosyaları[ad], düzey)
    döndür arsiv

işlev zip_yaz(yol, metin_dosyaları, düzey = 6)
    değişken arsiv = zip_oluştur(metin_dosyaları, düzey)
    arsiv.dosyaya_yaz(yol)
