"""Carte scure illustrate (E, EC, A, C): cancella il testo chiaro e lo ricompone in italiano.
spec: scala?, zone=[(x0,y0,x1,y1)], icone=[box...] (conservate), linee=[{y, cx|x, tok:[...], size, font, col, al}]"""
import sys, os, re
import numpy as np, cv2
from PIL import Image
sys.path.insert(0, os.path.dirname(__file__))
from carte_it import font, Disegno, runs, sprite, S, IMG, EN, incolla

def maschera_chiara(rgb, zone, escludi, soglia=34, k=15):
    escludi = []
    g = cv2.cvtColor(rgb, cv2.COLOR_RGB2GRAY)
    ker = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (k, k))
    t = cv2.morphologyEx(g, cv2.MORPH_TOPHAT, ker) > soglia
    m = np.zeros(g.shape, bool)
    for (x0, y0, x1, y1) in zone: m[y0:y1, x0:x1] = t[y0:y1, x0:x1]
    for (a, b, c, d) in escludi: m[max(0, b - 2):d + 2, max(0, a - 2):c + 2] = False
    return cv2.dilate(m.astype('uint8'), np.ones((7, 7), np.uint8))

def fai(cid, spec):
    src = EN + cid + ".webp"
    pil = Image.open(src).convert("RGB"); osz = pil.size
    if spec.get("scala"): pil = pil.resize((round(osz[0] * spec["scala"]), round(osz[1] * spec["scala"])), Image.LANCZOS)
    rgb = np.asarray(pil).copy(); H, W = rgb.shape[:2]
    ic = spec.get("icone", [])
    m = maschera_chiara(rgb, spec["zone"], ic, spec.get("soglia", 24))
    for (a, b, c, d) in ic: m[max(0, b - 4):d + 4, max(0, a - 4):c + 4] = 1
    out = cv2.inpaint(rgb, m, 5, cv2.INPAINT_TELEA)
    base = Image.fromarray(out).convert("RGBA")
    dg = Disegno(W, H); it = iter([sprite(rgb, b, 2) for b in ic]); posti = []
    for ln in spec["linee"]:
        fn = ln.get("font", "Cardo"); sz = ln.get("size", 22); col = ln.get("col", (232, 220, 190))
        toks = []
        for t in ln["tok"]:
            if t == "I": toks.append(("I", None, None)); continue
            for p, c in runs(t):
                toks.append((p, c, None))
        def w_(tk):
            p, c, _ = tk
            if p == "I": return None
            f = font("CardoItalic" if (c and fn == "Cardo") else fn, sz); return dg.larg(p, f)
        # misura
        isp = [sp for sp in []]
        tot = 0; widths = []
        for tk in toks:
            if tk[0] == "I":
                sp = ln["_sp"][len(widths) and 0] if False else None
            widths.append(w_(tk))
        ln["_w"] = widths
    # assegna sprite in ordine di lettura
    for ln in spec["linee"]:
        ln["_ic"] = [next(it) for t in ln["tok"] if t == "I"]
    for ln in spec["linee"]:
        fn = ln.get("font", "Cardo"); sz = ln.get("size", 22); col = ln.get("col", (232, 220, 190))
        toks = []
        for t in ln["tok"]:
            if t == "I": toks.append(("I", None))
            else: toks += [(p, c) for p, c in runs(t)]
        k = 0; wd = []
        for p, c in toks:
            if p == "I": sp = ln["_ic"][k]; k += 1; wd.append(sp[0].shape[1] + 6)
            else:
                f = font("CardoItalic" if (c and fn == "Cardo") else fn, sz); wd.append(dg.larg(p, f))
        tot = sum(wd)
        x = ln["cx"] - tot / 2 if "cx" in ln else ln["x"]
        k = 0
        for (p, c), w in zip(toks, wd):
            if p == "I":
                sp = ln["_ic"][k]; k += 1; posti.append((sp, x + 3, ln["y"] - sp[0].shape[0] / 2 - sz * 0.3)); x += w
            else:
                f = font("CardoItalic" if (c and fn == "Cardo") else fn, sz); dg.testo(x, ln["y"], p, f, col); x += w
    arr = np.asarray(base.convert("RGB")).astype(float)
    for (crop, a, _), x, y in posti:
        h, w = crop.shape[:2]; x = int(x); y = int(y)
        reg = arr[y:y + h, x:x + w]
        arr[y:y + h, x:x + w] = reg * (1 - a[..., None]) + crop * a[..., None]
    base = Image.fromarray(arr.astype('uint8')).convert("RGBA")
    incolla(base, dg.im)
    res = base.convert("RGB")
    if spec.get("scala"): res = res.resize(osz, Image.LANCZOS)
    return res

if __name__ == "__main__":
    from carte_specs2 import SPECS
    for cid in sys.argv[1:] or list(SPECS):
        im = fai(cid, SPECS[cid]); im.save(IMG + cid + ".webp", quality=94); im.save(f"/tmp/ci/{cid}.png"); print("ok", cid)
