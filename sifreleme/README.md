# sifreleme

Saf `.bal` ile yazılmış bütünlük özetleri (**CRC32**, **FNV-1a 32-bit**, **DJB2**, **SHA-256**), standart metin/ikili kodlamalar (**RFC 4648 Base64**, **Base64url**, **Onaltılık / Hex**, **RFC 3986 URL**) ve Türkçe 29 harfli alfabe destekli eğitim şifreleri (**Sezar**, **Vigenère**, **XOR**).

> **Not:** Sezar, Vigenère ve XOR işlevleri eğitim, bulmaca ve hafif gizleme amaçlıdır; parola saklama ya da kriptografik güvenlik için kullanılmaz.

## Hızlı Kullanım

```petek
kullan "sifreleme" sf olarak

yaz("CRC32:", sf.crc32("123456789"))                      # cbf43926
yaz("FNV-1a:", sf.fnv1a("foobar"))                        # bf9cf968
yaz("SHA-256:", sf.sha256("abc"))                         # ba7816bf...
b64 = sf.base64_kodla("Petek & Arı")
yaz("Base64:", b64, "->", sf.base64_çöz(b64))
yaz("Base64url:", sf.base64url_bayt_kodla([251, 255, 191]))
yaz("URL:", sf.url_kodla("İstanbul & İzmir"))
yaz("Vigenère:", sf.vigenere_şifrele("Merhaba", "petek"))
```

## API Özeti

- **Özetler:** `crc32(metin)`, `crc32_sayı(metin)`, `crc32_bayt(baytlar)`, `crc32_bayt_sayı(baytlar)`, `crc32_ogg(baytlar)`, `crc32_ogg_sayı(baytlar)`, `fnv1a(metin)`, `fnv1a_sayı(metin)`, `djb2(metin)`, `sha256(metin)`, `sha256_bayt(baytlar)`.
- **Base64:** `base64_kodla(metin)`, `base64_çöz(kod)`, `base64_bayt_kodla(baytlar)`, `base64_bayt_çöz(kod)`.
- **Base64url:** `base64url_kodla(metin, dolgulu = yanlış)`, `base64url_çöz(kod)`, `base64url_bayt_kodla(baytlar, dolgulu = yanlış)`, `base64url_bayt_çöz(kod)`.
- **Onaltılık (Hex):** `onaltılık_kodla(metin)`, `onaltılık_çöz(kod)`, `onaltılık_bayt_kodla(baytlar)`, `onaltılık_bayt_çöz(kod)`.
- **URL:** `url_kodla(metin)`, `url_çöz(kod)`.
- **Eğitim Şifreleri:** `sezar_şifrele`, `sezar_çöz`, `vigenere_şifrele`, `vigenere_çöz`, `xor_bayt`.
