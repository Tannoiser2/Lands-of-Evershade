"""Mappa di Evershade in italiano (Song of Luada, Atto 2) dalla prima pagina del manuale (pdf4.pdf): toglie il testo dal PDF, lo ricompone
e disegna l'anello del Gran Maestro (scheda298) e la linea fra Albatria e la Baia del Corno (scheda299).
Uso: python3 tools/mappa_evershade.py <pdf4.pdf>"""
import sys, re, math, io
import pymupdf
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageChops
K = 3.0
doc = pymupdf.open(sys.argv[1]); p = doc[0]; H = p.rect.height
font_b = doc.extract_font(p.get_fonts()[0][0])[3]; open("/tmp/banshee.cff", "wb").write(font_b)
righe = [(l, "".join(c["c"] for s in l["spans"] for c in s["chars"])) for b in p.get_text("rawdict")["blocks"] for l in b.get("lines", [])]
for x in p.get_contents():
    doc.update_stream(x, re.sub(rb"(?<![A-Za-z])BT(?![A-Za-z]).*?(?<![A-Za-z])ET(?![A-Za-z])", lambda m: b" 0 0 0 0 re W n " if b" 7 Tr" in m[0] or b"\n7 Tr" in m[0] else b" ",   # testo usato come ritaglio: ritaglio vuoto
        doc.xref_stream(x), flags=re.S))
pm = p.get_pixmap(matrix=pymupdf.Matrix(K, K)); im = Image.frombytes("RGB", (pm.width, pm.height), pm.samples).transpose(Image.ROTATE_270)
R = lambda o: ((H - o[1]) * K, o[0] * K)             # pagina -> mappa girata (nord in alto)
_f = {}
def F(s):
    if s not in _f: _f[s] = ImageFont.truetype("/tmp/banshee.cff", round(s * K))
    return _f[s]
INK = (29, 29, 27); inch = Image.new("L", im.size, 0); alone = Image.new("L", im.size, 0)
def lettera(c, x, y, ang, s):
    """c con la linea di base in (x, y), girata di ang gradi (antiorario)"""
    f = F(s); q = round(s * K * 2); su = 0
    if c in "’'": c, f, su = "I", F(s * .4), s * K * .42          # il font del PDF non ha l'apostrofo
    for dest, bordo in ((inch, 0), (alone, round(1.5 * K))):
        t = Image.new("L", (2 * q, 2 * q), 0); ImageDraw.Draw(t).text((q, q - su), c, font=f, fill=255, anchor="ls", stroke_width=bordo)
        t = t.rotate(ang, resample=Image.BICUBIC); z = (round(x - q), round(y - q)); dest.paste(ImageChops.lighter(dest.crop((*z, z[0] + 2 * q, z[1] + 2 * q)), t), z)
def dritto(testo, x, y, ang, s, passo=1.0, centro=False):
    w = [F(s).getlength(c) * passo for c in testo]; a = math.radians(ang)
    if centro: x -= math.cos(a) * sum(w) / 2; y += math.sin(a) * sum(w) / 2
    for c, l in zip(testo, w): lettera(c, x, y, ang, s); x += math.cos(a) * l; y -= math.sin(a) * l
def cerchio(a, b, c):
    ax, ay, bx, by, cx, cy = *a, *b, *c; d = 2 * (ax * (by - cy) + bx * (cy - ay) + cx * (ay - by)); A, B, C = ax * ax + ay * ay, bx * bx + by * by, cx * cx + cy * cy
    ux = (A * (by - cy) + B * (cy - ay) + C * (ay - by)) / d; uy = (A * (cx - bx) + B * (ax - cx) + C * (bx - ax)) / d; return ux, uy, math.hypot(ax - ux, ay - uy)
def arco(testo, punti, s, spazio=1.12, fuori=0):
    """testo lungo il cerchio dei tre punti (da sinistra a destra), centrato come l'originale"""
    ux, uy, r = cerchio(*punti); r += fuori * K; t = [math.atan2(uy - q[1], q[0] - ux) for q in punti]
    segno = 1 if (t[2] - t[0] + math.pi) % (2 * math.pi) - math.pi > 0 else -1       # +1: antiorario (testo in basso)
    f = F(s); w = [f.getlength(c) * spazio for c in testo]; estr = ((t[2] - t[0]) * segno) % (2 * math.pi) + f.getlength("S") / r
    a = t[0] + segno * (estr / 2 - sum(w) / r / 2)
    for c, l in zip(testo, w):
        lettera(c, ux + r * math.cos(a), uy - r * math.sin(a), math.degrees(a) + 90 * segno, s); a += segno * l / r
arc = {}   # lettere dei nomi ad arco, raccolte per cercare i tre punti
RIM1 = [(399, 649), (449, 612), (480, 571)]; RIM2 = [(479, 245), (442, 195), (402, 165)]; MID = [(388, 493), (397, 424), (391, 365)]
VIA = {"FORLORN", "SEA", "SUNWRECK", "EXPANSE", "ROTLANDS", "GRAIN", "RING", "BROKEN", "PEAK", "CRESCENT", "WOODS", "UTUA’SREST", "HORNBAY", "CLAYROAD", "SALTBREEZEMOUNTAINS", "SOMBRIAN", "DOMINION"}
for l, t in righe:
    s0 = l["spans"][0]; k = t.replace(" ", ""); s = s0["size"]
    if s0["color"] == 0 or k in VIA or round(s) in (17, 22): continue
    ang = math.degrees(math.atan2(-l["dir"][1], l["dir"][0])) - 90
    for sp in l["spans"]:
        for c in sp["chars"]:
            if c["c"].strip(): x, y = R(c["origin"]); lettera(c["c"], x, y, ang, sp["size"])
arco("TERRE DI CONFINE", [R(q) for q in RIM1], 12); arco("TERRE DI CONFINE", [R(q) for q in RIM2], 12, fuori=7); arco("TERRE DI MEZZO", [R(q) for q in MID], 15)
def D(t, o, s, ang=0, **k): dritto(t, *R(o), ang, s, **k)
D("MARE", (210, 499), 13, passo=1.25, centro=True); D("DESOLATO", (225, 499), 13, passo=1.12, centro=True); D("TERRE MARCE", (243, 376), 12, passo=1.05, centro=True)
D("DOMINIO", (123, 523), 8, centro=True); D("SOMBRIANO", (131, 523), 8, centro=True)
D("DISTESA DEL", (368, 704), 7, centro=True); D("RELITTO SOLARE", (375.5, 704), 7, centro=True)
D("PICCO", (229, 253), 6); D("SPEZZATO", (236, 253), 6); D("BOSCHI DELLA", (242, 604), 5.6, centro=True); D("MEZZALUNA", (248, 604), 5.6, centro=True)
D("RIPOSO DI UTUA", (329, 574), 6); D("BAIA DEL", (273, 474), 6); D("CORNO", (279, 474), 6)
def ang_di(n, k=0): return [math.degrees(math.atan2(-l["dir"][1], l["dir"][0])) - 90 for l, t in righe if t.replace(" ", "") == n][k]
D("ANELLO", (381, 609), 10.5, ang_di("GRAIN")); D("DEL GRANO", (392, 614), 10.5, ang_di("RING"))
D("ANELLO", (419, 252), 10.5, ang_di("GRAIN", 1)); D("DEL GRANO", (424, 243), 10.5, ang_di("RING", 1))
D("VIA DELL’ARGILLA", (296, 304.5), 7.6, ang_di("CLAYROAD")); D("MONTI DELLA BREZZA SALATA", (297, 290), 6, ang_di("SALTBREEZEMOUNTAINS"))
im.paste(Image.new("RGB", im.size, (246, 230, 184)), (0, 0), alone.filter(ImageFilter.GaussianBlur(1.1 * K)).point([int(v * .8) for v in range(256)])); im.paste(Image.new("RGB", im.size, INK), (0, 0), inch)
# carta piu' scura e calda: sul tavolo il bianco pieno abbaglia
im = Image.merge("RGB", [c.point([int(v * m) for v in range(256)]) for c, m in zip(im.split(), (.78, .69, .53))])
Q = 72 / 170; box = [int(v * K) for v in (96, 26, 762, 566)]
WW, CEN = R((735 * Q, 785 * Q)), R((735 * Q, 972 * Q)); ALB, HB = R((843 * Q, 637 * Q)), R((741 * Q, 1086 * Q)); ROS = (150, 34, 24)
def salva(nome, linea):
    b = im.resize((im.width * 1, im.height)).copy(); ov = Image.new("RGBA", b.size, (0, 0, 0, 0)); d = ImageDraw.Draw(ov)
    r = math.dist(WW, CEN); n = 90
    for k in range(n): a = k * 360 / n; d.arc((CEN[0] - r, CEN[1] - r, CEN[0] + r, CEN[1] + r), a, a + 2.4, fill=ROS + (210,), width=round(1.6 * K))
    if linea:
        d.line((ALB, HB), fill=ROS + (235,), width=round(1.5 * K))
        for q in (ALB, HB): d.ellipse((q[0] - 2.6 * K, q[1] - 2.6 * K, q[0] + 2.6 * K, q[1] + 2.6 * K), fill=ROS + (255,))
        vx, vy = HB[0] - ALB[0], HB[1] - ALB[1]; t = ((WW[0] - ALB[0]) * vx + (WW[1] - ALB[1]) * vy) / (vx * vx + vy * vy); m = (ALB[0] + t * vx, ALB[1] + t * vy); e = 5 * K
        for s in (1, -1): d.line((m[0] - e, m[1] - e * s, m[0] + e, m[1] + e * s), fill=ROS + (255,), width=round(2 * K))
    b.paste(ov, (0, 0), ov); b.crop(box).save(f"assets/img/{nome}.webp", quality=90); print(nome, b.crop(box).size)
salva("scheda298", False); salva("scheda299", True)
