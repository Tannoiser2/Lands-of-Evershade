# Costruisce data/atto1.json: il copione dell'Atto 1 che il gioco esegue.
# La struttura (tiri, scelte, rimandi, segni) viene dalla fonte inglese, che ha la marcatura affidabile;
# il testo narrativo viene dalla bozza italiana (data/libro_itw.json) senza riscriverlo.
import json,re,os,sys
sys.path.insert(0,os.path.dirname(__file__))
from traduci import formula
from glossario import CHIAVI,LUOGHI
base=os.path.join(os.path.dirname(__file__),'..')
V=json.load(open(f'{base}/tools/libro/voci_itw.json'))
D=json.load(open(f'{base}/data/libro_itw.json'))
IDS=json.load(open(f'{base}/tools/libro/atto1_ids.json'))
TUTORIAL={'10','20','21','25','27','79','11'}
ATT={'STR':'FOR','AGI':'AGI','INT':'INT','CHA':'CAR'}

def pulisci(t):
    t=re.sub(r'_([^_\s])_',r'\1',t)              # lettere accentate isolate dal corsivo
    t=re.sub(r'_([«»"“”])_',r'\1',t)
    t=t.replace('­','').replace('_','')
    t=re.sub(r'\*','',t)
    t=re.sub(r' +([,.;:!?»])',r'\1',t); t=re.sub(r'« +','«',t)
    return re.sub(r'\s+',' ',t).strip()

REGOLA=re.compile(r"^(?:◆|•|►|■|–|-|\{|[a-m]\)|\d\)|Vai a|Vai all|Scegliete|Tira su|Segna |Sulla |Su Foglio|Sul Foglio|Metti |Posiziona |Colloca |Ogni Personaggio|Ogni giocatore|"
 r"Tutorial|Importante|Lanciate|Tiro tutorial|Se ci sono solo|Se avete|Se hai|Con |Prendi|Esegui|L’AVVENTURA|Stai per)",re.I)
def narrativa_it(n):
    """Paragrafi narrativi della revisione italiana per la voce n (già ripuliti da tools/revisione.py)."""
    return [x for x in (pulisci(p['t']) for p in D.get(n,[]) if p.get('n')) if x]
def opzioni_it(n):
    out=[]
    for p in D.get(n,[]):
        t=pulisci(p['t'])
        if t[:1] in '◆•':
            t=re.sub(r'^[◆•]\s*(\([^)]*\))?\s*','',t)
            t=re.split(r'\s+–\s+(?:Vai|Tira|Muovi|Se la)| Vai a \d+| Vai all',t)[0]
            out.append(t.strip(' .–'))
    return out

def chiavi(s): return [CHIAVI.get(k,k) for k in re.findall(r'«([^»]+)»',s)]
def luogo(s):
    m=re.search(r'_([^_]+)_',s); return LUOGHI.get(m.group(1),m.group(1)) if m else ''
def tiro(s):
    m=re.search(r'Roll for \*(\w+)\*(?: or \*(\w+)\*)? \{D(\d+)\}',s)
    if not m: return None
    t={'att':[ATT[m.group(1)]]+([ATT[m.group(2)]] if m.group(2) else []),'diff':int(m.group(3)),'bonus':[],'esiti':[]}
    for q,ks in re.findall(r'([+-]\d) (?:dice|die): ((?:«[^»]+»,? ?)+)',s[m.end():]): t['bonus'].append({'q':int(q),'chiavi':chiavi(ks)})
    return t
def azione(s):
    """Traduce il testo di un esito o di un'opzione in passi."""
    p=[]
    m=re.search(r'If the lowest \*MOB\* among all Characters is \*(\d)\*, Move the Enemy',s)
    if m: p.append({'se_mob':int(m.group(1)),'passi':[{'nemico':1}]}); s=s[m.end():]
    m=re.search(r'Place a marker in the _([^_]+)_ space',s)
    if m: p.append({'segnalino':LUOGHI.get(m.group(1),m.group(1))})
    if re.search(r'Move the Enemy twice',s): p.append({'nemico':2})
    elif re.search(r'Move the Enemy',s): p.append({'nemico':1})
    if re.search(r'[Cc]hoose again',s): p.append({'ancora':'scelta'})
    elif re.search(r'roll again',s): p.append({'ancora':'tiro'})
    m=re.search(r'[Gg]o to (\d+)',s)
    if m: p.append({'vai':int(m.group(1))})
    return p

def struttura(n):
    passi=[]; scelta=None; opz=None; tr=None
    def chiudi():
        nonlocal scelta,opz,tr
        scelta=None; opz=None; tr=None
    for par in V[n]:
        narr=par.startswith('n '); s=par[2:] if narr else par
        s=re.sub(r' ?\d+ LANDS OF EVERSHADE ?',' ',s).replace('INTO THE WHITEWELL','').strip()
        if not s: continue
        if re.match(r'\*?\w?\)?\*? ?\*?Tutorial',s) or s.startswith('*Important') or s.startswith('*Note') or s.startswith('►'): continue
        if narr:
            if opz is not None and not opz['passi'] and re.search(r'[Gg]o to \d+',s):
                opz['passi']=azione(s[s.rfind('.',0,len(s)-12)+1:]); continue
            t=tiro(s); cut=s
            m=re.search(r'(If you have «|Roll for \*)',s)
            if m: cut=s[:m.start()]
            if cut.strip():
                if scelta is not None: chiudi()
                if passi and isinstance(passi[-1],dict) and 'T' in passi[-1] and len(passi[-1])==2: passi[-1]['T']+=len(cut); passi[-1]['k']+=1
                else: passi.append({'T':len(cut),'k':1})
            for ks,v in re.findall(r'If you have ((?:«[^»]+»(?:, | or )?)+), go to (\d+)',s): passi.append({'se_chiave':chiavi(ks),'vai':int(v)})
            if t: chiudi(); tr=t; passi.append({'tiro':t})
            continue
        if s.startswith('Choose') or s.startswith('Then, choose'):
            chiudi(); scelta={'scelta':[]}; passi.append(scelta); continue
        if s[:1] in '◆•' or s.startswith('*•'):
            if scelta is None: scelta={'scelta':[]}; passi.append(scelta)
            opz={'e':'','passi':[]}; tr=None
            m=re.match(r'\*?[◆•]\*? ?(\([^)]*\))? ?',s); req=m.group(1) or ''; resto=s[m.end():]
            if 'Danger model in your space' in req: opz['rich']={'pericolo':1}
            elif 'no marker' in req: opz['rich']={'senza_segnalino':luogo(req)}
            elif '«' in req: opz['rich']={'chiavi':chiavi(req)}
            lab,_,act=resto.partition(' – ')
            lab=lab.replace('* *',' ').strip('* ')
            t,_r=formula('*'+lab+'*'+' –'); opz['e_en']=lab; opz['e']=t.strip('*– ')
            for seg in re.findall(r'Mark \*(\w)\* in the Story Tracker',act): opz['passi'].append({'segna':seg})
            t=tiro(act)
            if t: tr=t; opz['passi'].append({'tiro':t})
            else: opz['passi']+=azione(act)
            scelta['scelta'].append(opz); continue
        m=re.match(r'\{(OK(\d|C)|KO)\} ?:? ?(.*)',s)
        if m and tr is not None:
            e={'passi':azione(m.group(3))}
            if m.group(1)=='KO': e['ko']=1
            else: e['min']=m.group(2)
            tr['esiti'].append(e); continue
        if scelta is not None and not s.startswith('{'): chiudi()
        t=tiro(s)
        if t: tr=t; passi.append({'tiro':t}); continue
        m=re.match(r'\{M([+-])(\w)\}(?: or \{M\+(\w)\})? ?:? ?(.*)',s)
        if m:
            c={'se_segno':[m.group(2)]+([m.group(3)] if m.group(3) else []),'passi':[]}
            if m.group(1)=='-': c['non']=1
            for seg in re.findall(r'Mark \*(\w)\*',m.group(4)): c['passi'].append({'segna':seg})
            c['passi']+=azione(m.group(4)); passi.append(c); continue
        m=re.match(r'Mark \*(\w)\* in the Story Tracker',s)
        if m: passi.append({'segna':m.group(1)}); continue
        m=re.match(r'(?:\*\w\)\* )?Place the Danger model in the _([^_]+)_',s)
        if m: passi.append({'pericolo':LUOGHI.get(m.group(1),m.group(1))}); continue
        m=re.match(r'(?:\*\w\)\* )?Place a marker in the _([^_]+)_',s)
        if m: passi.append({'segnalino':LUOGHI.get(m.group(1),m.group(1))}); continue
        m=re.match(r'Move the Party model to the _([^_]+)_',s)
        if m: passi.append({'gruppo':LUOGHI.get(m.group(1),m.group(1))}); continue
        m=re.match(r'If there’s a marker in the _([^_]+)_ space, go to (\d+)',s)
        if m: passi.append({'se_segnalino':LUOGHI.get(m.group(1),m.group(1)),'vai':int(m.group(2))}); continue
        m=re.match(r'If there’s a marker in this space, go to (\d+)',s)
        if m: passi.append({'se_segnalino':'qui','vai':int(m.group(1))}); continue
        m=re.match(r'If you have ((?:«[^»]+»(?:, | or )?)+), go to (\d+)',s)
        if m: passi.append({'se_chiave':chiavi(m.group(1)),'vai':int(m.group(2))}); continue
        if s.startswith('Move the Enemy'): passi+=azione(s); continue
        m=re.match(r'Go to (\d+)',s)
        if m: passi.append({'vai':int(m.group(1))}); continue
        if s.startswith('On Sheet'): continue
        passi.append({'?':s[:90]})
    return passi

SCONTRO=lambda piu,rid:{'combatti':{'melmosi_piu':piu,'riduci':rid,'vittoria':75,'sconfitta':78}}
# Voci scritte a mano: preparazioni che il gioco fa da solo, effetti sui Personaggi, voci particolari.
MANO={
 '1':[{'T':1},{'vai':9}],
 '3':[{'T':1},{'arma':1},{'vai':13}],
 '4':[{'scheda':1},{'gruppo':'Casa della Guarigione'},{'vai':8}],
 '5':[{'effetto':'ferita','q':1},{'T':1},{'vai':6}],
 '7':[{'T':1},{'barra':1},{'effetto':'terrore','q':1},{'se_segno':['A','B'],'passi':[{'vai':22}]},{'vai':23}],
 '9':[{'professione':1},{'vai':5}],
 '13':[{'T':1},{'effetto':'fato','q':1},'TIRO'],
 '19':[{'se_soli':1,'vai':17},{'T':1},{'decisione':1},{'vai':33}],
 '17':[{'T':1},{'vai':33}],
 '29':[{'T':1},{'oggetti':1},{'arma':1},{'segna':'A'},{'vai':13}],
 '64':[{'gruppo':'Porta della Città'},{'T':1},SCONTRO(0,4)],
 '65':[{'T':1},SCONTRO(1,0)],
 '70':[{'T':1},SCONTRO(1,2)],
 '75':[{'T':1},{'oggetto':'Noble’s Signet'},{'fine_scontro':1},{'effetto':'favori','q':2},{'vai':80}],
 '78':[{'T':1},{'fine_scontro':1},{'effetto':'cura','q':4},{'effetto':'favori','q':1},{'vai':80}],
 '85':[{'T':1},{'effetto':'esp','q':2},{'fine_atto':1}],
}
def assegna(passi,testi):
    """Distribuisce i paragrafi italiani fra i punti narrativi in proporzione alla lunghezza inglese."""
    ts=[]
    def cerca(ps):
        for p in ps:
            if isinstance(p,dict):
                if 'T' in p: ts.append(p)
                for k in ('passi',):
                    if k in p: cerca(p[k])
                if 'scelta' in p:
                    for o in p['scelta']: cerca(o['passi'])
                if 'tiro' in p:
                    for e in p['tiro']['esiti']: cerca(e['passi'])
    cerca(passi)
    if not ts: return len(testi)
    if sum(x.get('k',1) for x in ts)==len(testi):
        i=0
        for x in ts:
            k=x.pop('k',1); x['t']=testi[i:i+k]; i+=k; del x['T']
        return 0
    for x in ts: x.pop('k',None)
    tot=sum(t['T'] for t in ts) or 1; lt=sum(len(x) for x in testi) or 1
    lim=[]; a=0
    for t in ts: a+=t['T']/tot; lim.append(a); t['t']=[]
    b=0
    for x in testi:
        mid=(b+len(x)/2)/lt; b+=len(x)
        i=next((i for i,l in enumerate(lim) if mid<=l+1e-9),len(ts)-1); ts[i]['t'].append(x)
    for t in ts: del t['T']
    return 0
def togli_vuoti(ps):
    out=[]
    for p in ps:
        if isinstance(p,dict):
            if 't' in p and not p['t']: continue
            if 'passi' in p: p['passi']=togli_vuoti(p['passi'])
            if 'scelta' in p:
                for o in p['scelta']: o['passi']=togli_vuoti(o['passi']); o.pop('e_en',None)
            if 'tiro' in p:
                for e in p['tiro']['esiti']: e['passi']=togli_vuoti(e['passi'])
        out.append(p)
    return out

out={}; avvisi=[]
for n in IDS:
    if n in TUTORIAL: continue
    auto=struttura(n)
    if n in MANO:
        passi=[]
        for p in MANO[n]:
            if p=='TIRO': passi+=[x for x in auto if 'tiro' in x]
            else: passi.append(json.loads(json.dumps(p)))
    else: passi=auto
    testi=narrativa_it(n)
    if n=='9':
        tutto=' '.join(pulisci(p['t']) for p in D[n])
        pezzi=re.split(r'Se (?:hai|siete|avete)[^:]{0,60}?(?:leggi|leggete): ?',tutto)[1:]
        prof=[['Barbaro','Cacciatore'],['Druido','Plasmavita'],['Esecutore','Guerriero'],['Bardo','Furfante'],['Custode','Mago'],['Scudo di Luna','Sacerdote di Omu']]
        if len(pezzi)!=6: avvisi.append('voce 9: %d brani di professione invece di 6'%len(pezzi))
        passi[0]={'professione':[{'chiavi':prof[i],'t':re.sub(r' Vai a 5\.?$','',pezzi[i]).strip()} for i in range(min(6,len(pezzi)))]}
        testi=[]
    avanzo=assegna(passi,testi)
    if avanzo: avvisi.append(f'voce {n}: {avanzo} paragrafi narrativi senza posto')
    # etichette italiane delle opzioni dalla bozza, quando il glossario non le ha
    oi=opzioni_it(n); k=0
    for p in passi:
        if isinstance(p,dict) and 'scelta' in p:
            for o in p['scelta']:
                if k<len(oi) and (o['e']==o.get('e_en') or re.search(r'\b(the|you|and|to)\b',o['e'])): o['e']=oi[k]
                k+=1
                if re.search(r'\b(the|you|your)\b',o['e']): avvisi.append(f'voce {n}: opzione in inglese: {o["e"][:50]}')
    passi=togli_vuoti(passi)
    if n=='6': passi[-1]={'vai':19}
    for p in passi:
        if isinstance(p,dict) and 'scelta' in p:
            for o in p['scelta']: o['e']=re.split(r'\. (?:Marca|Segna) ',o['e'])[0]
    for p in passi:
        if isinstance(p,dict) and '?' in p: avvisi.append(f'voce {n}: riga non interpretata: {p["?"]}')
    out[n]=passi
# controlli: ogni rimando porta a una voce presente
def rimandi(ps,acc):
    for p in ps:
        if not isinstance(p,dict): continue
        if 'vai' in p: acc.add(str(p['vai']))
        for k in ('passi',):
            if k in p: rimandi(p[k],acc)
        if 'scelta' in p:
            for o in p['scelta']: rimandi(o['passi'],acc)
        if 'tiro' in p:
            for e in p['tiro']['esiti']: rimandi(e['passi'],acc)
        if 'combatti' in p: acc.update([str(p['combatti']['vittoria']),str(p['combatti']['sconfitta'])])
for n,ps in out.items():
    acc=set(); rimandi(ps,acc)
    for v in acc:
        if v not in out: avvisi.append(f'voce {n}: rimando a {v} che non è nell\'Atto 1')
en=sum(1 for n in out for p in D.get(n,[]) if p.get('en') and p.get('n'))
json.dump(out,open(f'{base}/data/atto1.json','w'),ensure_ascii=False,separators=(',',':'))
print('voci',len(out),'| paragrafi narrativi ancora in inglese nella bozza:',en)
print('\n'.join(avvisi))
