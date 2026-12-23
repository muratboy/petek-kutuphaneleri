# json_araclari

RFC 8259 uyumlu saf `.bal` JSON ayrıştırıcı (`json_ayrıştır`), yazıcı (`json_yaz`), derleme uyumlu tip güvenli düğüm yapısı (`JsonDüğüm`) ve nokta tabanlı yol sorgusu (`yol_al`).

- Nesne anahtar sırasını ekleme sırasıyla korur.
- Ayrıştırılan sayıların özgün metnini saklayarak kayıpsız geri yazım sağlar; programda kurulan tam sayıları düz yazar.
- `sayı_al()`, kaynağa yazılan aynı sayıyla aynı değeri verir (`json_ayrıştır("0.3").sayı_al() == 0.3`). `tam_al()` 64 bitlik tam sayılar içindir.
- Yazıcı seçenekleri (`ascii_zorunlu`, `girinti`, `öğe_ayracı`, `değer_ayracı`) standart JSON biçimleyicilerle (`girinti: 0` dahil) bayt bayt uyumludur.

## Sınırlar

- En çok 512 iç içe düzey ve 5 basamaklı üs okunur; aşan girdi hata fırlatır.
- Derlenmiş programda metinler `\u0000` taşıyamaz: böyle bir girdide program, metni sessizce kesmek yerine açık bir iletiyle durur. Yorumlayıcıda ve `--hızlı` ile sorunsuz okunur.
- `--hızlı-gerçek` ile derlenen programda sayılar double'dır: `1e400` gibi aralığı aşan değerler `sonsuz` okunur ve programda hesaplanan `sonsuz` JSON'a yazılamaz (hata fırlatır).

## Hızlı Kullanım

```petek
kullan "json_araclari" js olarak

kok = js.json_ayrıştır("{{\"sunucu\":{{\"port\":8080,\"etiketler\":[\"üretim\",\"v2\"]}}}}")
yaz("Port:", js.yol_al(kok, "sunucu.port").tam_al())
yaz("İlk etiket:", js.yol_al(kok, "sunucu.etiketler.0").metin_al())

yeni = js.düğüm_nesne()
yeni.koy("ad", js.düğüm_metin("İstanbul"))
yeni.koy("yil", js.düğüm_tam(2026))
yaz(js.json_yaz(yeni, ascii_zorunlu: yanlış, öğe_ayracı: ",", değer_ayracı: ":"))
yaz(js.json_yaz(yeni, ascii_zorunlu: yanlış, girinti: 2))
```

## API Özeti

- **Ayrıştırma ve Yazma:**
  - `json_ayrıştır(metin)` → `JsonDüğüm`
  - `json_yaz(düğüm, ascii_zorunlu = doğru, girinti = -1, öğe_ayracı = "", değer_ayracı = "")` → `metin`
  - `yol_al(kök, yol)` → `JsonDüğüm` veya `boş`
  - `json_eşit_mi(a, b)` → `mantık`
- **Kurucular:** `düğüm_boş()`, `düğüm_mantık(değer)`, `düğüm_tam(değer)`, `düğüm_sayı(değer)`, `düğüm_metin(değer)`, `düğüm_dizi(elemanlar = [])`, `düğüm_nesne()`.
- **`JsonDüğüm` Yöntemleri:**
  - Tür sorguları: `boş_mu()`, `mantık_mı()`, `sayı_mı()`, `tam_sayı_mı()`, `metin_mi()`, `dizi_mi()`, `nesne_mi()`.
  - Değer erişimi: `mantık_al()`, `tam_al()`, `sayı_al()`, `metin_al()`, `dizi_al()`, `uzunluk_al()`.
  - Dizi/Nesne: `ekle(eleman)`, `indeks_al(i)`, `var_mı(anahtar)`, `al(anahtar)`, `zorunlu_al(anahtar)`, `koy(anahtar, değer)`, `sil(anahtar)`, `anahtar_listesi()`, `yol_al(yol)`, `eşit_mi(diğer)`, `metne(...)`.
