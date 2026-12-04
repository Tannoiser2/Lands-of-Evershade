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

def rileva_icone(rgb, zone, k=1.0, titoli=True):
    g = cv2.cvtColor(rgb, cv2.COLOR_RGB2GRAY)
    r, gg, b = [rgb[:, :, i].astype(int) for i in range(3)]
    red = (r > 150) & (gg < 100) & (b < 100)
    m = ((g > 140) | red).astype('uint8')
    n, lab, st, _ = cv2.connectedComponentsWithStats(m, connectivity=8)
    C = []
    for i in range(1, n):
        x, y, w, h, a = st[i]
        cx_, cy_ = x + w / 2, y + h / 2
        if not any(z[0] <= cx_ <= z[2] and z[1] <= cy_ <= z[3] for z in zone): continue
        isred = red[lab == i].mean() > 0.4
        if (h >= (21 if titoli else 17.5) * k and w >= 13 * k and a > 60 * k * k) or (isred and w >= 14 * k and a > 40 * k * k): C.append([int(x), int(y), int(x + w), int(y + h), isred])
    bande = {}
    for c in C: bande.setdefault((c[1] + c[3]) // 2 // 12, []).append(c)
    # riga di titolo: >=4 lettere alte e nessuna rossa
    ok = []
    for k, L in bande.items():
        vic = bande.get(k - 1, []) + bande.get(k + 1, [])
        tot = L + vic
        if titoli and len([c for c in tot if not c[4]]) >= 4 and len(L) >= 2: continue
        ok += L
    ok.sort(key=lambda c: ((c[1] + c[3]) // 2 // 14, c[0]))
    return [c[:4] for c in ok]

def fai(cid, spec):
    src = EN + cid + ".webp"
    pil = Image.open(src).convert("RGB"); osz = pil.size
    if spec.get("scala"): pil = pil.resize((round(osz[0] * spec["scala"]), round(osz[1] * spec["scala"])), Image.LANCZOS)
    rgb = np.asarray(pil).copy(); H, W = rgb.shape[:2]
    ic = spec.get("icone") or ([b for b in rileva_icone(rgb, spec.get("izone", spec["zone"]), spec.get("k", 1), not spec.get("bande")) if not any(y0 <= (b[1] + b[3]) / 2 <= y1 for y0, y1 in spec.get("escludi_y", []))] if spec.get("auto") else [])
    print(cid, "icone", len(ic), "attese", sum(l["tok"].count("I") for l in spec["linee"]))
    m = maschera_chiara(rgb, spec["zone"], ic, spec.get("soglia", 24))
    for (a, b, c, d) in ic: m[max(0, b - 4):d + 4, max(0, a - 4):c + 4] = 1
    if spec.get("bande"):
        x0, y0, x1, y1 = spec["bande"]
        g = cv2.cvtColor(rgb, cv2.COLOR_RGB2GRAY); r_, g_, b_ = [rgb[:, :, i].astype(int) for i in range(3)]
        kk0 = spec.get('k', 1); ker = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (int(15 * kk0) | 1, int(15 * kk0) | 1))
        mk = (cv2.morphologyEx(g, cv2.MORPH_TOPHAT, ker) > 34) | ((r_ > 150) & (g_ < 100))
        prof = mk[y0:y1, x0:x1].sum(axis=1); kk = spec.get("k", 1)
        righe = []; cur = None
        for i, v in enumerate(prof):
            if v >= 3:
                if cur is None: cur = [i, i]
                else: cur[1] = i
            elif cur is not None:
                if i - cur[1] > 4 * kk:
                    righe.append(cur); cur = None
        if cur: righe.append(cur)
        righe = [r for r in righe if r[1] - r[0] >= 9 * kk]
        bas = []
        for a, b in righe:
            seg = prof[a:b + 1]; mx = seg.max(); idx = [i for i, v in enumerate(seg) if v >= 0.45 * mx]
            bas.append(y0 + a + idx[-1])
        if spec.get("bas"): bas = spec["bas"]
        print(cid, "bande", len(bas), bas, "linee", len(spec["linee"]))
        if len(bas) != len(spec["linee"]): raise SystemExit("bande != linee")
        for ln, y in zip(spec["linee"], bas): ln["y"] = y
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
        maxw = ln.get("maxw", spec.get("maxw", W - 36))
        while True:
            k = 0; wd = []
            for p, c in toks:
                if p == "I": sp = ln["_ic"][k]; k += 1; wd.append(sp[0].shape[1] + 6)
                else:
                    f = font("CardoItalic" if (c and fn == "Cardo") else fn, sz); wd.append(dg.larg(p, f))
            if sum(wd) <= maxw or sz <= 12: break
            sz -= 1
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
