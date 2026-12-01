# Estrae dal Manuale del Giocatore italiano (righe marcate da estrai_libro.py) le voci P del capitolo 15
# e scrive tools/libro/manuale_p_rev02.json: {"P1": "testo", ...}. Il testo resta quello della revisione.
#   python3 tools/manuale.py righe_manuale.json
import json,re,sys,os
base=os.path.join(os.path.dirname(__file__),'..')
d=json.load(open(sys.argv[1]))
def piano(s):
    s=re.sub(r'\{[^}]*\}',' ',s)
    return re.sub(r'⟦.([^⟧]*)⟧',r'\1',s)
P={}; cur=None; ultimo=0
inizio=next(i for i,pg in enumerate(d) if i>150 and any(re.match(r'⟦[BT]P1\s',o['s']) for o in pg))
for pg in d[inizio:]:
    for o in pg:
        s=o['s']
        if o['sz']<9 and len(piano(s))<30: continue          # intestazioni e numeri di pagina
        m=re.match(r'⟦[BT]P(\d+)\s',s)
        if m and ultimo<int(m.group(1))<=ultimo+12:
            ultimo=int(m.group(1)); cur='P%d'%ultimo; P[cur]=[]
            s=re.sub(r'^(⟦[BT])P\d+\s*',r'\1',s)
        if cur: P[cur].append(piano(s).strip())
out={}
for k,righe in P.items():
    t=' '.join(x for x in righe if x)
    t=t.replace('­',''); t=re.sub(r'([a-zàèéìòù])- ([a-zàèéìòù])',r'\1\2',t)
    out[k]=re.sub(r'\s+',' ',t).strip()
json.dump(out,open(f'{base}/tools/libro/manuale_p_rev02.json','w'),ensure_ascii=False,indent=0)
print('pagina iniziale',inizio+1,'voci P',len(out),'ultima',ultimo,'mancanti',[n for n in range(1,ultimo+1) if 'P%d'%n not in out][:40])
