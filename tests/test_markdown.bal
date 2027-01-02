kullan "markdown" md olarak

işlev test_guvenli_html_yardimcilari()
    doğrula(md.html_kaçış("<a>\"x\" & 'y'</a>") == "&lt;a&gt;&quot;x&quot; &amp; &#39;y&#39;&lt;/a&gt;", "HTML kaçışı tüm özel karakterleri dönüştürmeli.")
    doğrula(md.etiket("div", "<b>ic</b>", {"id": "kutu", "class": "ana"}) == "<div class=\"ana\" id=\"kutu\"><b>ic</b></div>", "Öznitelikler sıralı ve kaçışlı olmalı.")
    doğrula(md.metin_etiketi("span", "x < y") == "<span>x &lt; y</span>", "metin_etiketi içeriği kaçırmalı.")
    doğrula(md.etiket("hr", "", {}, doğru) == "<hr>", "Kendiliğinden kapanan etiket çalışmalı.")

    doğrula(md.url_güvenli_mi("https://petek.dev/belge"), "https onaylanmalı.")
    doğrula(md.url_güvenli_mi("/yerel/sayfa.html"), "Göreli yol onaylanmalı.")
    doğrula(md.url_güvenli_mi("#baslik"), "Çapa bağlantısı onaylanmalı.")
    doğrula(md.url_güvenli_mi("mailto:bilgi@ornek.com"), "mailto onaylanmalı.")
    doğrula(değil md.url_güvenli_mi("javascript:alert(1)"), "javascript: engellenmeli.")
    doğrula(değil md.url_güvenli_mi("  JaVa\tScRiPt:alert(1)"), "Büyük/küçük harf ve boşlukla gizlenmiş javascript: engellenmeli.")
    doğrula(değil md.url_güvenli_mi("data:text/html,<script>1</script>"), "data: engellenmeli.")

işlev test_markdown_bloklar_ve_satir_ici()
    kaynak = "# İstanbul Rehberi\n\nBu **kalın**, *eğik*, ~~üstü çizili~~ ve `a < b` kodudur.\nKaçış: \\*yıldız\\*.\n\n## Bölümler\n\n- İlk [bağlantı](https://petek.dev)\n- Tehlikeli [tıkla](javascript:alert(1))\n\n1. Birinci\n2. İkinci\n\n> Alıntı satırı\n\n---\n\n```petek\nyaz(\"1 < 2\")\n```\n\n## Bölümler\n\n| Ad | Puan |\n|:---|---:|\n| Ada | **95** |\n| Can | 88 |\n"
    belge = md.belge_çöz(kaynak)

    doğrula(uzunluk(belge.başlıklar) == 3, "Üç başlık çıkarılmalı.")
    doğrula(belge.başlıklar[0].kimlik == "istanbul-rehberi", "Türkçe başlık kimliği üretilmeli.")
    doğrula(belge.başlıklar[1].kimlik == "bolumler" ve belge.başlıklar[2].kimlik == "bolumler-2", "Tekrarlı başlık kimlikleri benzersiz olmalı.")
    doğrula(uzunluk(belge.bağlantılar) == 1 ve belge.bağlantılar[0].hedef == "https://petek.dev", "Yalnız güvenli bağlantı kaydedilmeli.")

    doğrula(içerir_mi(belge.html, "<h1 id=\"istanbul-rehberi\">İstanbul Rehberi</h1>"), "H1 ve kimlik doğru olmalı.")
    doğrula(içerir_mi(belge.html, "<strong>kalın</strong>") ve içerir_mi(belge.html, "<em>eğik</em>") ve içerir_mi(belge.html, "<del>üstü çizili</del>"), "Satır içi vurgular çalışmalı.")
    doğrula(içerir_mi(belge.html, "<code>a &lt; b</code>"), "Satır içi kod kaçırılmalı.")
    doğrula(içerir_mi(belge.html, "Kaçış: *yıldız*."), "Ters eğik kaçışı çalışmalı.")
    doğrula(değil içerir_mi(belge.html, "javascript:"), "Güvensiz URL HTML'de yer almamalı.")
    doğrula(içerir_mi(belge.html, "<pre><code class=\"language-petek\">yaz(&quot;1 &lt; 2&quot;)</code></pre>"), "Kod bloğu dil sınıfı ve kaçışlı olmalı.")
    doğrula(içerir_mi(belge.html, "<blockquote>\n<p>Alıntı satırı</p>\n</blockquote>"), "Alıntı bloğu çalışmalı.")
    doğrula(içerir_mi(belge.html, "<hr>"), "Yatay çizgi üretilmeli.")
    doğrula(içerir_mi(belge.html, "<th style=\"text-align:right\">Puan</th>") ve içerir_mi(belge.html, "<td style=\"text-align:right\"><strong>95</strong></td>"), "GFM tablosu ve hizalama çalışmalı.")

    toc = md.içindekiler_html(belge.başlıklar)
    doğrula(içerir_mi(toc, "href=\"#bolumler-2\""), "İçindekiler bağlantıları doğru olmalı.")
