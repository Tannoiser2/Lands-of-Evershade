# Costruisce data/libro_itw.json dalla bozza italiana fornita: uniforma le righe di regole e i termini di gioco,
# segnala i paragrafi rimasti in inglese. Il testo narrativo della bozza non viene riscritto.
import json,re,os,sys
sys.path.insert(0,os.path.dirname(__file__))
from traduci import formula
NORM=[(r'([Vv])ai al (\d+)',r'\1ai a \2'),(r'([Vv])ai al paragrafo (\d+)',r'\1ai a \2'),(r'Andate al? (\d+)',r'Vai a \1'),
 (r"Muov(?:i|ete) l['’]Avversario",'Muovi il Nemico'),(r'Muovete il Nemico','Muovi il Nemico'),(r'tira(?:te)? di nuovo','ripeti il tiro'),
 (r'Ogni Personaggio (?:guadagna|riceve)','Ogni Personaggio ottiene'),(r'Piazzate un segnalino','Metti un segnalino'),
 (r'Iniziate il Combattimento','Inizia il Combattimento'),(r'Story Tracker','Registro della Storia'),(r'Scegli:','Scegliete:'),
 (r' ?\d+ LANDS OF EVERSHADE ?',' '),(r'INTO THE WHITEWELL ?\d*','')]
EN=set('the and you your of to is with that this for from are was his her they have not but'.split())
IT=set('il la che di e un una per con non si è del della le gli vi voi sono ha più ma'.split())
def inglese(p):
    w=re.findall(r"[a-zàèéìòù]+",p.lower()); return sum(x in EN for x in w)>sum(x in IT for x in w) and len(w)>6
base=os.path.join(os.path.dirname(__file__),'..')
B=json.load(open(f'{base}/tools/libro/voci_itw_bozza.json')); out={}; rep=[]; tot=0
for n,pars in B.items():
    res=[]
    for p in pars:
        narr=p.startswith('n '); t=p[2:] if narr else p
        t,_=formula(t)
        for a,b in NORM: t=re.sub(a,b,t)
        t=re.sub(r' +',' ',t).strip()
        if not t: continue
        d={'t':t}
        if narr: d['n']=1
        tot+=1
        if inglese(re.sub(r'\{[^}]*\}|«[^»]*»','',t)): d['en']=1; rep.append((n,t[:70]))
        res.append(d)
    out[n]=res
os.makedirs(f'{base}/data',exist_ok=True)
json.dump(out,open(f'{base}/data/libro_itw.json','w'),ensure_ascii=False,separators=(',',':'))
open(f'{base}/tools/libro/da_tradurre_itw.txt','w').write('\n'.join(f'{n}\t{t}' for n,t in rep))
print('paragrafi',tot,'ancora in inglese',len(rep))
ids=json.load(open(sys.argv[1])) if len(sys.argv)>1 else []
if ids: print('di cui nell\'Atto 1:',sum(1 for n,_ in rep if n in ids),'in',len(set(n for n,_ in rep if n in ids)),'voci')
