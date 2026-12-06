# 109 · Ada yapıları: bütün bölgeler, ses efektleri (2 yeni oyuncak sesi)

**Öncelik: DÜŞÜK** (Motivasyon M2b). M2b'de yapı oyuncaklarına eklenen, dosyası olmayan 2 yeni efekt anahtarı: `sfx.toy_coin` (kumbara) ve `sfx.toy_sand` (elek). Diğer yeni yapıların oyuncak sesleri (`sfx.toy_bell`, `sfx.toy_bird`, `sfx.toy_water`, `sfx.toy_whoosh`, `sfx.toy_wood`) 106'daki anahtarlardır; bu partide yeniden istenmez. (Kontrol: `grep -ohr "sfx\.[a-z_]*" content scenes scripts autoload | sort -u`.)

> Bu dosya eklenmeden de oyun çalışır: dosyası olmayan efekt sessiz geçilir. **Hiçbir şey sahibin açık onayı olmadan indirilmez ya da üretilmez.** Seçim ve onay sahibindir; onaylanmamış ses `assets/`'e girmez.

## Kaynak kuralı
- Yalnızca **CC0** kayıtlar (elle bulunur; indirmeden önce dosya adı, kaynak ve boyut sahibe sorulur) ya da **kodla üretilmiş** sesler (`earshot`). Higgsfield'in müzik/efekt modelleri kullanılmaz.
- Her dosyanın yanına kaynak ve lisans kaydı konur: `<ad>.source.json` + `SOURCES.md` satırı (dosya, ne olduğu, üretildi/indirildi, araç ya da URL, yazar, lisans, tarih).
- Biçim: mono `.ogg`, 44,1 kHz. Seviye: önceki efektlerle aynı (yaklaşık −16 LUFS kısa süreli; tepe −3 dBFS altında).
- Ortak ses ölçütü: **yumuşak, çocuk dostu**, keskin tiz yok, ani yüksek patlama yok; dinleyerek (`earshot`) kontrol edilir.

## Özet tablo

| # | anahtar | Dosya yolu | Açıklama | Azami süre | Ses seviyesi / karakter |
|---|---|---|---|---|---|
| 1 | `sfx.toy_coin` | `assets/audio/sfx/toy_coin.ogg` | Kumbaraya düşen tek bir madeni paranın yumuşak, kısa 'tıngır'ı. | ≤ 0,6 sn | Yumuşak, sıcak; metalik çınlaması kısa, tiz ve delici değil. |
| 2 | `sfx.toy_sand` | `assets/audio/sfx/toy_sand.ogg` | Elekten ince kumun akması: kısa, yumuşak bir 'şışşş' ve birkaç küçük taşın hafif tıkırtısı. | ≤ 1,0 sn | Çok yumuşak; yüksek frekans hışırtısı bastırılmış, ani patlama yok. |

## Teslim kontrol listesi
- [ ] 2 dosya tabloda yazılı yollarda, azami süreleri aşmıyor.
- [ ] Her dosyanın kaynak/lisans kaydı yanında (CC0 ya da kodla üretilmiş).
- [ ] Dinlenerek doğrulandı: yumuşak, çocuk dostu, keskin tiz yok.
- [ ] `godot --headless --path . --import` ve `tools/missing_assets.gd` ile eksik listesinden çıktıkları doğrulandı.
