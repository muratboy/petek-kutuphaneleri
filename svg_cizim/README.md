# svg_cizim

Saf `.bal` ile yazılmış, dış bağımlılıksız bildirimsel **2B SVG vektör tuvali** ve hazır **veri grafikleri** (`çubuk_grafik`, `çizgi_grafik`, `pasta_grafik`).

Sayı biçimlendirmesi tamsayı yuvarlama tabanlıdır; yorumlayıcı, `--hızlı`, `petek derle` ve `petek derle --hızlı-gerçek` kiplerinin dördünde de bayt bayt özdeş SVG çıktısı üretir.

## Hızlı Kullanım

```petek
kullan "svg_cizim" svg olarak

t = svg.SvgTuval(320, 180, arka_plan: "#f8fafc", başlık: "Örnek")
t.dikdörtgen(20, 20, 120, 80, dolgu: "#2563eb", köşe: 8)
t.daire(220, 90, 45, dolgu: "#059669", çizgi: "#ffffff", çizgi_kalınlığı: 3)
t.metin(160, 155, "Petek SVG", boyut: 16, hiza: "middle", kalın: doğru)
t.dosyaya_yaz("ornek.svg")

grafik = svg.çubuk_grafik(["Oca", "Şub", "Mar"], [120, 185, 150], başlık: "Aylık Veri")
```

## API Özeti

- **`SvgTuval(genişlik = 400, yükseklik = 300, arka_plan = "", başlık = "")`**:
  - **Tanımlar:** `doğrusal_geçiş(kimlik, duraklar, ...)`, `radyal_geçiş(kimlik, duraklar, ...)` (`GeçişDurağı(konum, renk, saydamlık = 1.0)`), `tanım_ekle(ham_svg)`.
  - **Şekiller:** `dikdörtgen`, `daire`, `elips`, `çizgi`, `çoklu_çizgi`, `çokgen`, `yol`, `metin`.
  - **Gruplama ve Çıktı:** `grup_başlat(dönüşüm = "", saydamlık = 1.0, sınıf = "")`, `grup_bitir()`, `svg_metne()`, `dosyaya_yaz(yol)`.
- **Veri Grafikleri:**
  - `çubuk_grafik(etiketler, değerler, başlık = "", genişlik = 640, yükseklik = 360, renk = "#2563eb")`
  - `çizgi_grafik(etiketler, değerler, başlık = "", genişlik = 640, yükseklik = 360, renk = "#059669", alan_dolgusu = doğru)`
  - `pasta_grafik(etiketler, değerler, başlık = "", genişlik = 560, yükseklik = 360, renkler = [])`
- **Yardımcı:** `xml_kaçış(metin)`.
