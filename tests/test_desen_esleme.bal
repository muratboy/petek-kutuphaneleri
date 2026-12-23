kullan "desen_esleme" de olarak

işlev _export_donustur(es)
    döndür es.grup(1) + " " + es.grup(2)

işlev _import_donustur(es)
    döndür "const {{" + es.grup(1) + "}} = __m." + es.grup(2) + ";"

işlev test_temel_esleme_ve_siniflar()
    # ara, baştan_eşle, tam_eşle
    es = de.ara("\\d+", "fiyat: 145 TL")
    doğrula(es != boş ve es.grup(0) == "145" ve es.başlangıç == 7 ve es.bitiş == 10, "ara konum ve değer tutmalı.")
    doğrula(de.baştan_eşle("\\d+", "fiyat: 145") == boş, "baştan_eşle ortadan eşleşmemeli.")
    doğrula(de.baştan_eşle("\\w+", "fiyat: 145").grup(0) == "fiyat", "baştan_eşle baştan eşleşmeli.")
    doğrula(de.tam_eşle("[a-z]+", "abc1") == boş ve de.tam_eşle("[a-z]+", "abc") != boş, "tam_eşle tüm metni kapsamalı.")

    # Özel sınıflar \s \S \w \W \d \D ve olumsuz karakter sınıfı
    doğrula(de.tümünü_bul("\\S+", "  bir  iki\tüç  ") == ["bir", "iki", "üç"], "\\S+ sözcükleri bulmalı.")
    doğrula(de.tümünü_bul("\\D+", "a12bc3d") == ["a", "bc", "d"], "\\D+ rakam dışını bulmalı.")
    doğrula(de.tümünü_bul("\\W+", "ab_1!@#cd") == ["!@#"], "\\W+ sözcük dışını bulmalı.")
    doğrula(de.ara("[^}}]+", "abc}}def").grup(0) == "abc", "Olumsuz karakter sınıfı çalışmalı.")

    # Türkçe UTF-8 karakter konumları (bayt değil karakter indeksi)
    es_tr = de.ara("(\\w+)", "Çiçek: 42")
    doğrula(es_tr.grup(1) == "Çiçek" ve es_tr.başlangıç == 0 ve es_tr.bitiş == 5, "UTF-8 karakter konumları doğru olmalı.")
    es_tr2 = de.ara("(\\d+)", "Çiçek: 42")
    doğrula(es_tr2.grup(1) == "42" ve es_tr2.başlangıç == 7 ve es_tr2.bitiş == 9, "UTF-8 sonrası sayı konumu doğru olmalı.")

işlev test_nicelik_tembel_ve_secenek()
    # Açgözlü ve tembel nicelikleyiciler (*, +, ?, *?, +?, {n,m})
    doğrula(de.ara("<.*>", "<a><b>").grup(0) == "<a><b>", "Açgözlü .* en uzun eşleşmeyi bulmalı.")
    doğrula(de.ara("<.*?>", "<a><b>").grup(0) == "<a>", "Tembel .*? en kısa eşleşmeyi bulmalı.")
    doğrula(de.ara("a+?", "aaaa").grup(0) == "a", "Tembel +? en az 1 eşleşmeli.")
    doğrula(de.tümünü_bul("\\b[a-z]{{2,4}}\\b", "a ab abc abcd abcde") == ["ab", "abc", "abcd"], "{{n,m}} aralığı doğru çalışmalı.")
    doğrula(de.tümünü_bul("(?:kedi|köpek)", "kedi ve köpek ile kuş") == ["kedi", "köpek"], "Yakalamayan grup ve seçenek çalışmalı.")

    # Sıfır genişlikli tekrarda sonsuz döngü olmamalı
    doğrula(de.ara("(a*)*b", "aaab").grup(0) == "aaab", "Sıfır genişlikli tekrar güvenle sonlanmalı.")

    # Çok satır kipi (^ ve $)
    satirlar = "ilk\nikinci\nüçüncü"
    doğrula(de.tümünü_bul("^\\w+", satirlar, yanlış) == ["ilk"], "Tek satır kipinde ^ yalnız başta eşleşmeli.")
    doğrula(de.tümünü_bul("^\\w+", satirlar, doğru) == ["ilk", "ikinci", "üçüncü"], "Çok satır kipinde ^ her satır başında eşleşmeli.")
    doğrula(de.tümünü_bul("\\w+$", satirlar, doğru) == ["ilk", "ikinci", "üçüncü"], "Çok satır kipinde $ her satır sonunda eşleşmeli.")

işlev test_modul_css_ve_yol_desenleri()
    # 1. Modül import deseni (çok satır + yakalayan gruplar + [^}])
    import_d = de.derle("^import\\s*\\{{([^}}]*)\\}}\\s*from\\s*'\\./(\\w+)\\.js';\\s*$", doğru)
    # 2. Modül export deseni (çok satır + seçenekli grup)
    export_d = de.derle("^export\\s+(const|let|function|class|async function)\\s+(\\w+)", doğru)
    # 3. Çözülemeyen import kontrolü
    kalan_import_d = de.derle("^import\\s", doğru)

    js_kaynak = "import {{ A, B }} from './ayar.js';\nimport {{ c }} from './yardimci.js';\nexport const X = 1;\nexport async function yukle() {{}}\nexport class Motor {{}}\n"

    adlar = []
    her es içinde export_d.eşleşmeleri_gez(js_kaynak)
        adlar.ekle(es.grup(2))
    doğrula(adlar == ["X", "yukle", "Motor"], "Export eşleşmeleri tam bulunmalı.")

    donusmus = export_d.değiştir_işlevle(_export_donustur, js_kaynak)
    donusmus = import_d.değiştir_işlevle(_import_donustur, donusmus)
    doğrula(kalan_import_d.ara(donusmus) == boş, "Tüm geçerli import satırları dönüşmeli.")
    doğrula(içerir_mi(donusmus, "const {{ A, B }} = __m.ayar;"), "Import dönüşümü tutmalı.")
    doğrula(içerir_mi(donusmus, "async function yukle()"), "Async export dönüşümü tutmalı.")
    doğrula(kalan_import_d.ara("import x from 'dis.js';") != boş, "Çözülemeyen import yakalanmalı.")

    # Metin şablonlu değiştir (\1 \2)
    doğrula(export_d.değiştir("\\1 \\2", "export let sayac = 0;") == "let sayac = 0;", "Geri referanslı değiştir çalışmalı.")

    # 4. CSS font deseni (tembel .*? + çoklu grup)
    css_d = de.derle("font-weight:(\\d+);.*?url\\(\\.\\./fonts/([^)]+)\\).*?unicode-range:([^;]+);")
    css_ornek = "@font-face{{font-family:'Ornek';font-weight:400;src:url(../fonts/ornek-400.woff2) format('woff2');unicode-range:U+0000-00FF;}}@font-face{{font-family:'Ornek';font-weight:700;src:url(../fonts/ornek-700.woff2) format('woff2');unicode-range:U+0100-02AF;}}"
    css_son = css_d.tüm_grupları_bul(css_ornek)
    doğrula(uzunluk(css_son) == 2, "İki CSS font bloğu bulunmalı.")
    doğrula(css_son[0] == ["400", "ornek-400.woff2", "U+0000-00FF"], "İlk CSS font grubu yanlış.")
    doğrula(css_son[1] == ["700", "ornek-700.woff2", "U+0100-02AF"], "İkinci CSS font grubu yanlış.")

    # 5. HTML varlık yolu deseni (karakter sınıfı + yakalamayan grup)
    yol_d = de.derle("assets/media/[A-Za-z0-9_./-]+\\.(?:avif|webp|png|jpg|svg)")
    html_ornek = "<img src=\"assets/media/ikon_1.avif\"><img src=\"assets/media/alt/arka-plan.webp\"><img src=\"assets/media/yok.gif\">"
    doğrula(yol_d.tümünü_bul(html_ornek) == ["assets/media/ikon_1.avif", "assets/media/alt/arka-plan.webp"], "Varlık yolu deseni doğru yolları bulmalı.")

işlev test_kenar_durumlar_ve_hatalar()
    # Sınırlı değiştirme ve \g<N>
    doğrula(de.değiştir("(\\w+)", "[\\g<1>]", "bir iki üç", 2) == "[bir] [iki] üç", "Sınırlı değiştirme ve \\g<1> çalışmalı.")

    # İsteğe bağlı eşleşmeyen grup ve aralık
    es = de.ara("(a)(b)?(c)", "ac")
    doğrula(es != boş ve es.grup_var_mı(1) ve değil es.grup_var_mı(2) ve es.grup_var_mı(3), "grup_var_mı isteğe bağlı grubu ayırt etmeli.")
    doğrula(es.grup(2) == "" ve es.aralık(2) == [-1, -1] ve es.aralık(3) == [1, 2], "Eşleşmeyen grubun aralığı [-1, -1] olmalı.")

    # nokta_tümü kipi (. yeni satırı eşler)
    doğrula(de.ara("a.b", "a\nb", yanlış, yanlış) == boş, "Varsayılan kip '.' ile \\n eşlememeli.")
    doğrula(de.ara("a.b", "a\nb", yanlış, doğru) != boş, "nokta_tümü kipinde '.' ile \\n eşleşmeli.")

    # Geçersiz desenler hata fırlatmalı
    bozuklar = ["(abc", "[a-z", "*abc", "a{{5,2}}", "abc\\"]
    her d içinde bozuklar
        değişken yak = yanlış
        dene
            de.derle(d)
        yakala h
            yak = doğru
        doğrula(yak, "Geçersiz desen hata fırlatmalı: " + d)

işlev test_bos_eslesme_sonrasi()
    # Boş eşleşmeden sonra aynı konumda boş olmayan eşleşme de aranır; hiçbir eşleşme atlanmaz
    doğrula(de.tümünü_bul("\\b|\\w+", "ab") == ["", "ab", ""], "Boş eşleşme aynı yerdeki sözcüğü atlatmamalı.")
    doğrula(de.değiştir("^|,", "<\\0>", ",a,b") == "<><,>a<,>b", "Baştaki virgül boş eşleşmeden sonra da bulunmalı.")
    doğrula(de.değiştir("^|,", "-", ",a,b", 2) == "--a,b", "Sınır boş eşleşmeleri de saymalı.")
    doğrula(de.değiştir("x*", "-", "abxd") == "-a-b--d-", "Boş eşleşen desen her konumda değişmeli.")
    doğrula(de.değiştir_işlevle("|a", _koseli, "ab") == "[][a][]b[]", "değiştir_işlevle aynı eşleşmeleri gezmeli.")
    doğrula(uzunluk(de.eşleşmeleri_gez("a*", "baac")) == 4, "a* 'baac' içinde dört kez eşleşmeli.")

işlev _koseli(es)
    döndür "[" + es.grup(0) + "]"

işlev test_desteklenmeyen_sozdizimi()
    # Tanınmayan söz dizimi harf olarak okunmamalı, hata fırlatmalı
    her d içinde ["(\\w)\\1", "\\x41", "\\p", "[\\x41]", "(?=a)", "(?!a)", "(?<=a)b", "(?P<ad>a)", "(?i)a", "a++", "a**", "a???", "a{{2}}{{3}}", "^*"]
        değişken yak = yanlış
        dene
            de.derle(d)
        yakala h
            yak = doğru
        doğrula(yak, "Desteklenmeyen desen hata fırlatmalı: " + d)

    # Benzer görünen geçerli yazımlar
    doğrula(de.tam_eşle("a{{,2}}", "aa") != boş ve de.tam_eşle("a{{,2}}", "aaa") == boş, "{{,m}} en çok m kez eşlemeli.")
    doğrula(de.tam_eşle("(?:a+)+", "aaa") != boş ve de.tam_eşle("ab(?:$)?", "ab") != boş, "Gruba alınan tekrar ve çapa yeniden nicelenebilmeli.")
    doğrula(de.tam_eşle("a{{x\\.\\-", "a{{x.-") != boş, "Nicelikleyici olmayan ayraç ve noktalama kaçışları kendisini eşlemeli.")
    doğrula(de.ara("[\\b]", bayttan_metin([97, 8])).başlangıç == 1, "Sınıf içinde \\b geri silme karakteri olmalı.")
