"""Mappe/tavoli in italiano: etichette (coordinate in una miniatura di riferimento larga REF px) -> testo italiano.
spec: ref (larghezza miniatura), lab=[(cx, cy, [righe], size_ref, tipo)], blocchi=..., 
tipo: 'l' etichetta chiara (Cardo), 'g' titolo oro, 'r' regole (chiaro), 'o' scuro su pergamena"""
import sys, os, re
import numpy as np, cv2
from PIL import Image, ImageDraw, ImageFont
sys.path.insert(0, os.path.dirname(__file__))
F = "/tmp/cartefont/"
CR = (236, 224, 196); ORO = (196, 156, 88); ARA = (226, 140, 70); SCU = (60, 40, 24)
def fnt(n, px): return ImageFont.truetype(F + n + ".ttf", max(8, int(round(px))))

def maschera(rgb, rect, scuro=False):
    x0, y0, x1, y1 = rect
    g = cv2.cvtColor(rgb, cv2.COLOR_RGB2GRAY)
    k = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (21, 21))
    t = (cv2.morphologyEx(g, cv2.MORPH_BLACKHAT, k) if scuro else cv2.morphologyEx(g, cv2.MORPH_TOPHAT, k)) > 26
    m = np.zeros(g.shape, np.uint8); m[y0:y1, x0:x1] = t[y0:y1, x0:x1]
    return cv2.dilate(m, np.ones((7, 7), np.uint8))

def disegna(im, testo, cx=None, x=None, y=0, size=20, font="Cardo", col=CR, bold=1.0, ombra=True, maxw=None):
    """testo con *corsivo*; y = linea di base (px nativi)"""
    d = ImageDraw.Draw(im)
    parts = [(p, i % 2 == 1) for i, p in enumerate(testo.split("*")) if p]
    def misura(sz):
        return sum(d.textlength(p, font=fnt(sz, 0) if False else fnt_(font, c, sz)) for p, c in parts)
    def fnt_(fn, c, sz): return fnt("CardoItalic" if (c and fn == "Cardo") else fn, sz)
    sz = size
    if maxw:
        while misura(sz) > maxw and sz > 10: sz -= 1
    tot = misura(sz)
    xx = cx - tot / 2 if cx is not None else x
    for p, c in parts:
        f = fnt_(font, c, sz)
        if ombra: d.text((xx + 1.5, y + 1.5), p, font=f, fill=(10, 8, 12), anchor="ls", stroke_width=bold)
        d.text((xx, y), p, font=f, fill=col, anchor="ls", stroke_width=bold * 0.4 if bold else 0, stroke_fill=col)
        xx += d.textlength(p, font=f)

def fai(spec):
    src = "tools/libro/mappe_en/" + spec["img"] + ".webp"
    pil = Image.open(src).convert("RGB"); W, H = pil.size
    f = W / spec["ref"]
    R = lambda v: int(round(v * f))
    rgb = np.asarray(pil).copy()
    m = np.zeros(rgb.shape[:2], np.uint8)
    for (rect, scuro) in spec["maschere"]:
        m |= maschera(rgb, tuple(R(v) for v in rect), scuro)
    icone = spec.get("icone", [])
    sprites = []
    for (a, b, c, d_) in icone:
        a, b, c, d_ = R(a), R(b), R(c), R(d_)
        sprites.append((rgb[b:d_, a:c].copy(), (a, b)))
        m[b - 3:d_ + 3, a - 3:c + 3] = 1
    out = cv2.inpaint(rgb, m, 5, cv2.INPAINT_TELEA)
    im = Image.fromarray(out)
    for sp, (a, b) in sprites: pass
    dd = ImageDraw.Draw(im)
    for l in spec["testi"]:
        if "seq" in l:
            sz = R(l.get("s", 14)); font = l.get("font", "Cardo")
            def larg(sz_):
                tot = 0
                for tk in l["seq"]:
                    if isinstance(tk, int): tot += sprites[tk][0].shape[1] + R(3)
                    else:
                        for i, pz in enumerate(tk.split("*")):
                            if pz: tot += dd.textlength(pz, font=fnt("CardoItalic" if i % 2 else font, sz_))
                return tot
            while larg(sz) > R(l.get("maxw", 9999)) and sz > 10: sz -= 1
            xx = R(l["x"]); yy = R(l["y"])
            for tk in l["seq"]:
                if isinstance(tk, int):
                    sp = sprites[tk][0]; im.paste(Image.fromarray(sp), (int(xx), int(yy - sz * 0.32 - sp.shape[0] / 2))); xx += sp.shape[1] + R(3)
                else:
                    for i, pz in enumerate(tk.split("*")):
                        if not pz: continue
                        f_ = fnt("CardoItalic" if i % 2 else font, sz)
                        if l.get("ombra", True): dd.text((xx + 1, yy + 1), pz, font=f_, fill=(10, 8, 12), anchor="ls")
                        dd.text((xx, yy), pz, font=f_, fill=l.get("col", CR), anchor="ls"); xx += dd.textlength(pz, font=f_)
            continue
        t = l["t"]; sz = R(l.get("s", 14))
        kw = dict(size=sz, font=l.get("font", "Cardo"), col=l.get("col", CR), bold=l.get("bold", 1.0), ombra=l.get("ombra", True))
        if "maxw" in l: kw["maxw"] = R(l["maxw"])
        if "cx" in l: disegna(im, t, cx=R(l["cx"]), y=R(l["y"]), **kw)
        else: disegna(im, t, x=R(l["x"]), y=R(l["y"]), **kw)
    for (fn, x, y) in spec.get("incolla", []):
        im.paste(Image.open(fn).convert("RGB"), (x, y))
    return im

if __name__ == "__main__":
    from mappe_specs import SPECS
    for k in sys.argv[1:] or list(SPECS):
        im = fai(SPECS[k]); im.save("assets/img/" + k + ".webp", quality=92); im.resize((1400, round(1400 * im.height / im.width))).save(f"/tmp/ci/{k}.png"); print("ok", k)
