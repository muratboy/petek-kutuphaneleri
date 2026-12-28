kullan "ses_isleme" si olarak

işlev _hata_verir_mi(işlem)
    dene
        işlem()
    yakala h
        döndür doğru
    döndür yanlış

işlev _aynı_mı(a, b, tolerans)
    eğer uzunluk(a) != uzunluk(b) ise
        döndür yanlış
    değişken i = 0
    i < uzunluk(a) iken
        eğer mutlak(a[i] - b[i]) > tolerans ise
            döndür yanlış
        i += 1
    döndür doğru

işlev test_wav_gidis_donus()
    sol = [0.0, 0.5, -0.5, 0.25, -1.0]
    sağ = [0.125, -0.75, 0.0, 1.5, -2.0]
    s = si.ses([sol, sağ], 8000)
    f = si.wav_çöz(si.wav_kodla(s, "f32"))
    doğrula(f.hız == 8000 ve f.kanal_sayısı() == 2 ve f.örnek_sayısı() == 5, "Başlık bilgisi yanlış.")
    doğrula(f.kanallar[0] == sol ve f.kanallar[1] == sağ, "f32 tam değerleri korumalı.")
    t = si.wav_çöz(si.wav_kodla(s, "s16"))
    doğrula(t.kanallar[0] == sol, "s16 bu değerleri tam korur.")
    doğrula(t.kanallar[1][3] == 32767 / 32768.0 ve t.kanallar[1][4] == -1.0, "Taşan örnekler kırpılmalı.")
    u = si.wav_çöz(si.wav_kodla(si.ses([[0.1, -0.1, 0.9]], 48000), "s24"))
    doğrula(_aynı_mı(u.kanallar[0], [0.1, -0.1, 0.9], 0.00000006), "s24 yuvarlaması yanlış.")

işlev test_wav_baytlari()
    b = si.wav_kodla(si.ses([[0.5, -0.5]], 22050))
    doğrula(uzunluk(b) == 48 ve b[0:4] == baytlar("RIFF") ve b[4:8] == [40, 0, 0, 0], "RIFF başlığı yanlış.")
    doğrula(b[20:24] == [1, 0, 1, 0] ve b[24:28] == [34, 86, 0, 0], "Tür, kanal ya da hız yanlış.")
    doğrula(b[44:48] == [0, 64, 0, 192], "Örnek baytları yanlış.")
    # 0.1'in 32 bitlik kayan nokta karşılığı 0x3DCCCCCD; 1e-40 normal altı: 0x000116C2
    f = si.wav_kodla(si.ses([[0.1, 1e-40]], 8000), "f32")
    doğrula(f[44:52] == [205, 204, 204, 61, 194, 22, 1, 0], "Kayan nokta baytları yanlış: {f[44:52]}")

işlev test_wav_bilinmeyen_bolum_ve_acik_uzunluk()
    b = si.wav_kodla(si.ses([[0.5, -0.5]], 8000))
    # 'fmt ' ile 'data' arasına tek uzunluklu (dolgulu) bölüm; veri uzunluğu bilinmiyor (0xFFFFFFFF)
    c = b[:36] + baytlar("LIST") + [3, 0, 0, 0, 1, 2, 3, 0] + baytlar("data") + [255, 255, 255, 255] + b[44:]
    doğrula(si.wav_çöz(c).kanallar == [[0.5, -0.5]], "Bilinmeyen bölüm atlanmalı.")
    # 8 bit işaretsiz
    d = b[:32] + [1, 0, 8, 0] + baytlar("data") + [4, 0, 0, 0, 128, 0, 255, 64]
    doğrula(si.wav_çöz(d).kanallar == [[0.0, -1.0, 0.9921875, -0.5]], "8 bitlik WAV yanlış çözüldü.")

işlev test_wav_bozuk()
    b = si.wav_kodla(si.ses([[0.5, -0.5]], 8000))
    doğrula(_hata_verir_mi(() => si.wav_çöz([])), "Boş veri hata vermeli.")
    doğrula(_hata_verir_mi(() => si.wav_çöz(b[:30])), "Kesik başlık hata vermeli.")
    doğrula(_hata_verir_mi(() => si.wav_çöz(b[:36])), "Veri bölümü yoksa hata vermeli.")
    doğrula(_hata_verir_mi(() => si.wav_çöz(b[:20] + [85, 0] + b[22:])), "MP3 içeren WAV hata vermeli.")
    doğrula(_hata_verir_mi(() => si.ses([[0.0], [0.0, 1.0]], 8000)), "Eşit olmayan kanallar hata vermeli.")
    doğrula(si.wav_çöz(b[:47]).kanallar == [[0.5]], "Yarım kalan son kare atılmalı.")

işlev test_desibel()
    doğrula(yakın_mı(si.db_oran(20), 10.0) ve yakın_mı(si.oran_db(0.1), -20.0), "Desibel dönüşümü yanlış.")
    doğrula(si.oran_db(0) == -240.0, "Sessizlik −240 dB olmalı.")
    s = si.kazanç_uygula(si.ses([[0.1, -0.2]], 8000), 6.020599913279624)
    doğrula(_aynı_mı(s.kanallar[0], [0.2, -0.4], 0.000000001), "Kazanç yanlış.")

işlev test_ses_yuksekligi()
    # Tam ölçekli 1 kHz mono sinüs: BS.1770'e göre yaklaşık −3 LUFS (SciPy ile aynı süzgeçlerden: −2,990712)
    s = si.sinüs_dalgası(1000, 0.6, 8000)
    doğrula(yakın_mı(si.ses_yüksekliği(s), -2.990712, 0.000001), "LUFS yanlış: {si.ses_yüksekliği(s)}")
    # Stereo iki kat güç = +3,01 LU
    st = si.ses([s.kanallar[0], s.kanallar[0]], 8000)
    doğrula(yakın_mı(si.ses_yüksekliği(st) - si.ses_yüksekliği(s), 3.0103, 0.0001), "Kanal toplamı yanlış.")
    doğrula(si.ses_yüksekliği(si.kes(s, 0, 100)) == -70.0, "Kısa ses −70 vermeli.")

işlev test_gercek_tepe_ve_kazanc()
    # 45° kaymış fs/4 tonu: örnekler 0,707'de kalır, gerçek tepe 1'e yakındır
    değişken x = []
    değişken i = 0
    i < 200 iken
        x.ekle(sinüs(90.0 * i + 45))
        i += 1
    s = si.ses([x], 8000)
    doğrula(yakın_mı(si.tepe_db(s), -3.0103, 0.0001), "Örnek tepesi yanlış.")
    doğrula(mutlak(si.gerçek_tepe_db(s)) < 0.6, "Gerçek tepe örneklerin arasını görmeli: {si.gerçek_tepe_db(s)}")
    # −40 dB'lik ton −6 LUFS'a çok yükselmek ister; −20 dBTP sınırı kazancı ~20 dB'de tutar
    t = si.sinüs_dalgası(500, 0.4, 4000, 0.01)
    doğrula(yakın_mı(si.yükseklik_kazancı(t, -6.0, -20.0), 20.0, 0.1), "Tepe sınırı kazancı kısmalı.")

işlev test_ornekleme_hizi()
    s = si.sinüs_dalgası(200, 0.05, 4000)
    t = si.hızı_değiştir(s, 6000)
    doğrula(t.hız == 6000 ve t.örnek_sayısı() == 300, "Yeni uzunluk yanlış.")
    # Kenarlardan uzakta aynı ton
    b = si.sinüs_dalgası(200, 0.05, 6000)
    doğrula(_aynı_mı(t.kanallar[0][100:200], b.kanallar[0][100:200], 0.002), "Ton korunmalı.")
    doğrula(si.oranla_örnekle([1, 2, 3], 5, 5) == [1.0, 2.0, 3.0], "Oran 1 ise ses değişmemeli.")

işlev test_suzgec()
    # y[n] = x[n] + 0,5·y[n−1]
    doğrula(si.süz_iir([1, 0, 0, 0], [1], [1, -0.5]) == [1.0, 0.5, 0.25, 0.125], "Özyinelemeli süzgeç yanlış.")
    doğrula(si.süz_iir([1, 0, 0], [2, 4], [2]) == [1.0, 2.0, 0.0], "a[0] ile ölçeklenmeli.")

işlev _yapay_çözümleme()
    # Saniyede 20 kare; 0,5 sn'de bir vuruş (120/dk), her ölçü başında bas; ezgi 4 ölçüde (8 sn) bir yinelenir
    değişken mel = []
    değişken zarf = []
    değişken i = 0
    i < 800 iken
        değişken vuruş = i % 10 == 3
        değişken ölçü = i % 40 == 3
        zarf.ekle(vuruş ise 1.0 yoksa 0.0)
        mel.ekle(ölçü ise 3.0 yoksa 1.0)
        mel.ekle(1.0 + (i // 40 % 4) * 0.5)
        mel.ekle(vuruş ise 2.0 yoksa 0.5)
        i += 1
    döndür si.Çözümleme(mel, zarf, 3, 20.0)

işlev test_tempo_ve_olcu()
    ç = _yapay_çözümleme()
    t = si.tempo_bul(ç)
    doğrula(yakın_mı(t.vuruş_dk, 120.0, 0.5) ve t.güven > 0.9, "Tempo yanlış: {t.vuruş_dk}")
    faz = si.vuruş_fazı(ç, 120.0)
    doğrula(mutlak(faz - 3.0) <= 0.5, "Vuruş fazı yanlış: {faz}")
    doğrula(si.ölçü_başı(ç, 120.0, 3.0) == 0 ve si.ölçü_başı(ç, 120.0, 13.0) == 3, "Ölçü başı yanlış.")

işlev test_dongu_bulma()
    ç = _yapay_çözümleme()
    d = si.döngü_bul(ç, 1000, vuruş_dk: 120, ölçü_katı: 2, en_az_sn: 6.0, en_çok_sn: 13.0, sondan_atla: 1.0)
    doğrula(d != boş, "Döngü bulunmalı.")
    doğrula(yakın_mı(d.saniye, 8.0, 0.05), "Ezginin yinelendiği 8 sn seçilmeli: {d.saniye}")
    doğrula(d.benzerlik > 0.99 ve d.baş >= 2000, "Benzerlik ya da baş yanlış.")
    doğrula(si.döngü_bul(ç, 1000, vuruş_dk: 120, en_az_sn: 100.0, en_çok_sn: 120.0) == boş, "Sığmayan döngü boş vermeli.")

işlev test_dongu_kurma()
    # 100 Hz ton, 1000 Hz hız: periyot 10 örnek. Son 3 örnek kayık verilirse hizalama düzeltir
    s = si.sinüs_dalgası(100, 0.5, 1000)
    k = si.döngü_kur(s, 100, 303, 50, 4)
    doğrula(k.kayma == -3 ve k.ses.örnek_sayısı() == 200, "Hizalama yanlış: {k.kayma}")
    x = k.ses.kanallar[0]
    doğrula(yakın_mı(x[199], s.kanallar[0][99], 0.000001), "Son örnek, baştan önceki örneğe varmalı.")
    doğrula(si.sarma_oranı(k.ses) <= 1.0, "Sarmada basamak kalmamalı.")
    kötü = si.kes(s, 100, 293)
    doğrula(si.dikiş_hatası(kötü, 50)[0] > si.dikiş_hatası(k.ses, 50)[0], "Kötü dikiş daha büyük sıçrama vermeli.")
    doğrula(_hata_verir_mi(() => si.döngü_kur(s, 0, 200, 50)), "Baştan önce malzeme yoksa hata vermeli.")

işlev test_dongu_esnetme()
    s = si.sinüs_dalgası(100, 0.1, 1000)
    t = si.döngüyü_esnet(si.ses([s.kanallar[0], s.kanallar[0]], 1000), 110)
    değişken b = []
    değişken i = 0
    i < 110 iken
        b.ekle(sinüs(360.0 * 10 * i / 110))
        i += 1
    doğrula(_aynı_mı(t.kanallar[0], b, 0.000000001) ve _aynı_mı(t.kanallar[1], b, 0.000000001), "Esnetme yanlış.")

işlev test_cozumleme()
    # Sessizlik + ton: başlangıç zarfı tonun girdiği karede tepe yapar
    değişken x = []
    değişken i = 0
    i < 1200 iken
        x.ekle(i < 600 ise 0.0 yoksa sinüs(360.0 * 125 * i / 1000))
        i += 1
    ç = si.çözümle(si.ses([x], 1000), pencere: 64, adım: 20, bant: 6, en_az_hz: 20.0, en_çok_hz: 450.0)
    doğrula(ç.kare_sayısı == 57 ve ç.kare_hızı == 50.0 ve uzunluk(ç.mel) == 57 * 6, "Boyutlar yanlış.")
    değişken en = 0
    i = 0
    i < ç.kare_sayısı iken
        eğer ç.zarf[i] > ç.zarf[en] ise
            en = i
        i += 1
    doğrula(en >= 27 ve en <= 30, "Zarf tepesi yanlış yerde: {en}")
    doğrula(ç.mel[0] == 0.0, "Sessiz karede enerji 0 olmalı.")
    doğrula(_hata_verir_mi(() => si.çözümle(si.ses([[0.0, 0.1]], 1000))), "Pencereden kısa ses hata vermeli.")
