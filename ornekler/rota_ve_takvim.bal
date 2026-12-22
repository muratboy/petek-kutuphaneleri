# Rota Optimizasyonu, Takvim Serisi, 2B Geometri, Formül Çözücü ve Form Doğrulama
# Kullanılan kütüphaneler: tarih_saat, matris, graf, geometri2d, ifade_cozucu, dogrulama, metin_araclari
kullan "tarih_saat" ts olarak
kullan "matris" mt olarak
kullan "graf" gr olarak
kullan "geometri2d" geo olarak
kullan "ifade_cozucu" ic olarak
kullan "dogrulama" dg olarak
kullan "metin_araclari" ma olarak

# 1. Günlük çalışma serisi ve Türkçe takvim (tarih_saat)
girisler = ["2026-12-16", "2026-12-17", "2026-12-18", "2026-12-18", "2026-12-19", "2026-12-21"]
değişken son_gun = ""
değişken seri = 0
değişken takvim_satirlar = []

her gun_iso içinde girisler
    değişken yeni_seri = ts.günlük_seri_güncelle(son_gun, gun_iso, seri)
    değişken ayni_gun = son_gun == gun_iso
    seri = yeni_seri
    son_gun = gun_iso
    değişken t = ts.iso_çöz(gun_iso)
    değişken durum = ayni_gun ise "Aynı gün" yoksa ("Seri: " + metin(seri))
    takvim_satirlar.ekle([t.türkçe(), t.haftanın_günü_adı(), durum])

yaz(ma.kutu_çiz("GÜNLÜK TAKVİM ÖZETİ", böl(ma.tablo_çiz(["Tarih", "Gün", "Durum"], takvim_satirlar), "\n")))

# 2. Polinomsal eğri uyumu: y(x) = a*x^2 + b*x + c (matris)
# x = 0 -> 10, x = 2 -> 24, x = 5 -> 75  =>  y(x) = 2x^2 + 3x + 10
mat_a = mt.listeden_matris([
    [0.0, 0.0, 1.0],
    [4.0, 2.0, 1.0],
    [25.0, 5.0, 1.0]
])
katsayilar = mt.sistem_çöz(mat_a, [10.0, 24.0, 75.0])
doğrula(mat_a.çarp(mat_a.ters()).yakın_eşit_mi(mt.birim_matris(3)), "Matris tersi doğrulanmalı.")
doğrula(yakın_mı(katsayilar[0], 2.0) ve yakın_mı(katsayilar[1], 3.0) ve yakın_mı(katsayilar[2], 10.0), "Katsayılar [2, 3, 10] olmalı.")

# 3. Şehirler arası en kısa yol ve bağımlılık sırası (graf)
rota = gr.yönlü_graf()
rota.kenar_ekle("İstanbul", "Bursa", 2.0)
rota.kenar_ekle("İstanbul", "Eskişehir", 3.0)
rota.kenar_ekle("Bursa", "İzmir", 3.5)
rota.kenar_ekle("Eskişehir", "Ankara", 2.5)
rota.kenar_ekle("İzmir", "Antalya", 5.0)
rota.kenar_ekle("Ankara", "Konya", 3.0)
rota.kenar_ekle("Konya", "Antalya", 3.5)

doğrula(değil rota.döngü_var_mı(), "Rota grafında döngü olmamalı.")
en_kisa = rota.en_kısa_yol("İstanbul", "Antalya")
doğrula(en_kisa.bulundu ve yakın_mı(en_kisa.mesafe, 10.5), "İstanbul->Bursa->İzmir->Antalya 10.5 birim olmalı.")
sira = rota.topolojik_sırala()
doğrula(sira[0] == "İstanbul" ve sira[-1] == "Antalya", "Topolojik uçlar tutmalı.")

# 4. 2B dışbükey zarf, kesişim ve formül çözücü (geometri2d + ifade_cozucu)
noktalar = [
    geo.Nokta(0.0, 0.0), geo.Nokta(80.0, 0.0), geo.Nokta(90.0, 60.0),
    geo.Nokta(40.0, 90.0), geo.Nokta(-10.0, 50.0), geo.Nokta(35.0, 40.0)
]
zarf = geo.dışbükey_zarf(noktalar)
merkez = geo.çokgen_ağırlık_merkezi(zarf)
doğrula(uzunluk(zarf) == 5 ve geo.nokta_çokgende_mi(merkez, zarf), "Zarf 5 dış köşeyi seçmeli ve merkezi kapsamalı.")

ucret_formulu = ic.derle("sınırla(taban + mesafe * birim_fiyat, 50, 2000)")
tutar = ucret_formulu.hesapla({"taban": 40.0, "mesafe": en_kisa.mesafe, "birim_fiyat": 12.0})
doğrula(yakın_mı(tutar, 166.0), "Formül sonucu 166.0 olmalı.")

# 5. Kullanıcı kayıt doğrulaması (dogrulama)
form = dg.Doğrulayıcı()
form.zorunlu_metin("ad", "Ada Yılmaz")
form.eposta("eposta", "ada@ornek.com.tr")
form.url("site", "https://petek.dev")
form.tckn("kimlik", "10000000146")
form.iban_tr("iban", "TR33 0006 1005 1978 6457 8413 26")
doğrula(form.geçerli_mi(), "Geçerli form hatasız onaylanmalı.")

yaz("En kısa rota (", biçimle(en_kisa.mesafe, 1), "):", birleştir(en_kisa.yol, " -> "), "| Hesaplanan tutar:", biçimle(tutar, 1))
yaz("Zarf köşe:", uzunluk(zarf), "| Alan:", biçimle(geo.çokgen_alanı(zarf), 1), "| Form:", form.özet())
