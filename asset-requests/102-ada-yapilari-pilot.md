# 102 · Ada yapıları pilotu: 12 yapı, rüzgârgülü kanatları, yapım alanı, tabela

**Öncelik: ORTA** (Motivasyon M2a, 1. sınıf Türkçe patikası). Çocuk bir bölümü bitirince patikada yapıyı dokunarak kurar (`content/landmarks.json`). Bu parti 12 yapıyı, rüzgârgülünün ayrı dönen kanat katmanını, yapım alanını (`map.yapim_alani`) ve patika tabelasını (`map.tabela`) ister. Toplam 15 görsel.

Bu görseller gelene kadar oyun çalışır: `AssetRegistry` yer tutucu gösterir. Dosyayı tablodaki yola koymak yeterlidir; kod değişikliği gerekmez. Anahtar yolları `scripts/core/asset_paths.gd` kuralına göredir (`landmark.ruzgargulu.parca` → `landmarks/ruzgargulu/parca.png`).

- Her görsel bir **sprite**tır: arka planı silinir, şeffaf PNG kaydedilir, 1:1. Yapılar patikada yaklaşık 240 px gösterilir; silüet küçükte de okunaklı olmalı.
- Bütün yapılar **aynı ışık ve aynı bakış açısıyla** (3/4 görünüm: hafif önden, hafif yukarıdan) üretilmeli; patikada yan yana duracaklar. Önce 2–3 tanesini üretip birbirine uyduğunu kontrol et.
- Görsellerde yazı, harf ya da rakam yok (kitap sırtları, tabela, kutular boş). Cansız nesnelerde yüz yok; yalnızca kuş evindeki küçük kuşun gözü olabilir.
- Harf Vadisi paleti (yumuşak lavanta moru, şeker pembesi, krem) her promptun sonunda.
- **Bayrak direği:** Türk bayrağı doğru oranlarda ve saygılı çizilmeli (kırmızı zemin, beyaz ay ve yıldız); insan ve Atatürk görseli yok. Sahip bayrağı özellikle kontrol eder.
- **Rüzgârgülü:** direk (`ruzgargulu.png`) ve kanatlar (`ruzgargulu/parca.png`) **aynı boyda kare tuvalde** olmalı; oyun kanat katmanını direğin üstüne bindirip **tuvalin tam ortası** etrafında döndürür. Bu yüzden direğin göbeği tuvalin tam ortasında (yatayda ve dikeyde) durur; kanatlar önden (yüz yüze) çizilir, ışınsal simetriktir ve merkezleri de tuvalin tam ortasındadır. İki görseli üst üste koyup hizayı kontrol et.
- **Yapım alanı** yapı silüeti içermez.

Stil bloğu: `docs/assets/style-guide.md` → `STYLE_SPRITE`. Promptların sonunda tam metin olarak yer alıyor. İnsansız öğelerde kil adayının yanında `STYLE_REAL` aday da üretilir (style-guide §1.9); bayrak direği bunun dışındadır, yalnızca kil adayı üretilir.

## Özet tablo

| # | Dosya yolu | Oran | Referans | Ne |
|---|---|---|---|---|
| 1 | `assets/images/landmarks/okul_cani.png` | 1:1 | — | Okul çanı |
| 2 | `assets/images/landmarks/cop_kutusu.png` | 1:1 | — | Çöp kutusu |
| 3 | `assets/images/landmarks/bayrak_diregi.png` | 1:1 | — | Bayrak direği |
| 4 | `assets/images/landmarks/posta_kutusu.png` | 1:1 | — | Posta kutusu |
| 5 | `assets/images/landmarks/kus_evi.png` | 1:1 | — | Kuş evi |
| 6 | `assets/images/landmarks/fidan.png` | 1:1 | — | Fidan |
| 7 | `assets/images/landmarks/kitaplik.png` | 1:1 | — | Kitaplık |
| 8 | `assets/images/landmarks/okuma_banki.png` | 1:1 | — | Okuma bankı |
| 9 | `assets/images/landmarks/sahne.png` | 1:1 | — | Sahne |
| 10 | `assets/images/landmarks/ruzgargulu.png` | 1:1 | — | Rüzgârgülü |
| 11 | `assets/images/landmarks/cesme.png` | 1:1 | — | Çeşme |
| 12 | `assets/images/landmarks/trafik_isigi.png` | 1:1 | — | Trafik ışığı |
| 13 | `assets/images/landmarks/ruzgargulu/parca.png` | 1:1 | — | Rüzgârgülü dönen kanatlar |
| 14 | `assets/images/map/yapim_alani.png` | 1:1 | — | Yapım alanı |
| 15 | `assets/images/map/tabela.png` | 1:1 | — | Yol tabelası |

## Promptlar

### 1. `assets/images/landmarks/okul_cani.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok  
- **Açıklama:** Okul çanı. İnsan yok: ayrıca STYLE_REAL adayı.

```
Three-quarter view (seen from slightly above and slightly from the front), same camera angle and same light direction as all other landmarks in this batch. A small school bell: a chubby golden clay bell hanging from a short sturdy wooden frame with two posts and a crossbar, a short rope with a soft knob hanging from the clapper, standing on a small round lavender-purple clay base. No building, no person. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: soft lavender purple, bubblegum pink and cream accents.
```

### 2. `assets/images/landmarks/cop_kutusu.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok  
- **Açıklama:** Çöp kutusu. İnsan yok: ayrıca STYLE_REAL adayı.

```
Three-quarter view (seen from slightly above and slightly from the front), same camera angle and same light direction as all other landmarks in this batch. A cheerful rubbish bin: a chubby round clay bin in soft mint green with a slightly open round lid, a small recycling-style leaf shape embossed on the front (a plain leaf, no arrows, no letters), standing on a small round base. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: soft lavender purple, bubblegum pink and cream accents.
```

### 3. `assets/images/landmarks/bayrak_diregi.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok  
- **Açıklama:** Bayrak direği. İnsan yok; yalnızca kil adayı, STYLE_REAL adayı gerekmez.
- **Not:** Türk bayrağı doğru oranda (2:3), kırmızı zemin, beyaz ay ve yıldız; bayrak direğin en tepesinde (yarıya indirilmiş değil), yıldız hilalin açıklığının hemen dışında (hilalin içinde değil). Saygılı ve sade; insan, portre ya da başka sembol yok. Üretimden sonra bayrağı ölçü ve yön açısından sahip gözle kontrol eder. Yalnızca kil adayı üretilir; `STYLE_REAL` adayı gerekmez.

```
Three-quarter view (seen from slightly above and slightly from the front), same camera angle and same light direction as all other landmarks in this batch. A flagpole: a tall slim silver-grey clay pole with a small round golden ball on top, standing on a small round stone-like base, with the flag of Turkey flying at the very top of the pole, directly below the golden ball (full mast, never half-mast). The flag has the correct official proportions (height : length = 2 : 3, so the flag is one and a half times as long as it is tall), a plain red field (#E30A17) with one white crescent and one white five-pointed star placed to the left-centre: the crescent opens to the right and the star is placed just outside the crescent's opening, to the right of its horns, not inside the crescent. The flag hangs softly with only one gentle wave. The flag keeps its true red and white colours (the pastel palette applies only to the rest). Respectful, simple, clean and correctly drawn. No person, no portrait, no face, no other flags, no extra symbols. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: soft lavender purple, bubblegum pink and cream accents.
```

### 4. `assets/images/landmarks/posta_kutusu.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok  
- **Açıklama:** Posta kutusu. İnsan yok: ayrıca STYLE_REAL adayı.

```
Three-quarter view (seen from slightly above and slightly from the front), same camera angle and same light direction as all other landmarks in this batch. A post box: a chubby rounded clay mail box in soft sunny yellow, a curved top, a narrow mail slot on the front, a small round flap, standing on a short wooden post with a small round base. A single plain cream envelope shape (blank, no stamp, no writing) peeks out of the slot. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: soft lavender purple, bubblegum pink and cream accents.
```

### 5. `assets/images/landmarks/kus_evi.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok  
- **Açıklama:** Kuş evi. İnsan yok: ayrıca STYLE_REAL adayı.

```
Three-quarter view (seen from slightly above and slightly from the front), same camera angle and same light direction as all other landmarks in this batch. A birdhouse: a cute little wooden house with a pointed pinkish-brown roof, a round entrance hole, and a tiny perch, mounted on a short wooden post with a small round base. A tiny round pastel-blue clay bird sits on the perch (a bird may have two small eyes; the house has none). 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: soft lavender purple, bubblegum pink and cream accents.
```

### 6. `assets/images/landmarks/fidan.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok  
- **Açıklama:** Fidan. İnsan yok: ayrıca STYLE_REAL adayı.

```
Three-quarter view (seen from slightly above and slightly from the front), same camera angle and same light direction as all other landmarks in this batch. A young sapling: a thin wobbly brown trunk with five or six big round soft green leaves, planted in a small mound of brown clay soil, held by a short wooden stake. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: soft lavender purple, bubblegum pink and cream accents.
```

### 7. `assets/images/landmarks/kitaplik.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok  
- **Açıklama:** Kitaplık. İnsan yok: ayrıca STYLE_REAL adayı.

```
Three-quarter view (seen from slightly above and slightly from the front), same camera angle and same light direction as all other landmarks in this batch. A little bookcase: a chubby wooden bookcase with three shelves filled with colorful clay books in pink, lilac, cream and mint (spines and covers completely blank, no writing at all), a small rounded top. Standing on small round feet. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: soft lavender purple, bubblegum pink and cream accents.
```

### 8. `assets/images/landmarks/okuma_banki.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok  
- **Açıklama:** Okuma bankı. İnsan yok: ayrıca STYLE_REAL adayı.

```
Three-quarter view (seen from slightly above and slightly from the front), same camera angle and same light direction as all other landmarks in this batch. A reading bench: a cozy wooden park bench with a curved back and rounded armrests, a soft lilac cushion on the seat, and one blank closed book (no title) lying on the seat. Empty bench, no person. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: soft lavender purple, bubblegum pink and cream accents.
```

### 9. `assets/images/landmarks/sahne.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok  
- **Açıklama:** Sahne. İnsan yok: ayrıca STYLE_REAL adayı.

```
Three-quarter view (seen from slightly above and slightly from the front), same camera angle and same light direction as all other landmarks in this batch. A small open-air stage: a round wooden platform with two low steps, a soft pink curtain tied back on each side, a bubblegum-pink arch at the back with little cream scallops on top, and a plain lavender floor. Empty stage, no person, no instruments. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: soft lavender purple, bubblegum pink and cream accents.
```

### 10. `assets/images/landmarks/ruzgargulu.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok  
- **Açıklama:** Rüzgârgülü. İnsan yok: ayrıca STYLE_REAL adayı.
- **Not:** Kanatsız direk; kanatlar ayrı katmandır (aşağıdaki 13). Göbek tuvalin tam ortasında (yatayda ve dikeyde).

```
Three-quarter view (seen from slightly above and slightly from the front), same camera angle and same light direction as all other landmarks in this batch. The stationary part of a pinwheel windmill toy (WITHOUT its blades): a slim wooden pole standing on a small round base, with a round golden hub knob at the top where the blades will be attached. No blades, no flowers. The hub knob must sit at the exact centre of the image canvas, both horizontally and vertically (the pole runs from the canvas centre down to the base), so that the separate blades layer can be laid over it and rotated around the canvas centre. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: soft lavender purple, bubblegum pink and cream accents.
```

### 11. `assets/images/landmarks/cesme.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok  
- **Açıklama:** Çeşme. İnsan yok: ayrıca STYLE_REAL adayı.

```
Three-quarter view (seen from slightly above and slightly from the front), same camera angle and same light direction as all other landmarks in this batch. A drinking fountain: a chubby rounded stone-coloured clay fountain with a small basin on a short pedestal, a small curved tap spout, and a little arc of clear light-blue water falling from the spout into the basin. Water is a simple smooth clay shape, no text. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: soft lavender purple, bubblegum pink and cream accents.
```

### 12. `assets/images/landmarks/trafik_isigi.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok  
- **Açıklama:** Trafik ışığı. İnsan yok: ayrıca STYLE_REAL adayı.

```
Three-quarter view (seen from slightly above and slightly from the front), same camera angle and same light direction as all other landmarks in this batch. A traffic light: a chubby dark-grey-blue clay pole with a rounded box on top holding three round lamps, red on top, yellow in the middle, green on the bottom, all three softly lit and equally bright; standing on a small round base. No text, no crossing sign, no cars, no person. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: soft lavender purple, bubblegum pink and cream accents.
```

### 13. `assets/images/landmarks/ruzgargulu/parca.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok  
- **Açıklama:** Rüzgârgülü dönen kanatlar. Ayrı katman. Önden (yüz yüze) çizilir, ışınsal simetrik; `landmark.ruzgargulu` direğiyle aynı boyda kare tuval, saydam; dönme merkezi (kanat göbeği) tuvalin tam ortası, yatayda ve dikeyde. İnsan yok: ayrıca STYLE_REAL adayı.

```
Front view, seen straight on (face-on, not a three-quarter view), same light direction as all other landmarks in this batch. The rotating blades layer of a pinwheel, drawn alone: four rounded clay blades in bubblegum pink, lavender purple, cream and soft yellow, arranged like a classic pinwheel around a small round golden centre knob, radially symmetric around the knob. The centre knob sits at the exact centre of the image canvas, both horizontally and vertically, and the canvas size is identical to the pinwheel pole image (landmark.ruzgargulu, square 1:1), so that this layer can be laid over the pole image with its knob on the pole's hub and rotated around the canvas centre. The background is removed afterwards (transparent PNG). No pole, no base, no shadow. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: soft lavender purple, bubblegum pink and cream accents.
```

### 14. `assets/images/map/yapim_alani.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok  
- **Açıklama:** Yapım alanı. Yapı silüeti YOK. Çocuğa 'burada bir şey yapılacak' hissi verir; 240×240 alanın ortasında dururken yapı ile aynı yeri kaplar. İnsan yok: ayrıca STYLE_REAL adayı.

```
Three-quarter view (seen from slightly above and slightly from the front), same camera angle and same light direction as all other landmarks in this batch. A small empty construction plot seen from three-quarters above: a rounded patch of light sandy clay ground, four short wooden stakes at the corners joined by a loose cream rope, and a small tidy pile of building materials on one side (three wooden planks, a few round pebbles and one small pastel-coloured bucket). No building, no silhouette or outline of any building, no walls, no frame, no person, no tools in use. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: soft lavender purple, bubblegum pink and cream accents.
```

### 15. `assets/images/map/tabela.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok  
- **Açıklama:** Yol tabelası. Tabela tahtası boş (yazısız); 120×120 alanda gösterilir. İnsan yok: ayrıca STYLE_REAL adayı.

```
Three-quarter view (seen from slightly above and slightly from the front), same camera angle and same light direction as all other landmarks in this batch. A small wooden signpost: a short sturdy post with one blank rounded wooden board attached on top, slightly tilted, standing on a small mound of clay ground with two tiny grass tufts. The board is completely blank: no text, no letters, no numbers, no arrows, no symbols. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: soft lavender purple, bubblegum pink and cream accents.
```

## Teslim kontrol listesi
- [ ] 15 PNG şeffaf, 1:1, yazı/harf/rakam yok, tabloda yazılı yollarda.
- [ ] Yapılar aynı bakış açısı ve ışıkta; Harf Vadisi paletine uyuyor.
- [ ] Bayrak oranı ve yönü doğru; bayrak direğin tepesinde, yıldız hilalin açıklığının hemen dışında; insan/portre yok.
- [ ] Rüzgârgülü: direğin göbeği tuvalin tam ortasında (yatayda ve dikeyde); kanatlar önden (yüz yüze), ışınsal simetrik, göbekleri tuvalin tam ortasında, aynı tuval boyunda ve saydam; üst üste konunca iki göbek çakışıyor.
- [ ] Yapım alanında yapı silüeti yok; tabela boş.
- [ ] Bayrak direği dışındaki her öğe için kil adayının yanında `STYLE_REAL` adayı da üretildi; hangisinin kalacağına sahip karar verdi.
- [ ] Model, sürüm, tohum ve prompt kaydı tutuldu (`docs/assets/image-provenance.jsonl`); seçim ve onay sahibindir.
- [ ] `godot --headless --path . --import`, sonra `godot --headless --path . -s res://tools/missing_assets.gd` ile eksik listesinden çıktıkları doğrulandı.
