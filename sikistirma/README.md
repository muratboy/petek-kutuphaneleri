# sikistirma

Saf `.bal` ile yazılmış, dış bağımlılıksız sıkıştırma ve açma kütüphanesi: **zlib** (RFC 1950), **DEFLATE** (RFC 1951) ve **gzip** (RFC 1952). CRC32 hesabı `sifreleme` kütüphanesinden alınır.

Yorumlayıcı, `--hızlı`, `petek derle` ve `petek derle --hızlı-gerçek` kiplerinin dördünde de aynı girdi için **birebir aynı baytları** üretir. Python `zlib` çıktılarıyla çift yönlü uyumludur.

## Hızlı Kullanım

```petek
kullan "sikistirma" sk olarak

veri = baytlar("Arılar petek gözlerine bal doldurur. " * 20)
paket = sk.sıkıştır(veri)                   # varsayılan: düzey 6, "zlib"
geri = sk.aç(paket)                         # biçim başlıktan tanınır
yaz(uzunluk(veri), "->", uzunluk(paket), "bayt; eşit:", geri == veri)

gz = sk.sıkıştır(veri, düzey: 9, biçim: "gzip")
yaz(bayttan_metin(sk.aç(gz)))
yaz("Adler-32:", sk.adler32(baytlar("Wikipedia")))
```

Büyük dosyalarda programı derlemen önerilir: `petek derle` ile megabaytlarca veri saniyenin küçük bir kesrinde sıkıştırılıp açılır.

## API Özeti

- **`sıkıştır(veri, düzey = 6, biçim = "zlib")`**
  - `veri`: `0..255` tam sayılarından oluşan bayt listesi.
  - `düzey`: `0` (yalnız saklı/sıkıştırılmamış bloklar) ile `9` (en derin arama) arası sıkıştırma düzeyi. `1..5` düzeylerinde karma zincirli açgözlü LZ77, `6..9` düzeylerinde tembel eşleme (lazy matching) kullanılır. Her blokta saklı, sabit Huffman ve 15/7 bit sınırlı dinamik Huffman arasından en küçük çıktı seçilir.
  - `biçim`: `"zlib"` (RFC 1950), `"gzip"` (RFC 1952) ya da `"ham"` (RFC 1951 ham DEFLATE).
- **`aç(paket, biçim = "", en_çok = 67108864)`**
  - `biçim` boş bırakılırsa `"gzip"` ve `"zlib"` akışları başlıklarından kendiliğinden tanınır; ham DEFLATE için `biçim: "ham"` verilmelidir.
  - Saklı, sabit ve dinamik Huffman bloklarını iki katmanlı tabloyla hızlı çözer. `gzip` biçiminde `FEXTRA`, `FNAME`, `FCOMMENT`, `FHCRC` başlık alanlarını ve art arda eklenmiş birden çok üyeyi destekler.
  - `en_çok`: açılabilecek en fazla çıktı boyutu (varsayılan 64 MiB). Sıkıştırma bombalarına karşı çıktı sınırı aşılınca işlem durdurulur.
  - Yarım kesilmiş veri, geçersiz başlık, geçersiz blok türü, eksik ya da aşırı dolu Huffman kod uzunlukları, pencere dışı uzaklık ve tutmayan Adler-32/CRC32/ISIZE denetim toplamı her zaman `dene ... yakala` ile yakalanabilen açıklayıcı Türkçe hatayla durur.
- **`adler32(veri)`**
  - RFC 1950 Adler-32 denetim toplamını 32 bitlik işaretsiz tam sayı olarak döndürür.

## Bağımlılık

`sikistirma`, CRC32 için bu depodaki [`sifreleme`](../sifreleme/README.md) kütüphanesini `kullan "sifreleme"` ile yükler; `PETEK_YOL` depoyu gösterdiği sürece ek ayar gerekmez.
