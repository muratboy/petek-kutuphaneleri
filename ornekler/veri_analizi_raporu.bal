# CLI + CSV Tablo Analizi, İstatistik, Önek Arama, Erişilebilir Renk ve CRC32 Özeti
# Kullanılan kütüphaneler: komut_satiri, csv_araclari, istatistik, veri_yapilari, renk, metin_araclari, sifreleme
kullan "komut_satiri" ks olarak
kullan "csv_araclari" csv olarak
kullan "istatistik" ist olarak
kullan "veri_yapilari" vy olarak
kullan "renk" rn olarak
kullan "metin_araclari" ma olarak
kullan "sifreleme" sf olarak

# 1. Komut satırı argümanlarını ayrıştır
ay = ks.Ayrıştırıcı("veri-raporu", "Bölgesel ölçüm verilerini özetler ve doğrular.")
ay.seçenek_ekle("kategori", kısa: "k", varsayılan: "yazilim", açıklama: "Süzülecek kategori")
ay.seçenek_ekle("limit", kısa: "n", varsayılan: "4", açıklama: "Listelenecek en yüksek kayıt sayısı")
ay.bayrak_ekle("ozet", kısa: "v", açıklama: "Bütünlük özetlerini göster")

sec = ay.ayrıştır(ks.komut_satırını_böl("-v --kategori=yazilim --limit=4"))
doğrula(sec.bayrak_mı("ozet") ve sec.seçenek_al("kategori") == "yazilim" ve sec.tam_seçenek("limit") == 4, "CLI ayrıştırma tutmalı.")

# 2. CSV verisini ayrıştır ve sorgula
veri = birleştir([
    "proje,sehir,kategori,sure_ms",
    "petek-derleyici,Ankara,yazilim,142",
    "petek-denetle,Ankara,yazilim,66",
    "petek-lsp,İstanbul,yazilim,95",
    "petek-defter,İzmir,yazilim,118",
    "petek-web,Bursa,yazilim,210",
    "veri-katalogu,Ankara,veri,180",
    "veri-sorgu,İstanbul,veri,154",
    "harita-cizim,İzmir,grafik,240"
], "\n")

tablo = csv.tablo_çöz(veri)
doğrula(tablo.satır_sayısı() == 8, "Tablo 8 satır içermeli.")

kat_tablo = tablo.süz_eşit("kategori", sec.seçenek_al("kategori"))
en_yavaslar = kat_tablo.sırala_sütun("sure_ms", sayısal: doğru, ters: doğru).sütun_seç(["proje", "sehir", "sure_ms"]).ilk(sec.tam_seçenek("limit"))

değişken satirlar = []
değişken i = 0
iken i < en_yavaslar.satır_sayısı()
    satirlar.ekle([en_yavaslar.al(i, "proje"), en_yavaslar.al(i, "sehir"), en_yavaslar.al(i, "sure_ms")])
    i += 1

# 3. İstatistik özeti + önek ağacı araması + erişilebilir renk etiketi
sureler = tablo.sayı_sütunu("sure_ms")
oz = ist.özet(sureler)
q = ist.çeyrekler(sureler)

agac = vy.ÖnekAğacı()
her ad içinde tablo.sütun("proje")
    agac.ekle(ad)
petek_projeleri = agac.önekle_başlayanlar("petek-")
doğrula(uzunluk(petek_projeleri) == 5, "'petek-' önekiyle 5 proje bulunmalı.")

arka = rn.onaltılıktan("#1b5e20")
yazi = rn.uyumlu_metin_rengi(arka)
doğrula(arka.okunur_mu(yazi), "Seçilen metin rengi WCAG AA standardını geçmeli.")

# 4. Bütünlük özeti ve rapor çıktısı
crc = sf.crc32(veri)
fnv = sf.fnv1a(veri)
damga = sf.base64_kodla("8:" + crc)
doğrula(sf.base64_çöz(damga) == "8:" + crc, "Base64 damga gidiş-dönüşü tutmalı.")

yaz(ma.kutu_çiz("EN UZUN 4 YAZILIM ÖLÇÜMÜ", böl(ma.tablo_çiz(["Proje", "Şehir", "Süre (ms)"], satirlar), "\n")))
yaz("İstatistik — Ortalama:", biçimle(oz.ortalama, 1), "| Medyan:", biçimle(oz.medyan, 1), "| Q1/Q3:", biçimle(q[0], 1), "/", biçimle(q[2], 1))
yaz("Önek 'petek-':", birleştir(petek_projeleri, ", "))
yaz("Durum rengi:", arka.onaltılık(), "üstü", yazi.onaltılık(), "| Kontrast:", biçimle(arka.kontrast(yazi), 2))
yaz("Bütünlük CRC32:", crc, "| FNV-1a:", fnv, "| Damga:", damga)
