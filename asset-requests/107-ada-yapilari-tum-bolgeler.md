# 107 · Ada yapıları: bütün bölgeler (27 yeni yapı)

**Öncelik: ORTA** (Motivasyon M2b, Matematik, Hayat Bilgisi ve Fen Bilimleri patikaları). 102'deki 12 Türkçe yapıdan sonra, `content/landmarks.json` içindeki diğer **27 yapının** görselleri: Hayat Bilgisi 6, Matematik 13, Fen Bilimleri 8. Toplam 27 görsel. Hiçbirinde dönen katman yoktur (`spin` boş).

Bu görseller gelene kadar oyun çalışır: `AssetRegistry` yer tutucu gösterir. Dosyayı tablodaki yola koymak yeterlidir; kod değişikliği gerekmez. Anahtar yolları `scripts/core/asset_paths.gd` kuralına göredir (`landmark.kumbara` → `landmarks/kumbara.png`).

- Her görsel bir **sprite**tır: arka planı silinir, şeffaf PNG kaydedilir, 1:1. Aynı görsel **patikada yaklaşık 240 px**, **haritada süs olarak 44–56 px** gösterilir. Bu yüzden **silüet küçükte de okunaklı olmalı**: tek, kalın, sade bir ana şekil; ince ayrıntıya güvenme. Küçültüp (48 px) kontrol et.
- Bütün yapılar **aynı ışık ve aynı bakış açısıyla** (3/4 görünüm: hafif önden, hafif yukarıdan) üretilmeli; patikada 102'deki yapıların yanında duracaklar. Önce 2–3 tanesini üretip 102'dekilerle uyduğunu kontrol et.
- Görsellerde yazı, harf ya da rakam yok. Cansız nesnelerde yüz yok; yalnızca kümesteki tavuk ve civcivin gözü olabilir.
- Bölge paleti her promptun sonunda: Matematik için Sayı Ormanı, Hayat Bilgisi için Hayat Kasabası, Fen Bilimleri için Keşif Laboratuvarı paleti (`docs/assets/style-guide.md` §3).
- **Ek parçalar çizilmez:** 2. sınıfta flama, 3. sınıfta ışıklar, saygılı yapılarda çiçekler kodla çizilir; bu partide ek parça görseli yoktur.
- **Yapı notları (inceleme bulguları):** bahçe şemsiyesinde tam dört eş dilim; grafik panosu meyve resim grafiği (yükselen çubuk yok, ilerleme göstergesine benzemesin); ilk yardım çantasında küçük artı (ekle düğmesi gibi değil, kırmızı haç ve hilal yok, ilaç yok); saat kulesinde kadranda rakam yok; geri dönüşüm kutularında yazı yok; büyüteç ışığı odaklamaz; pil ve ampulde duy yok. Her birinin kendi satırında yazıyor.
- **Teslim sonrası kontrol (sahip):** rüzgârgülü gibi katmanlı yapı bu partide yok; ancak gerçek görseller gelince haritada ve patikada **ek parçanın üst üste binme sırası** bir kez gözle kontrol edilir (rüzgârgülünün kanat katmanı, 102).

Stil bloğu: `docs/assets/style-guide.md` → `STYLE_SPRITE`. Promptların sonunda tam metin olarak yer alıyor. **İnsansız her öğede kil adayının yanında `STYLE_REAL` aday da üretilir** (style-guide §1.9; bu partideki bütün yapılar insansızdır, kümesteki hayvanlar da insan değildir). Hangisinin kalacağına sahip karar verir.

## Özet tablo

| # | Dosya yolu | Oran | Referans | Ders | Ne |
|---|---|---|---|---|---|
| 1 | `assets/images/landmarks/tahterevalli.png` | 1:1 | — | Hayat Bilgisi | Tahterevalli |
| 2 | `assets/images/landmarks/ilk_yardim_cantasi.png` | 1:1 | — | Hayat Bilgisi | İlk yardım çantası |
| 3 | `assets/images/landmarks/piknik_masasi.png` | 1:1 | — | Hayat Bilgisi | Piknik masası |
| 4 | `assets/images/landmarks/tas_kopru.png` | 1:1 | — | Hayat Bilgisi | Taş köprü |
| 5 | `assets/images/landmarks/geri_donusum_kutulari.png` | 1:1 | — | Hayat Bilgisi | Geri dönüşüm kutuları |
| 6 | `assets/images/landmarks/gunes_paneli.png` | 1:1 | — | Hayat Bilgisi | Güneş paneli |
| 7 | `assets/images/landmarks/labirent.png` | 1:1 | — | Matematik | Labirent |
| 8 | `assets/images/landmarks/abakus.png` | 1:1 | — | Matematik | Abaküs |
| 9 | `assets/images/landmarks/renkli_cit.png` | 1:1 | — | Matematik | Renkli çit |
| 10 | `assets/images/landmarks/boy_cetveli.png` | 1:1 | — | Matematik | Boy cetveli |
| 11 | `assets/images/landmarks/pazar_tezgahi.png` | 1:1 | — | Matematik | Pazar tezgâhı |
| 12 | `assets/images/landmarks/kumbara.png` | 1:1 | — | Matematik | Kumbara |
| 13 | `assets/images/landmarks/mozaik_duvar.png` | 1:1 | — | Matematik | Mozaik duvar |
| 14 | `assets/images/landmarks/grafik_panosu.png` | 1:1 | — | Matematik | Grafik panosu |
| 15 | `assets/images/landmarks/oyuncak_kale.png` | 1:1 | — | Matematik | Oyuncak kale |
| 16 | `assets/images/landmarks/terazi.png` | 1:1 | — | Matematik | Terazi |
| 17 | `assets/images/landmarks/bahce_semsiyesi.png` | 1:1 | — | Matematik | Bahçe şemsiyesi |
| 18 | `assets/images/landmarks/saat_kulesi.png` | 1:1 | — | Matematik | Saat kulesi |
| 19 | `assets/images/landmarks/kelebek_heykeli.png` | 1:1 | — | Matematik | Kelebek heykeli |
| 20 | `assets/images/landmarks/buyutec.png` | 1:1 | — | Fen Bilimleri | Büyüteç |
| 21 | `assets/images/landmarks/kumes.png` | 1:1 | — | Fen Bilimleri | Kümes |
| 22 | `assets/images/landmarks/fosilli_kaya.png` | 1:1 | — | Fen Bilimleri | Fosilli kaya |
| 23 | `assets/images/landmarks/elek.png` | 1:1 | — | Fen Bilimleri | Elek |
| 24 | `assets/images/landmarks/salincak.png` | 1:1 | — | Fen Bilimleri | Salıncak |
| 25 | `assets/images/landmarks/pil_ampul.png` | 1:1 | — | Fen Bilimleri | Pil ve ampul |
| 26 | `assets/images/landmarks/sebze_bahcesi.png` | 1:1 | — | Fen Bilimleri | Sebze bahçesi |
| 27 | `assets/images/landmarks/bocek_oteli.png` | 1:1 | — | Fen Bilimleri | Böcek oteli |

## Promptlar

### 1. `assets/images/landmarks/tahterevalli.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok
- **Açıklama:** Tahterevalli. Boş (çocuk yok). Ders: Hayat Bilgisi. İnsan yok: ayrıca STYLE_REAL adayı.

```
Three-quarter view (seen from slightly above and slightly from the front), same camera angle and same light direction as all other landmarks in this batch. A seesaw: a long chubby wooden plank in warm pastel yellow balanced on a small round blue clay pivot, a small rounded handle at each end, both ends at the same gentle tilt, standing on a small round base. Empty: no child, no person. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: sunny yellow, sky blue and brick red accents
```

### 2. `assets/images/landmarks/ilk_yardim_cantasi.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok
- **Açıklama:** İlk yardım çantası. Küçük artı işareti. Ders: Hayat Bilgisi. İnsan yok: ayrıca STYLE_REAL adayı.
- **Not:** Küçük, yeşil bir artı işareti; ekle (+) düğmesi gibi büyük ya da yuvarlak içinde olmasın. Kırmızı haç ve hilal yok; ilaç, şişe, iğne yok. Çanta kapalı. Üretimden sonra sahip artı işaretini ölçü ve görünüm açısından kontrol eder.

```
Three-quarter view (seen from slightly above and slightly from the front), same camera angle and same light direction as all other landmarks in this batch. A first-aid kit: a small rounded cream-white clay case with a sturdy carrying handle and two small round latches, and one small plain soft-green cross emblem (a simple small plus shape, drawn modestly, about one fifth of the case front, NOT a big plus button, NOT inside a circle, NOT a red cross and NOT a crescent), standing on a small round base. The case is closed; no medicine, no pills, no bottles, no syringe, no bandage roll, no person. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: sunny yellow, sky blue and brick red accents
```

### 3. `assets/images/landmarks/piknik_masasi.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok
- **Açıklama:** Piknik masası. İnsansız. Ders: Hayat Bilgisi. İnsan yok: ayrıca STYLE_REAL adayı.

```
Three-quarter view (seen from slightly above and slightly from the front), same camera angle and same light direction as all other landmarks in this batch. A picnic table: a chubby wooden table with two attached benches, a pastel red-and-cream checkered cloth draped over the table (plain squares, no text), and a small round wicker basket with a few round pastel fruits on the table, standing on a small round grass base. Nobody sits there: no person. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: sunny yellow, sky blue and brick red accents
```

### 4. `assets/images/landmarks/tas_kopru.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok
- **Açıklama:** Taş köprü. Ders: Hayat Bilgisi. İnsan yok: ayrıca STYLE_REAL adayı.

```
Three-quarter view (seen from slightly above and slightly from the front), same camera angle and same light direction as all other landmarks in this batch. A small old stone bridge: a chubby single-arch bridge made of rounded warm grey clay stones with low rounded side walls, a few tiny pale-blue clay water ripples under the arch, standing on a small round base with two tiny grass tufts. No person, no vehicle, no flag. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: sunny yellow, sky blue and brick red accents
```

### 5. `assets/images/landmarks/geri_donusum_kutulari.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok
- **Açıklama:** Geri dönüşüm kutuları. Üç kutu, yazısız. Ders: Hayat Bilgisi. İnsan yok: ayrıca STYLE_REAL adayı.
- **Not:** Kutularda yazı, ok ya da simge yok; yalnızca renkleriyle ayrılırlar.

```
Three-quarter view (seen from slightly above and slightly from the front), same camera angle and same light direction as all other landmarks in this batch. Three recycling bins side by side: three chubby round clay bins in equal size, one soft blue, one soft yellow and one soft green, each with a slightly open round lid, standing on one shared small round base. The bins are completely plain: no text, no letters, no numbers, no arrows, no recycling symbols and no pictures on them; they differ only by colour. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: sunny yellow, sky blue and brick red accents
```

### 6. `assets/images/landmarks/gunes_paneli.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok
- **Açıklama:** Güneş paneli. Ders: Hayat Bilgisi. İnsan yok: ayrıca STYLE_REAL adayı.

```
Three-quarter view (seen from slightly above and slightly from the front), same camera angle and same light direction as all other landmarks in this batch. A solar panel: a chubby rectangular dark-blue clay panel with a soft grid of equal small cells, tilted on a short sturdy stand, with a thin rounded frame in light grey, standing on a small round base. No sun, no sun rays, no wires, no building, no person. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: sunny yellow, sky blue and brick red accents
```

### 7. `assets/images/landmarks/labirent.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok
- **Açıklama:** Labirent. Yazısız. Ders: Matematik. İnsan yok: ayrıca STYLE_REAL adayı.

```
Three-quarter view (seen from slightly above and slightly from the front), same camera angle and same light direction as all other landmarks in this batch. A small hedge maze seen from three-quarters above: a rounded square garden patch with soft green clay hedge walls forming a simple clear winding path with one entrance gap on the front and one exit gap on the back, a small pale path floor in cream, standing on a small round base. No person, no sign, no flag. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: leafy greens, warm orange and honey yellow accents
```

### 8. `assets/images/landmarks/abakus.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok
- **Açıklama:** Abaküs. Boncuklar sayısız ve yazısız. Ders: Matematik. İnsan yok: ayrıca STYLE_REAL adayı.

```
Three-quarter view (seen from slightly above and slightly from the front), same camera angle and same light direction as all other landmarks in this batch. An abacus: a chubby wooden rectangular frame with four horizontal rods, each rod holding a few round pastel clay beads (pink, yellow, mint, blue), the beads slid to different sides so the shapes read clearly, standing upright on two short feet. The beads carry no digits: no text, no letters, no numbers. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: leafy greens, warm orange and honey yellow accents
```

### 9. `assets/images/landmarks/renkli_cit.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok
- **Açıklama:** Renkli çit. Tekrar eden renk örüntüsü. Ders: Matematik. İnsan yok: ayrıca STYLE_REAL adayı.

```
Three-quarter view (seen from slightly above and slightly from the front), same camera angle and same light direction as all other landmarks in this batch. A colourful picket fence: a short row of seven chubby upright clay pickets in a clearly repeating colour pattern (pink, yellow, mint, then pink, yellow, mint, then pink), each picket with a softly rounded top, standing on a small long rounded grass base. No gate, no text, no person. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: leafy greens, warm orange and honey yellow accents
```

### 10. `assets/images/landmarks/boy_cetveli.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok
- **Açıklama:** Boy cetveli. Çizgili, rakamsız. Ders: Matematik. İnsan yok: ayrıca STYLE_REAL adayı.
- **Not:** Çizgiler yalnızca kısa yatay çentiktir; rakam ve yazı yok.

```
Three-quarter view (seen from slightly above and slightly from the front), same camera angle and same light direction as all other landmarks in this batch. A height chart: a tall chubby wooden board standing upright on a small base, with evenly spaced short horizontal tick marks carved into one side and a small rounded sliding marker block near the middle. The tick marks are plain lines only: no numbers, no letters, no text. No person, no child. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: leafy greens, warm orange and honey yellow accents
```

### 11. `assets/images/landmarks/pazar_tezgahi.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok
- **Açıklama:** Pazar tezgâhı. Meyve sepetli, insansız. Ders: Matematik. İnsan yok: ayrıca STYLE_REAL adayı.

```
Three-quarter view (seen from slightly above and slightly from the front), same camera angle and same light direction as all other landmarks in this batch. A market stall: a chubby wooden counter table with a soft striped awning in pastel orange and cream (plain stripes), and on the counter two round wicker baskets full of round pastel clay fruits (apples, oranges and pears), standing on a small round base. No vendor, no person, no price tags, no text. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: leafy greens, warm orange and honey yellow accents
```

### 12. `assets/images/landmarks/kumbara.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok
- **Açıklama:** Kumbara. Ders: Matematik. İnsan yok: ayrıca STYLE_REAL adayı.

```
Three-quarter view (seen from slightly above and slightly from the front), same camera angle and same light direction as all other landmarks in this batch. A piggy bank in the form of a plain chubby rounded clay pig-shaped money box in soft pink, with a coin slot on its back, a small rounded curly tail, four short stubby legs and two small round ears, and one shiny golden coin standing half-way into the slot. Because this is an inanimate object it has no face, no eyes and no mouth, and no snout drawing beyond a simple rounded bump. Standing on a small round base. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: leafy greens, warm orange and honey yellow accents
```

### 13. `assets/images/landmarks/mozaik_duvar.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok
- **Açıklama:** Mozaik duvar. Kare, üçgen ve daire parçalar. Ders: Matematik. İnsan yok: ayrıca STYLE_REAL adayı.

```
Three-quarter view (seen from slightly above and slightly from the front), same camera angle and same light direction as all other landmarks in this batch. A mosaic wall: a short chubby rounded wall made of clay, whose front is covered with flat colourful tiles in three clearly different shapes only: squares, triangles and circles, in pastel pink, yellow, mint, blue and orange, arranged in a cheerful repeating pattern, standing on a small round base. No text, no letters, no numbers. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: leafy greens, warm orange and honey yellow accents
```

### 14. `assets/images/landmarks/grafik_panosu.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok
- **Açıklama:** Grafik panosu. Meyve resim grafiği. Ders: Matematik. İnsan yok: ayrıca STYLE_REAL adayı.
- **Not:** Meyve resim grafiği: satırlarda eşit boyda meyve belirteçleri. Yükselen sütun, merdiven ya da ilerleme çubuğu görünümü olmayacak (çocuk bunu ilerleme göstergesi sanmamalı).

```
Three-quarter view (seen from slightly above and slightly from the front), same camera angle and same light direction as all other landmarks in this batch. A fruit pictograph board: a chubby upright wooden board with three horizontal rows separated by thin soft lines; every row holds a row of equal-sized round pastel clay fruit tokens, a different number in each row (for example apples in the first row, oranges in the second, pears in the third), all rows start at the same left edge, standing on two short feet. It is a picture graph made of fruit tokens, NOT rising bars, NOT a staircase, NOT columns that grow taller and NOT a progress meter. No axes, no text, no letters, no numbers. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: leafy greens, warm orange and honey yellow accents
```

### 15. `assets/images/landmarks/oyuncak_kale.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok
- **Açıklama:** Oyuncak kale. Küp, silindir ve koni parçalar. Ders: Matematik. İnsan yok: ayrıca STYLE_REAL adayı.

```
Three-quarter view (seen from slightly above and slightly from the front), same camera angle and same light direction as all other landmarks in this batch. A toy castle built from simple solid shapes: a central chubby cube-shaped keep in cream, two cylinder-shaped towers at the sides in soft blue, each topped with a cone-shaped roof in pink, and a small arched door shape on the front, standing on a small round base. No flag with symbols, no person, no text. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: leafy greens, warm orange and honey yellow accents
```

### 16. `assets/images/landmarks/terazi.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok
- **Açıklama:** Terazi. Dengede. Ders: Matematik. İnsan yok: ayrıca STYLE_REAL adayı.

```
Three-quarter view (seen from slightly above and slightly from the front), same camera angle and same light direction as all other landmarks in this batch. A balance scale: a chubby upright wooden stand with a rounded horizontal beam on top, two round pastel clay pans hanging by short chains at the two ends, both pans exactly level and in balance, each pan holding one identical round pastel clay ball so the scale reads as perfectly balanced, standing on a small round base. No weights with numbers, no text. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: leafy greens, warm orange and honey yellow accents
```

### 17. `assets/images/landmarks/bahce_semsiyesi.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok
- **Açıklama:** Bahçe şemsiyesi. Tam dört eş dilim. Ders: Matematik. İnsan yok: ayrıca STYLE_REAL adayı.
- **Not:** Tam dört eş dilim, net ayrılmış ve dördü de görünür (çeyrek kavramı için); beş ya da üç dilim, eşit olmayan dilimler olmasın.

```
Three-quarter view (seen from slightly above and slightly from the front), same camera angle and same light direction as all other landmarks in this batch. A garden parasol: a chubby open round umbrella canopy seen from three-quarters above with exactly four equal wedge-shaped panels, clearly separated by thin seam lines, coloured alternately in two pastel colours (pink, cream, pink, cream), a short sturdy pole and a small round base. Exactly four panels, all the same size, all four visible. No text, no fringe pattern, no person. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: leafy greens, warm orange and honey yellow accents
```

### 18. `assets/images/landmarks/saat_kulesi.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok
- **Açıklama:** Saat kulesi. Kadranda rakam yok. Ders: Matematik. İnsan yok: ayrıca STYLE_REAL adayı.
- **Not:** Kadranda rakam, harf ya da Romen rakamı yok; yalnızca küçük yuvarlak noktalar ve iki akrep/yelkovan.

```
Three-quarter view (seen from slightly above and slightly from the front), same camera angle and same light direction as all other landmarks in this batch. A clock tower: a chubby square clay tower in warm cream with a small pitched pastel-pink roof, one big round clock face on the front with a plain cream dial, two simple rounded hands and only small round dots as hour marks. The clock face has NO numerals, no digits, no Roman numerals and no letters, only the small dots. Standing on a small round base. No bell with text, no person. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: leafy greens, warm orange and honey yellow accents
```

### 19. `assets/images/landmarks/kelebek_heykeli.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok
- **Açıklama:** Kelebek heykeli. Simetrik. Ders: Matematik. İnsan yok: ayrıca STYLE_REAL adayı.
- **Not:** Sağ ve sol kanat birbirinin tam yansıması (simetri öğretimi için).

```
Three-quarter view (seen from slightly above and slightly from the front), same camera angle and same light direction as all other landmarks in this batch. A butterfly sculpture: a large chubby clay butterfly statue seen from the front, perfectly left-right symmetrical, with two mirrored pairs of rounded wings in pink, lavender and yellow with exactly mirrored dot patterns, a slim rounded body, standing upright on a small round stone-like plinth. As a statue it has no face, no eyes and no mouth. No person, no flowers. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: leafy greens, warm orange and honey yellow accents
```

### 20. `assets/images/landmarks/buyutec.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok
- **Açıklama:** Büyüteç. Işık odaklamaz. Ders: Fen Bilimleri. İnsan yok: ayrıca STYLE_REAL adayı.
- **Not:** Güneş ışığı odaklanması, ışın, parlak nokta ve yanma görüntüsü kesinlikle yok (güvenlik).

```
Three-quarter view (seen from slightly above and slightly from the front), same camera angle and same light direction as all other landmarks in this batch. A magnifying glass: a chubby round clear glass lens in a thick rounded warm-wood ring with a short sturdy handle, leaning upright against a small round clay base so that the whole lens is visible. The lens is simply clear and plain. No sunlight, no sun, no light rays, no beam of light, no bright spot and no burning or fire; no text, no scale marks. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: turquoise, mint and clean white with small coral accents
```

### 21. `assets/images/landmarks/kumes.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok
- **Açıklama:** Kümes. Anne tavuk ve civciv (hayvan, insan yok). Ders: Fen Bilimleri. İnsan yok: ayrıca STYLE_REAL adayı.
- **Not:** Tavuk ve civciv hayvandır, göz ve gaga olabilir; kümesin kendisinde yüz yok. İnsan yok.

```
Three-quarter view (seen from slightly above and slightly from the front), same camera angle and same light direction as all other landmarks in this batch. A small chicken coop: a chubby wooden coop house with a soft pastel red pitched roof, a small round doorway with a little ramp, a tiny wooden fenced yard in front, and one round clay hen and one tiny round yellow clay chick standing on the ramp, standing on a small round grass base. The hen and the chick are animals and may have two small simple eyes and a small beak; the coop itself has no face. No person, no eggs with text. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: turquoise, mint and clean white with small coral accents
```

### 22. `assets/images/landmarks/fosilli_kaya.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok
- **Açıklama:** Fosilli kaya. Ders: Fen Bilimleri. İnsan yok: ayrıca STYLE_REAL adayı.

```
Three-quarter view (seen from slightly above and slightly from the front), same camera angle and same light direction as all other landmarks in this batch. A fossil rock: a chubby rounded boulder in warm sandy grey clay, split-looking flat front face with one clear spiral-shell fossil imprint (an ammonite-like swirl, pressed into the surface, simple and bold) and a few small layered stripes, standing on a small round base. No dinosaur skeleton, no bones, no scary shapes, no person. It has no face, no eyes and no mouth. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: turquoise, mint and clean white with small coral accents
```

### 23. `assets/images/landmarks/elek.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok
- **Açıklama:** Elek. Kum ve taşlar. Ders: Fen Bilimleri. İnsan yok: ayrıca STYLE_REAL adayı.

```
Three-quarter view (seen from slightly above and slightly from the front), same camera angle and same light direction as all other landmarks in this batch. A sieve over a heap: a chubby round wooden-rimmed sieve with a fine regular grid of tiny holes, tilted on a small stand above a soft mound of fine sand in pale yellow, with a few round pastel pebbles left lying on top of the sieve and a thin trickle of sand falling through the holes, standing on a small round base. No person, no text. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: turquoise, mint and clean white with small coral accents
```

### 24. `assets/images/landmarks/salincak.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok
- **Açıklama:** Salıncak. Boş (çocuk yok). Ders: Fen Bilimleri. İnsan yok: ayrıca STYLE_REAL adayı.

```
Three-quarter view (seen from slightly above and slightly from the front), same camera angle and same light direction as all other landmarks in this batch. A playground swing set: a chubby A-frame of wooden poles with a rounded top beam, two short thick ropes hanging down and one small round pastel seat hanging empty and slightly swung to one side, standing on a small round grass base. Empty: no child, no person. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: turquoise, mint and clean white with small coral accents
```

### 25. `assets/images/landmarks/pil_ampul.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok
- **Açıklama:** Pil ve ampul. Ders: Fen Bilimleri. İnsan yok: ayrıca STYLE_REAL adayı.
- **Not:** Ampulde duy (soket) yok; priz, fiş ya da düğme yok.

```
Three-quarter view (seen from slightly above and slightly from the front), same camera angle and same light direction as all other landmarks in this batch. A battery and a light bulb: a chubby cylinder clay battery in soft orange and cream with a small round top terminal, joined by two smooth loops of soft grey clay wire to a round glass-like light bulb that glows warm yellow, both placed on a small round base. The bulb has no socket and no lamp holder: its two wire ends are joined directly, and there is no plug, no switch, no wall outlet and no text. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: turquoise, mint and clean white with small coral accents
```

### 26. `assets/images/landmarks/sebze_bahcesi.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok
- **Açıklama:** Sebze bahçesi. Ders: Fen Bilimleri. İnsan yok: ayrıca STYLE_REAL adayı.

```
Three-quarter view (seen from slightly above and slightly from the front), same camera angle and same light direction as all other landmarks in this batch. A vegetable garden bed: a chubby rectangular raised wooden bed filled with brown clay soil in neat rows, with a few round green cabbages, two orange carrot tops, and small leafy green sprouts, and a small round pastel-blue watering can beside it, standing on a small round grass base. No person, no scarecrow with a face, no text. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: turquoise, mint and clean white with small coral accents
```

### 27. `assets/images/landmarks/bocek_oteli.png`

- **Oran:** 1:1  
- **Referans görsel:** yok  
- **İnsan:** yok
- **Açıklama:** Böcek oteli. Böcek yok. Ders: Fen Bilimleri. İnsan yok: ayrıca STYLE_REAL adayı.

```
Three-quarter view (seen from slightly above and slightly from the front), same camera angle and same light direction as all other landmarks in this batch. An insect hotel: a chubby stacked wooden frame with several square compartments filled with bundles of short bamboo tubes, round pine cones, dry straw and drilled log pieces in warm wood colours, with a small pitched pastel-green roof on top, standing on two short legs on a small round base. No insects, no bugs, no butterflies, no bees, no spiders, no person, no text. It has no face, no eyes and no mouth. 3D claymation style, handcrafted plasticine toy look, soft rounded chunky shapes, subtle fingerprint texture, smooth matte clay surface, warm soft studio lighting, gentle ambient occlusion, bright cheerful candy-pastel colors, cute child-friendly design, single subject centered and fully visible, isolated on a plain solid light grey background (#EEEEEE), no ground shadow, no props unless described, no text, no letters, no numbers, no watermark. dominant palette: turquoise, mint and clean white with small coral accents
```

## Teslim kontrol listesi
- [ ] 27 PNG şeffaf, 1:1, yazı/harf/rakam yok, tabloda yazılı yollarda.
- [ ] Yapılar aynı bakış açısı ve ışıkta; 102'deki yapılarla ve bölge paletleriyle uyumlu.
- [ ] 48 px'e küçültünce silüet hâlâ okunuyor (haritada süs olarak o boyda görünür).
- [ ] Bahçe şemsiyesi: tam dört eş, net ayrılmış dilim. Grafik panosu: meyve resim grafiği, yükselen çubuk ya da ilerleme göstergesi görünümü yok.
- [ ] İlk yardım çantası: küçük artı işareti, ekle düğmesi görünümü yok, kırmızı haç ve hilal yok, ilaç yok.
- [ ] Saat kulesi kadranında rakam yok. Geri dönüşüm kutularında yazı ve simge yok. Büyüteçte ışık ışını ya da parlak nokta yok. Pil ve ampulde duy yok.
- [ ] Hiçbirinde insan yok; cansız nesnelerde yüz yok (yalnızca kümesteki tavuk ve civciv).
- [ ] Her öğe için kil adayının yanında `STYLE_REAL` aday da üretildi; hangisinin kalacağına sahip karar verdi.
- [ ] Model, sürüm, tohum ve prompt kaydı tutuldu (`docs/assets/image-provenance.jsonl`); seçim ve onay sahibindir.
- [ ] `godot --headless --path . --import`, sonra `godot --headless --path . -s res://tools/missing_assets.gd` ile eksik listesinden çıktıkları doğrulandı.
