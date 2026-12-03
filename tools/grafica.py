"""Genera le texture dell'interfaccia (pergamena, pietra, cornici, bottoni, icone)."""
import numpy as np, math, random
from PIL import Image, ImageDraw, ImageFilter, ImageChops
random.seed(7); np.random.seed(7)
O = "assets/ui/"
ORO=(201,163,90); ORO2=(240,211,138); ORO0=(120,92,44)

def rumore(w, h, scala, seed):
    r = np.random.RandomState(seed)
    a = r.rand(h//scala+2, w//scala+2)
    im = Image.fromarray((a*255).astype('uint8')).resize((w, h), Image.BICUBIC)
    return np.asarray(im).astype(float)/255

def fbm(w,h,seed):
    t = 0; amp = 1; tot = 0
    for i,s in enumerate([128,64,32,16,8,4]):
        t += rumore(w,h,s,seed+i)*amp; tot += amp; amp *= .55
    return t/tot

def pergamena(w=1024,h=1024):
    n = fbm(w,h,1); g = fbm(w,h,40)
    base = np.array([233,220,187],float)
    img = base[None,None,:]*(0.9+0.14*n[:,:,None])
    # macchie di umidita' calde
    mac = np.clip((g-0.58)*2.2,0,1)[:,:,None]*np.array([-12,-20,-34])
    img += mac
    # grana fine
    img += (np.random.rand(h,w,1)-.5)*10
    # vignettatura bruciata ai bordi
    yy,xx = np.mgrid[0:h,0:w]
    d = np.minimum.reduce([xx,yy,w-1-xx,h-1-yy]).astype(float)
    v = np.clip(1-d/90,0,1)**2*(0.55+0.6*fbm(w,h,9))
    img -= v[:,:,None]*np.array([95,120,150])
    Image.fromarray(np.clip(img,0,255).astype('uint8')).save(O+"pergamena.webp",quality=90)

def pietra(w=512,h=512):
    n = fbm(w,h,3); m = fbm(w,h,30)
    img = np.zeros((h,w,3))
    base = np.array([26,28,38],float)
    img[:] = base*(0.7+0.7*n[:,:,None]) 
    img += (m[:,:,None]-.5)*np.array([10,10,14])
    img += (np.random.rand(h,w,1)-.5)*8
    # venature di blocchi
    im = Image.fromarray(np.clip(img,0,255).astype('uint8'))
    d = ImageDraw.Draw(im)
    for y in range(0,h,128):
        d.line([(0,y),(w,y)],fill=(10,11,16),width=3)
        off = 0 if (y//128)%2==0 else 128
        for x in range(off,w,256):
            d.line([(x,y),(x,y+128)],fill=(10,11,16),width=3)
    im = im.filter(ImageFilter.GaussianBlur(.8))
    im.save(O+"pietra.webp",quality=90)

def cornice(nome, W=160, bordo=(201,163,90), fondo=(18,20,29,235), ang=True):
    """Pannello scuro con doppio filetto dorato e angoli decorati; 9-slice con margine 48."""
    S=4; w=W*S
    im = Image.new("RGBA",(w,w),(0,0,0,0)); d = ImageDraw.Draw(im)
    r = 14*S
    d.rounded_rectangle([4*S,4*S,w-4*S,w-4*S],r,fill=fondo,outline=bordo+(255,),width=3*S)
    d.rounded_rectangle([10*S,10*S,w-10*S,w-10*S],r-4*S,outline=bordo+(110,),width=1*S)
    if ang:
        for (cx,cy,sx,sy) in [(4,4,1,1),(W-4,4,-1,1),(4,W-4,1,-1),(W-4,W-4,-1,-1)]:
            cx*=S; cy*=S
            pts=[(cx,cy+26*S*sy),(cx+8*S*sx,cy+8*S*sy),(cx+26*S*sx,cy)]
            d.line(pts,fill=ORO2+(255,),width=2*S)
            rr=5*S
            d.polygon([(cx+9*S*sx,cy+9*S*sy-rr*sy),(cx+9*S*sx+rr*sx,cy+9*S*sy),(cx+9*S*sx,cy+9*S*sy+rr*sy),(cx+9*S*sx-rr*sx,cy+9*S*sy)],fill=ORO2+(255,))
    im.resize((W,W),Image.LANCZOS).save(O+nome+".png")

def bottone(nome, fondo, bordo, luce, W=96):
    S=4; w=W*S; h=W*S
    im = Image.new("RGBA",(w,h),(0,0,0,0)); d = ImageDraw.Draw(im)
    r=12*S
    d.rounded_rectangle([3*S,3*S,w-3*S,h-3*S],r,fill=fondo+(255,),outline=bordo+(255,),width=3*S)
    d.rounded_rectangle([8*S,8*S,w-8*S,h-8*S],r-4*S,outline=luce+(120,),width=1*S)
    im.resize((W,W),Image.LANCZOS).save(O+nome+".png")

def icona(nome, disegna, col, S=8, W=64):
    im = Image.new("RGBA",(W*S,W*S),(0,0,0,0)); d = ImageDraw.Draw(im)
    disegna(d, W*S, col)
    im.resize((W,W),Image.LANCZOS).save(O+nome+".png")

def pf(d,w,c):  # cuore
    s=w/64
    d.polygon([(32*s,56*s),(8*s,30*s),(8*s,18*s),(18*s,8*s),(28*s,10*s),(32*s,16*s),(36*s,10*s),(46*s,8*s),(56*s,18*s),(56*s,30*s)],fill=c)
    d.ellipse([8*s,8*s,32*s,34*s],fill=c); d.ellipse([32*s,8*s,56*s,34*s],fill=c)
def fato(d,w,c):  # stella a otto punte
    s=w/64; cx=cy=32*s; pts=[]
    for i in range(16):
        r=(28 if i%2==0 else 10)*s; a=math.pi/8*i-math.pi/2
        pts.append((cx+r*math.cos(a),cy+r*math.sin(a)))
    d.polygon(pts,fill=c)
def terrore(d,w,c):  # teschio
    s=w/64
    d.ellipse([10*s,6*s,54*s,46*s],fill=c)
    d.rounded_rectangle([20*s,38*s,44*s,58*s],4*s,fill=c)
    for x in (22,36): d.ellipse([x*s,22*s,(x+8)*s,32*s],fill=(0,0,0,0))
    d.polygon([(32*s,34*s),(28*s,42*s),(36*s,42*s)],fill=(0,0,0,0))
    for x in (25,31,37): d.line([(x*s,48*s),(x*s,58*s)],fill=(0,0,0,0),width=int(2*s))
def favori(d,w,c):  # fiamma di Divinum
    s=w/64
    d.polygon([(32*s,4*s),(48*s,28*s),(52*s,42*s),(44*s,58*s),(32*s,62*s),(20*s,58*s),(12*s,42*s),(18*s,28*s),(26*s,38*s)],fill=c)
    d.ellipse([25*s,36*s,39*s,56*s],fill=(0,0,0,0))
def ferite(d,w,c):  # goccia di sangue
    s=w/64
    d.polygon([(32*s,4*s),(50*s,34*s),(32*s,34*s),(14*s,34*s)],fill=c)
    d.ellipse([14*s,22*s,50*s,58*s],fill=c)
def mob(d,w,c):  # stivale / freccia ad ali
    s=w/64
    d.polygon([(8*s,32*s),(34*s,10*s),(34*s,24*s),(56*s,24*s),(56*s,40*s),(34*s,40*s),(34*s,54*s)],fill=c)

def divisore(W=640,H=24):
    S=4; im=Image.new("RGBA",(W*S,H*S),(0,0,0,0)); d=ImageDraw.Draw(im)
    cy=H*S//2
    for x in range(0,W*S):
        t=abs(x-W*S/2)/(W*S/2)
        a=int(255*(1-t)**0.8)
        if abs(x-W*S/2)>16*S:
            d.point((x,cy),fill=(*ORO0,a)); d.point((x,cy+1),fill=(*ORO0,a))
    c=W*S//2
    for k,(r,col) in enumerate([(9,ORO),(5,(20,16,10)),(3,ORO2)]):
        d.polygon([(c,cy-r*S),(c+r*S,cy),(c,cy+r*S),(c-r*S,cy)],fill=col+(255,))
    for dx in (-22,22):
        d.ellipse([c+dx*S-2*S,cy-2*S,c+dx*S+2*S,cy+2*S],fill=ORO+(255,))
    im.resize((W,H),Image.LANCZOS).save(O+"divisore.png")

def titolo_banner(W=900,H=160):
    """Nastro d'ombra per il titolo, sfumato."""
    im=Image.new("RGBA",(W,H),(0,0,0,0)); a=np.zeros((H,W))
    yy,xx=np.mgrid[0:H,0:W]; a=np.clip(1-((xx-W/2)/(W/2))**2-((yy-H/2)/(H/2))**2*0.6,0,1)**1.4*200
    arr=np.zeros((H,W,4),'uint8'); arr[:,:,:3]=(6,7,12); arr[:,:,3]=a.astype('uint8')
    Image.fromarray(arr,'RGBA').save(O+"ombra.png")

def sfondo_titolo(W=1920,H=1080):
    """Schermata del titolo: cielo notturno, disco di Luada, Pozzo Bianco che emana luce, foschia."""
    yy,xx=np.mgrid[0:H,0:W].astype(float)
    cielo=np.zeros((H,W,3))
    t=yy/H
    cielo[:]=np.array([8,10,20])[None,None,:]*(1-t[:,:,None])+np.array([22,26,44])[None,None,:]*t[:,:,None]
    # stelle
    r=np.random.RandomState(4)
    for _ in range(420):
        x,y=r.randint(0,W),r.randint(0,int(H*.7)); b=r.randint(90,230)
        cielo[y,x]+=b; 
        if r.rand()<.15 and 0<x<W-1 and 0<y<H-1: cielo[y,x+1]+=b/2; cielo[y+1,x]+=b/2
    cielo=np.clip(cielo,0,255)
    # disco di Luada
    cx,cy=W*0.72,H*0.30
    dd=np.hypot(xx-cx,yy-cy)
    alone=np.exp(-(dd/260)**2)*70
    cielo+=alone[:,:,None]*np.array([.65,.78,1])
    disco=np.clip((120-dd)/2,0,1)[:,:,None]
    luna=np.array([226,232,246])*(0.82+0.18*fbm(W,H,2)[:,:,None])
    cielo=cielo*(1-disco)+luna*disco
    # anello spezzato
    ring=np.exp(-((dd-150)/3.5)**2)*(0.5+0.5*np.sin(np.arctan2(yy-cy,xx-cx)*3))*110
    cielo+=ring[:,:,None]*np.array([.6,.7,1])
    # colline
    for k,(base,amp,col) in enumerate([(0.68,70,(16,19,30)),(0.76,60,(11,13,22)),(0.86,50,(6,7,12))]):
        ph=r.rand()*10
        prof=H*base+amp*np.sin(xx/(240+90*k)+ph)+amp*.5*np.sin(xx/(97+30*k)+ph*2)
        m=(yy>prof)[:,:,None]
        cielo=np.where(m,np.array(col)[None,None,:]*(1+0.4*fbm(W,H,3+k)[:,:,None]*(0.2)),cielo)
    # Pozzo Bianco: bagliore verticale pallido al centro-sinistra
    px,py=W*0.30,H*0.74
    bag=np.exp(-(((xx-px)/70)**2+((yy-py)/230)**2))*140
    cielo+=bag[:,:,None]*np.array([.75,.95,1])
    colonna=np.exp(-(((xx-px)/9)**2))*np.clip((py-yy)/120,0,1)*np.clip((yy-H*.2)/(py-H*.2),0,1)*160
    cielo+=colonna[:,:,None]*np.array([.8,1,1])
    # foschia
    f=fbm(W,H,17); fo=np.clip((f-0.45)*2,0,1)*np.clip((yy-H*.55)/(H*.4),0,1)*55
    cielo+=fo[:,:,None]*np.array([.6,.7,.85])
    # vignettatura
    v=np.clip(np.hypot((xx-W/2)/(W/2),(yy-H/2)/(H/2))-0.45,0,1)**1.5
    cielo*= (1-0.75*v)[:,:,None]
    Image.fromarray(np.clip(cielo,0,255).astype('uint8')).save(O+"titolo.webp",quality=88)

pergamena(); pietra(); sfondo_titolo(); divisore(); titolo_banner()
cornice("cornice"); cornice("cornice_viva",bordo=ORO2,fondo=(30,32,46,240))
cornice("cornice_sangue",bordo=(168,60,48),fondo=(30,16,18,240))
bottone("btn",(214,196,152),(112,82,40),(255,240,200))
bottone("btn_hover",(236,220,176),(176,128,56),(255,250,220))
bottone("btn_press",(190,170,124),(112,82,40),(80,60,30))
bottone("btn_off",(170,160,138),(120,112,96),(200,190,170))
bottone("btn_scuro",(38,40,56),(150,120,64),(220,190,120))
bottone("btn_scuro_hover",(56,58,80),(240,211,138),(255,230,160))
for n,f,c in [("pf",pf,(214,70,60)),("fato",fato,(240,211,138)),("terrore",terrore,(176,170,196)),("favori",favori,(120,215,205)),("ferite",ferite,(150,40,40)),("mob",mob,(190,200,150))]:
    icona("i_"+n,f,c+(255,))
print("ok")
