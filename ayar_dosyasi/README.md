# ayar_dosyasi

Saf `.bal` ile yazılmış, dış bağımlılıksız **INI** ve **`.env`** yapılandırma dosyası ayrıştırıcı ve yazıcısı.

Yorumlayıcı, `--hızlı`, `petek derle` ve `petek derle --hızlı-gerçek` kiplerinin dördünde de aynı sonucu verir.

## Hızlı Kullanım

```petek
kullan "ayar_dosyasi" ay olarak

ayarlar = ay.ini_çöz("[sunucu]\nadres = 127.0.0.1\nkapi = 8080\netkin = evet\netiketler = web, api\n")
yaz(ayarlar.al("sunucu", "adres"))
yaz(ayarlar.tam_al("sunucu", "kapi"))
yaz(ayarlar.mantık_al("sunucu", "etkin"))
yaz(ayarlar.liste_al("sunucu", "etiketler"))

env = ay.env_çöz("UYGULAMA=petek\nURL=\"https://${{UYGULAMA}}.dev\"\n")
yaz(env["URL"])
```

## API Özeti

### INI (`Ayarlar`)
- **`ini_çöz(metin)`**, **`ini_yaz(ayarlar)`**, **`ini_oku(yol)`**, **`ini_dosyaya_yaz(yol, ayarlar)`** — UTF-8 BOM, `\r\n`, `#`/`;` yorumları, `[bölüm]` başlıkları, `=` ve `:` ayırıcıları ile tek/çift tırnaklı kaçışlı değerleri destekler; bölüm ve anahtar sırasını korur.
- **`Ayarlar`** metotları: `bölüm_ekle`, `bölüm_var_mı`, `bölümler`, `koy`, `var_mı`, `sil`, `anahtarlar_al`, `bölüm_al`, `al`, `zorunlu_al`, `tam_al`, `gerçek_al`, `mantık_al` (`true/doğru/evet/on/açık/1` ↔ `false/yanlış/hayır/off/kapalı/0`), `liste_al`, `ini_metne`.

### `.env`
- **`env_çöz(metin, genişlet = doğru, ortam = {})`** — `export` öneki, `#` yorumları, tek/çift tırnaklı ve çok satırlı değerler ile `$AD`, `${AD}`, `${AD:-varsayılan}` değişken genişletmeyi destekler.
- **`env_yaz(değerler)`**, **`env_oku(yol, genişlet = doğru, ortam = {})`**, **`env_dosyaya_yaz(yol, değerler)`**.
