# 106 · Ada yapıları pilotu: ses efektleri (inşa + oyuncak sesleri)

**Öncelik: DÜŞÜK** (Motivasyon M2a). Kodun kullandığı ama `assets/audio/sfx/` içinde dosyası olmayan 15 efekt anahtarı: 3 inşa sesi ve Ağaç Evi / ada yapılarındaki 12 oyuncak sesi. (Kontrol: `grep -ohr "sfx\.[a-z_]*" content scenes scripts autoload | sort -u`; mevcut dosyalar: balloon_pop, correct, drop, page_turn, pickup, star, sticker, tap, wrong.)

> Bu dosya eklenmeden de oyun çalışır: dosyası olmayan efekt sessiz geçilir. **Hiçbir şey sahibin açık onayı olmadan indirilmez ya da üretilmez.** Seçim ve onay sahibindir; onaylanmamış ses `assets/`'e girmez.

## Kaynak kuralı
- Yalnızca **CC0** kayıtlar (elle bulunur; indirmeden önce dosya adı, kaynak ve boyut sahibe sorulur) ya da **kodla üretilmiş** sesler (`earshot`). Higgsfield'in müzik/efekt modelleri kullanılmaz.
- Her dosyanın yanına kaynak ve lisans kaydı konur: `<ad>.source.json` + `SOURCES.md` satırı (dosya, ne olduğu, üretildi/indirildi, araç ya da URL, yazar, lisans, tarih).
- Biçim: mono `.ogg`, 44,1 kHz. Seviye: önceki efektlerle aynı (yaklaşık −16 LUFS kısa süreli; tepe −3 dBFS altında).
- Ortak ses ölçütü: **yumuşak, çocuk dostu**, keskin tiz yok, ani yüksek patlama yok; dinleyerek (`earshot`) kontrol edilir.

## Özet tablo

| # | anahtar | Dosya yolu | Açıklama | Azami süre | Ses seviyesi / karakter |
|---|---|---|---|---|---|
| 1 | `sfx.build_step` | `assets/audio/sfx/build_step.ogg` | Kısa, yumuşak tahta 'tok' (ahşap bir blokun hafif oturması). İnşada her dokunuşta çalar; 0,25 sn aralıkla art arda tetiklenebilir. | ≤ 0,2 sn | Yumuşak, tok orta frekans; keskin tiz ve tıkırtı yok; kuyruk uzamaz. |
| 2 | `sfx.build_done` | `assets/audio/sfx/build_done.ogg` | Kısa, yumuşak kutlama: iki üç notalık yumuşak yükselen çınlama ya da küçük bir 'tada'. Yapı bittiğinde bir kez çalar. | ≤ 1,5 sn | Yumuşak, çocuğu ürkütmeyen; alkış ya da korna yok; keskin tiz yok. |
| 3 | `sfx.hammer` | `assets/audio/sfx/hammer.ogg` | Küçük oyuncak tahta çekiç vuruşu: yumuşak, tok bir 'tak'. Yapım alanında çalar. | ≤ 0,4 sn | Yumuşak; metalik çınlama ve sert vuruş yok. |
| 4 | `sfx.toy_bell` | `assets/audio/sfx/toy_bell.ogg` | Küçük bir çanın tek, tatlı çınlaması (okul çanı ve rüzgâr çanı oyuncağı). | ≤ 1,2 sn | Yumuşak ve sıcak; tiz ve rahatsız edici yüksek harmonik yok. |
| 5 | `sfx.toy_bird` | `assets/audio/sfx/toy_bird.ogg` | Kısa, neşeli bir kuş ötüşü (iki üç cıvıltı). | ≤ 1,0 sn | Hafif, yumuşak; çığlık gibi keskin değil. |
| 6 | `sfx.toy_boing` | `assets/audio/sfx/toy_boing.ogg` | Yaylanan oyuncağın yumuşak 'boing'i (minder, top, at, küre). | ≤ 0,6 sn | Yumuşak, kısa; sert vurgu yok. |
| 7 | `sfx.toy_drum` | `assets/audio/sfx/toy_drum.ogg` | Küçük bir davulda iki yumuşak vuruş ('dum dum'). | ≤ 0,8 sn | Yumuşak, tok; gürültülü ya da sert değil. |
| 8 | `sfx.toy_music` | `assets/audio/sfx/toy_music.ogg` | Müzik kutusundan dört beş notalık tatlı bir melodi parçası (telifsiz, özgün). | ≤ 2,0 sn | Yumuşak, ince ama tiz değil; yavaş tempo. |
| 9 | `sfx.toy_page` | `assets/audio/sfx/toy_page.ogg` | Kitap sayfası çevirme hışırtısı (kısa). | ≤ 0,6 sn | Yumuşak; yüksek frekans hışırtısı bastırılmış. |
| 10 | `sfx.toy_squeak` | `assets/audio/sfx/toy_squeak.ogg` | Peluş ayının yumuşak, sevimli 'cik'i. | ≤ 0,4 sn | Çok yumuşak; delici tiz ses yok. |
| 11 | `sfx.toy_water` | `assets/audio/sfx/toy_water.ogg` | Birkaç su damlası ve hafif bir şıpırtı (çeşme, deniz kabuğu, gemi). | ≤ 1,2 sn | Yumuşak, ferah; sert sıçrama yok. |
| 12 | `sfx.toy_whistle` | `assets/audio/sfx/toy_whistle.ogg` | Oyuncak trenin kısa, tatlı düdüğü. | ≤ 0,8 sn | Yumuşak, orta perde; keskin tiz düdük yok. |
| 13 | `sfx.toy_whoosh` | `assets/audio/sfx/toy_whoosh.ogg` | Küçük roketin kısa, yumuşak 'vıııt'ı. | ≤ 0,8 sn | Yumuşak; gürültü patlaması yok, yavaş giriş ve çıkış. |
| 14 | `sfx.toy_wood` | `assets/audio/sfx/toy_wood.ogg` | İki tahta bloğun hafif birbirine çarpması ('tok tok'). | ≤ 0,5 sn | Yumuşak, tok; sert çıtırtı yok. |
| 15 | `sfx.toy_xylophone` | `assets/audio/sfx/toy_xylophone.ogg` | Ksilofonda yukarı doğru üç dört notalık kısa bir gam. | ≤ 1,0 sn | Yumuşak çubuk sesi; tiz ve çınlayan değil. |

## Teslim kontrol listesi
- [ ] 15 dosya tabloda yazılı yollarda, azami süreleri aşmıyor.
- [ ] Her dosyanın kaynak/lisans kaydı yanında (CC0 ya da kodla üretilmiş).
- [ ] `build_step` art arda hızlı dokunuşta yorucu ya da üst üste binen bir ses çıkarmıyor.
- [ ] `godot --headless --path . --import` ve `tools/missing_assets.gd` ile eksik listesinden çıktıkları doğrulandı.
