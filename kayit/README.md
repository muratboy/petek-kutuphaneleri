# kayit

Oyun kayıtları ve uygulama ayarları için sürümlü, RFC 1950 Adler-32 sağlama kodlu, düz metin ve dosya tabanlı kayıt kütüphanesi.

Tüm değerler deterministik (sıralı anahtarlı), insan tarafından okunabilir ve kaçış karakterli bir metin biçimine dökülür; bu sayede hem yorumlayıcıda, hem `--hızlı` kipinde, hem yerel derlemede (`petek derle`), hem de tarayıcı motorunda (bellek içi metinle) birebir aynı çalışır.

## Hızlı Kullanım

```petek
kullan "kayit" ky olarak

k = ky.Kayıt(2)
k.koy_tam("puan", 1450)
k.koy_tam("seviye", 15)
k.koy_mantık("ses_acik", doğru)
k.koy_metin("tema", "koyu")
k.koy_liste("etiketler", ["baslangic", "usta", "hizli"])

metin_hali = k.metne_dök()
geri = ky.metinden_yükle(metin_hali, sağlama_zorunlu: doğru)
yaz("Puan:", geri.tam_al("puan"), "Tema:", geri.metin_al("tema"))
```

### Sürüm Yükseltme (Migration)

```petek
kullan "kayit" ky olarak

eski_kayit = ky.Kayıt(1)
eski_kayit.koy_tam("puan", 1450)

işlev yukselt(kayıt, surum)
    eğer surum == 1 ise
        # v1 -> v2: puan değerinden seviye hesapla
        kayıt.koy_tam("seviye", kayıt.tam_al("puan") // 100)

ky.sürüm_yükselt(eski_kayit, 2, yukselt)
yaz("Sürüm:", eski_kayit.sürüm, "Seviye:", eski_kayit.tam_al("seviye"))
```

## API Özeti

### `Kayıt(sürüm = 1)`
- Yazma: `koy_metin`, `koy_tam`, `koy_gerçek`, `koy_mantık`, `koy_liste`
- Okuma: `metin_al`, `tam_al`, `gerçek_al`, `mantık_al`, `liste_al`
- Yardımcılar: `var_mı`, `sil`, `anahtarlar_sıralı`, `sayı_ekle`, `en_büyük_güncelle`, `kopyala`
- Çıktı: `metne_dök(sağlamalı = doğru)`, `dosyaya_kaydet(yol, sağlamalı = doğru)`

### Modül İşlevleri
- `sağlama_kodu(metin)` — 8 karakterlik onaltılık Adler-32 sağlama kodu.
- `metinden_yükle(metin, sağlama_zorunlu = yanlış)` — metni çözer ve sağlama kodunu doğrular.
- `dosyadan_yükle(yol, sağlama_zorunlu = yanlış)` — dosyadan okur ve doğrular.
- `güvenli_dosyadan_yükle(yol, varsayılan_sürüm = 1)` — dosya yoksa ya da bozulmuşsa temiz `Kayıt` döndürür.
- `sürüm_yükselt(kayıt, hedef_sürüm, yükseltici)` — sürümü adım adım hedef sürüme taşır.
