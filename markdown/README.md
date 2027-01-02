# markdown

Saf `.bal` ile yazılmış, dış bağımlılıksız **Markdown → güvenli HTML** dönüştürücü, GFM tablo ayrıştırıcısı, otomatik içindekiler (TOC) çıkarıcı ve XSS-güvenli HTML yardımcıları. Başlık kimlikleri için [`metin_araclari`](../metin_araclari/README.md) kütüphanesini kullanır.

Yorumlayıcı, `--hızlı`, `petek derle` ve `petek derle --hızlı-gerçek` kiplerinin dördünde de aynı sonucu verir.

## Hızlı Kullanım

```petek
kullan "markdown" md olarak

belge = md.belge_çöz("# Merhaba\n\nBu **kalın** ve `güvenli` bir [bağlantı](https://petek.dev).\n")
yaz(belge.html)
yaz(md.içindekiler_html(belge.başlıklar))
yaz(md.metin_etiketi("p", "1 < 2 & 3 > 1"))
```

## API Özeti

### Markdown Dönüştürme
- **`belge_çöz(kaynak, güvenli_url = doğru, başlık_kimliği = doğru)`** — `MarkdownBelge` döndürür: `html`, `başlıklar` (`Başlık`: `seviye`, `metin`, `kimlik`) ve `bağlantılar` (`Bağlantı`: `metin`, `hedef`).
- **`markdown_html(kaynak, güvenli_url = doğru, başlık_kimliği = doğru)`** — Yalnız üretilen HTML metnini döndürür.
- **`içindekiler_html(başlıklar)`** — Başlık listesinden `<nav class="icindekiler"><ul>...</ul></nav>` üretir.
- **Desteklenen sözdizimi:** `#..######` başlıklar (benzersiz Türkçe slug kimlikleri), paragraflar, `**kalın**`/`__kalın__`, `*eğik*`/`_eğik_`, `~~üstü çizili~~`, `` `kod` ``, çitli kod blokları (` ```dil ` / ` ~~~ `), sıralı/sırasız listeler, `>` alıntılar, `---` yatay çizgi, GFM hizalamalı tablolar, bağlantılar ve görseller.

### Güvenli HTML Yardımcıları
- **`html_kaçış(metin)`**, **`öznitelik_kaçış(metin)`** — `&`, `<`, `>`, `"`, `'` karakterlerini güvenli biçimde kaçırır.
- **`url_güvenli_mi(url)`** — `javascript:`, `vbscript:` ve `data:` şemalarını (boşluk/büyük-küçük harf gizlemeleri dahil) engeller.
- **`etiket(ad, içerik = "", öznitelikler = {}, kendiliğinden_kapanır = yanlış)`** ve **`metin_etiketi(ad, metin, öznitelikler = {})`**.
