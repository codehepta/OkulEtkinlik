# 103 · Bilge'nin Ağaç Evi: ikinci süs grubu (18 yeni süs)

**Öncelik: DÜŞÜK** (Motivasyon M2a). Ağaç Evi kataloğu 12'den 30 süse çıktı (`content/tree_house.json`, 13–30. sıra). Çocuk bir üniteyi bitirince sıradaki süs açılır (ünite başına bir süs; sayaç ya da yıldız eşiği yok). Bu parti yeni 18 süsü ister; ilk 12 süs 023'te istenmişti ve üretildi.

Bu görseller gelene kadar oyun her süs için adını yazan renkli bir yer tutucu gösterir. Dosyayı tablodaki yola koymak yeterlidir; kod değişikliği gerekmez.

- Her süs bir **sprite**tır: arka planı silinir, şeffaf PNG kaydedilir, 1:1, **023'teki mevcut 12 süsle aynı boy ve çerçevede** (oyunda yaklaşık 200 px; silüet küçükte de okunaklı). Önce 2–3 tanesini üretip mevcut süslerin yanına koyarak boy ve ışık uyumunu kontrol et.
- Süsler oda içinde yan yana duracağı için **aynı ışık ve aynı bakış açısıyla** (hafif önden, hafif yukarıdan) üretilmeli.
- Görsellerde yazı, harf ya da rakam yok. Cansız süslerde yüz yok; yalnızca peluş ayı, sallanan at ve yemlikteki kuşun gözü olabilir.
- Ağaç Evi paleti (sıcak ahşap kahveleri, turuncu ışık, yumuşak yeşiller) her promptun sonunda.

Stil bloğu: `docs/assets/style-guide.md` → `STYLE_SPRITE`. Promptların sonunda tam metin olarak yer alıyor. İnsansız öğelerde kil adayının yanında `STYLE_REAL` aday da üretilir (style-guide §1.9).

## Özet tablo

| # | Dosya yolu | Oran | Referans | Ne |
|---|---|---|---|---|
| 1 | `assets/images/decor/ucurtma.png` | 1:1 | — | Uçurtma. |
| 2 | `assets/images/decor/oyuncak_tren.png` | 1:1 | — | Oyuncak tren. |
| 3 | `assets/images/decor/ksilofon.png` | 1:1 | — | Ksilofon. |
| 4 | `assets/images/decor/yapboz.png` | 1:1 | — | Yapboz. |
| 5 | `assets/images/decor/renkli_top.png` | 1:1 | — | Renkli top. |
| 6 | `assets/images/decor/sallanan_at.png` | 1:1 | — | Sallanan at. |
| 7 | `assets/images/decor/kus_yemligi.png` | 1:1 | — | Kuş yemliği. |
| 8 | `assets/images/decor/teraryum.png` | 1:1 | — | Teraryum. |
| 9 | `assets/images/decor/deniz_kabugu.png` | 1:1 | — | Deniz kabuğu. |
| 10 | `assets/images/decor/muzik_kutusu.png` | 1:1 | — | Müzik kutusu. |
| 11 | `assets/images/decor/boya_paleti.png` | 1:1 | — | Boya paleti. |
| 12 | `assets/images/decor/tahta_bloklar.png` | 1:1 | — | Tahta bloklar. |
| 13 | `assets/images/decor/kaktus.png` | 1:1 | — | Kaktüs. |
| 14 | `assets/images/decor/pelus_ayi.png` | 1:1 | — | Peluş ayı. |
| 15 | `assets/images/decor/gezegen_mobil.png` | 1:1 | — | Gezegen mobili. |
| 16 | `assets/images/decor/davul.png` | 1:1 | — | Davul. |
| 17 | `assets/images/decor/cicek_vazo.png` | 1:1 | — | Çiçek vazosu. |
| 18 | `assets/images/decor/gemi_maketi.png` | 1:1 | — | Gemi maketi. |

## Promptlar

### 1. `assets/images/decor/ucurtma.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok  
- **Açıklama:** Uçurtma: a classic diamond-shaped kite in bubblegum pink, sunny yellow and sky blue clay panels, a long wavy cream tail with three small bow ties, held by a short curl of string; no face. İnsan yok: ayrıca STYLE_REAL adayı.

```
A classic diamond-shaped kite in bubblegum pink, sunny yellow and sky blue clay panels, a long wavy cream tail with three small bow ties, held by a short curl of string; no face. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: warm wood browns, cozy orange light, soft green leaves.
```

### 2. `assets/images/decor/oyuncak_tren.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok  
- **Açıklama:** Oyuncak tren: a small chunky toy steam train with a red engine, a round chimney, a yellow wagon and a blue wagon on a short piece of wooden track; round wooden wheels; no face. İnsan yok: ayrıca STYLE_REAL adayı.

```
A small chunky toy steam train with a red engine, a round chimney, a yellow wagon and a blue wagon on a short piece of wooden track; round wooden wheels; no face. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: warm wood browns, cozy orange light, soft green leaves.
```

### 3. `assets/images/decor/ksilofon.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok  
- **Açıklama:** Ksilofon: a small toy xylophone with eight wooden bars in rainbow pastel colours getting shorter from left to right, in a warm wooden frame, with two little mallets lying in front; no markings on the bars. İnsan yok: ayrıca STYLE_REAL adayı.

```
A small toy xylophone with eight wooden bars in rainbow pastel colours getting shorter from left to right, in a warm wooden frame, with two little mallets lying in front; no markings on the bars. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: warm wood browns, cozy orange light, soft green leaves.
```

### 4. `assets/images/decor/yapboz.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok  
- **Açıklama:** Yapboz: a half-assembled jigsaw puzzle: a few interlocking pastel puzzle pieces joined into a small square, with two loose pieces resting beside it; the picture on the pieces is abstract colour blocks only. İnsan yok: ayrıca STYLE_REAL adayı.

```
A half-assembled jigsaw puzzle: a few interlocking pastel puzzle pieces joined into a small square, with two loose pieces resting beside it; the picture on the pieces is abstract colour blocks only. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: warm wood browns, cozy orange light, soft green leaves.
```

### 5. `assets/images/decor/renkli_top.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok  
- **Açıklama:** Renkli top: a big bouncy ball made of curved clay stripes in red, yellow, green and blue, glossy-free matte clay, a soft round shape; no face. İnsan yok: ayrıca STYLE_REAL adayı.

```
A big bouncy ball made of curved clay stripes in red, yellow, green and blue, glossy-free matte clay, a soft round shape; no face. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: warm wood browns, cozy orange light, soft green leaves.
```

### 6. `assets/images/decor/sallanan_at.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok  
- **Açıklama:** Sallanan at: a small wooden rocking horse with a cream body, a pink painted mane and tail, a little saddle and two curved wooden rockers; friendly simple shape, two small round eyes are allowed on the horse. İnsan yok: ayrıca STYLE_REAL adayı.

```
A small wooden rocking horse with a cream body, a pink painted mane and tail, a little saddle and two curved wooden rockers; friendly simple shape, two small round eyes are allowed on the horse. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: warm wood browns, cozy orange light, soft green leaves.
```

### 7. `assets/images/decor/kus_yemligi.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok  
- **Açıklama:** Kuş yemliği: a small wooden bird feeder shaped like a tiny house with a slanted roof and an open front tray filled with a few golden seeds, hanging from a short rope loop; one tiny round blue clay bird sitting on the tray. İnsan yok: ayrıca STYLE_REAL adayı.

```
A small wooden bird feeder shaped like a tiny house with a slanted roof and an open front tray filled with a few golden seeds, hanging from a short rope loop; one tiny round blue clay bird sitting on the tray. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: warm wood browns, cozy orange light, soft green leaves.
```

### 8. `assets/images/decor/teraryum.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok  
- **Açıklama:** Teraryum: a rounded glass terrarium jar with a small cork lid, inside a mound of brown soil, two tiny green plants and a small smooth grey stone, with a soft warm glow; the glass is transparent light-blue clay-like. İnsan yok: ayrıca STYLE_REAL adayı.

```
A rounded glass terrarium jar with a small cork lid, inside a mound of brown soil, two tiny green plants and a small smooth grey stone, with a soft warm glow; the glass is transparent light-blue clay-like. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: warm wood browns, cozy orange light, soft green leaves.
```

### 9. `assets/images/decor/deniz_kabugu.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok  
- **Açıklama:** Deniz kabuğu: a large spiral seashell in cream and soft peach pink with a gentle ridged fan shape and a smooth rounded opening, resting on a tiny pile of sand; no face. İnsan yok: ayrıca STYLE_REAL adayı.

```
A large spiral seashell in cream and soft peach pink with a gentle ridged fan shape and a smooth rounded opening, resting on a tiny pile of sand; no face. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: warm wood browns, cozy orange light, soft green leaves.
```

### 10. `assets/images/decor/muzik_kutusu.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok  
- **Açıklama:** Müzik kutusu: a small wooden music box with a curved lid slightly open, a tiny wind-up key at the side, and a small round golden knob on the lid. İnsan yok: ayrıca STYLE_REAL adayı.

```
A small wooden music box with a curved lid slightly open, a tiny wind-up key at the side, and a small round golden knob on the lid. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: warm wood browns, cozy orange light, soft green leaves.
```

### 11. `assets/images/decor/boya_paleti.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok  
- **Açıklama:** Boya paleti: a wooden painter's palette in a kidney shape with a thumb hole and six round blobs of paint in red, orange, yellow, green, blue and purple, plus one thick clay paintbrush lying across it. İnsan yok: ayrıca STYLE_REAL adayı.

```
A wooden painter's palette in a kidney shape with a thumb hole and six round blobs of paint in red, orange, yellow, green, blue and purple, plus one thick clay paintbrush lying across it. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: warm wood browns, cozy orange light, soft green leaves.
```

### 12. `assets/images/decor/tahta_bloklar.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok  
- **Açıklama:** Tahta bloklar: a small stacked tower of colourful wooden toy blocks: cubes, a triangle roof block and a cylinder in pastel red, yellow, blue and green; the blocks are plain, no letters or numbers on them. İnsan yok: ayrıca STYLE_REAL adayı.

```
A small stacked tower of colourful wooden toy blocks: cubes, a triangle roof block and a cylinder in pastel red, yellow, blue and green; the blocks are plain, no letters or numbers on them. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: warm wood browns, cozy orange light, soft green leaves.
```

### 13. `assets/images/decor/kaktus.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok  
- **Açıklama:** Kaktüs: a cute chubby green cactus with two rounded arms and a tiny pink flower on top, in a small terracotta pot; soft rounded stubby dots instead of sharp spines; no face. İnsan yok: ayrıca STYLE_REAL adayı.

```
A cute chubby green cactus with two rounded arms and a tiny pink flower on top, in a small terracotta pot; soft rounded stubby dots instead of sharp spines; no face. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: warm wood browns, cozy orange light, soft green leaves.
```

### 14. `assets/images/decor/pelus_ayi.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok  
- **Açıklama:** Peluş ayı: a soft plush teddy bear in warm light brown clay, sitting upright, round ears, a cream muzzle, a little pink bow tie, button eyes and a tiny smile; friendly and calm. İnsan yok: ayrıca STYLE_REAL adayı.

```
A soft plush teddy bear in warm light brown clay, sitting upright, round ears, a cream muzzle, a little pink bow tie, button eyes and a tiny smile; friendly and calm. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: warm wood browns, cozy orange light, soft green leaves.
```

### 15. `assets/images/decor/gezegen_mobil.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok  
- **Açıklama:** Gezegen mobili: a hanging mobile with a thin wooden crossbar and three strings holding three round planets in different pastel colours (one with a ring, one striped, one small); no stars, no numbers. İnsan yok: ayrıca STYLE_REAL adayı.

```
A hanging mobile with a thin wooden crossbar and three strings holding three round planets in different pastel colours (one with a ring, one striped, one small); no stars, no numbers. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: warm wood browns, cozy orange light, soft green leaves.
```

### 16. `assets/images/decor/davul.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok  
- **Açıklama:** Davul: a small round toy drum with red clay sides, cream top skin, zig-zag ropes in light brown along the sides, and two wooden drumsticks lying on top; no markings. İnsan yok: ayrıca STYLE_REAL adayı.

```
A small round toy drum with red clay sides, cream top skin, zig-zag ropes in light brown along the sides, and two wooden drumsticks lying on top; no markings. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: warm wood browns, cozy orange light, soft green leaves.
```

### 17. `assets/images/decor/cicek_vazo.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok  
- **Açıklama:** Çiçek vazosu: a round chubby ceramic vase in soft blue with a cream stripe, holding a bouquet of five simple flowers in pink, yellow, white and orange with green stems and leaves. İnsan yok: ayrıca STYLE_REAL adayı.

```
A round chubby ceramic vase in soft blue with a cream stripe, holding a bouquet of five simple flowers in pink, yellow, white and orange with green stems and leaves. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: warm wood browns, cozy orange light, soft green leaves.
```

### 18. `assets/images/decor/gemi_maketi.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok  
- **Açıklama:** Gemi maketi: a small wooden toy sailing ship model with a brown hull, two masts with cream sails (plain, no marks), standing on a tiny wooden stand; no face. İnsan yok: ayrıca STYLE_REAL adayı.

```
A small wooden toy sailing ship model with a brown hull, two masts with cream sails (plain, no marks), standing on a tiny wooden stand; no face. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: warm wood browns, cozy orange light, soft green leaves.
```

## Teslim kontrol listesi
- [ ] 18 PNG şeffaf, 1:1, yazı/harf/rakam yok, tabloda yazılı yollarda.
- [ ] Mevcut 12 süsle aynı boy, çerçeve, ışık ve açı.
- [ ] Her süs için kil adayının yanında `STYLE_REAL` adayı da üretildi; hangisinin kalacağına sahip karar verdi.
- [ ] Model, sürüm, tohum ve prompt kaydı tutuldu; seçim ve onay sahibindir.
- [ ] `--import` ve `tools/missing_assets.gd` ile eksik listesinden çıktıkları doğrulandı.
