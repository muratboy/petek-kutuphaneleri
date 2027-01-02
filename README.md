# Petek Kütüphaneleri

[Petek](https://github.com/muratboy/petek) programlama dili için saf `.bal` ile yazılmış, dış bağımlılıksız, yeniden kullanılabilir kütüphaneler koleksiyonu.

Her kütüphane yorumlayıcıda (`petek`), Python çeviricisinde (`petek --hızlı`) ve yerel makine koduna derlemede (`petek derle` ve `petek derle --hızlı-gerçek`) aynı sonucu verecek biçimde tasarlanır ve sınanır.

Petek'in tarayıcıdaki oyun alanı `kullan` ile dosya yükleyemez; orada denemek için kütüphanenin kaynağını yapıştırman gerekir. `sifreleme`, `json_araclari`, `desen_esleme`, `sikistirma`, `png`, `ses_isleme`, `zip`, `url_araclari`, `yol_araclari`, `ayar_dosyasi` ve `markdown` (UTF-8 bayt veya dosya yerleşiklerini kullanan kısımlar) ile `tarih_saat`'in `bugün()` işlevi, oyun alanında bulunmayan yerleşikleri kullandığından orada tam olarak çalışmaz.

## Kütüphaneler

| Kütüphane | Klasör | Açıklama |
|---|---|---|
| **rastgele** | [`rastgele/`](rastgele/README.md) | Tohumlanabilir belirlenimci (deterministic) rastgele sayı üreteci (`Üreteç`), Python'un `random.Random` dizisini veren `MersenneÜreteci`, ağırlıklı seçim, Fisher-Yates karıştırma ve tekrarsız torba (`Torba`, `İndeksTorbası`). |
| **fizik2d** | [`fizik2d/`](fizik2d/README.md) | 2B vektör (`Vektör`), eksene hizalı çarpışma kutusu (`Kutu` / AABB), kıl payı algılama ve 2B koşucu/platform fiziği benzetimi (`KoşucuFizik`). |
| **zamanlayici** | [`zamanlayici/`](zamanlayici/README.md) | Tek/tekrarlı geri sayım (`GeriSayım`), bekleme süresi (`BeklemeSüresi`), coyote/giriş tamponu (`TamponSüre`) ve yumuşatma eğrili ara değer (`AraDeğer` / tween). |
| **durum_makinesi** | [`durum_makinesi/`](durum_makinesi/README.md) | Olay ve izin tabanlı sonlu durum makinesi (`DurumMakinesi`), ekran/modal yığını (`DurumYığını`) ve erişilebilirlik/çıkmaz grafı analizi. |
| **kayit** | [`kayit/`](kayit/README.md) | Sürümlü, RFC 1950 Adler-32 sağlama kodlu, şema yükseltmeli (`sürüm_yükselt`) düz metin ve dosya tabanlı kayıt/ayar kütüphanesi (`Kayıt`). |
| **izgara2d** | [`izgara2d/`](izgara2d/README.md) | 2B ızgara (`Izgara`), ikili yığınlı A\* en kısa yol bulma, bağlı bölge bulma (flood fill) ve Bresenham görüş hattı. |
| **olay_veriyolu** | [`olay_veriyolu/`](olay_veriyolu/README.md) | Yayınla/abone-ol (`OlayVeriyolu`), tek seferlik dinleyici (`bir_kez`), joker (`"*"`) abonelik ve ertelenmiş olay kuyruğu. |
| **metin_araclari** | [`metin_araclari/`](metin_araclari/README.md) | Türkçe uyumlu hizalama, sözcük sarma, `slugla`, `{{anahtar}}` şablon doldurma, Levenshtein benzerliği ve Unicode tablo/kutu çizimi. |
| **istatistik** | [`istatistik/`](istatistik/README.md) | Betimsel istatistik (`özet`, `medyan`, `yüzdelik`, `çeyrekler`, `varyans`, `standart_sapma`), `hareketli_ortalama`, `korelasyon`, `doğrusal_regresyon` ve histogram. |
| **veri_yapilari** | [`veri_yapilari/`](veri_yapilari/README.md) | `Yığın`, O(1) amortize `Kuyruk`, `HalkaTampon`, kararlı `ÖncelikKuyruğu`, Türkçe `ÖnekAğacı` (Trie) ve `ikili_ara`. |
| **renk** | [`renk/`](renk/README.md) | RGB / HSL / Hex dönüşümü (`Renk`), renk karıştırma, WCAG kontrast oranı (`kontrast`, `okunur_mu`), `uyumlu_metin_rengi` ve `geçiş_paleti`. |
| **tarih_saat** | [`tarih_saat/`](tarih_saat/README.md) | Gregoryen takvim aritmetiği (`Tarih`, `Saat`), ISO çözme/biçimleme, bugünün tarihi (`bugün()`), Türkçe gün/ay adları, günlük seri takibi ve süre biçimleme. |
| **matris** | [`matris/`](matris/README.md) | 2B matris aritmetiği (`Matris`), kısmi pivotlu determinant, Gauss-Jordan ters matris, `Ax = b` doğrusal sistem çözücüsü ve 2B dönüşümler. |
| **graf** | [`graf/`](graf/README.md) | Yönlü/yönsüz ağırlıklı `Graf`, BFS/DFS, ikili yığınlı Dijkstra en kısa yol, Kahn topolojik sıralama, döngü algılama ve bağlı bileşenler. |
| **geometri2d** | [`geometri2d/`](geometri2d/README.md) | 2B hesaplamalı geometri: `Nokta`, `Çember`, `DoğruParçası` kesişimi/uzaklığı, çokgen alanı/içerme testi ve Andrew dışbükey zarf (`dışbükey_zarf`). |
| **ifade_cozucu** | [`ifade_cozucu/`](ifade_cozucu/README.md) | Matematiksel ifade ayrıştırıcı, RPN derleyici (`derle` → `İfade`), Türkçe değişken adları, öncelik/sağdan birleşmeli `^` ve yerleşik matematik işlevleri. |
| **dogrulama** | [`dogrulama/`](dogrulama/README.md) | Türkçe hata raporlu yapılandırılmış girdi doğrulama (`Doğrulayıcı`), `eposta_mı`, `url_mi`, `tckn_geçerli_mi` ve ISO 7064 Mod 97-10 `iban_tr_mi`. |
| **komut_satiri** | [`komut_satiri/`](komut_satiri/README.md) | Kısa/uzun bayrak (`-vq`, `--ayrıntılı`), seçenek (`--limit=25`), konumsal argüman ayrıştırıcı (`Ayrıştırıcı`), `komut_satırını_böl` ve otomatik Türkçe `--yardım`. |
| **sifreleme** | [`sifreleme/`](sifreleme/README.md) | CRC32, FNV-1a, DJB2, SHA-256 özetleri, RFC 4648 Base64/Base64url, Onaltılık (Hex), RFC 3986 URL kodlama ve Türkçe 29 harfli Sezar/Vigenère/XOR şifreleri. |
| **csv_araclari** | [`csv_araclari/`](csv_araclari/README.md) | RFC 4180 uyumlu CSV ayrıştırıcı/yazıcı (`csv_ayrıştır`, `csv_yaz`) ve sütun seçme, filtreleme, sıralama, gruplama destekli `Tablo` motoru. |
| **json_araclari** | [`json_araclari/`](json_araclari/README.md) | RFC 8259 uyumlu saf `.bal` JSON ayrıştırıcı/yazıcı (`json_ayrıştır`, `json_yaz`), derleme uyumlu `JsonDüğüm`, anahtar sırası koruma ve nokta yol sorgusu (`yol_al`). |
| **desen_esleme** | [`desen_esleme/`](desen_esleme/README.md) | Geri izlemeli düzenli ifade (regex) motoru: `^`/`$` (`çok_satır`), sınıflar, yakalayan/yakalamayan gruplar, seçenek, açgözlü/tembel nicelikleyiciler, `ara`, `baştan_eşle`, `tümünü_bul`, `eşleşmeleri_gez`, `değiştir`. |
| **goruntu_olcum** | [`goruntu_olcum/`](goruntu_olcum/README.md) | Düz piksel tamponları üzerinde görüntü kalite ölçümleri: tek ve çok kanallı `mse_kanal`, `psnr_kanal`, `mse_piksel`, `psnr_piksel`, blok tabanlı `ssim_kanal` ve alfa ön-çarpım destekli `ssim_piksel`. |
| **goruntu_isleme** | [`goruntu_isleme/`](goruntu_isleme/README.md) | Düz piksel tamponlarında kırpma, kanal ve alfa işlemleri, çevirme ve döndürme, Gauss bulanıklığı, parlaklık ve doygunluk, Pillow ile bayt bayt aynı `yeniden_boyutla` (Lanczos, bikübik, doğrusal), maske işlemleri ve beyaz zeminden dekupe (`beyaz_zemini_kaldır`). |
| **sikistirma** | [`sikistirma/`](sikistirma/README.md) | Saf `.bal` RFC 1950 (zlib), RFC 1951 (DEFLATE) ve RFC 1952 (gzip) sıkıştırma/açma (`sıkıştır`, `aç`, `adler32`); 0–9 düzeyleri, tembel eşlemeli LZ77, 15/7 bit sınırlı Huffman ve sıkıştırma bombası koruması (`en_çok`). |
| **png** | [`png/`](png/README.md) | Saf `.bal` PNG çözücü/kodlayıcı ve dosya okuyucu/yazıcı (`png_oku`, `png_yaz`, `png_çöz`, `png_kodla`, `png_bilgi`); bütün renk türleri (0–6), 1–16 bit, palet, `tRNS`, Adam7, beş süzgeç ve `tEXt`/`zTXt`/`iTXt` üstverisi. |
| **fourier** | [`fourier/`](fourier/README.md) | Her uzunlukta hızlı Fourier dönüşümü (`Fourier`, `fourier`, `genlikler`; asal uzunlukta Bluestein), Hann penceresi, `evrişim` ve SciPy ile aynı kuralla periyodik `yeniden_örnekle`. |
| **ses_isleme** | [`ses_isleme/`](ses_isleme/README.md) | WAV okuma/yazma, ses yüksekliği (LUFS, BS.1770-4), gerçek tepe, örnekleme hızı değiştirme, tempo ölçümü ve ölçü başında kesilen dikişsiz müzik döngüsü (`döngü_bul`, `döngü_kur`). |
| **yol_araclari** | [`yol_araclari/`](yol_araclari/README.md) | Dosya yolu işleme (`yol_birleştir`, `normalleştir`, `dizin_adı`, `dosya_adı`, `uzantı`, `göreli_yol`, `altında_mı`), glob desen eşleme (`kalıp_eşle`: `*`, `?`, `**`, `[a-z]`), sıralı klasör tarama (`dosyaları_gez`) ve atomik güvenli yazma (`güvenli_yaz`). |
| **ayar_dosyasi** | [`ayar_dosyasi/`](ayar_dosyasi/README.md) | Standart **INI** (`[bölüm]`, yorumlar, tırnaklı kaçış, tipli okuma `tam_al`/`mantık_al`/`liste_al`) ve **`.env`** (`export`, çok satırlı tırnak, `${DEGISKEN:-varsayılan}` genişletme) ayrıştırıcı ve yazıcısı. |
| **url_araclari** | [`url_araclari/`](url_araclari/README.md) | RFC 3986 **URL** ayrıştırma/kurma/birleştirme (`url_ayrıştır`, `url_birleştir`), çok değerli sorgu parametreleri (`sorgu_çöz`, `sorgu_kur`), HTTP çerezleri (`çerez_çöz`, `çerez_başlığı`) ve parametreli **HTTP yol yönlendiricisi** (`Yönlendirici`). |
| **zip** | [`zip/`](zip/README.md) | Saf `.bal` PKWARE **ZIP** arşiv okuyucu ve yazıcısı (`ZipArşiv`, `zip_çöz`, `zip_oku`, `zip_yaz`): STORE + DEFLATE, UTF-8 dosya adları, Data Descriptor desteği, CRC32 doğrulama, yol kaçışı ve zip-bombası koruması. |
| **metin_farki** | [`metin_farki/`](metin_farki/README.md) | LCS tabanlı satır/sözcük/liste farkı (`liste_farkı`, `satır_farkı`, `benzerlik_oranı`), standart birleşik fark (`birleşik_fark`) ve bağlam doğrulamalı yama uygulama (`yama_uygula`). |
| **markdown** | [`markdown/`](markdown/README.md) | **Markdown → güvenli HTML** dönüştürücü (`belge_çöz`, `markdown_html`, `içindekiler_html`), GFM tabloları, benzersiz başlık kimlikleri ve XSS-güvenli HTML yardımcıları (`html_kaçış`, `url_güvenli_mi`, `etiket`). |
| **svg_cizim** | [`svg_cizim/`](svg_cizim/README.md) | Bildirimsel **2B SVG vektör tuvali** (`SvgTuval`: şekiller, eğriler, geçişler, gruplar) ve motorlar arası bayt bayt özdeş veri grafikleri (`çubuk_grafik`, `çizgi_grafik`, `pasta_grafik`). |

## Kurulum ve Kullanım

Kütüphaneler Petek'in [GitHub'daki güncel sürümünü](https://github.com/muratboy/petek) gerektirir; 0.8.0 etiketi `PETEK_YOL`'u ve `bayttan_metin` yerleşiğini henüz tanımaz.

Depoyu klonlayıp klasörünü `PETEK_YOL` ortam değişkenine eklemen yeterlidir:

```bash
git clone https://github.com/muratboy/petek-kutuphaneleri.git
export PETEK_YOL="$PWD/petek-kutuphaneleri"
```

Ardından herhangi bir Petek programında kütüphaneleri doğrudan adıyla çağırabilirsin:

```petek
kullan "rastgele" r olarak
kullan "fizik2d" f olarak
kullan "istatistik" ist olarak
kullan "veri_yapilari" vy olarak
kullan "renk" rn olarak
kullan "metin_araclari" ma olarak
kullan "json_araclari" js olarak
kullan "desen_esleme" de olarak

u = r.Üreteç(42)
yaz("Zar:", u.tam(1, 6))
yaz("Medyan:", ist.medyan([200, 240, 310]))
yaz("Altın metin:", rn.uyumlu_metin_rengi(rn.onaltılıktan("#FFD700")).onaltılık())
yaz("Slug:", ma.slugla("İstanbul & İzmir 2026!"))
yaz("JSON:", js.yol_al(js.json_ayrıştır("{{\"sehir\":\"İzmir\"}}"), "sehir").metin_al())
yaz("Desen:", de.tümünü_bul("\\d+", "v1.2.3"))
```

Aynı klasör yapısı olmadan tek dosya kullanmak istersen ilgili `.bal` dosyasını doğrudan kendi projenin yanına kopyalayıp `kullan "rastgele"` yazabilirsin.

## Örnekler

- [`ornekler/kutuphane_dogrulama.bal`](ornekler/kutuphane_dogrulama.bal): 35 kütüphanenin tamamını birlikte çalıştırarak yorumlayıcı, `--hızlı`, `petek derle` ve `petek derle --hızlı-gerçek` çıktı eşliğini doğrular.
- [`ornekler/web_ve_rapor_paketi.bal`](ornekler/web_ve_rapor_paketi.bal): `yol_araclari`, `ayar_dosyasi`, `url_araclari`, `markdown`, `svg_cizim`, `metin_farki`, `zip` ve `sifreleme` kütüphaneleriyle yapılandırma, rota eşleme, HTML/SVG raporlama, fark/yama ve ZIP paketleme akışını gösterir.
- [`ornekler/veri_analizi_raporu.bal`](ornekler/veri_analizi_raporu.bal): `komut_satiri`, `csv_araclari`, `istatistik`, `veri_yapilari`, `renk`, `metin_araclari` ve `sifreleme` kütüphaneleriyle uçtan uca CLI + CSV analizi ve bütünlük raporu üretir.
- [`ornekler/rota_ve_takvim.bal`](ornekler/rota_ve_takvim.bal): `tarih_saat`, `matris`, `graf`, `geometri2d`, `ifade_cozucu` ve `dogrulama` kütüphanelerini takvim serisi, doğrusal sistem, en kısa rota, 2B zarf, dinamik formül ve form doğrulaması üzerinde birleştirir.
- [`ornekler/oyun_dongusu.bal`](ornekler/oyun_dongusu.bal): `rastgele`, `fizik2d`, `zamanlayici`, `durum_makinesi`, `kayit`, `izgara2d` ve `olay_veriyolu` ile genel 2B oyun ve simülasyon altyapısını gösterir.

```bash
PETEK_YOL=. petek derle --hızlı-gerçek ornekler/veri_analizi_raporu.bal -o /tmp/veri_raporu
/tmp/veri_raporu
```

## Sınama ve Denetim

```bash
PETEK_YOL=. petek test
PETEK_YOL=. petek test --hızlı
PETEK_YOL=. petek denetle rastgele fizik2d zamanlayici durum_makinesi kayit izgara2d olay_veriyolu metin_araclari istatistik veri_yapilari renk tarih_saat matris graf geometri2d ifade_cozucu dogrulama komut_satiri sifreleme csv_araclari json_araclari desen_esleme goruntu_olcum goruntu_isleme sikistirma png fourier ses_isleme yol_araclari ayar_dosyasi url_araclari zip metin_farki markdown svg_cizim tests ornekler
```

Depodan kurulu olmayan bir Petek kopyası kullanıyorsan `petek` yerine `python3 /yol/petek/ana.py` yazabilirsin.

## Lisans

[MIT](LICENSE) — Telif Hakkı (c) 2026 Murat Boy.

## Geliştirme notu

Petek Kütüphaneleri, yapay zekâ kodlama araçlarının yardımıyla geliştirildi. Kodun, testlerin, belgelerin ve örneklerin büyük bölümü bu araçlarla yazıldı; tasarım kararları, inceleme ve denemeler bana ait.
