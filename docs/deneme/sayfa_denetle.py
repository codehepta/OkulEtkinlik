#!/usr/bin/env python3
"""Basılacak PDF'leri ve sayfa görüntülerini ölçer. Kullanım (depo kökünden): sayfa_denetle.py <önizleme_klasörü>
Önce docs/deneme/uret.sh aynı klasörle çalıştırılır. Pillow ister."""
import glob, os, re, sys
from PIL import Image

DIR = os.path.dirname(os.path.abspath(__file__))
PAGES = {"kagit": 11, "formlar": 3}
errors = []
def check(ok, msg):
    if not ok: errors.append(msg)

def check_pdf(short, pages):
    """Sayfa sayısı, A4 kâğıt boyu ve dosya boyutu."""
    path = os.path.join(DIR, f"bulmaca-koyu-{short}.pdf")
    if not os.path.isfile(path):
        check(short != "kagit", f"{os.path.basename(path)} yok")
        return False
    data = open(path, "rb").read()
    found = len(re.findall(rb"/Type\s*/Page[^s]", data))
    check(found == pages, f"{short}.pdf: {found} sayfa, beklenen {pages}")
    boxes = re.findall(rb"/MediaBox\s*\[([^\]]*)\]", data)
    check(boxes, f"{short}.pdf: MediaBox yok")
    for box in boxes:
        x0, y0, x1, y1 = (float(v) for v in box.split())
        check(abs(x1 - x0 - 595) <= 1 and abs(y1 - y0 - 842) <= 1, f"{short}.pdf: kâğıt {x1 - x0:g}×{y1 - y0:g} pt, A4 değil")
    check(len(data) <= 2 * 1024 * 1024, f"{short}.pdf: {len(data) / 1048576:.1f} MB, sınır 2 MB")
    print(f"{short}.pdf: {found} sayfa, {len(data) / 1024:.0f} KB")
    return True

def load_gray(path):
    im = Image.open(path).convert("RGBA")
    white = Image.new("RGBA", im.size, (255, 255, 255, 255))
    white.alpha_composite(im)
    return white.convert("L")

def check_frame(name, im):
    """A4 oranı; dıştaki 8 mm'lik bantta mürekkep yok."""
    w, h = im.size
    check(abs((h / w) / (297 / 210) - 1) <= 0.005, f"{name}: oran {h / w:.4f}, A4 değil")
    band = round(8 * h / 297)
    for side, box in {"üst": (0, 0, w, band), "alt": (0, h - band, w, h), "sol": (0, 0, band, h), "sağ": (w - band, 0, w, h)}.items():
        darkest = im.crop(box).getextrema()[0]
        check(darkest >= 200, f"{name}: {side} kenardaki 8 mm'lik bantta içerik var (en koyu {darkest})")

def dark_runs(im, y_mm, x0_mm=0, x1_mm=210):
    """Satırdaki 128'den koyu ardışık piksel kümeleri: [(ilk, son)]."""
    k = im.size[1] / 297; px = im.load(); runs = []; start = None
    y = round(y_mm * k); end = min(im.size[0], round(x1_mm * k))
    for x in range(round(x0_mm * k), end):
        if px[x, y] < 128:
            if start is None: start = x
        elif start is not None:
            runs.append((start, x - 1)); start = None
    if start is not None: runs.append((start, end - 1))
    return runs, k

def check_scale(images):
    if "kagit-s03" in images:
        runs, k = dark_runs(images["kagit-s03"], 262, 10, 130)
        length = max((b - a + 1 for a, b in runs), default=0) / k
        check(abs(length - 100) <= 0.5, f"kagit-s03: kontrol çizgisi {length:.2f} mm, beklenen 100")
        print(f"kontrol çizgisi {length:.2f} mm")
    if "kagit-s01" in images:
        runs, k = dark_runs(images["kagit-s01"], 89)
        width = ((runs[-1][0] + runs[-1][1]) - (runs[0][0] + runs[0][1])) / 2 / k if runs else 0
        check(abs(width - 120) <= 0.7, f"kagit-s01: tahta genişliği {width:.2f} mm, beklenen 120")
        print(f"tahta genişliği {width:.2f} mm")

if __name__ == "__main__":
    if len(sys.argv) != 2: sys.exit("Kullanım: sayfa_denetle.py <önizleme_klasörü>")
    images = {os.path.basename(p)[:-4]: load_gray(p) for p in sorted(glob.glob(os.path.join(sys.argv[1], "*-s[0-9][0-9].png")))}
    for short, pages in PAGES.items():
        if check_pdf(short, pages):
            for i in range(1, pages + 1):
                check(f"{short}-s{i:02d}" in images, f"{short}-s{i:02d}.png yok")
    for name, im in images.items(): check_frame(name, im)
    check_scale(images)
    print(f"{len(images)} sayfa görüntüsü ölçüldü")
    for m in errors: print("HATA:", m)
    print("SAYFA DENETİMİ:", "GEÇTİ" if not errors else f"{len(errors)} HATA")
    sys.exit(1 if errors else 0)
