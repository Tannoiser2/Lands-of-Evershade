"""Fogli e carte di Song of Luada in italiano: cancella il testo inglese in un riquadro e ricompone il testo italiano, andando a capo da solo.
Uso: python3 tools/sol_it.py [E09 scheda202 ...]   Originali in tools/libro/carte_en/ e tools/libro/mappe_en/; icone in tools/libro/icone_sol/."""
import sys, os, re, shutil
import numpy as np, cv2
from PIL import Image, ImageDraw, ImageFont
QUI = os.path.dirname(os.path.abspath(__file__)); F = QUI + "/../assets/font/"; IC = QUI + "/libro/icone_sol/"
ORO = (190, 142, 84); CR = (238, 224, 190); BRUNO = (52, 38, 28); NERO = (24, 14, 8); ARA = (214, 128, 74); BI = (246, 240, 228); BRONZO = (142, 98, 52)
S = 2
FONT = {"c": "/tmp/cartefont/Cardo.ttf", "i": "/tmp/cartefont/CardoItalic.ttf", "t": "/tmp/cartefont/CinzelBold.ttf"}
def _ttf():
    from fontTools.ttLib import TTFont
    os.makedirs("/tmp/cartefont", exist_ok=True)
    for n in ("Cardo", "CardoItalic", "CinzelBold"):
        if not os.path.exists(f"/tmp/cartefont/{n}.ttf"):
            f = TTFont(F + n + ".woff2"); f.flavor = None; f.save(f"/tmp/cartefont/{n}.ttf")
_ttf()
_cf = {}
def fnt(k, px):
    k = (k, round(px * S))
    if k not in _cf: _cf[k] = ImageFont.truetype(FONT[k[0]], k[1])
    return _cf[k]

def maschera(rgb, r, scuro=False, k=41, soglia=26):
    x0, y0, x1, y1 = [int(v) for v in r]; H, W = rgb.shape[:2]
    p = k; a, b, c, d = max(0, x0 - p), max(0, y0 - p), min(W, x1 + p), min(H, y1 + p)
    w = rgb[b:d, a:c]; g = cv2.cvtColor(w, cv2.COLOR_RGB2GRAY); ker = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (k, k))
    t = cv2.morphologyEx(g, cv2.MORPH_BLACKHAT if scuro else cv2.MORPH_TOPHAT, ker) > soglia
    R, G, B = [w[..., i].astype(int) for i in range(3)]
    t |= (R > 110) & (R - G > 70) & (R - B > 60)
    m = np.zeros(rgb.shape[:2], np.uint8); q = np.zeros(t.shape, bool)
    q[y0 - b:y1 - b, x0 - a:x1 - a] = t[y0 - b:y1 - b, x0 - a:x1 - a]
    m[b:d, a:c] = q
    return cv2.dilate(m, np.ones((5, 5), np.uint8))

_ic = {}
def icona(n, h, col):
    """Icona della libreria alta h px (nativi), tinta del testo; DAN e GET hanno i colori loro."""
    if n not in _ic: _ic[n] = Image.open(IC + n + ".png").convert("RGBA")
    i = _ic[n]
    if n not in ("DAN", "GET", "FRE", "FATO"):
        t = Image.new("RGBA", i.size, col + (0,)); t.putalpha(i.split()[3]); i = t
    return i.resize((max(1, round(i.width * h * S / i.height)), round(h * S)), Image.LANCZOS)
ALT = {"DAN": .92, "TER": 1.02, "SCU": 1.0, "BAN": 1.02, "MEZ": 1.02, "GET": 1.0, "FRE": .8}

def pezzi(t, base, sz, col, orig):
    """-> parole: ciascuna lista di (tipo, dato, larghezza)"""
    out = [[]]
    for i, p in enumerate(re.split(r"(\{[^}]*\}|\*| )", t)):
        if not p: continue
        if p == "*": pezzi.cor = not pezzi.cor; continue
        if p == " ": out.append([]); continue
        if p[0] == "{":
            if p[1] == "@":
                v = [float(x) for x in p[2:-1].split(",")]; c = orig.crop([int(x) for x in v[:4]]).convert("RGBA")
                a = np.full((c.height, c.width), 255, np.uint8); a[0] = a[-1] = 90; a[:, 0] = a[:, -1] = 90; c.putalpha(Image.fromarray(a))
                im = c.resize((c.width * S, c.height * S), Image.LANCZOS)
            else: im = icona(p[1:-1], sz * 1.12 * ALT.get(p[1:-1], 1.1), col)
            out[-1].append(("I", im, im.width / S + sz * .12))
        else:
            k = "i" if (pezzi.cor and base == "c") else base
            out[-1].append((k, p, fnt(k, sz).getlength(p) / S))
    return [w for w in out if w]

def componi(testo, base, sz, larg, col, orig, cont=0):
    pezzi.cor = False; sp = fnt(base, sz).getlength(" ") / S; righe = [[]]; x = 0
    for w in pezzi(testo, base, sz, col, orig):
        lw = sum(q[2] for q in w)
        if x and x + sp + lw > larg - (cont if len(righe) > 1 else 0): righe.append([]); x = 0
        x += (sp if x else 0) + lw; righe[-1].append((w, lw))
    return righe, sp

def blocco(ov, b, orig):
    """b: r=(x0,y0,x1,y1), p=[paragrafi], s=corpo, al='c'|'l', col, f='c'|'t', passo, gap. Un paragrafo puo' essere (testo, {opzioni})."""
    x0, y0, x1, y1 = b["r"]; sz = b["s"]
    while True:
        y = 0; piano = []
        for p in b["p"]:
            t, o = p if isinstance(p, tuple) else (p, {})
            o = {**b, **o}; s = sz * o.get("k", 1)
            if t == "": y += sz * .55; continue
            dx = o.get("dx", 0) * sz; cont = o.get("cont", 0) * sz
            rr, sp = componi(t, o.get("f", "c"), s, x1 - x0 - dx, o.get("col", CR), orig, cont)
            if o.get("al", "c") == "c" and len(rr) > 1:   # righe bilanciate, senza parole orfane
                lo = (x1 - x0) * .5
                for k in range(1, 40):
                    q, _ = componi(t, o.get("f", "c"), s, (x1 - x0) * (1 - k * .012), o.get("col", CR), orig)
                    if len(q) > len(rr) or (x1 - x0) * (1 - k * .012) < lo: break
                    buono = q
                    if k >= 1: rr2 = q
                else: rr2 = rr
                rr = locals().get("rr2") or rr; rr2 = None
            for n, r in enumerate(rr):
                y += s * o.get("passo", 1.24); piano.append((r, sp, y, s, o, dx + (cont if n else 0)))
            y += sz * o.get("gap", .28)
        ultimo = piano[-1][2] + piano[-1][3] * .25
        troppo = max(sum(l for _, l in r) + sp * (len(r) - 1) + d for r, sp, _, _, _, d in piano) > x1 - x0 + 1
        if (ultimo <= y1 - y0 and not troppo) or sz < 7: break
        sz *= .97
    if sz < b["s"] * .8: print("   ridotto", b["p"][0], round(sz, 1), "da", b["s"])
    dy = (y1 - y0 - ultimo) / 2 if b.get("v") == "m" else 0
    d = ImageDraw.Draw(ov)
    for r, sp, y, s, o, ex in piano:
        tot = sum(l for _, l in r) + sp * (len(r) - 1)
        x = (x0 + x1 - tot) / 2 if o.get("al", "c") == "c" else x0 + ex
        yb = y0 + dy + y - s * .12; col = o.get("col", CR)
        for w, lw in r:
            for k, q, l in w:
                if k == "I": ov.alpha_composite(q, (max(0, round((x + s * .06) * S)), max(0, round((yb - s * .32) * S - q.height / 2))))
                else:
                    if o.get("ombra"): d.text((x * S + 2, yb * S + 2), q, font=fnt(k, s), fill=(6, 6, 12, 230), anchor="ls", stroke_width=o["ombra"])
                    d.text((x * S, yb * S), q, font=fnt(k, s), fill=col + (255,), anchor="ls", stroke_width=o.get("grasso", 0), stroke_fill=col + (255,))
                x += l
            x += sp

def fai(nome, sp):
    carta = not nome.startswith("scheda"); pre = "SoL_" if re.match(r"[EOC]\d", nome) else ""; img = "assets/img/" + pre + nome + ".webp"
    src = "tools/libro/" + ("carte_en/" + pre if carta else "mappe_en/") + nome + ".webp"
    if not os.path.exists(src): shutil.copy(img, src)
    orig = Image.open(src).convert("RGB"); f = orig.width / sp.get("ref", orig.width); rgb = np.asarray(orig).copy()
    m = np.zeros(rgb.shape[:2], np.uint8)
    for b in sp["b"]:
        if b.get("angolo"):   # testo inclinato: maschera nel riquadro ruotato
            x0, y0, x1, y1 = [v * f for v in b["r"]]; c = ((x0 + x1) / 2, (y0 + y1) / 2); L_ = max(x1 - x0, y1 - y0)
            q = maschera(rgb, (c[0] - L_ / 2 - 9, c[1] - L_ / 2, c[0] + L_ / 2 + 9, c[1] + L_ / 2), False, 21, 22)
            z = np.zeros_like(q); cv2.fillPoly(z, [cv2.boxPoints((c, (x1 - x0, y1 - y0), -b["angolo"])).astype(np.int32)], 1); m |= q * z; continue
        for r in b.get("m", [b["r"]]):
            if r and b.get("pieno"):   # titolo con ombra scura attorno: si allarga la maschera
                q = maschera(rgb, [v * f for v in r], False, b.get("mk", 41), 20); m |= cv2.dilate(q, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (round(b["pieno"] * f) * 2 + 1,) * 2))
            elif r: m |= maschera(rgb, [v * f for v in r], b.get("scuro", False), b.get("mk", 41), b.get("soglia", 26))
    for r in sp.get("tieni", []): m[int(r[1] * f):int(r[3] * f), int(r[0] * f):int(r[2] * f)] = 0
    base = Image.fromarray(cv2.inpaint(rgb, m, 5, cv2.INPAINT_TELEA)).convert("RGBA")
    ov = Image.new("RGBA", (orig.width * S, orig.height * S), (0, 0, 0, 0))
    for b in sp["b"]:
        if not b.get("p"): continue
        b = {**b, "r": [v * f for v in b["r"]], "s": b["s"] * f}
        if b.get("angolo"):
            x0, y0, x1, y1 = b["r"]; w, h = x1 - x0 + 30, y1 - y0 + 8
            t = Image.new("RGBA", (round(w * S), round(h * S)), (0, 0, 0, 0)); blocco(t, {**b, "r": (0, 0, w, h)}, orig); t = t.rotate(b["angolo"], expand=True, resample=Image.BICUBIC)
            ov.alpha_composite(t, (round((x0 + x1) / 2 * S - t.width / 2), round((y0 + y1) / 2 * S - t.height / 2)))
        elif b.get("ruota"):   # testo verticale: si compone in orizzontale e si gira
            x0, y0, x1, y1 = b["r"]; w, h = y1 - y0, x1 - x0
            t = Image.new("RGBA", (round(w * S), round(h * S)), (0, 0, 0, 0)); blocco(t, {**b, "r": (0, 0, w, h)}, orig)
            ov.alpha_composite(t.rotate(90 * b["ruota"], expand=True), (round(x0 * S), round(y0 * S)))
        else: blocco(ov, b, orig)
    base.alpha_composite(ov.resize(base.size, Image.LANCZOS)); im = base.convert("RGB"); im.save(img, quality=92); im.save(f"/tmp/ci/{nome}.png"); return im

if __name__ == "__main__":
    sys.path.insert(0, QUI)
    from sol_specs import SPECS
    import aoh_specs
    for k in sys.argv[1:] or list(SPECS): fai(k, SPECS[k]); print("ok", k)
