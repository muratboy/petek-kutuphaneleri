# desen_esleme

Saf `.bal` ile yazılmış, bayt kodlu geri izlemeli düzenli ifade (regex) motoru. Yorumlayıcı, `--hızlı` ve `petek derle` kiplerinin tamamında birebir çalışır.

## Desteklenen Sözdizimi

- **Çapalar:** `^`, `$` (`çok_satır` kipi destekli), `\b`, `\B`, `\A`, `\Z`.
- **Karakter sınıfları:** `.` (`nokta_tümü` seçeneğiyle `\n` dahil), `\d`, `\D`, `\s`, `\S`, `\w`, `\W`, `[abc]`, `[a-z0-9_./-]`, `[^}]`.
- **Gruplar ve seçenekler:** Yakalayan grup `(...)`, yakalamayan grup `(?:...)`, seçenek `a|b`.
- **Nicelikleyiciler:** `*`, `+`, `?`, `{{n}}`, `{{n,}}`, `{{n,m}}`, `{{,m}}` ve tembel (en az eşleyen) sürümleri `*?`, `+?`, `??`, `{{n,m}}?`.
- **Değiştirme referansları:** `\0`, `\1`–`\9`, `\g<N>`, `\\`, `\n`, `\r`, `\t` veya geri çağırım işlevi (`değiştir_işlevle`).

## Davranış

- Eşleşme sırası Python'un `re` modülüyle aynıdır: seçenekler soldan sağa denenir, boş bir eşleşmeden sonra aynı konumda boş olmayan eşleşme de aranır (`değiştir("^|,", "-", ",a")` → `"--a"`). Tek fark, gövdesi boş eşleşebilen sınırsız tekrarlardadır (`(a*)*`): boş geçen tur JavaScript'teki gibi sayılmaz.
- `\d` ve `\s` yalnız ASCII rakam ve boşlukları eşler. `\w`; ASCII harf, rakam ve `_` ile Türkçe harfler dahil Latin harflerini eşler.
- Desteklenmeyen sözdizimi sessizce başka bir şey eşlemez, `derle` hata fırlatır: desende geri referans (`\1`), ileri/geri bakış (`(?=...)`, `(?<=...)`), adlandırılmış grup, satır içi seçenek (`(?i)`), art arda nicelikleyici (`a++`), `\x41` ve `\u0131` gibi kaçışlar.
- Aşırı geri izlemede program asılı kalmaz; 20 milyon adımdan sonra hata fırlatılır.

## Hızlı Kullanım

```petek
kullan "desen_esleme" de olarak

d = de.derle("^export\\s+(const|let|function)\\s+(\\w+)", çok_satır: doğru)
kaynak = "export const PI = 3.14\nexport function topla(a, b) {{}}"

her es içinde d.eşleşmeleri_gez(kaynak)
    yaz(es.grup(1), "->", es.grup(2), es.aralık())

yaz(d.değiştir("\\1 \\2", kaynak))
yaz(de.tümünü_bul("key=([a-z0-9]+)", "key=a1 key=b2"))
```

## API Özeti

- **Derleme:** `derle(desen, çok_satır = yanlış, nokta_tümü = yanlış)` → `DerlenmişDesen`
- **Arama ve Eşleme:** `ara(...)`, `baştan_eşle(...)`, `tam_eşle(...)`, `eşleşmeleri_gez(...)`, `tümünü_bul(...)`, `tüm_grupları_bul(...)`.
- **Değiştirme:** `değiştir(desen, yeni, metin, sınır = 0, ...)`, `değiştir_işlevle(desen, işlev, metin, sınır = 0, ...)`.
- **`Eşleşme`:** `metin_değer`, `başlangıç`, `bitiş`, `grup(no = 0)`, `grup_var_mı(no)`, `grup_listesi()`, `aralık(no = 0)`.
