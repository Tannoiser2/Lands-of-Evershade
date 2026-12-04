"""Carte in italiano sulla grafica originale: cancella il testo inglese, mantiene le icone e compone il testo italiano.
Uso: python3 tools/carte_it.py [ID ...]   (scrive in assets/img/<ID>.webp, l'originale inglese resta in tools/libro/carte_en/)"""
import sys, os, re, shutil
import numpy as np, cv2
from PIL import Image, ImageDraw, ImageFont
from scipy import ndimage as ndi

IMG = "assets/img/"
EN = "tools/libro/carte_en/"
F = "/tmp/cartefont/"
TITOLO = (126, 80, 42)
NERO = (22, 10, 4)
CREMA = (233, 222, 196)
S = 3  # supersampling
PICCOLE = ('in', 'di', 'e', 'o', 'il', 'la', 'a', 'da', 'con')

def font(n, px): return ImageFont.truetype(F + n + ".ttf", int(px * S))

# ---------- testo con *corsivo* ----------
def runs(t):
    out = []
    for i, p in enumerate(t.split("*")):
        if p: out.append((p, i % 2 == 1))
    return out

class Disegno:
    def __init__(self, w, h):
        self.im = Image.new("RGBA", (w * S, h * S), (0, 0, 0, 0))
        self.d = ImageDraw.Draw(self.im)
    def testo(self, x, y, t, f, col):  # y = linea di base
        self.d.text((x * S, y * S), t, font=f, fill=col + (255,), anchor="ls")
    def larg(self, t, f): return self.d.textlength(t, font=f) / S

def titolo_maiuscoletto(dg, cx, ybase, riga, col, big=33, small=26):
    parole = riga.split(" ")
    pezzi = []
    for k, w in enumerate(parole):
        for j, ch in enumerate(w):
            pezzi.append((ch.upper(), big if (j == 0 and w.lower() not in PICCOLE) else small))
        if k < len(parole) - 1: pezzi.append((" ", small))
    tot = sum(dg.larg(c, font("CinzelBold", s)) for c, s in pezzi)
    x = cx - tot / 2
    for c, s in pezzi:
        f = font("CinzelBold", s)
        dg.testo(x, ybase, c, f, col)
        x += dg.larg(c, f)
    return tot

def larghezza_titolo(riga, big=33, small=26):
    d = ImageDraw.Draw(Image.new("RGBA", (10, 10)))
    tot = 0
    for k, w in enumerate(riga.split(" ")):
        for j, ch in enumerate(w):
            tot += d.textlength(ch.upper(), font=font("CinzelBold", big if (j == 0 and w.lower() not in PICCOLE) else small)) / S
        if k < len(riga.split(" ")) - 1: tot += d.textlength(" ", font=font("CinzelBold", small)) / S
    return tot

def spezza_titolo(t, maxw):
    if larghezza_titolo(t) <= maxw: return [t]
    parole = t.split(" ")
    best = None
    for i in range(1, len(parole)):
        a, b = " ".join(parole[:i]), " ".join(parole[i:])
        w = max(larghezza_titolo(a), larghezza_titolo(b))
        if best is None or w < best[0]: best = (w, [a, b])
    return best[1]

# ---------- icone ----------
def trova_icone(rgb, zona):
    x0, y0, x1, y1 = zona
    g = cv2.cvtColor(rgb, cv2.COLOR_RGB2GRAY)
    r, gg, b = [rgb[:, :, i].astype(int) for i in range(3)]
    rosso = (r > 150) & (gg < 90) & (b < 90)
    scuro = (g < 105) | rosso
    m = np.zeros_like(scuro); m[y0:y1, x0:x1] = scuro[y0:y1, x0:x1]
    n, lab, st, _ = cv2.connectedComponentsWithStats(m.astype('uint8'), connectivity=8)
    icone = []
    for i in range(1, n):
        x, y, w, h, a = st[i]
        if a < 40: continue
        isrosso = rosso[lab == i].mean() > 0.5
        if h >= 26 or (w >= 32 and h >= 20) or (isrosso and w >= 18):
            icone.append([x, y, x + w, y + h])
    # unisce le componenti contenute (cifre nella pillola)
    icone.sort()
    fuse = []
    for b_ in icone:
        for f in fuse:
            if b_[0] < f[2] + 3 and b_[2] > f[0] - 3 and b_[1] < f[3] + 3 and b_[3] > f[1] - 3:
                f[0] = min(f[0], b_[0]); f[1] = min(f[1], b_[1]); f[2] = max(f[2], b_[2]); f[3] = max(f[3], b_[3]); break
        else: fuse.append(b_[:])
    # ordina per riga e per x
    fuse.sort(key=lambda b: ((b[1] + b[3]) // 2 // 22, b[0]))
    return fuse

def sprite(rgb, box, pad=3):
    x0, y0, x1, y1 = box
    x0 -= pad; y0 -= pad; x1 += pad; y1 += pad
    crop = rgb[y0:y1, x0:x1].copy()
    h, w = crop.shape[:2]
    a = np.ones((h, w), float)
    f = 3
    for k in range(f):
        v = (k + 1) / (f + 1)
        a[k, :] = np.minimum(a[k, :], v); a[h - 1 - k, :] = np.minimum(a[h - 1 - k, :], v)
        a[:, k] = np.minimum(a[:, k], v); a[:, w - 1 - k] = np.minimum(a[:, w - 1 - k], v)
    return crop, a, (x0, y0)

# ---------- cancellazione ----------
def maschera_testo(rgb, zona, icone, chiara=False):
    x0, y0, x1, y1 = zona
    g = cv2.cvtColor(rgb, cv2.COLOR_RGB2GRAY)
    k = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (13, 13))
    scuro = cv2.morphologyEx(g, cv2.MORPH_BLACKHAT, k) > 28
    chiaro = cv2.morphologyEx(g, cv2.MORPH_TOPHAT, k) > 45
    m = np.zeros(g.shape, bool)
    t = scuro | (chiaro if chiara else False)
    m[y0:y1, x0:x1] = t[y0:y1, x0:x1]
    for (a, b, c, d) in icone:
        m[max(0, b - 4):d + 4, max(0, a - 4):c + 4] = True
    return cv2.dilate(m.astype('uint8'), np.ones((5, 5), np.uint8))

def incolla(base, ov):
    ov = ov.resize((base.width, base.height), Image.LANCZOS)
    base.alpha_composite(ov)

# ---------- una carta ----------
def impagina_corpo(dg, paragrafi, icone_sp, x0, ytop, maxx, pitch, size):
    """paragrafi: lista di dict {t: [token], ind: x_continuazione}; token = str con *corsivo* oppure 'I' (icona)."""
    f = font("Cardo", size); fi = font("CardoItalic", size)
    y = ytop
    it = iter(icone_sp)
    for p in paragrafi:
        x = x0 + p.get("dx", 0)
        ind = x0 + p.get("ind", p.get("dx", 0))
        parole = []
        for tok in p["t"]:
            if tok == "I": parole.append(("I", None))
            else:
                for pezzo, cors in runs(tok):
                    for k, w in enumerate(re.split(r"( )", pezzo)):
                        if w: parole.append((w, cors))
        for w, cors in parole:
            if w == "I":
                sp = next(it)
                crop, a, (ox, oy) = sp
                ww = crop.shape[1]
                if x + ww > maxx and x > ind + 5:
                    x = ind; y += pitch
                x += 3
                yield ("icona", sp, x, y)
                x += ww - 4
                continue
            ff = fi if cors else f
            lw = dg.larg(w, ff)
            if x + lw > maxx and w.strip() != "" and x > ind + 5:
                x = ind; y += pitch
            if w == " " and x == ind: continue
            dg.testo(x, y, w, ff, NERO)
            x += lw
        y += p.get("h", pitch)
    return

def fai(cid, spec):
    src = EN + cid + ".webp"
    if not os.path.exists(src):
        os.makedirs(EN, exist_ok=True); shutil.copy(IMG + cid + ".webp", src)
    pil = Image.open(src).convert("RGB")
    orig_size = pil.size
    if spec.get("scala"): pil = pil.resize((round(orig_size[0] * spec["scala"]), round(orig_size[1] * spec["scala"])), Image.LANCZOS)
    rgb = np.asarray(pil).copy()
    H, W = rgb.shape[:2]
    corpo_z = spec.get("corpo_z", (108, 124, 546, 352))
    icone = spec.get("icone_man") or trova_icone(rgb, corpo_z)
    n_ic = sum(p["t"].count("I") for p in spec["corpo"])
    if len(icone) != n_ic:
        raise SystemExit(f"{cid}: icone trovate {len(icone)} attese {n_ic}: {icone}")
    sprites = [sprite(rgb, b) for b in icone]
    # testo da cancellare: testata, corpo, etichetta destra, linguetta
    mask = np.zeros(rgb.shape[:2], 'uint8')
    mask |= maschera_testo(rgb, (108, 4, 452, 128), [])
    mask |= maschera_testo(rgb, corpo_z, icone)
    if spec.get("destra"):
        mask |= maschera_testo(rgb, (436, 100, 556, 178), [])
    mask |= maschera_testo(rgb, spec.get("tab_z", (10, 104, 66, 250)), [], chiara=True)
    # la griglia e il badge restano: ripristinati dopo
    if spec.get("cancella_testata", True) is False:
        pass
    # protegge badge e griglia
    mask[0:80, 0:108] = 0
    mask[0:100, 452:556] = 0
    ripristina = rgb.copy()
    out = cv2.inpaint(rgb, mask, 5, cv2.INPAINT_TELEA)
    base = Image.fromarray(out).convert("RGBA")
    dg = Disegno(W, H)
    # titolo
    cx = spec.get("cx", 280)
    righe = spezza_titolo(spec["titolo"], 330)
    sub = spec.get("sub", [])
    y = spec.get("ytit", 53)
    for r in righe:
        titolo_maiuscoletto(dg, cx, y, r, TITOLO); y += 30
    y = y - 30 + 27 + (0 if sub else 0)
    for s_ in sub:
        rr = runs(s_); tot = sum(dg.larg(p, font("CardoItalic" if c else "Cardo", 22)) for p, c in rr)
        x = cx - tot / 2
        for p, c in rr:
            f = font("CardoItalic" if c else "Cardo", 22)
            dg.testo(x, y, p, f, NERO); x += dg.larg(p, f)
        y += spec.get("sub_step", 27)
    # corpo
    first = spec.get("y_corpo", 163)
    gen = impagina_corpo(dg, spec["corpo"], sprites, spec.get("x_corpo", 118), first, 548, spec.get("pitch", 31), spec.get("size", 28))
    for ev in gen:
        _, sp, x, yb = ev
        crop, a, (ox, oy) = sp
        h, w = crop.shape[:2]
        # centra l'icona verticalmente sulla riga: l'originale era centrata a metà x-height
        ycen = yb - 8
        py = int(ycen - (oy and 0 or 0) - h / 2)
        reg = np.asarray(base.convert("RGB"))[py:py + h, int(x):int(x) + w].astype(float)
        if reg.shape[:2] != crop.shape[:2]: continue
        mix = reg * (1 - a[..., None]) + crop * a[..., None]
        arr = np.asarray(base.convert("RGB")).copy()
        arr[py:py + h, int(x):int(x) + w] = mix.astype('uint8')
        base = Image.fromarray(arr).convert("RGBA")
    # etichetta destra
    for k, t in enumerate(spec.get("destra", [])):
        f = font("Cardo", 22); w = dg.larg(t, f)
        dg.testo(spec.get("xdestra", 495) - w / 2, spec.get("ydestra", 129) + 23 * k, t, f, NERO)
    # linguetta ruotata
    tab = Image.new("RGBA", (H * S, 80 * S), (0, 0, 0, 0)); td = ImageDraw.Draw(tab)
    col = spec.get("tab_col", CREMA)
    for k, t in enumerate(spec["tab"]):
        f = font("CinzelBold", 20)
        td.text(((250 - 100) / 2 * S + 75 * S, (22 + 26 * k) * S), t, font=f, fill=col + (255,), anchor="mm")
    # il testo si compone orizzontale in una striscia 150x56 poi si ruota di 90 gradi antiorari
    strip = Image.new("RGBA", (150 * S, 64 * S), (0, 0, 0, 0)); sd = ImageDraw.Draw(strip)
    n = len(spec["tab"])
    tsz = 22
    while tsz > 12 and max(sd.textlength(t, font=font("CinzelBold", tsz)) / S for t in spec["tab"]) > spec.get("tab_max", 118): tsz -= 1
    for k, t in enumerate(spec["tab"]):
        f = font("CinzelBold", tsz)
        sd.text((75 * S, (32 + (k - (n - 1) / 2) * (tsz + 5)) * S), t, font=f, fill=col + (255,), anchor="mm")
    rot = strip.rotate(90, expand=True)
    ov = Image.new("RGBA", (W * S, H * S), (0, 0, 0, 0))
    cx_t, cy_t = spec.get("tab_c", (38, 178))
    ov.alpha_composite(rot, (int(cx_t * S - rot.width / 2), int(cy_t * S - rot.height / 2)))
    dg.im.alpha_composite(ov)
    incolla(base, dg.im)
    res = base.convert("RGB")
    if spec.get("scala"): res = res.resize(orig_size, Image.LANCZOS)
    return res

if __name__ == "__main__":
    from carte_specs import SPECS
    ids = sys.argv[1:] or list(SPECS)
    for cid in ids:
        im = fai(cid, SPECS[cid])
        im.save(IMG + cid + ".webp", quality=94)
        im.save(f"/tmp/ci/{cid}.png")
        print("ok", cid)
