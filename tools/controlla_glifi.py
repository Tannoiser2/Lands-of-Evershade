# Controlla che ogni carattere usato nell'interfaccia e nei testi esista nei font del gioco.
import json,os,re,sys,glob
from fontTools.ttLib import TTFont
base=os.path.join(os.path.dirname(__file__),'..')
def cmap(f): return set(TTFont(f'{base}/assets/font/{f}').getBestCmap().keys())
titoli=cmap('Cinzel.ttf'); testo=cmap('EBGaramond.ttf')
usati_gd=set()
for f in glob.glob(f'{base}/scripts/*.gd'):
    for s in re.findall(r'"((?:[^"\\]|\\.)*)"',open(f,encoding='utf-8').read()): usati_gd|=set(s.replace('\\n','\n'))
def raccogli(x,acc):
    if isinstance(x,str): acc|=set(x)
    elif isinstance(x,list):
        for y in x: raccogli(y,acc)
    elif isinstance(x,dict):
        for y in x.values(): raccogli(y,acc)
dati=set()
for nome in ('atto1','atto2','segreti'): raccogli(json.load(open(f'{base}/data/{nome}.json',encoding='utf-8')),dati)
ok=True
for nome,usati,font in (('interfaccia (Cinzel)',usati_gd,titoli),('interfaccia (EB Garamond)',usati_gd,testo),('testi (EB Garamond)',dati,testo)):
    manca=sorted(c for c in usati if ord(c)>31 and ord(c) not in font)
    print(nome,'caratteri',len(usati),'mancanti',[f'{c} U+{ord(c):04X}' for c in manca])
    ok=ok and not manca
sys.exit(0 if ok else 1)
