# Bulmaca Koyu B0 + B1: Gözlem ve Kâğıt Denemesi Paketi — Uygulama Planı

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Emrah'ın tek başına, siyah-beyaz yazıcı, makas ve bir madeni parayla en az 3 çocukla yapacağı B0 gözlemi ve B1 kâğıt denemesi için basılmaya hazır paketi üretmek; sonuç gelince özetleyip KAPI-1 kararını yazıya dökmek.

**Architecture:** Bulmaca verisi tek bir JSON bloğu olarak `bulmaca-koyu-kagit.html` içinde durur; sayfadaki bütün tahtalar, kilimler, yön haritaları ve yerleşim tabloları o bloktan satır içi JavaScript ile çizilir. `kagit_dogrula.py` aynı bloğu HTML'den okuyup çözer; böylece basılan bulmaca ile doğrulanan bulmaca ayrışamaz. PDF, kurulu Google Chrome'un başsız kipiyle üretilir; her sayfa ayrıca PNG'ye çevrilip gözle ve ölçüyle denetlenir.

**Tech Stack:** HTML + satır içi SVG/JS (çerçeve yok), Python 3.9 standart kitaplığı (`/usr/bin/python3`), Pillow (yalnızca sayfa denetimi ve görsel küçültme; bu Mac'te kurulu: 11.3.0), Google Chrome 159 başsız kip (`--print-to-pdf`), `sips` (PDF → PNG). Bu Mac'te `wkhtmltopdf`, `weasyprint`, `pandoc`, `pdftoppm`, ImageMagick ve Ghostscript **yok**; kurulmaz.

**Spec:** `docs/superpowers/specs/2026-12-22-bulmaca-koyu-design.md` (revizyon 4; özellikle §1.3, §4.4–4.5, §5.1, §6, §9, §14). Gözlem kuralları: `docs/gozlem-protokolu.md`.

**Yerini aldığı:** `docs/superpowers/plans/2026-12-23-bulmaca-koyu-b1-b2.md` Görev 1. O dosya ayrıntılı planlar yazılınca silindi; git geçmişinde durur.

## Sıra, dallar ve kapı

| Bölüm | Görevler | Dal ve PR | Başlama koşulu |
|---|---|---|---|
| Paket | 1–4 | `docs/bulmaca-koyu-kagit` (`main`'den) | `feat/bulmaca-koyu-spec` `main`'e birleşmiş |
| **KAPI-1** | — | — | Emrah PR'ı birleştirir, yazdırır, B0 ve B1'i yapar, sonucu sohbette söyler. **Hiçbir oyun kodu bu kapıdan önce yazılmaz.** |
| Özet ve karar | 5 | `docs/bulmaca-koyu-b0-b1` (`main`'den) | Emrah sonuçları sohbette verdi |

PR'ları Emrah birleştirir. Kod, Godot testi ve asset üretimi yoktur; `godot` çalıştırılmaz. Değişen dosyalar yalnızca `docs/` altındadır.

## Dosya yapısı

| Dosya | Sorumluluk |
|---|---|
| `docs/deneme/bulmaca-koyu-kagit.html` | Bir kez basılan 11 sayfa: tahtalar, kilimler, evler, kesim sayfası, yetişkin kartı. Veri bloğu burada |
| `docs/deneme/bulmaca-koyu-formlar.html` | Çocuk başına basılan 3 sayfa: onam, B0 gözlem formu, B1 formu |
| `docs/deneme/bulmaca-koyu-kagit.pdf`, `…-formlar.pdf` | Emrah'ın yazdıracağı çıktılar (commit edilir) |
| `docs/deneme/bulmaca-koyu-kagit.md` | Emrah için tek sayfalık kılavuz: yazdır, kes, uygula, bildir |
| `docs/deneme/.gdignore` (boş) | Godot bu klasörü içe aktarmasın; gri hayvan kopyaları uygulama paketine girmesin (Görev 1'in commit'inde) |
| `docs/deneme/kagit_dogrula.py` | Bulmaca verisini çözen denetim (standart kitaplık) |
| `docs/deneme/sayfa_denetle.py` | PDF ve sayfa görüntülerinin ölçü ve taşma denetimi (Pillow) |
| `docs/deneme/uret.sh` | HTML → PDF → sayfa PNG'leri |
| `docs/deneme/img/<ad>.jpg` (10 dosya) | Hayvan görsellerinin küçültülmüş gri kopyaları |
| `docs/gozlem-protokolu.md` | Tur satırı, B0/B1/B2g/B4, B0 karar tablosu (Görev 4) |
| `docs/reviews/<tarih>-bulmaca-koyu-b0-b1-gozlem.md` | Sonuç özeti ve KAPI-1 kararı (Görev 5) |

## Global Constraints

- Çocuk hakkında **ad, okul, tanı yazılmaz**; yalnızca yaş bandı (6–7 / 8–9), sınıf ve "okuyor mu". Ses, görüntü ve ekran kaydı alınmaz. Ham notlar özetten sonra imha edilir. İmzalı onam kâğıdı Emrah'ta kalır; depoya ve sohbete girmez.
- Çocuk istediği an bırakır; ikna edilmez. Ceza, süre baskısı, puan, "doğru/yanlış" yargısı yoktur.
- **Önce sözsüz gösterim.** Yönerge cümlesi yalnızca ikinci gösterimde söylenir; form ikisini ayrı işaretler (uygulamada kuralı gösterim taşıyacak, cihaz sesi olmayabilir: spec §4.5, §8.8).
- **Kayıkta çocuk yalnızca yön gösterir, parayı yetişkin kaydırır.** Kayığın kâğıt sonucu "geçti" ya da "belirsiz"dir; oyunu tek başına çıkarmaz (spec §9).
- Kâğıtta **ölçülmez:** basamak eşikleri (§6), cihaz sesi, süre davranışı, geri al düğmesi. Bunlar B2g ve B4'tedir; formda yerleri yoktur.
- En az 3 çocuk: her sınıftan biri, biri henüz okuyamayan. B0 ve B1 aynı ziyarette olabilir (B0 15 dk, 5 dk ara, B1 en çok 15 dk).
- Emrah'ın işi: yazdırmak, 16 kareyi ve ok kartını kesmek, uygulamak, sonucu sohbette söylemek. Özet, spec ve plan düzeltmeleri ajanındır.
- Kâğıt ölçüleri: A4 dikey, tek yüz, kenar boşluğu 10 mm; kayık hücresi **30 mm**; kilim hücresi 40 mm, seçenek 35 mm; kart ve kapı boşluğu 40 mm. Bütün ölçüler CSS'te `mm` ile yazılır.
- Çocuğun gördüğü sayfalarda yazı yoktur; yalnızca köşede 7 pt gri sayfa etiketi (yetişkin için) bulunur.
- **Depo herkese açıktır:** özet yalnızca onam metninin söylediği kadarını yayımlar.
- Veliye ve çocuğa giden metinlerde (onamdaki "yapay zekâ yardımcısı" dışında) "zekâ", "BİLSEM", "test", "sınav", "geliştirir" sözcükleri geçmez (spec §1.2, §2).
- Belgeler Türkçe; dosya adlarında Türkçe karakter yok. Ders adları tam ve büyük: Matematik, Türkçe, Hayat Bilgisi, Fen Bilimleri.
- İnternete hiçbir şey gönderilmez; paket indirilmez.
- Commit biçimi `docs(deneme): …`; commit ve PR'da atıf satırı (`Co-Authored-By`, "Generated with …") yoktur.

## Review Focus

1. **Yazıcı "sayfaya sığdır" ile küçültür:** hücre 30 mm olmaz, para başlangıç dairesine sığmaz. Sayfa 3'te 100 mm'lik kontrol çizgisi; `sayfa_denetle.py` çizgiyi ölçer; kılavuz "Gerçek boyut / %100" der ve cetvelle ölçtürür. (Görev 2, 3)
2. **Çizilen bulmaca doğrulanan bulmaca değil:** kaya bir hücre kayar, seçenek sırası değişir. Çizim yalnızca veri bloğundan yapılır; betik HTML'i okur; Görev 2 Adım 5'te her sayfa veriyle tek tek karşılaştırılır. (Görev 1, 2)
3. **Siyah-beyazda ayırt edilemeyen desen:** üç dolgu (düz, içi boş, kalın çizgili), 10 hayvan ve 5 çatı gri baskıda ve 35 mm'de ayrışmalı. Küçültülmüş gri önizlemeye bakılır. (Görev 2)
4. **Cevabın sızması:** hayvan kâğıdın arkasından seçilir, balondaki sıra ev sırasını verir, yetişkin kartı çocuğun önünde durur. Kapı kartı yoğun desenlidir; balon sırası betikte denetlenir; kılavuz kartın çocuğa dönük tutulmamasını söyler. (Görev 1, 2, 3)
5. **Eksik ya da yarım sonuç:** çocuk bırakır, 3'ten az çocuk olur, Emrah bir alanı söylemez. Özet "ölçülmedi" yazar, tahmin yürütmez; eksik veriyle KAPI-1 kapanmaz. (Görev 5)

---

### Task 1: Bulmaca verisi ve doğrulama betiği

**Files:**
- Create: `docs/deneme/kagit_dogrula.py`, `docs/deneme/.gdignore` (boş dosya)
- Create: `docs/deneme/bulmaca-koyu-kagit.html` (bu görevde yalnızca iskelet ve veri bloğu)

**Interfaces:**
- Produces: `bulmaca-koyu-kagit.html` içinde `<script type="application/json" id="veri">…</script>` bloğu (aşağıdaki JSON, aynen). Görev 2 bütün çizimi bu bloktan yapar.
- Produces: `python3 docs/deneme/kagit_dogrula.py <veri.json | sayfa.html> [hayvan_klasörü]` → her bulmaca için bir satır, sonda `SONUÇ: GEÇTİ` (çıkış 0) ya da `SONUÇ: N HATA` (çıkış 1).

**Veri sözlüğü.** Koordinatlar `[x, y]`, sol üst `[0, 0]`, `y` aşağı doğru artar. Yönler `U` yukarı, `D` aşağı, `L` sol, `R` sağ.
- `kayik[]`: `rocks` kayalar, `start` başlangıç, `harbor` `[kıyı, satır]` (kıyı `L` ya da `R`), `n` en kısa çözümün itiş sayısı, `solution` tek en kısa çözüm, `hint` ulaşılabilen her duruş hücresi için limana yaklaştıran yön (yetişkinin yön haritası). `G` gösterim tahtasıdır; `A`, `B`, `C` denenir.
- `kilim[]`: `shape` ve `fill` çözülmüş kilimdir (`[satır][sütun]`); doğru cevap `hole` hücresidir, ayrıca yazılmaz. Şekiller: 0 daire, 1 kare, 2 üçgen, 3 yıldız, 4 kalp, 5 baklava. Dolgular: 0 düz (siyah), 1 içi boş, 2 kalın çizgili. `options` basılacak sırayla `[şekil, dolgu]`. `KG` gösterimdir. `K3` kur kipidir: `palette_shapes` ve `palette_fills` basılacak sıradır.
- `evler`: `roofs` soldan sağa 5 evin çatısı; `sets` iki ayrık kadro havuzu; `balloon` balon sayfasındaki sıra (5×2, satır satır); `trials.<ad>.cast[i]` başlangıçta `i`. evdeki hayvan; `ask` sorulacak hayvanların **başlangıç** ev sıraları; `swap` yer değiştiren iki ev. `orders` iki uygulama sırası.

**Tasarım kararları (verinin neden böyle olduğu):**
- Kayık: gösterim tahtası `G` denenen hiçbir tahtanın aynısı ya da ayna eşi değildir. `A` 2, `B` 3, `C` 4 itiş (spec §5.1'in 1., 2. ve 3. basamakları); `C` 5×5'tir. Dördünde de tek bir en kısa çözüm vardır (yetişkin kartı sade kalır) ve çıkmaz yoktur.
- Kilim: `KG` olay fırtınasındaki gösterim sahnesidir; `K1` 1. basamak (2×2 satır kuralı, 3 seçenek), `K2` 4. basamak (3×3, her satır ve sütunda üçü birer kez, 4 seçenek), `K3` 5. basamak (şekil satırda, dolgu sütunda, kur kipi). 2. ve 3. basamak süre yüzünden denenmez.
- Evler: 10 hayvan iki kümeye ayrılır; art arda gelen denemeler farklı kümeden gelir (spec §8.2 "art arda bulmacalarda aynı hayvanlar yok"; aynı beş hayvanla yapılırsa kâğıt, uygulamadan zor bir oyunu ölçer). 5 ev ile yer değiştirmenin sırası çocuktan çocuğa değişir (sıra A ve B), çünkü spec §5.1 bu ikisinin sırasını denemeye bırakmıştır ve sabit sıra yorgunluğu zorlukla karıştırır.
- Hayvanlar gri baskıdaki siluete göre seçildi (21 görselin gri dökümüne bakıldı): X = tavşan, ayı, fil, zürafa, kaplumbağa; Y = inek, kedi, kelebek, balık, kirpi. Civciv, ördek, kuş, tavuk, horoz (yuvarlak, birbirine benzer) ve köpek (kediyle), fare (ayıyla aynı duruş) kullanılmaz. Dosyaların hepsi `assets/images/items/hayvan/` altında vardır.

- [x] **Step 1: `main`'den `docs/bulmaca-koyu-kagit` dalını aç; `docs/deneme/kagit_dogrula.py` dosyasını aşağıdaki içerikle yaz**

```python
#!/usr/bin/env python3
"""Kâğıt denemesi bulmaca verisini doğrular. Kullanım: kagit_dogrula.py <veri.json | sayfa.html> [hayvan_klasoru]
HTML verilirse veri <script type="application/json" id="veri"> içinden okunur. Yalnızca standart kitaplık."""
import json, os, re, sys
from collections import deque
from itertools import combinations

D = {"U": (0, -1), "D": (0, 1), "L": (-1, 0), "R": (1, 0)}
errors = []
def check(ok, msg):
    if not ok: errors.append(msg)

def load(path):
    text = open(path, encoding="utf-8").read()
    if path.endswith(".html"):
        m = re.search(r'<script type="application/json" id="veri">(.*?)</script>', text, re.S)
        if not m: sys.exit("HATA: veri bloğu yok")
        text = m.group(1)
    return json.loads(text)

# ---- Kayık Yolu ----
def slide(b, pos, d):
    """Kayık kayaya ya da kıyıya kadar kayar; liman sırasında liman kıyısına varırsa 'H' (içine girer)."""
    rocks = {tuple(r) for r in b["rocks"]}
    x, y = pos; dx, dy = D[d]
    while True:
        nx, ny = x + dx, y + dy
        if not (0 <= nx < b["w"] and 0 <= ny < b["h"]):
            side, row = b["harbor"]
            if dy == 0 and y == row and ((dx == 1 and side == "R") or (dx == -1 and side == "L")): return "H"
            break
        if (nx, ny) in rocks: break
        x, y = nx, ny
    return (x, y)

def analyze(b):
    start = tuple(b["start"]); dist = {start: 0}; edges = {}; q = deque([start])
    while q:
        p = q.popleft()
        if p == "H": continue
        for d in "UDLR":
            n = slide(b, p, d)
            if n == p: continue
            edges.setdefault(p, []).append((d, n))
            if n not in dist: dist[n] = dist[p] + 1; q.append(n)
    rev = {}
    for p, es in edges.items():
        for _, n in es: rev.setdefault(n, []).append(p)
    to_h = {"H": 0}; q = deque(["H"])
    while q:
        p = q.popleft()
        for r in rev.get(p, []):
            if r not in to_h: to_h[r] = to_h[p] + 1; q.append(r)
    sols = []
    def go(p, path):
        if p == "H": sols.append(path); return
        for d, n in edges.get(p, []):
            if to_h.get(n, 99) == to_h[p] - 1: go(n, path + d)
    if start in to_h: go(start, "")
    wrong_first = sum(1 for _, n in edges[start] if to_h.get(n, 99) >= to_h.get(start, 99))
    hint = {f"{p[0]},{p[1]}": min((d for d, n in edges[p] if to_h.get(n, 99) == to_h[p] - 1), key="UDLR".index)
            for p in dist if p != "H" and p in to_h}
    return {"n": dist.get("H"), "states": len(dist) - (1 if "H" in dist else 0), "hint": hint,
            "dead": [p for p in dist if p not in to_h], "sols": sols, "wrong_first": wrong_first}

def mirrors(b):
    """Dört ayna görüntüsünün (özdeş, yatay, dikey, ikisi) kanonik biçimi."""
    out = set()
    for fx in (0, 1):
        for fy in (0, 1):
            mx = lambda x: b["w"] - 1 - x if fx else x
            my = lambda y: b["h"] - 1 - y if fy else y
            side = b["harbor"][0]
            if fx: side = "L" if side == "R" else "R"
            out.add((b["w"], b["h"], tuple(sorted((mx(x), my(y)) for x, y in b["rocks"])),
                     (mx(b["start"][0]), my(b["start"][1])), side, my(b["harbor"][1])))
    return out

def check_kayik(boards):
    for b in boards:
        i = b["id"]; rocks = {tuple(r) for r in b["rocks"]}; side, row = b["harbor"]
        check(b["w"] <= 6 and b["h"] <= 6, f"kayık {i}: tahta 6×6'dan büyük")
        check(side in "LR" and 1 <= row <= b["h"] - 2, f"kayık {i}: liman sol/sağ kıyıda ve orta satırda değil")
        check(tuple(b["start"]) not in rocks, f"kayık {i}: başlangıç kayada")
        check(((0 if side == "L" else b["w"] - 1), row) not in rocks, f"kayık {i}: liman ağzında kaya")
        a = analyze(b)
        check(a["n"] == b["n"], f"kayık {i}: en kısa çözüm {a['n']}, beklenen {b['n']}")
        check(not a["dead"], f"kayık {i}: çıkmaz konumlar {a['dead']}")
        check(a["sols"] == [b["solution"]], f"kayık {i}: en kısa çözümler {a['sols']}, yazılan {b['solution']}")
        check(a["hint"] == b["hint"], f"kayık {i}: yön haritası hesapla uyuşmuyor; beklenen {json.dumps(a['hint'], sort_keys=True)}")
        print(f"kayık {i}: {b['w']}×{b['h']} en kısa {a['n']} çözüm {a['sols']} konum {a['states']} "
              f"çıkmaz {len(a['dead'])} ilk itişte yanıltıcı yön {a['wrong_first']}")
    for p, q in combinations(boards, 2):
        check(not (mirrors(p) & mirrors(q)), f"kayık {p['id']} ile {q['id']} aynı ya da ayna eşi")
    ns = [b["n"] for b in boards if b["id"] != "G"]
    check(ns == sorted(ns), "kayık: denenen tahtalar kolaydan zora değil")

# ---- Eksik Kilim ----
DOMAIN = {"shape": range(6), "fill": range(3)}
def rows(m): return [list(r) for r in m]
def cols(m): return [list(c) for c in zip(*m)]
def rule_holds(name, m):
    n = len(m); flat = [v for r in m for v in r]
    if name == "all_same": return len(set(flat)) == 1
    if name == "row_const": return all(len(set(r)) == 1 for r in rows(m))
    if name == "col_const": return all(len(set(c)) == 1 for c in cols(m))
    if name == "row_latin": return all(len(set(r)) == n and set(r) == set(m[0]) for r in rows(m))
    if name == "col_latin": return all(len(set(c)) == n and set(c) == set(cols(m)[0]) for c in cols(m))
    if name == "mirror_lr": return all(r == r[::-1] for r in rows(m))
    if name == "mirror_ud": return all(c == c[::-1] for c in cols(m))
    if name == "equal_counts": return len({flat.count(v) for v in set(flat)}) == 1
    raise ValueError(name)
RULES = ["all_same", "row_const", "col_const", "row_latin", "col_latin", "mirror_lr", "mirror_ud", "equal_counts"]

def forced(attr, m, hole):
    """Makul kurallardan biri deliği tek bir değere zorluyorsa o değer kümeye girer."""
    out = {}
    for name in RULES:
        ok = []
        for v in DOMAIN[attr]:
            g = rows(m); g[hole[0]][hole[1]] = v
            if rule_holds(name, g): ok.append(v)
        if len(ok) == 1: out.setdefault(ok[0], []).append(name)
    return out

def classify(m):
    n = len(m)
    if rule_holds("all_same", m): return "const"
    r, c = rule_holds("row_const", m), rule_holds("col_const", m)
    if r and len({tuple(x) for x in rows(m)}) == n: return "row"
    if c and len({tuple(x) for x in cols(m)}) == n: return "col"
    if rule_holds("row_latin", m) and rule_holds("col_latin", m): return "latin"
    return "none"

def check_kilim(rugs):
    for k in rugs:
        i = k["id"]; n = k["n"]; h = k["hole"]
        ans = (k["shape"][h[0]][h[1]], k["fill"][h[0]][h[1]])
        for attr in ("shape", "fill"):
            m = k[attr]
            check(len(m) == n and all(len(r) == n for r in m), f"kilim {i}: {attr} {n}×{n} değil")
            check(all(v in DOMAIN[attr] for r in m for v in r), f"kilim {i}: {attr} alan dışı")
            check(classify(m) == k["rules"][attr], f"kilim {i}: {attr} kuralı {classify(m)}, yazılan {k['rules'][attr]}")
            f = forced(attr, m, h)
            check(set(f) == {ans[["shape", "fill"].index(attr)]}, f"kilim {i}: {attr} için dayatılan değerler {f}")
        varying = [a for a in ("shape", "fill") if k["rules"][a] != "const"]
        if k["mode"] == "pick":
            opts = [tuple(o) for o in k["options"]]
            check(len(opts) == (3 if n == 2 else 4), f"kilim {i}: seçenek sayısı {len(opts)}")
            check(len(set(opts)) == len(opts), f"kilim {i}: yinelenen seçenek")
            check(opts.count(ans) == 1, f"kilim {i}: doğru cevap seçeneklerde tam bir kez değil")
            sim = [sum((o[0] == p[0]) + (o[1] == p[1]) for p in opts if p is not o) for o in opts]
            best = max(sim)
            check(not (sim[opts.index(ans)] == best and sim.count(best) == 1),
                  f"kilim {i}: doğru cevap tek başına en çok benzeyen seçenek {sim}")
            print(f"kilim {i}: {n}×{n} kurallar {k['rules']} cevap {ans} seçenek sırası {opts.index(ans) + 1}/{len(opts)} benzerlik {sim}")
        else:
            check(n == 3 and sorted(varying) == ["fill", "shape"], f"kilim {i}: kur kipi 3×3 ve iki nitelik ister")
            pairs = [(k["shape"][r][c], k["fill"][r][c]) for r in range(n) for c in range(n)]
            check(len(set(pairs)) == 9, f"kilim {i}: (şekil, dolgu) çiftleri farklı değil")
            check(sorted(k["palette_shapes"]) == sorted({v for r in k["shape"] for v in r}), f"kilim {i}: şekil paleti kilimle uyuşmuyor")
            check(sorted(k["palette_fills"]) == sorted({v for r in k["fill"] for v in r}), f"kilim {i}: dolgu paleti kilimle uyuşmuyor")
            print(f"kilim {i}: {n}×{n} kurallar {k['rules']} cevap {ans} kur kipi, 9 çift farklı")
    check([k["id"] for k in rugs] == ["KG", "K1", "K2", "K3"], "kilim: sıra KG, K1, K2, K3 olmalı")

# ---- Kim Nerede? ----
def check_evler(e, animal_dir):
    roofs = e["roofs"]; check(len(set(roofs)) == 5, "evler: 5 farklı çatı yok")
    sets = {k: set(v) for k, v in e["sets"].items()}
    check(len(sets["X"]) == 5 and len(sets["Y"]) == 5 and not (sets["X"] & sets["Y"]), "evler: X ve Y 5'er ayrık hayvan değil")
    check(sorted(e["balloon"]) == sorted(sets["X"] | sets["Y"]), "evler: balon 10 hayvanın hepsini birer kez içermiyor")
    bad = {frozenset(p) for p in e["confusable"]}
    if animal_dir:
        for a in sorted(sets["X"] | sets["Y"]):
            check(os.path.isfile(os.path.join(animal_dir, a + ".png")), f"evler: görsel yok: {a}.png")
    want = {"EG": (2, 1, False), "E2": (2, 1, False), "E3": (3, 2, False), "E4": (4, 2, False),
            "E5a": (5, 3, False), "E5b": (5, 3, False), "ESa": (4, 2, True), "ESb": (4, 2, True)}
    answers = {}
    for name, t in e["trials"].items():
        houses, nq, swap = want[name]; cast = t["cast"]; ask = t["ask"]
        check(len(cast) == houses and len(set(cast)) == houses, f"evler {name}: kadro {houses} farklı hayvan değil")
        check(set(cast) <= sets["X"] or set(cast) <= sets["Y"], f"evler {name}: kadro tek kümeden değil")
        check(not any(frozenset(p) in bad for p in combinations(cast, 2)), f"evler {name}: karışan çift var")
        check(len(ask) == nq and len(set(ask)) == nq and nq <= houses - 1 and all(0 <= a < houses for a in ask), f"evler {name}: soru sayısı ya da sırası hatalı")
        pos = list(range(houses))  # pos[i] = başlangıçta i. evdeki hayvanın şimdiki evi
        if swap:
            s = t["swap"]; check(len(set(s)) == 2 and all(0 <= x < houses for x in s), f"evler {name}: yer değiştirme hatalı")
            pos[s[0]], pos[s[1]] = s[1], s[0]
            check(sum(a in s for a in ask) == 1, f"evler {name}: sorulanlardan tam biri yer değiştiren değil")
        else:
            check("swap" not in t, f"evler {name}: beklenmeyen yer değiştirme")
        by_balloon = sorted(cast, key=e["balloon"].index)
        check(len(cast) < 3 or (by_balloon != cast and by_balloon != cast[::-1]), f"evler {name}: balondaki sıra ev sırasını veriyor")
        answers[name] = [(cast[a], pos[a]) for a in ask]
        check(len({p for _, p in answers[name]}) == nq, f"evler {name}: iki sorunun cevabı aynı ev")
        print(f"evler {name}: {houses} ev {dict(enumerate(cast))} " + (f"yer değiştiren evler {t['swap']} " if swap else "") +
              "sorular " + ", ".join(f"{a}→ev {p + 1} ({roofs[p]})" for a, p in answers[name]))
    for oname, order in e["orders"].items():
        last = {}
        for prev, cur in zip(order, order[1:]):
            check(not (set(e["trials"][prev]["cast"]) & set(e["trials"][cur]["cast"])), f"evler sıra {oname}: {prev} ve {cur} ortak hayvanlı")
        for name in order:
            for hi, a in enumerate(e["trials"][name]["cast"]):
                check(last.get(a) != hi, f"evler sıra {oname}: {a} {name}'de önceki eviyle aynı evde")
                last[a] = hi
        firsts = [answers[n][0][1] for n in order[1:]]
        check(max(firsts.count(p) for p in set(firsts)) <= 2, f"evler sıra {oname}: ilk sorunun cevabı aynı evde yığılıyor {firsts}")
        print(f"evler sıra {oname}: {order} ilk cevap evleri {[p + 1 for p in firsts]}")

if __name__ == "__main__":
    data = load(sys.argv[1])
    check_kayik(data["kayik"]); check_kilim(data["kilim"]); check_evler(data["evler"], sys.argv[2] if len(sys.argv) > 2 else None)
    for m in errors: print("HATA:", m)
    print("SONUÇ:", "GEÇTİ" if not errors else f"{len(errors)} HATA")
    sys.exit(1 if errors else 0)
```

- [x] **Step 2: Betiği HTML olmadan çalıştır, başarısız olduğunu gör**

Run: `python3 docs/deneme/kagit_dogrula.py docs/deneme/bulmaca-koyu-kagit.html assets/images/items/hayvan`
Expected: `FileNotFoundError` (dosya henüz yok).

- [x] **Step 3: `docs/deneme/bulmaca-koyu-kagit.html` iskeletini yaz: `<!doctype html>`, `<meta charset="utf-8">`, boş `<body>` ve içinde aşağıdaki veri bloğu (aynen)**

```html
<script type="application/json" id="veri">
{
 "kayik": [
  {"id": "G", "w": 4, "h": 4, "rocks": [[0,0]], "start": [0,3], "harbor": ["R",1], "n": 2, "solution": "UR",
   "hint": {"0,1":"R","0,3":"U","1,0":"D","1,3":"L","3,0":"D","3,3":"L"}},
  {"id": "A", "w": 4, "h": 4, "rocks": [[1,3],[2,0]], "start": [1,1], "harbor": ["L",2], "n": 2, "solution": "DL",
   "hint": {"0,0":"R","0,1":"U","0,3":"U","1,0":"D","1,1":"D","1,2":"L","2,1":"L","2,3":"U","3,0":"D","3,1":"L","3,2":"L","3,3":"L"}},
  {"id": "B", "w": 4, "h": 4, "rocks": [[0,3],[3,1]], "start": [1,1], "harbor": ["R",2], "n": 3, "solution": "LDR",
   "hint": {"0,0":"D","0,1":"D","0,2":"R","1,0":"L","1,1":"L","1,3":"R","2,0":"L","2,1":"L","2,3":"R","3,0":"L","3,2":"R","3,3":"U"}},
  {"id": "C", "w": 5, "h": 5, "rocks": [[2,4],[3,2],[4,0]], "start": [1,2], "harbor": ["L",1], "n": 4, "solution": "URDL",
   "hint": {"0,0":"R","0,2":"U","0,3":"R","0,4":"U","1,0":"R","1,2":"U","1,4":"U","2,0":"R","2,2":"U","2,3":"R","3,0":"D","3,1":"L","3,3":"R","3,4":"R","4,1":"L","4,3":"U","4,4":"U"}}
 ],
 "kilim": [
  {"id": "KG", "n": 2, "shape": [[0,0],[2,2]], "fill": [[0,0],[1,1]], "hole": [1,1],
   "rules": {"shape": "row", "fill": "row"}, "mode": "pick", "options": [[2,1],[0,0],[1,1]]},
  {"id": "K1", "n": 2, "shape": [[4,4],[3,3]], "fill": [[0,0],[0,0]], "hole": [1,1],
   "rules": {"shape": "row", "fill": "const"}, "mode": "pick", "options": [[4,0],[5,0],[3,0]]},
  {"id": "K2", "n": 3, "shape": [[0,1,2],[1,2,0],[2,0,1]], "fill": [[1,1,1],[1,1,1],[1,1,1]], "hole": [2,2],
   "rules": {"shape": "latin", "fill": "const"}, "mode": "pick", "options": [[2,1],[1,1],[3,1],[0,1]]},
  {"id": "K3", "n": 3, "shape": [[2,2,2],[0,0,0],[3,3,3]], "fill": [[0,1,2],[0,1,2],[0,1,2]], "hole": [1,2],
   "rules": {"shape": "row", "fill": "col"}, "mode": "build", "palette_shapes": [0,3,2], "palette_fills": [1,2,0]}
 ],
 "evler": {
  "roofs": ["sivri", "kubbe", "duz", "basamakli", "cift_tepe"],
  "sets": {"X": ["tavsan","ayi","fil","zurafa","kaplumbaga"], "Y": ["inek","kedi","kelebek","balik","kirpi"]},
  "balloon": ["ayi","kirpi","zurafa","kedi","kelebek","fil","inek","tavsan","kaplumbaga","balik"],
  "confusable": [["civciv","ordek"],["civciv","kus"],["kus","ordek"],["kedi","kopek"],["tavuk","horoz"],["fare","ayi"]],
  "trials": {
   "EG":  {"cast": ["tavsan","ayi"], "ask": [0]},
   "E2":  {"cast": ["kedi","inek"], "ask": [1]},
   "E3":  {"cast": ["fil","kaplumbaga","zurafa"], "ask": [2,0]},
   "E4":  {"cast": ["balik","kirpi","kelebek","kedi"], "ask": [1,3]},
   "E5a": {"cast": ["ayi","zurafa","tavsan","fil","kaplumbaga"], "ask": [3,0,2]},
   "ESa": {"cast": ["inek","kelebek","kirpi","balik"], "swap": [0,2], "ask": [2,3]},
   "ESb": {"cast": ["zurafa","tavsan","kaplumbaga","ayi"], "swap": [0,3], "ask": [0,2]},
   "E5b": {"cast": ["kelebek","balik","kirpi","inek","kedi"], "ask": [4,1,3]}
  },
  "orders": {"A": ["EG","E2","E3","E4","E5a","ESa"], "B": ["EG","E2","E3","E4","ESb","E5b"]}
 }
}
</script>
```

- [x] **Step 4: Betiği çalıştır, geçtiğini gör**

Run: `python3 docs/deneme/kagit_dogrula.py docs/deneme/bulmaca-koyu-kagit.html assets/images/items/hayvan`
Expected (tam çıktı; plan yazılırken aynı veriyle alındı):

```
kayık G: 4×4 en kısa 2 çözüm ['UR'] konum 6 çıkmaz 0 ilk itişte yanıltıcı yön 1
kayık A: 4×4 en kısa 2 çözüm ['DL'] konum 12 çıkmaz 0 ilk itişte yanıltıcı yön 3
kayık B: 4×4 en kısa 3 çözüm ['LDR'] konum 12 çıkmaz 0 ilk itişte yanıltıcı yön 3
kayık C: 5×5 en kısa 4 çözüm ['URDL'] konum 17 çıkmaz 0 ilk itişte yanıltıcı yön 3
kilim KG: 2×2 kurallar {'shape': 'row', 'fill': 'row'} cevap (2, 1) seçenek sırası 1/3 benzerlik [1, 0, 1]
kilim K1: 2×2 kurallar {'shape': 'row', 'fill': 'const'} cevap (3, 0) seçenek sırası 3/3 benzerlik [2, 2, 2]
kilim K2: 3×3 kurallar {'shape': 'latin', 'fill': 'const'} cevap (1, 1) seçenek sırası 2/4 benzerlik [3, 3, 3, 3]
kilim K3: 3×3 kurallar {'shape': 'row', 'fill': 'col'} cevap (0, 2) kur kipi, 9 çift farklı
evler EG: 2 ev {0: 'tavsan', 1: 'ayi'} sorular tavsan→ev 1 (sivri)
evler E2: 2 ev {0: 'kedi', 1: 'inek'} sorular inek→ev 2 (kubbe)
evler E3: 3 ev {0: 'fil', 1: 'kaplumbaga', 2: 'zurafa'} sorular zurafa→ev 3 (duz), fil→ev 1 (sivri)
evler E4: 4 ev {0: 'balik', 1: 'kirpi', 2: 'kelebek', 3: 'kedi'} sorular kirpi→ev 2 (kubbe), kedi→ev 4 (basamakli)
evler E5a: 5 ev {0: 'ayi', 1: 'zurafa', 2: 'tavsan', 3: 'fil', 4: 'kaplumbaga'} sorular fil→ev 4 (basamakli), ayi→ev 1 (sivri), tavsan→ev 3 (duz)
evler ESa: 4 ev {0: 'inek', 1: 'kelebek', 2: 'kirpi', 3: 'balik'} yer değiştiren evler [0, 2] sorular kirpi→ev 1 (sivri), balik→ev 4 (basamakli)
evler ESb: 4 ev {0: 'zurafa', 1: 'tavsan', 2: 'kaplumbaga', 3: 'ayi'} yer değiştiren evler [0, 3] sorular zurafa→ev 4 (basamakli), kaplumbaga→ev 3 (duz)
evler E5b: 5 ev {0: 'kelebek', 1: 'balik', 2: 'kirpi', 3: 'inek', 4: 'kedi'} sorular kedi→ev 5 (cift_tepe), balik→ev 2 (kubbe), inek→ev 4 (basamakli)
evler sıra A: ['EG', 'E2', 'E3', 'E4', 'E5a', 'ESa'] ilk cevap evleri [2, 3, 2, 4, 1]
evler sıra B: ['EG', 'E2', 'E3', 'E4', 'ESb', 'E5b'] ilk cevap evleri [2, 3, 2, 4, 5]
SONUÇ: GEÇTİ
```

- [x] **Step 5: Betiğin bozuk veriyi yakaladığını gör (dosyayı değiştirmeden, geçici kopyada)**

Veri bloğunu geçici bir `.json` dosyasına çıkar ve sırayla şu tek değişiklikleri dene; her biri `HATA` satırı ve çıkış 1 vermeli: `A`'nın ilk kayası `[1,2]`; `C.hint["1,2"] = "L"`; `K2.options[2] = [1,0]`; `KG.shape[0] = [0,2]`; `ESa.ask = [0,2]`; `E4.cast[0] = "fil"`. Geçici dosyayı sil.

- [x] **Step 6: Commit**

```bash
git add docs/deneme/.gdignore docs/deneme/kagit_dogrula.py docs/deneme/bulmaca-koyu-kagit.html
git commit -m "docs(deneme): kâğıt denemesi bulmaca verisi ve doğrulama betiği"
```

---

### Task 2: Basılacak sayfalar, PDF ve sayfa denetimi

**Files:**
- Modify: `docs/deneme/bulmaca-koyu-kagit.html`
- Create: `docs/deneme/img/{tavsan,ayi,fil,zurafa,kaplumbaga,inek,kedi,kelebek,balik,kirpi}.jpg`
- Create: `docs/deneme/uret.sh`, `docs/deneme/sayfa_denetle.py`
- Create: `docs/deneme/bulmaca-koyu-kagit.pdf`

**Interfaces:**
- Consumes: Görev 1'in veri bloğu. Sayfadaki hiçbir bulmaca değeri elle yazılmaz; JS `JSON.parse(document.getElementById('veri').textContent)` ile okur.
- Produces: her sayfa `<section class="sayfa" id="sN">` (N = 1…11). Adres `#sN` ile açılınca yalnızca o sayfa basılır (JS `body`'ye `tek` sınıfı ekler, öbür sayfalar `display:none`). Görev 3'ün form dosyası aynı kalıbı kullanır.
- Produces: `docs/deneme/uret.sh <önizleme_klasörü>` ve `python3 docs/deneme/sayfa_denetle.py <önizleme_klasörü>`.

**Ortak biçim.** `@page { size: A4; margin: 0 }`; `.sayfa { width: 210mm; height: 297mm; position: relative; overflow: hidden; page-break-after: always }`. İçerik kenardan en az 10 mm içeridedir. Çizimler `viewBox` birimi mm olan satır içi SVG'dir. Renk yalnızca siyah, beyaz ve gri (`#333`, `#bbb`, `#ddd`). Yazı tipi `Helvetica Neue, Arial, sans-serif`. "Katla" çizgisi: y = 148,5 mm'de 0,3 mm kesik gri çizgi.

**Sayfalar:**

| # | İçerik | Yerleşim (mm; sayfanın sol üstünden) |
|---|---|---|
| 1 | Kayık `G` (üst yarı) ve `A` (alt yarı); ortada katla çizgisi | `G`: tahta x 30–150, y 14–134, liman girintisi x 150–180. `A`: girinti x 30–60, tahta x 60–180, y 163–283 |
| 2 | Kayık `B` (üst yarı); alt yarı boş | tahta x 30–150, y 14–134, girinti x 150–180 |
| 3 | Kayık `C` ve kontrol çizgisi | girinti x 15–45, tahta x 45–195, y 40–190. Kontrol çizgisi: x 20–120, y 261–263, siyah dolu dikdörtgen; yanında "10 cm" etiketi |
| 4 | Kilim `KG` (üst yarı) ve `K1` (alt yarı); katla çizgisi | kilim 80×80 yatayda ortalı; `KG` y 14–94, seçenekler y 104–139; `K1` y 163–243, seçenekler y 250–285 |
| 5 | Kilim `K2` | kilim 120×120 ortalı, y 30–150; 4 seçenek y 170–205 |
| 6 | Kilim `K3` | kilim y 20–140; şekil sırası y 158–193; dolgu sırası y 205–223 |
| 7 | Evler (yatay) | 277×190 mm'lik kap, sayfada 90° döndürülmüş (`transform: rotate(90deg)`; kabın sol üstü sayfanın sağ üstüne gelir, kenar 10 mm). Kabın içinde: 5 ev, adım 52 mm, ilk evin solu x 8; çatı y 20–48, gövde 46×56 (y 48–104), kapı boşluğu 40×40 gövdenin altına ortalı; güneş-ay düğmesi 30 mm daire, 1. evin altında, merkez (31, 140) |
| 8 | Balon (üst yarı) ve üç yüzlü kart (alt yarı); katla çizgisi | balon: düşünce balonu çerçevesi içinde `balloon` sırasıyla 5×2 hayvan, her biri 30 mm; yüzler: 40 mm üç daire (üzgün, düz, gülen), çizgiyle |
| 9 | Kesim sayfası | 4×4 kare, her biri 40 mm, x 15–175, y 15–175: ilk 10 kare hayvan (X sonra Y, `sets` sırasıyla), son 6 kare kapı kartı (5 + 1 yedek). Ok kartı 80×80, x 15–95, y 190–270 |
| 10–11 | Yetişkin kartı (2 sayfa) | Görev 3 doldurur; bu görevde yalnızca kayık yön haritaları ve evler yerleşim tablosu çizilir (aşağıda) |

**Çizim kuralları:**
- **Kayık tahtası:** hücre 30 mm; dış çerçeve 1,2 mm siyah; iç çizgiler 0,3 mm `#bbb`. Kaya: hücrede 3 mm içeriden 24 mm, köşesi yuvarlak, `#333` dolu kare. Başlangıç: hücre ortasında çapı 27 mm, 0,6 mm kesik çizgili daire (1 TL 26,15 mm'dir, sığar). Liman: tahtanın dışında, `harbor` satırında 30×30 mm girinti; tahta çerçevesi o hücrenin kenarında açıktır, girintinin öbür üç kenarı 1,2 mm siyah; içinde 45° ince tarama ve 12 mm'lik bayrak simgesi.
- **Ok kartı:** 80×80 mm, 0,3 mm kesim çizgisi; artı biçiminde dört daire düğme (çap 26 mm, merkezler kart merkezinden 27 mm), her birinde içi dolu üçgen ok.
- **Kilim:** hücre 40 mm, çift çizgili dış çerçeve (dikiş); desen hücre ortasında 26 mm'lik kutuya sığar (seçenekte 23 mm). Delik: 0,8 mm kesik çizgili boş hücre. Dolgular: düz = siyah dolu; içi boş = beyaz dolu, 1,6 mm siyah çizgi; kalın çizgili = 45°, 1,6 mm çizgi, 3,6 mm adımlı SVG `pattern` ve 1,2 mm dış çizgi. Seçenekler kilimin altında ortalı, 35 mm kare, aralarında 8 mm.
- **`K3` paleti:** şekil sırası `palette_shapes` sırasıyla üç 35 mm kutu; şekiller çizgisiz, `#bbb` dolu (üç dolgudan hiçbiri gibi görünmemeli). Dolgu sırası `palette_fills` sırasıyla üç yatay "hap" (35×18 mm, köşe yarıçapı 9 mm), her biri kendi dolgusuyla.
- **Evler:** çizgi 1,2 mm, çatı dolgusu `#ddd`. Çatılar `roofs` sırasıyla: `sivri` üçgen; `kubbe` yarım daire; `duz` 52×8 mm taşan düz levha; `basamakli` üç basamaklı piramit; `cift_tepe` yan yana iki üçgen. Kapı boşluğu 0,6 mm kesik çizgili kare. Güneş-ay düğmesi: dairenin sol yarısı güneş (ışınlı), sağ yarısı hilal.
- **Hayvan görseli:** `img/<ad>.jpg`, 34 mm, kareye ortalı (balonda 28 mm). **Kapı kartı:** 8 mm aralıklı 1,2 mm dikey tahta çizgileri, `#bbb` zemin, 5 mm tokmak dairesi; desen karenin tamamını kaplar (arkadan görünmeyi örter).
- **Yön haritası (sayfa 10):** her kayık tahtası 12 mm hücreyle küçük çizilir; `hint`'teki her hücreye o yönün oku, başlangıç hücresine kalın çerçeve, altına `solution` Türkçe yazıyla ("yukarı, sağ").
- **Evler yerleşim tablosu (sayfa 11):** `trials` ve `orders`'tan üretilir; her deneme için ev sırasıyla hayvan adları, sorulacak hayvanlar ve doğru evleri. Hayvan adları JS'te şu eşlemeyle Türkçeleşir: tavsan→tavşan, ayi→ayı, fil→fil, zurafa→zürafa, kaplumbaga→kaplumbağa, inek→inek, kedi→kedi, kelebek→kelebek, balik→balık, kirpi→kirpi. Çatı adları: sivri, kubbe, düz, basamaklı, çift tepeli.

- [x] **Step 1: Hayvan görsellerinin gri kopyalarını üret**

```bash
python3 - <<'EOF'
from PIL import Image
import os
os.makedirs('docs/deneme/img', exist_ok=True)
for a in ['tavsan','ayi','fil','zurafa','kaplumbaga','inek','kedi','kelebek','balik','kirpi']:
    im = Image.open(f'assets/images/items/hayvan/{a}.png').convert('RGBA')
    bg = Image.new('RGBA', im.size, (255, 255, 255, 255)); bg.alpha_composite(im)
    g = bg.convert('L'); g.thumbnail((480, 480)); g.save(f'docs/deneme/img/{a}.jpg', quality=88)
EOF
ls docs/deneme/img | wc -l
```
Expected: `10`.

- [x] **Step 2: `docs/deneme/uret.sh` dosyasını yaz ve çalıştırılabilir yap**

```bash
#!/bin/bash
# Kullanım (depo kökünden): docs/deneme/uret.sh <önizleme_klasörü>
# PDF'leri docs/deneme/ altına, sayfa PNG'lerini önizleme klasörüne yazar. Önizleme klasörü deponun dışında olmalı.
set -euo pipefail
CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
DIR="$(cd "$(dirname "$0")" && pwd)"; OUT="$1"; mkdir -p "$OUT"
pdf() { "$CHROME" --headless=new --disable-gpu --no-pdf-header-footer --print-to-pdf="$2" "$1" 2>/dev/null; }
for spec in kagit:11 formlar:3; do
  kisa="${spec%%:*}"; n="${spec##*:}"; html="$DIR/bulmaca-koyu-$kisa.html"
  [ -f "$html" ] || continue
  pdf "file://$html" "$DIR/bulmaca-koyu-$kisa.pdf"
  for i in $(seq 1 "$n"); do
    p=$(printf "%02d" "$i")
    pdf "file://$html#s$i" "$OUT/$kisa-s$p.pdf"
    sips -s format png --resampleHeight 2339 "$OUT/$kisa-s$p.pdf" --out "$OUT/$kisa-s$p.png" >/dev/null
  done
done
```

(Bu zincir plan yazılırken bu Mac'te denendi: Chrome 159 A4 sayfayı 595×842 pt üretiyor, `#sN` ile tek sayfa basılıyor, 90° döndürülmüş kap doğru çıkıyor, `sips` PNG'sinde 30 mm'lik kare 29,97 mm ölçülüyor.)

- [x] **Step 3: `docs/deneme/sayfa_denetle.py` dosyasını yaz**

`python3 docs/deneme/sayfa_denetle.py <önizleme_klasörü>`; hata varsa `HATA:` satırı ve çıkış 1, yoksa `SAYFA DENETİMİ: GEÇTİ`. Denetimler:
1. `docs/deneme/bulmaca-koyu-kagit.pdf` 11, `…-formlar.pdf` (varsa) 3 sayfa: dosya baytlarında `rb'/Type\s*/Page[^s]'` eşleşme sayısı. Her `/MediaBox` 595×842 pt (±1). Her PDF en çok 2 MB.
2. Önizleme klasöründeki her `*-sNN.png`: saydam zemin beyaza bindirilip griye çevrilir; yükseklik/genişlik oranı 297/210 (±%0,5); dıştaki 8 mm'lik bantta 200'den koyu piksel yok (taşma).
3. `kagit-s03.png`: y = 262 mm satırında, x 10–130 mm arasında 128'den koyu ardışık piksellerin uzunluğu **100 mm ± 0,5** (ölçek = yükseklik / 297).
4. `kagit-s01.png`: y = 89 mm satırında (tahta `G`'nin 3. satırının ortası; kaya, başlangıç ve liman yok) 128'den koyu ilk ve son piksel kümelerinin orta noktaları arası **120 mm ± 0,7** (dış çerçeve; iç çizgiler `#bbb` olduğu için eşiğe takılmaz).

- [x] **Step 4: Sayfa 1–9'u ve sayfa 10–11'in çizim bölümlerini HTML'e yaz; üret ve denetle**

Önizleme klasörü olarak oturumun geçici klasörünü kullan (depoya girmez).

Run: `docs/deneme/uret.sh <önizleme> && python3 docs/deneme/sayfa_denetle.py <önizleme> && python3 docs/deneme/kagit_dogrula.py docs/deneme/bulmaca-koyu-kagit.html assets/images/items/hayvan | tail -1`
Expected: `SAYFA DENETİMİ: GEÇTİ` ve `SONUÇ: GEÇTİ`.

- [x] **Step 5: 11 sayfa görüntüsünün her birini aç ve BAK; her sayfayı veriyle karşılaştır**

Görüntüler Read ile açılır; "üretildi" sonuç değildir. Sayfa sayfa denetim listesi:
- Sayfa 1–3: her tahtada kaya hücreleri, başlangıç ve liman satırı/kıyısı veri bloğuyla aynı (`G`: kaya sol üst, başlangıç sol alt, liman sağda 2. satır; `A`: kayalar `[1,3]` ve `[2,0]`, başlangıç `[1,1]`, liman solda 3. satır; `B`: kayalar `[0,3]` ve `[3,1]`, başlangıç `[1,1]`, liman sağda 3. satır; `C`: kayalar `[2,4]`, `[3,2]`, `[4,0]`, başlangıç `[1,2]`, liman solda 2. satır). Yazılı çözümü görüntü üstünde parmakla yürüt: kayık limana giriyor.
- Sayfa 4–6: delik doğru hücrede; seçenek sırası veriyle aynı (`KG`: içi boş üçgen, dolu daire, içi boş kare; `K1`: dolu kalp, dolu baklava, dolu yıldız; `K2`: içi boş üçgen, kare, yıldız, daire; `K3` şekil sırası: daire, yıldız, üçgen; dolgu sırası: içi boş, çizgili, düz). Baklava ile kare, kalp ile daire karışmıyor.
- Sayfa 7: beş çatı birbirinden ayrışıyor; kapı boşluğu 40 mm; hiçbir şey kesilmemiş.
- Sayfa 8–9: 10 hayvan gri tonda birbirinden ayrışıyor (beyaz tavşan zeminde kaybolmuyor; kaybolursa görsele 0,3 mm `#bbb` dış çizgi ya da `#eee` kare zemin ver); kapı kartı deseni kareyi tümüyle kaplıyor.
- Siyah-beyaz ve uzaklık sınaması: sayfa 4, 5, 6 ve 9'un PNG'sini 600 px yüksekliğe küçült (`sips -Z 600`) ve bak: üç dolgu hâlâ ayırt ediliyor mu? Edilmiyorsa çizgi kalınlığını 2 mm'ye, adımı 4,5 mm'ye çıkar ve yeniden üret.
- Hiçbir çocuk sayfasında (1–9) köşe etiketi dışında yazı, harf ya da rakam yok.

- [x] **Step 6: Commit**

```bash
git add docs/deneme/bulmaca-koyu-kagit.html docs/deneme/img docs/deneme/uret.sh docs/deneme/sayfa_denetle.py
git commit -m "docs(deneme): kâğıt denemesi sayfaları, üretim ve sayfa denetimi"
```
(PDF, Görev 3'ün sonunda yetişkin kartı tamamlanınca commit edilir.)

---

### Task 3: Yetişkin kartı, formlar, onam ve kılavuz

**Files:**
- Modify: `docs/deneme/bulmaca-koyu-kagit.html` (sayfa 10–11 metni)
- Create: `docs/deneme/bulmaca-koyu-formlar.html`, `docs/deneme/bulmaca-koyu-formlar.pdf`
- Create: `docs/deneme/bulmaca-koyu-kagit.md`
- Create: `docs/deneme/bulmaca-koyu-kagit.pdf` (son hâli)

**Interfaces:**
- Consumes: Görev 2'nin `#sN` kalıbı, `uret.sh`, `sayfa_denetle.py`.
- Produces: `bulmaca-koyu-formlar.html` sayfaları: `s1` onam, `s2` B0 gözlem formu, `s3` B1 formu.

> **Uygulama notu (2026-12-24):** Son incelemede yetişkin kartının 4, 5, 6, 7, 9. maddeleri, K3 işaretleme kuralı, B1 formunun yardım/yanlış satırları, B0 formunun başlığı, onamın iki cümlesi ve kılavuz netleştirildi; "Bitirirken" 10. sayfaya taşındı. Geçerli metin `docs/deneme/` altındaki dosyalardır, aşağıdakiler ilk taslaktır.

Aşağıdaki metinler **aynen** kullanılır. Yetişkin kartı 10 pt, iki sayfaya sığar; sığmazsa yazı 9 pt'ye iner, metin kısaltılmaz.

#### Yetişkin kartı (sayfa 10–11)

**Genel kural (üç oyunda aynı).**
1. **Sözsüz gösterim:** yalnızca "Bak." de, gösterim tahtasında kendin yap. Sonra tahtayı başa al, "Şimdi sen." de.
2. Çocuk aynı tahtada kendi dener. Yaptıysa ilk bulmacaya geç.
3. Yapamadıysa (15 saniye hiçbir şey yapmadı ya da aşağıda yazan sınırı aştı): **ikinci gösterim, bu kez cümleyle.** Cümle her oyunun altında yazıyor; başka açıklama yapma. Çocuk yine dener.
4. Yine yapamadıysa o oyunu bırak, forma "hayır" yaz, sıradaki oyuna geç.
5. İlk bulmacada (Kayık A, Kilim K1, 2 ev) birlikte çözmek gerekirse ve cümleyi henüz söylemediysen: önce 3. adımı yap, sonra aynı bulmacayı baştan ver.
6. **Yardım sırası** (çocuk isterse, 20 saniye duraksarsa ya da dönüp durursa "Yardım ister misin?" diye sor; evet derse): 1. yardım nereye bakacağını gösterir, 2. yardım kuralı gösterir, 3. yardımda birlikte çözersiniz. Her yardım forma bir çentiktir. Birlikte çözülen bulmaca yeniden sorulmaz.
7. Forma "kuralı anladı" şöyle yazılır: **1. göst** = cümle hiç söylenmedi ve ilk bulmaca birlikte çözülmeden bitti; **2. göst** = cümle söylendi ve ilk bulmaca birlikte çözülmeden bitti; **hayır** = öbür durumlar.
8. Bu kartı çocuğa dönük tutma. Övgü: "Oldu." ya da gülümseme yeter; "aferin, çok zekisin" deme.

9. **Süre:** en çok 15 dakika; çocuğa söylenmez. 10. dakikada hâlâ evlere geçmediysen eldeki bulmaca bitince kalan kayık ve kilim bulmacalarını bırak, evlere geç ve 3 evli denemeyi atla. Yapılmayan denemenin yanına çizgi çek (özette "ölçülmedi"); acele ettirme.

**Başlarken:** "Sana üç oyun göstereceğim. Kâğıttan, deneme için. İstediğin zaman bırakabilirsin. Doğru ya da yanlış yok; oyun anlaşılıyor mu, ona bakıyorum."

**1. Kayık Yolu** (sayfa 1–3, para, ok kartı)
- Kurulum: sayfa 1'i katla, `G` üstte. Parayı kesik çizgili daireye koy. Ok kartını tahtanın sağ altına koy.
- Sözsüz gösterim: "Bak." Ok kartında **yukarı** oka bas; parayı yukarı, kayaya dayanana kadar tek hareketle kaydır; bir saniye dur. **Sağ** oka bas; parayı sağa kaydırıp limana sok; bir saniye dur. Parayı daireye geri koy. "Şimdi sen."
- Çocuğun **ilk yaptığını** forma işaretle (oka dokundu / parayı tuttu / limana ya da tahtaya dokundu / bekledi). Parayı tutarsa: "Kayık kendi kayar. Sen oka dokun." (Bu söz ikinci gösterim sayılmaz.)
- Çocuk bir oku gösterince parayı o yönde kayaya ya da kıyıya kadar **sen** kaydır. Para liman satırında limanın olduğu kıyıya varırsa limana girer. O yönde hemen engel varsa para oynamaz.
- Sınır: gösterim tahtasında 6 itişte limana varamadıysa ikinci gösterim.
- İkinci gösterimin cümlesi: **"Kayığı limana götür. Kayık, önüne bir şey çıkana kadar kayar."**
- Bulmacalar: `A` (sayfa 1'in öbür yarısı), `B` (sayfa 2), `C` (sayfa 3). Her birinde parayı daireye koy, "Şimdi bu." de.
- Yardım: 1. o anki hücre için yön haritasındaki oku göster; 2. paranın o yönde duracağı kareyi parmağınla göster; 3. birlikte çöz. "Dönüp durma" ölçüsü: yaklaşık 10 itiş.
- Çözümler: `G` yukarı, sağ · `A` aşağı, sol · `B` sol, aşağı, sağ · `C` yukarı, sağ, aşağı, sol. (Yanında dört yön haritası.)

**2. Eksik Kilim** (sayfa 4–6)
- Kurulum: sayfa 4'ü katla, `KG` üstte.
- Sözsüz gösterim: "Bak." Üst satırda parmağını soldaki desenden sağdakine götür (ikisi aynı); bir saniye dur. Alt satırda soldaki desenden boş kareye götür, orada dur. Seçeneklerde **dolu daireyi** (ortadaki) göster, boş kareye doğru götürür gibi yap, başını "olmaz" diye salla. **İçi boş üçgene** (soldaki) dokun, parmağını boş kareye götür, başını "evet" diye salla. "Şimdi sen."
- Çocuk parmağıyla gösterir. Sınır: yanlış parçayı gösterdiyse ya da 15 saniye beklediyse ikinci gösterim.
- İkinci gösterimin cümlesi: **"Kilimin bir parçası eksik. Hangisi uyar? Doğru olana dokun."**
- Bulmacalar: `K1` (sayfa 4'ün öbür yarısı), `K2` (sayfa 5). "Şimdi bu." de. Yanlışta: 1. yanlış "Bir daha bak."; 2. yanlış 1. yardım; 3. yanlış birlikte çöz.
- Yardım: 1. deliğin satırını (K2'de satırını ve sütununu) parmağınla göster; 2. dolu bir satırdaki desenleri tek tek göster, sonra deliğin satırındakileri ve boş kareyi; 3. birlikte çöz.
- `K3` (sayfa 6), "parçayı kur". Sözsüz gösterim, cevabı vermeden: "Bak." **Sol üst kareyi** göster; şekil sırasında **üçgene** dokun; dolgu sırasında **düz siyah** olana dokun; yine sol üst kareye dokun. Sonra boş kareyi göster: "Şimdi sen." Çocuk bir şekil ve bir dolgu göstermezse (yalnızca birini gösterdi ya da 15 saniye bekledi) cümleyle yinele: **"Bu sefer parçayı sen kuracaksın. Önce şeklini seç, sonra içini."** Forma "parçayı kur" satırını ayrıca işaretle.
- `K3`'te biri tutup öbürü tutmadıysa: tutanın üstüne parmağını koy, "Bu oldu. Öbürüne bir daha bak." de.
- Cevaplar: `KG` soldaki (içi boş üçgen) · `K1` sağdaki (dolu yıldız) · `K2` soldan ikinci (içi boş kare) · `K3` şekil: daire (soldaki), dolgu: çizgili (ortadaki).

**3. Kim Nerede?** (sayfa 7 ve 8, hayvan ve kapı kartları, boş bir kâğıt)
- Kurulum: evler sayfası çocuğun önünde yatay. Kullanılmayan evleri boş bir A4 ile ört. Balon sayfasını katla, balon üstte; evlerin yanına koy. Hayvan kartlarını yerleşim tablosuna göre kapı boşluklarına yüzü açık koy; kapı kartları elinde.
- Sözsüz gösterim (ev 1 tavşan, ev 2 ayı): "Bak." Parmağınla önce tavşanı, sonra ayıyı göster. **Güneş-ay düğmesine** dokun. İki kapı kartını hayvanların üstüne kapat. Balonda **tavşanı** göster, sonra iki kapıyı sırayla göster. Ev 1'in kapısına dokun, kapı kartını kaldır; balondaki ve kapıdaki tavşanı birlikte göster; bir saniye dur. Kapıları kaldır (sabah). "Şimdi sen."
- Çocuk bakar; **güneş-ay düğmesine çocuk dokununca** kapıları kapat ve balonda tavşanı göster. 15 saniye dokunmazsa düğmeyi bir kez göster ve forma "güneşe kendi dokundu: H" yaz. Sınır: düğmeye yine dokunmadıysa ya da yanlış kapıyı gösterdiyse ikinci gösterim.
- İkinci gösterimin cümleleri: **"Hayvanlar evlerinde. İstediğin kadar bak. Hazır olunca güneşe dokun."** ve soruda **"Bu hangi evde?"** (Cümle söylendiyse sonraki her denemenin ilk sorusunda "Bu hangi evde?" de; söylenmediyse hiç deme.)
- Denemeler sırayla yerleşim tablosundan. 1., 3., 5. çocukta **sıra A**, 2. ve 4. çocukta **sıra B**; hangisi olduğunu forma yaz. Her denemede: hayvanları diz, "Şimdi bu." de, çocuk güneşe dokununca kapıları kapat, balonda sorulan hayvanı göster.
- Doğru kapı: aç, açık bırak. Yanlış kapı: aç, içindekini göster, kapat, bekle. Aynı soruda 2. yanlışta 1. yardım, 3. yanlışta doğru kapıyı sen aç.
- Yardım (çocuk "bir daha bakayım" derse de): 1. iki evde kapıları iki saniye açıp kapat; daha çok evde kapalı yanlış kapıların yaklaşık yarısını elinle ört. 2. doğru evin çatısını havada parmağınla çiz. 3. doğru kapıyı sen aç.
- **Yer değiştirme:** kapılar kapandıktan sonra tabloda yazan iki evin kapısını aç, iki hayvanı çocuğun gözü önünde yavaşça birbirinin evine taşı, kapıları kapat. Sonra sor. Bu denemede sorulan hayvan yer değiştirdiyse 1. yardım: o iki evi göster, parmağınla birinden öbürüne git gel.
- Evler bitince tek soru: "Nasıl hatırladın?" Sözünü forma yaz.
- Yerleşim tablosu (veriden çizilir; beklenen içerik):

| Deneme | Ev 1 (sivri) | Ev 2 (kubbe) | Ev 3 (düz) | Ev 4 (basamaklı) | Ev 5 (çift tepeli) | Sorular → doğru ev |
|---|---|---|---|---|---|---|
| Gösterim | tavşan | ayı | | | | tavşan → 1 |
| 2 ev | kedi | inek | | | | inek → 2 |
| 3 ev | fil | kaplumbağa | zürafa | | | zürafa → 3, fil → 1 |
| 4 ev | balık | kirpi | kelebek | kedi | | kirpi → 2, kedi → 4 |
| **Sıra A:** 5 ev | ayı | zürafa | tavşan | fil | kaplumbağa | fil → 4, ayı → 1, tavşan → 3 |
| Sıra A: yer değiştirme | inek | kelebek | kirpi | balık | | ev 1 ↔ ev 3 değişir; kirpi → 1, balık → 4 |
| **Sıra B:** yer değiştirme | zürafa | tavşan | kaplumbağa | ayı | | ev 1 ↔ ev 4 değişir; zürafa → 4, kaplumbağa → 3 |
| Sıra B: 5 ev | kelebek | balık | kirpi | inek | kedi | kedi → 5, balık → 2, inek → 4 |

**Bitirirken:** balon sayfasını çevir, üç yüzü göster. "Bu oyunlar nasıldı?" (çocuk bir yüze dokunur) · "En çok hangisini sevdin?" · "Zor ya da sıkıcı olan var mıydı?" · "Bunlardan birini bir daha oynamak ister misin? Hangisini?" (isterse gösterim tahtasını bir kez daha oynat). Çocuk ödül sorarsa ("Ne kazandım?") sözünü yaz; cevap: "Bu oyunlarda ödül yok, oyunun kendisi var."

#### B1 formu (`formlar.html` sayfa 3; alanlar bu sırayla, işaretlenecek seçenekler kutucuklu)

```
BULMACA KOYU · KÂĞIT DENEMESİ (B1)                 Çocuk no: __   (Ad, okul, tanı yazılmaz.)
Tarih: ______   Yaş bandı: 6–7 / 8–9   Sınıf: 1 / 2 / 3   Okuyor mu: Evet / Henüz değil
B0 ile aynı ziyarette: E / H        Evler sırası: A (önce 5 ev) / B (önce yer değiştirme)

                          KAYIK YOLU           EKSİK KİLİM          KİM NEREDE?
Kuralı anladı             1.göst/2.göst/hayır  1.göst/2.göst/hayır  1.göst/2.göst/hayır
   (1.göst = sözsüz, 2.göst = cümleyle)
Yardımsız bitirdiği       A   B   C            K1   K2   K3         2   3   4   5   YD
Birlikte çözülen          A   B   C            K1   K2   K3         2   3   4   5   YD
Yardım sayısı (çentik)    ________             ________             ________
Çok kolay buldu           E / H                E / H                E / H
Bir daha istedi           kendi/sorunca/hayır  kendi/sorunca/hayır  kendi/sorunca/hayır

Kayık · gösterimden sonra ilk yaptığı: oka dokundu / parayı tuttu / limana ya da tahtaya dokundu / bekledi
Kilim · "parçayı kur" (K3):            1.göst / 2.göst / hayır
Evler · güneşe kendi dokundu: E / H    Daha zor geleni: 5 ev / yer değiştirme / fark yok
Evler · "Nasıl hatırladın?": ________________________________________________
Çocuğun sözleri (aynen; hangi oyunda): ______________________________________
_____________________________________________________________________________
Bıraktı mı, nerede: _________________________________________________________
Ödül sordu mu: E / H     Sözü: ______________________________________________
Yüz kartı: üzgün / düz / gülen     En sevdiği: __________   Zor ya da sıkıcı: __________
Kâğıttan kaynaklanan sorun (desen seçilmedi, kart kaydı, para sığmadı): ______________
```
"Daha zor geleni": yardımı ya da yanlışı çok olan deneme; eşitse "fark yok". "YD" yer değiştirmedir.

#### Onam metni (`formlar.html` sayfa 1)

```
VELİ ONAMI

Bilgi Adası, 6–9 yaş için ücretsiz ve açık kaynak bir eğitim oyunudur. Oyuna eklenmesi
düşünülen bulmaca oyunlarının çocuklar için anlaşılır olup olmadığını görmek istiyorum.

Ne yapacağım: Çocuğunuzla yaklaşık 35 dakika geçireceğim. 15 dakika telefonda oyunun
bugünkü sürümünü oynayacak, kısa bir aradan sonra en çok 15 dakika kâğıt üzerinde üç
bulmaca oyununu deneyecek. Ben yanında oturup izleyeceğim.

Ne yazacağım: Yalnızca elle not tutarım. Notta çocuğunuzun adı, okulu ya da sağlık
bilgisi yer almaz; yalnızca yaş bandı (6–7 ya da 8–9), sınıfı ve okumayı bilip bilmediği
yazar. Ses, görüntü ya da ekran kaydı almam. Uygulama internete bağlanmaz ve veri toplamaz.

Notlara ne olacak: Bütün çocukların notlarını adsız tek bir özette toplar, sonra kâğıt
notları imha ederim. Özeti hazırlarken bir yapay zekâ yardımcısı kullanırım. Oyun açık
kaynak olduğu için özet internette herkese açık yayımlanır; içinde çocuğunuzu tanıtacak
bir bilgi olmaz, söylediği bir söz adsız yer alabilir. Bu onam kâğıdı bende kalır,
kimseyle paylaşılmaz.

Çocuğunuzun hakları: Çocuğunuza da ayrıca sorarım. İstediği an bırakabilir; bırakırsa
devam etmesi için ısrar etmem. Bu bir ölçme ya da değerlendirme değildir; çocuğunuza
puan ya da sonuç verilmez. Siz de istediğiniz an onayınızı geri alabilirsiniz.

Okudum, onaylıyorum.        Veli imzası: ______________        Tarih: ______________
```
Altında, yetişkin için tek satır: Çocuğa sorulacak: "Bu oyunu oynarken seni biraz izlesem olur mu? İstediğin zaman bırakabilirsin."

#### B0 gözlem formu (`formlar.html` sayfa 2)

`docs/gozlem-protokolu.md` "Gözlem formu" bloğunun aynısı; farklar: başlık "GÖZLEM FORMU (B0)", tur satırında B0 işaretli, olay tablosu 14 boş satır, üstte tek satır hatırlatma: "Günlük süre 15 dakika. Yardım istenmedikçe konuşma. En önemli işaret: 'Sıkıldım', 'Bitmedi mi?', 'Yine mi bu?' (kelimesi kelimesine ve o an ekranda ne vardı)."

#### Kılavuz (`docs/deneme/bulmaca-koyu-kagit.md`, başlıklar ve içerik)

1. **Ne lazım:** siyah-beyaz yazıcı, makas, bir madeni para (1 TL), kalem, boş bir A4.
2. **Yazdırma:** `bulmaca-koyu-kagit.pdf` bir kez (11 sayfa); `bulmaca-koyu-formlar.pdf` çocuk sayısı kadar (3 sayfa). Tek yüz, **"Gerçek boyut" / %100** ("sayfaya sığdır" kapalı). Sayfa 3'ün altındaki çizgiyi cetvelle ölç: 10 cm olmalı; para sayfa 1'deki kesik daireye sığmalı.
3. **Kesme ve katlama:** sayfa 9'daki 16 kareyi ve ok kartını düz çizgilerden kes (yaklaşık 5 dakika). Sayfa 1, 4 ve 8'i ortadaki çizgiden katla.
4. **Ziyaret:** onam (veli imzalar, çocuğa sorulur) → B0: telefonda 15 dakika (`docs/gozlem-protokolu.md`, form sayfa 2) → 5 dakika ara → B1: en çok 15 dakika (yetişkin kartı sayfa 10–11, form sayfa 3). Çocuk yorulduysa B1 başka güne kalır. Kardeşler ayrı ayrı. En az 3 çocuk: her sınıftan biri, biri henüz okuyamayan.
5. **Sonucu bildirme:** doldurulmuş form sayfalarının (sayfa 2 ve 3) fotoğrafını ya da yazıya dökülmüş hâlini sohbete ver; başka bir şey gerekmez. Onam kâğıdını gönderme. Özet PR'ı birleşince kâğıt notları imha et.
6. **Kâğıdın ölçmedikleri:** zorluk eşikleri, cihaz sesi, süre, geri al. Kayıkta kaymayı sen yaptığın için Kayık Yolu'nun kararı ekranda (B2g) verilir.
7. **Yeniden üretme:** `docs/deneme/uret.sh <klasör>`, sonra `python3 docs/deneme/kagit_dogrula.py docs/deneme/bulmaca-koyu-kagit.html assets/images/items/hayvan` ve `python3 docs/deneme/sayfa_denetle.py <klasör>`.
8. **Kaynak:** `img/*.jpg`, `assets/images/items/hayvan/*.png` dosyalarının 480 px'e küçültülmüş gri kopyalarıdır (Pillow, 2026-12); ayrı lisans kaydı gerekmez, kaynak görsellerin kaydı geçerlidir.

- [x] **Step 1: Sayfa 10–11'e yetişkin kartı metnini, `bulmaca-koyu-formlar.html`'e üç sayfayı yaz**
- [x] **Step 2: Üret ve denetle**

Run: `docs/deneme/uret.sh <önizleme> && python3 docs/deneme/sayfa_denetle.py <önizleme>`
Expected: `SAYFA DENETİMİ: GEÇTİ` (kagit 11 sayfa, formlar 3 sayfa).

- [x] **Step 3: `kagit-s10.png`, `kagit-s11.png`, `formlar-s01…s03.png` görüntülerine BAK**

Metin kesilmemiş, taşmamış; Türkçe harfler (ç, ğ, ı, İ, ö, ş, ü) doğru; yerleşim tablosu yukarıdaki tabloyla hücre hücre aynı; dört yön haritasındaki oklar veri bloğundaki `hint` ile aynı (her tahtada başlangıç hücresinin oku `solution`'ın ilk yönü); form tek sayfada ve elle yazmaya yetecek boşlukta (satır aralığı en az 8 mm).

- [x] **Step 4: Metin taraması**

Run: `grep -n -i -E 'zekâ|zeka|bilsem|sınav|geliştir' docs/deneme/bulmaca-koyu-formlar.html docs/deneme/bulmaca-koyu-kagit.md | grep -v -i 'yapay zekâ yardımcısı'; grep -c -E 'Co-Authored|Generated with' docs/deneme/*.md`
Expected: ilk komut eşleşme vermez (yetişkin kartındaki "çok zekisin deme" uyarısı `kagit.html`'dedir, taranmaz); ikinci `0`.

- [x] **Step 5: Kılavuzu yaz; commit**

```bash
git add docs/deneme
git commit -m "docs(deneme): yetişkin kartı, formlar, onam metni ve kılavuz"
```

---

### Task 4: Gözlem protokolü ve PR

**Files:**
- Modify: `docs/gozlem-protokolu.md`

- [x] **Step 1: Protokolde yalnızca şu beş değişikliği yap**

1. "## Ne zaman" listesinin sonuna:
```markdown
3. **Bulmaca Koyu** (spec: `docs/superpowers/specs/2026-12-22-bulmaca-koyu-design.md` §9):
   - B0: koydan önce, uygulamanın mevcut sürümüyle (bu protokol aynen);
   - B1: kâğıt denemesi (`docs/deneme/bulmaca-koyu-kagit.md`); B0 ile aynı ziyarette, 5 dakika aradan sonra yapılabilir;
   - B2g: Kayık Yolu ara denemesi (geliştirme derlemesi, 2 çocuk, 10 dakika);
   - B4: pilot gözlemi.
```
2. "## Kimlerle" listesinin sonuna: `- B0 ve B1 için en az 3 çocuk yeter: her sınıftan biri, biri henüz okuyamayan.`
3. "## Onam ve rıza" ilk maddesinin sonuna: ` Hazır metin: \`docs/deneme/bulmaca-koyu-formlar.pdf\`, 1. sayfa.`
4. "## Gözlem formu" başlığından hemen önce yeni bölüm:
```markdown
## B0 kararı
B0 turunun özeti şu tabloya göre bir karar satırıyla biter. Kararı Emrah, özet PR'ını birleştirerek onaylar.

| Bulgu | Karar |
|---|---|
| En az 2 çocukta sıkılma, tekrar eden mekaniğe bağlı ("yine mi bu", başka oyun isteme) | Koy ilerler |
| Sıkılma beklemeye, ses temposuna ya da zorluğa bağlı | Koy bekler, önce o sorun çözülür |
| Sıkılma görülmedi | Emrah karar verir: ücretsiz erişim gerekçesi tek başına yeter mi? |
```
5. Form bloğunda tur satırı: `Tarih: ____  Gözlem turu: Taban / M1 / M2a / M3 / B0 / B1 / B2g / B4`

- [x] **Step 2: Değişikliğin sınırını doğrula**

Run: `git diff --stat docs/gozlem-protokolu.md`
Expected: tek dosya, yalnızca ekleme ve bir satır değişikliği (yaklaşık 17 ekleme, 1 silme).

- [x] **Step 3: Son denetim, commit, PR**

Run: `python3 docs/deneme/kagit_dogrula.py docs/deneme/bulmaca-koyu-kagit.html assets/images/items/hayvan | tail -1 && git status --short | grep -v '^.. docs/' | wc -l`
Expected: `SONUÇ: GEÇTİ` ve `0` (`docs/` dışında değişiklik yok).

```bash
git add docs/gozlem-protokolu.md
git commit -m "docs(gozlem): protokole B0/B1/B2g/B4 turları ve B0 karar tablosu"
git push -u origin docs/bulmaca-koyu-kagit
```
PR başlığı: `docs(deneme): Bulmaca Koyu gözlem ve kâğıt denemesi paketi (B0 + B1)`. Açıklamada: iki PDF'in yolu ve sayfa sayısı; `kagit_dogrula.py` ve `sayfa_denetle.py` çıktısının son satırları; "Godot testi yok, kod değişmedi"; Emrah'ın yapacakları (kılavuzun 2–5. maddeleri); atıf satırı yok. Sohbette Emrah'a iki PDF'in yolunu ve "yazdır, 16 kare kes, en az 3 çocuk, formların fotoğrafını gönder" özetini ver.

**KAPI-1: Emrah sonuçları sohbette vermeden Görev 5'e ve hiçbir koy koduna geçme.**

---

### Task 5: Sonuç özeti ve KAPI-1 kararı (sonuç geldikten sonra)

**Files:**
- Create: `docs/reviews/<YYYY-AA-GG>-bulmaca-koyu-b0-b1-gozlem.md` (tarih, son gözlemin günü)
- Modify (yalnızca aşağıdaki tablo tetiklerse): `docs/superpowers/specs/2026-12-22-bulmaca-koyu-design.md`, `docs/superpowers/plans/2026-12-23-bulmaca-koyu-{b2-kayik,b3a-kilim,b3b-evler-veli}.md`

**Girdi kuralları:**
- Emrah'ın verdiği her form bir çocuktur; çocuklar "Ç1 (6–7, 1. sınıf, okumuyor)" biçiminde anılır. Ad geçerse özete alınmaz.
- Söylenmeyen ya da işaretlenmemiş alan **"ölçülmedi"** yazılır; tahmin yürütülmez. Karar tablosunda bir satır ancak verisi olan çocuklar üzerinden sayılır.
- Yarıda bırakan çocuk, bitirdiği oyunlar için sayılır; bırakması "Bırakma" başlığına yazılır.
- 3'ten az çocukta ya da üç sınıftan biri eksikse özet yazılır ama **KAPI-1 açık kalır:** eksik, Emrah'a tek cümleyle söylenir.
- "Kâğıttan kaynaklanan sorun" alanı doluysa o oyunun o çocuktaki sonucu karar sayımına girmez; ayrı listelenir.
- "Çoğu" = verisi olan çocukların yarısından fazlası (3 çocukta 2).
- Çizgi çekilen alan "ölçülmedi"dir; "hayır" sayılmaz.
- **Tahmin payı:** kilimde ya da evlerde "1. göst" işaretli çocuğun ilk bulmacasında (K1, 2 ev) yanlış çentiği varsa, kural elemeyle bulunmuş olabilir. O çocuk o oyunda "belirsiz" yazılır ve 1. ile 5. satırın sayımına girmez.
- 8. satır yalnızca hem "5 ev" hem "yer değiştirme" yapılmışsa sayılır; karşılaştırma bulmaca başına yardım + yanlış çentiğiyle yapılır.

**Özet dosyasının bölümleri (bu sırayla):**
1. **Kapsam:** tarih aralığı, çocuk sayısı, yaş bandı/sınıf/okuma dağılımı, B0 ayarları (normal / ses kapalı / hareketi azalt), B1'in aynı ziyarette olup olmadığı.
2. **B0:** protokolün beş başlığı (Sıkılma anları, Merak anları, Bırakma, Erişilebilirlik, Öneriler) ve **B0 kararı** (protokoldeki tablonun hangi satırı).
3. **B1 tablosu:** oyun × çocuk: kuralı anladı (1. göst / 2. göst / hayır), yardımsız bitenler, birlikte çözülenler, yardım sayısı, bir daha istedi.
4. **B1 özel sorular:** kayıkta ilk yapılan; "parçayı kur"; 5 ev ile yer değiştirme (sıra A/B ayrı); güneşe kendi dokunma; "Nasıl hatırladın?"; ödül soruları; çocuk sözleri (aynen, adsız; kişi, okul, yer ya da aile bilgisi geçen söz yazılmaz).
5. **Bulgu → karar:** aşağıdaki tablonun tetiklenen satırları, her biri kaç çocukta.
6. **KAPI-1 kararı** ve Emrah'a kalan sorular.
7. **Kâğıdın ölçmedikleri:** B2g ve B4'e devredilenler.

**B1 bulgu → karar tablosu** (özetin 5. bölümü bunu uygular):

| # | Bulgu | Karar | Değişen yer |
|---|---|---|---|
| 1 | Kilimde ya da evlerde çocukların çoğu "hayır" | O oyunun gösterimi ya da kuralı değişir; değişiklik önerisi yazılır. Emrah isterse yeniden kâğıt denemesi; değilse oyun pilottan çıkar (K3 Emrah'a geri gelir) | Spec §4.5, §5.1, §11 K3; ilgili plan (`b3a-kilim` ya da `b3b-evler-veli`) bekler |
| 2 | Kayıkta çocukların çoğu "hayır" | Oyun çıkmaz. Sonuç **"belirsiz"** yazılır; karar B2g'de ekranda verilir | Spec değişmez; `b2-kayik` planının B2g adımına "kâğıtta belirsiz" notu |
| 3 | Kayıkta çocukların çoğu "1. göst" ya da "2. göst" | Kayık **"geçti"** | — |
| 4 | Kayıkta çocukların çoğu ilk iş parayı tuttu ya da limana/tahtaya dokundu | Gösterimin başına bir "deneme itişi" eklenir (Bilge önce kıyıya kadar iter, geri alır); B2g'de yeniden bakılır | Spec §4.5; `b2-kayik` gösterim görevi |
| 5 | Herhangi bir oyunda çocukların çoğu "2. göst" | Sözsüz gösterim o oyunda yetmiyor: gösterim sahnesi güçlendirilir **ve** Emrah'a sorulur: o oyunun yönergesi için kayıt kararı (spec §8.8) B4'ü beklemeden verilsin mi? | Spec §4.5, §8.8, §12 "Kural sesle anlatılamıyor"; ilgili oyun planı |
| 6 | "Parçayı kur" çocukların çoğunda "hayır" | Kilimin 5. ve 6. basamağı 4 seçenekli seç kipinde kalır | Spec §5.1 Eksik Kilim, §4.5 ("build" gösterimi kalkar), §8.4 `demo`; `b3a-kilim` |
| 7 | "Parçayı kur" çoğunda "2. göst" | Kur kipi kalır; gösterimi ayrı ve zorunlu olur (spec zaten böyle); gösterim sahnesi kâğıttaki gibi "dolu bir kareyi kurarak" yapılır | `b3a-kilim` gösterim görevi |
| 8 | "5 ev" denemesi, çocukların çoğunda "yer değiştirme" denemesinden daha zor geldi (iki sırada da aynı yönde) | Kim Nerede? 4. ve 5. basamak yer değiştirir. Yalnızca tek sırada görüldüyse "belirsiz", sıra korunur, B4'e not | Spec §5.1 Kim Nerede? basamak satırı; `b3b-evler-veli` |
| 9 | 3. sınıf çocuğu üç ilk bulmacanın (A, K1, 2 ev) hepsinde "ilk bulmaca çok kolay geldi: E" ve yardımsız | 3. sınıf başlangıcı 2 korunur | — |
| 10 | 3. sınıf çocuğu ilk bulmacalardan birinde yardım aldı | Emrah'a sorulur: 3. sınıf başlangıcı 1'e insin mi? (tek çocuk; kesin karar B2g/B4) | Spec §6 başlangıç basamağı |
| 11 | 1. sınıf çocuğu bir oyunun ilk bulmacasını yardımsız bitiremedi | Kolaylaştırma önerisi yazılır ve Emrah'a sorulur (tek çocuk): kayıkta gösterim tek itişlik bir ön adımla başlar; kilim ve evlerde 1. basamak aynı kalır, gösterim güçlendirilir | Spec §4.5, §5.1; ilgili oyun planı |
| 12 | En az 2 çocuk ödül sordu | K4 değişmez; "ödül sorusu" B4'te özellikle bakılacaklar listesine girer | Spec §9 B4 satırı |
| 13 | Hiçbir çocuk hiçbir oyunu "bir daha" istemedi (kendiliğinden ya da sorunca) | Emrah'a sorulur: devam mı, bekleme mi? (koyun 1. gerekçesi zayıflar) | Spec §1.1; KAPI-1 |
| 14 | Çocukların çoğu güneş-ay düğmesine kendiliğinden dokunmadı | Düğmenin çevresindeki halka gösterim bitince hemen kabarır (12 sn beklemeden) | `b3b-evler-veli` gösterim görevi |

Tabloda olmayan bir bulgu (örneğin bir desen hiç tanınmadı) "Öneriler"e yazılır ve Emrah'a sorulur; ajan kendiliğinden spec değiştirmez.

**KAPI-1 kararı** (özetin 6. bölümü; tek satır, şunlardan biri):

| B0 | B1 | Karar |
|---|---|---|
| "Koy ilerler" | Tabloda spec'i değiştiren satır yok | **Devam:** `b2-kayik` planı başlar |
| "Koy ilerler" | Spec'i ya da planı değiştiren satır var (4–8, 14) | **Değişiklikle devam:** spec revizyon 5 ve ilgili plan düzeltmeleri bu PR'da; `b2-kayik` yalnızca 4. ve 5. satırdan etkilenir |
| "Koy ilerler" | 5., 10. ya da 11. satır (Emrah'a soru içerenler) | **Devam, soruyla:** soru PR açıklamasında; cevabı yalnızca ilgili oyunun planını bekletir |
| "Koy ilerler" | 1. satır (bir ya da iki oyunda) ya da 13. satır | **Emrah'a soru** (K3 ya da devam); cevap gelene kadar kod yok |
| "Koy bekler" | ne olursa | **Bekle:** önce B0'ın gösterdiği sorun; B1 bulguları özete yazılır, spec'e işlenmez |
| "Sıkılma görülmedi" | ne olursa | **Emrah'a soru:** ücretsiz erişim gerekçesi tek başına yeter mi? |

Birden çok satır uyarsa en kısıtlayıcısı geçerlidir (soru ya da bekleme, devamdan önce gelir).

Kayık Yolu'nun kâğıt sonucu bu tabloda hiçbir satırı tek başına "Bekle"ye çevirmez.

- [ ] **Step 1: `main`'den `docs/bulmaca-koyu-b0-b1` dalını aç; Emrah'ın verdiği formları girdi kurallarına göre çocuk çocuk tabloya dök; eksik alanları Emrah'a tek mesajda sor (varsa)**
- [ ] **Step 2: Özet dosyasını yedi bölümüyle yaz; bulgu → karar tablosunu uygula; KAPI-1 satırını seç**
- [ ] **Step 3: Tetiklenen satırların "Değişen yer" sütunundaki düzeltmeleri yap**

Spec değişirse: başlıktaki revizyon 5 olur; §14'ün altına "## 15. B0–B1 günlüğü (<tarih>)" tablosu eklenir (bulgu, kaç çocuk, karar); §9'daki B0 ve B1 satırlarına "yapıldı: `docs/reviews/<dosya>`" notu düşülür. Plan dosyası henüz yoksa değişiklik özetin "Öneriler"ine o planın adıyla yazılır.

- [ ] **Step 4: Gizlilik ve tutarlılık taraması**

Run: `grep -n -i -E 'okulu|ilkokulu|tanı|dehb|otizm' docs/reviews/*bulmaca-koyu-b0-b1-gozlem.md`
Expected: her eşleşme tek tek okunur; hiçbiri bir çocuk hakkında bilgi değildir ("tanı" araması "tanıdı" gibi sözcükleri de getirir). Ayrıca özeti baştan oku: özel ad yok; her sayı bir forma dayanıyor; "ölçülmedi" alanları tahminle doldurulmamış.

- [ ] **Step 5: Commit, PR, Emrah'a karar cümlesi**

```bash
git add docs/reviews docs/superpowers
git commit -m "docs(reviews): Bulmaca Koyu B0–B1 gözlem özeti ve KAPI-1 kararı"
git push -u origin docs/bulmaca-koyu-b0-b1
```
PR açıklaması: KAPI-1 satırı, tetiklenen bulgular, değişen spec/plan bölümleri, Emrah'a kalan sorular; atıf satırı yok. Sohbette: karar tek cümleyle ve "PR'ı birleştirmen kararı onaylar; birleşince kâğıt notları imha edebilirsin". **PR birleşmeden `b2-kayik` planına başlanmaz.**
