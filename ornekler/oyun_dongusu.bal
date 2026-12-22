# Genel 2B Oyun ve Uygulama Altyapısı Örneği
# Kullanılan kütüphaneler: rastgele, fizik2d, zamanlayici, durum_makinesi, kayit, izgara2d, olay_veriyolu
kullan "rastgele" r olarak
kullan "fizik2d" f olarak
kullan "zamanlayici" z olarak
kullan "durum_makinesi" dm olarak
kullan "kayit" ky olarak
kullan "izgara2d" iz olarak
kullan "olay_veriyolu" ov olarak

# 1. Durum makinesi ve olay veriyolu
makine = dm.DurumMakinesi("menu", 16)
makine.olay_ekle("menu", "basla", "oyun")
makine.olay_ekle("oyun", "duraklat", "duraklat")
makine.olay_ekle("duraklat", "devam", "oyun")
makine.olay_ekle("oyun", "bitir", "oyun_sonu")
makine.olay_ekle("oyun_sonu", "yeniden", "oyun")
doğrula(uzunluk(makine.erişilebilir()) == 4 ve makine.çıkmazlar() == [], "Tüm durumlar erişilebilir ve çıkmazsız olmalı.")

değişken olay_gunlugu = []
işlev _kaydet(veri)
    olay_gunlugu.ekle(veri)

hat = ov.OlayVeriyolu(16)
hat.abone_ol("durum", _kaydet)
makine.tetikle_zorunlu("basla")
hat.yayınla("durum", makine.mevcut)

# 2. Zamanlayıcılar ve 2B koşucu/platform fiziği
bekleme = z.BeklemeSüresi(1.2)
tampon = z.TamponSüre(0.12)
bekleme.tetikle()
bekleme.güncelle(0.5)
doğrula(değil bekleme.hazır_mı(), "Bekleme süresi dolmadan hazır olmamalı.")
bekleme.güncelle(0.8)
doğrula(bekleme.hazır_mı(), "Bekleme süresi dolunca hazır olmalı.")

tampon.işaretle()
tampon.güncelle(0.06)
doğrula(tampon.tüket(), "Giriş tamponu süre içinde tüketilmeli.")

fizik = f.KoşucuFizik()
yer_engeli = fizik.engel_kutusu(900.0, 96.0, 96.0, 0.15, 0.85, 0.10, 1.0)
asili_engel = fizik.engel_kutusu(1100.0, 120.0, 220.0, 0.25, 0.75, 0.55, 0.98, asılı_mı: doğru, uç_y: 690.0)
pencere_ms = fizik.zıplama_penceresi_ms(yer_engeli, 660.0)
doğrula(pencere_ms >= 350 ve fizik.kayarak_geçer_mi(asili_engel), "Yer engeli atlanabilir, asılı engel kayılabilir olmalı.")

# 3. 2B Izgara A* en kısa yol ve tekrarsız torba
harita = iz.haritadan_izgara([
    "S..#...",
    ".#.#.#.",
    ".#...#.",
    "...#..E"
])
yol = harita.en_kısa_yol(0, 0, 6, 3)
doğrula(uzunluk(yol) > 0 ve yol[-1] == [6, 3], "A* hedefe ulaşmalı.")

torba = r.Torba(2026, ["kart_a", "kart_b", "kart_c", "kart_d"])
cekilenler = [torba.çek(), torba.çek(), torba.çek(), torba.çek()]
doğrula(uzunluk(tekil(cekilenler)) == 4, "Torba 4 kartı tekrarsız vermeli.")

# 4. Sürümlü kayıt ve Adler-32 bütünlük doğrulaması
k = ky.Kayıt(1)
k.koy_tam("puan", 1450)
k.koy_liste("kartlar", cekilenler)

işlev yukselt(hedef, surum)
    eğer surum == 1 ise
        hedef.koy_tam("seviye", hedef.tam_al("puan") // 100)

ky.sürüm_yükselt(k, 2, yukselt)
dokum = k.metne_dök(doğru)
geri = ky.metinden_yükle(dokum, doğru)
doğrula(geri.tam_al("seviye") == 14 ve geri.tam_al("puan") == 1450, "Kayıt gidiş-dönüşü eşleşmeli.")

yaz("Durum:", makine.mevcut, "| Zıplama penceresi:", pencere_ms, "ms | A* adım:", uzunluk(yol), "| Seviye:", geri.tam_al("seviye"))
yaz("SONUÇ: tüm örnek sınamalar geçti")
