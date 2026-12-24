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
