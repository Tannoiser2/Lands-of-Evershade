# Costruisce data/atto1.json: il copione dell'Atto 1 che il gioco esegue.
# La struttura (tiri, scelte, rimandi, segni) viene dalla fonte inglese, che ha la marcatura affidabile;
# il testo narrativo viene dalla bozza italiana (data/libro_itw.json) senza riscriverlo.
import json,re,os,sys,glob
sys.path.insert(0,os.path.dirname(__file__))
from traduci import formula
from glossario import CHIAVI,LUOGHI
base=os.path.join(os.path.dirname(__file__),'..')
V=json.load(open(f'{base}/tools/libro/voci_itw.json'))
D=json.load(open(f'{base}/data/libro_itw.json'))
ATTO=int(sys.argv[1]) if len(sys.argv)>1 else 1
IDS=json.load(open(f'{base}/tools/libro/atto{ATTO}_ids.json'))
if ATTO==2: IDS+=[x for x in ['104','136','138','139','151','158','216','250','251','261','271'] if x not in IDS]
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

def chiavi(s):
    s=s.replace('«Close» «Combat»','«Close Combat»').replace('«Support» «Magic»','«Support Magic»').replace('«Battle» «Magic»','«Battle Magic»')
    return [CHIAVI.get(k,k) for k in re.findall(r'«([^»]+)»',s)]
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
    if re.search(r'Discard a Quest model from this (?:space|Location)',s): p.append({'missione_via':'qui'})
    mg=re.search(r'Place the Party model in the _([^_]+)_ space',s)
    if mg: p.append({'gruppo':LUOGHI.get(mg.group(1),mg.group(1))})
    if re.search(r'Move the Enemy twice',s): p.append({'nemico':2})
    elif re.search(r'Move the Enemy',s): p.append({'nemico':1})
    for q in re.findall(r'Progress the Time token by (\d+)',s): p.append({'tempo':int(q)})
    m=re.search(r'Place (?:one|a) marker in this space',s)
    if m: p.append({'segnalino':'qui'})
    if re.search(r'discards? one «Injury» or «Trauma» Condition',s): p.append({'cura_ferita':1})
    mp=re.search(r'Go to \*P(\d+)\*',s)
    if mp: p.append({'manuale_p':int(mp.group(1))}); return p
    if re.search(r'[Cc]hoose again',s): p.append({'ancora':'scelta'})
    elif re.search(r'roll again',s): p.append({'ancora':'tiro'})
    m=re.search(r'[Gg]o to (\d+)',s)
    if m: p.append({'vai':int(m.group(1))})
    else:
        m=re.search(r'(?:[Tt]ake|Perform) an? ?(?:any )?Action from Sheet \*(\d+)\*',s)
        if m: p.append({'foglio':int(m.group(1))})
    return p


def L(x): return LUOGHI.get(x,x)
def etichetta(e):
    """Toglie dall'etichetta di un'opzione le istruzioni di regole che il gioco esegue da solo."""
    e=re.split(r'\. (?:Marca|Segna) ',e)[0]
    e=re.split(r'[.,]? ?(?:Tira|Tirate|Lancia) su ',e)[0]
    e=re.sub(r'^: Vai a \d+\. \*?','',e)
    a,sep,b=e.partition(' – ')
    if sep and re.search(r'Foglio|Fase \d|[Aa]zione|[Vv]ai a|Segna|Guadagn|Ottien',b):
        b=re.split(r'\.? ?(?:Poi, )?(?:Prend\w+|Esegu\w+|Segna\w*|Guadagn\w+|Ottien\w+|[Vv]ai) ',b)[0].strip(' .–')
        e=a+(': '+b[0].lower()+b[1:] if len(b)>12 else '')
    return e.strip(' .–,:')
def richiesta(req):
    """Condizione scritta fra parentesi davanti a un'opzione."""
    r={}
    if 'Danger model in your space' in req: r['pericolo']=1
    m=re.search(r'no marker (?:in|on) the _([^_]+)_',req)
    if m: r['senza_segnalino']=L(m.group(1))
    if 'only one marker in this space' in req: r['segnalini_qui']=[1,1]
    m=re.search(r'at least (\d) markers? in this space',req)
    if m: r['segnalini_qui']=[int(m.group(1)),9]
    m=re.search(r'Quest model in the _([^_]+)_',req)
    if m: r['missione']=L(m.group(1))
    if re.search(r'Quest model in this (?:space|Location)',req): r['missione']='qui'
    m=re.search(r'Requires (?:the )?_([^_]+)_( Item)?',req)
    if m and m.group(2): r['oggetto']=L(m.group(1))
    elif m: r['chiavi']=[CHIAVI.get(m.group(1),m.group(1))]
    m=re.search(r'Pay (\d+) brill',req)
    if m: r['paga']=int(m.group(1))
    if 'Lose all brill' in req: r['paga']='tutto'
    m=re.search(r'\{M\+(\w)\}',req)
    if m: r['segno']=m.group(1)
    m=re.search(r'requires _([^_]+)_ Camp card',req)
    if m: r['carta']=m.group(1)
    if re.search(r'Requires no «',req): r['senza_chiavi']=chiavi(req)
    elif '«' in req: r['chiavi']=chiavi(req)
    return r
def extra(s):
    """Righe di regole oltre a quelle dell'Atto 1. Restituisce una lista di passi oppure None."""
    s=re.sub(r'^\*?\w\)\*? ?','',s)
    m=re.match(r'Place Sheet \*(\d+)\* in the left slot',s)
    if m: return [{'scheda':int(m.group(1))}]
    m=re.match(r'Place (?:the|a) Quest model in the _([^_]+)_',s)
    if m: return [{'missione':L(m.group(1))}]
    if re.match(r'Place a Quest model in this|If there’s no Quest model in this space, place one',s): return [{'missione':'qui'}]
    m=re.match(r'Discard a Quest model from (?:this space|the _([^_]+)_)',s)
    if m: return [{'missione_via':L(m.group(1)) if m.group(1) else 'qui'}]
    m=re.match(r'If there’s a Quest model in this space, go to (\d+)',s)
    if m: return [{'se_missione':'qui','vai':int(m.group(1))}]
    m=re.match(r'Place a _Days_ Time token in the Story Tracker and set it to (\d+) days',s)
    if m: return [{'tempo_imposta':int(m.group(1))}]
    if re.match(r'Remove the Time token',s): return [{'tempo_via':1}]
    m=re.match(r'If there’s no Time token in the Story Tracker, go to (\d+)\.?(?: Go to (\d+))?',s)
    if m: return [{'se_senza_tempo':1,'vai':int(m.group(1))}]+([{'vai':int(m.group(2))}] if m.group(2) else [])
    m=re.match(r'Check the number of days remaining on the Time token\. If the result is (\d+) or more, go to (\d+)',s)
    if m: return [{'se_giorni':int(m.group(1)),'vai':int(m.group(2))}]
    m=re.match(r'Reduce the Time token by (\d+)',s)
    if m: return [{'tempo':-int(m.group(1))}]+azione(s[m.end():])
    m=re.match(r'(?:\*\w\)\* )?If there’s no Quest model in the _([^_]+)_ space, place one there',s)
    if m: return [{'missione':LUOGHI.get(m.group(1),m.group(1))}]
    m=re.match(r'If there’s a Danger model on Sheet \*11\*, go to (\d+)',s)
    if m: return [{'se_pericolo_foglio':int(m.group(1))}]
    m=re.match(r'Each Character (?:receives|loses) (\d+) (?:\{dan\}|HP),? reduced by their \*(\w+)\*',s)
    if m: return [{'perdi_pf_att':int(m.group(1)),'meno':ATT[m.group(2)]}]+azione(s[m.end():])
    if re.match(r'Discard any Danger models',s): return [{'pericoli':[]}]
    m=re.match(r'If there’s no Danger model on Sheet \*11\*, go to (\d+)',s)
    if m: return [{'se_senza_pericolo':int(m.group(1))}]
    m=re.match(r'Each Character restores their HP and discards one Condition token',s)
    if m: return [{'effetto':'cura','q':99},{'effetto':'scarta_condizione','q':1}]
    m=re.match(r'Any Character has the _([^_]+)_ Item ?:? ?Go to (\d+)',s)
    if m: return [{'se_ha':LUOGHI.get(m.group(1),m.group(1)),'vai':int(m.group(2))}]
    m=re.match(r'Place a brill token in the _([^_]+)_ space',s)
    if m: return [{'segnalino':LUOGHI.get(m.group(1),m.group(1)),'se_zero':1}]
    m=re.match(r'Place (?:a|one) Danger model in the _([^_]+)_ space(?:, and one in the _([^_]+)_ space| on Sheet \*11\*)?\.(.*)',s)
    if m:
        lp=[LUOGHI.get(m.group(1),m.group(1))]+([LUOGHI.get(m.group(2),m.group(2))] if m.group(2) else [])
        return [{'pericoli':lp}]+(extra(m.group(3).strip()) or [] if m.group(3).strip() else [])
    m=re.match(r'Place the Party model in the _([^_]+)_ space',s)
    if m: return [{'gruppo':L(m.group(1))}]+azione(s[m.end():])
    if re.match(r'If there’s no marker in (?:this|your) space, place one|If there’s no marker in this space, place one',s):
        return [{'segnalino':'qui','se_zero':1}]+azione(re.sub(r'^[^.]*\.','',s))
    m=re.match(r'If there’s no marker in the _([^_]+)_ space, place one',s)
    if m: return [{'segnalino':L(m.group(1)),'se_zero':1}]+azione(re.sub(r'^[^.]*\.','',s))
    if re.match(r'Place (?:a|one) marker in this space and the _',s):
        return [{'segnalino':'qui','se_zero':1}]+[{'segnalino':L(x),'se_zero':1} for x in re.findall(r'_([^_]+)_',s)]+azione(re.sub(r'^[^.]*\.','',s))
    if re.match(r'Place (?:a|one) marker in this space',s): return [{'segnalino':'qui'}]+azione(s[30:])
    if re.match(r'If (?:there[’\']s no marker (?:in|on) any of the following spaces|any of the following spaces ha(?:ve|s) no markers?), place one there',s):
        return [{'segnalino':L(x),'se_zero':1} for x in re.findall(r'_([^_]+)_',s)]
    m=re.match(r'If there are two markers in this space[^.]*?(?:go to (\d+)|\. Take an Action from Sheet \*(\d+)\*)',s)
    if m: return [{'se_due':'qui','passi':[{'vai':int(m.group(1))}] if m.group(1) else [{'foglio':int(m.group(2))}]}]
    if re.match(r'Discard all tokens from this space',s): return [{'segnalini_via':'qui'}]
    m=re.match(r'Gain (\d+) brill',s)
    if m: return [{'brill':int(m.group(1))}]
    m=re.match(r'Gain the _([^_]+)_ (Item|Achievement)',s)
    if m: return [{'oggetto':LUOGHI.get(m.group(1),m.group(1))}]
    m=re.match(r'Each Character gains (\d+) \*Exp\*',s)
    if m: return [{'effetto':'esp','q':int(m.group(1))}]
    if re.match(r'Each Character gains an «Injury» Condition',s): return [{'effetto':'ferita','q':1}]
    m=re.match(r'Each Character gains (\d+) chosen Boon',s)
    if m: return [{'effetto':'favori','q':int(m.group(1))}]
    m=re.match(r'Each Character heals (\d+) HP',s)
    if m: return [{'effetto':'cura','q':int(m.group(1))}]
    if re.match(r'Upgrade your Divinum die',s): return [{'divinum':1}]
    m=re.match(r'If there’s more than one Character in play, go to (\d+)',s)
    if m: return [{'se_piu':1,'vai':int(m.group(1))}]
    m=re.match(r'If you’re in the _([^_]+)_ space, go to (\d+)',s)
    if m: return [{'se_luogo':L(m.group(1)),'vai':int(m.group(2))}]
    m=re.match(r'If you have the _([^_]+)_(?:, _([^_]+)_)? (?:Item|Camp card|Origin token)[^.]*?go to (\d+)',s)
    if m: return [{'se_ha':m.group(1)+(', '+m.group(2) if m.group(2) else ''),'vai':int(m.group(3))}]
    m=re.match(r'Discard the _([^_]+)_(?:, _([^_]+)_)? Camp card',s)
    if m: return [{'perde':m.group(1)+(', '+m.group(2) if m.group(2) else '')}]+extra_coda(s)
    if re.match(r'Discard the Danger model',s): return [{'pericolo':''}]
    if re.match(r'(If there is a Danger model on the Sheet, roll|Roll) a \*D8\* and check the result below|\*1-5\* – Move the Danger model',s):
        return [{'pericolo_dado':1}]+[{'se_pericolo':1,'vai':int(x)} for x in re.findall(r'Danger model in your space, go to (\d+)',s)]
    if re.match(r'\*6-8\* – Move the Danger model',s): return []
    if re.match(r'Move the Danger model to a connected space',s): return [{'pericolo_dado':1}]+azione(re.sub(r'^[^.]*\.','',s))
    m=re.match(r'If there’s (?:now )?a Danger model in your space, go to (\d+)',s)
    if m: return [{'se_pericolo':1,'vai':int(m.group(1))}]
    if re.search(r'\*Camp Sheet\*.*(resolve|resolving) the Camp Phase',s): return [{'campo':1}]
    m=re.match(r'(?:Once all Characters make their Rolls, t|T)ake (?:an|any) Action from Sheet \*(\d+)\*|Perform an Action from Sheet \*(\d+)\*',s)
    if m: return [{'foglio':int(m.group(1) or m.group(2))}]
    m=re.match(r'Otherwise, go to (\d+)',s)
    if m: return [{'vai':int(m.group(1))}]
    if re.match(r'If you have «[^»]+», go to \*P\d+\*',s): return [{'segreto':chiavi(s)[0]}]+azione(re.sub(r'^[^.]*\.','',s))
    return None
def extra_coda(s):
    m=re.search(r'If there’s more than one Character in play, go to (\d+)',s)
    return [{'se_piu':1,'vai':int(m.group(1))}] if m else []

def struttura(n):
    passi=[]; scelta=None; opz=None; tr=None
    def chiudi():
        nonlocal scelta,opz,tr
        scelta=None; opz=None; tr=None
    for par in V.get(n,[]):
        narr=par.startswith('n '); s=par[2:] if narr else par
        s=re.sub(r' ?\d+ LANDS OF EVERSHADE ?',' ',s).replace('INTO THE WHITEWELL','').strip()
        if not s: continue
        if ATTO==5 and s.startswith('*Note') and 'Discard a Quest model from this space' in s: passi.append({'missione_via':'qui'}); continue
        if ATTO==5 and s.startswith('*Note') and re.search(r'Go to (\d+)\.?$',s):
            passi.append({'vai':int(re.search(r'Go to (\d+)\.?$',s).group(1))}); continue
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
            for dn,at in re.findall(r'Each Character (?:receives|loses) (\d+) (?:\{dan\}|HP),? reduced by their \*(\w+)\*',s): passi.append({'perdi_pf_att':int(dn),'meno':ATT[at]})
            if re.search(r'Each Character restores their HP and discards one Condition token',s): passi+=[{'effetto':'cura','q':99},{'effetto':'scarta_condizione','q':1}]
            for lg in re.findall(r'Place the Party model in the _([^_]+)_ space',s): passi.append({'gruppo':LUOGHI.get(lg,lg)})
            for ks in re.findall(r'If you have «([^»]+)», go to \*P\d+\*',s):
                st={'segreto':CHIAVI.get(ks,ks)}
                if st not in passi: passi.append(st)
            for blocco in re.findall(r'Quest models? in the ((?:_[^_]+_ ?)+)space',s): passi.append({'missione':LUOGHI.get(blocco.replace('_','').strip().replace('  ',' '),blocco.replace('_','').strip())})
            for blocco in re.findall(r'(?:, | and )one Quest model in the ((?:_[^_]+_ ?)+)space',s): passi.append({'missione':LUOGHI.get(blocco.replace('_','').strip(),blocco.replace('_','').strip())})
            if opz is None:
                for seg in re.findall(r'Mark \*(\w)\* in the Story Tracker',s): passi.append({'segna':seg})
                if not t and re.search(r'[Gg]o to \d+\.?$',s) and not m: passi+=azione(s[-14:])
            if t: chiudi(); tr=t; passi.append({'tiro':t})
            continue
        if s.startswith('Choose') or s.startswith('Then, choose'):
            chiudi(); scelta={'scelta':[]}; passi.append(scelta); continue
        if s[:1] in '◆•' or s.startswith('*•'):
            if scelta is None: scelta={'scelta':[]}; passi.append(scelta)
            opz={'e':'','passi':[]}; tr=None
            m=re.match(r'\*?[◆•]\*? ?(?:\) ?)?(\([^)*]*\)?)? ?',s); req=m.group(1) or ''; resto=s[m.end():]
            rq=richiesta(req)
            if rq: opz['rich']=rq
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
        m=re.match(r'(?:\*\w\)\* )?\{M([+-])(\w)\}(?: (or|and) \{M\+(\w)\})? ?:? ?(.*)',s)
        if m:
            c={'se_segno':[m.group(2)]+([m.group(4)] if m.group(4) else []),'passi':[]}
            if m.group(3)=='and': c['tutti']=1
            if m.group(1)=='-': c['non']=1
            mi=re.match(r'and (?:any Character has|you have) the _([^_]+)_ Item ?:? ?(.*)',m.group(5))
            if mi:
                c['passi']=[{'se_ha':LUOGHI.get(mi.group(1),mi.group(1)),'vai':int(re.search(r'[Gg]o to (\d+)',mi.group(2)).group(1))}]; passi.append(c); continue
            for seg in re.findall(r'Mark \*(\w)\*',m.group(5)): c['passi'].append({'segna':seg})
            xx=extra(re.sub(r'^(?:\*\w\)\* )','',m.group(5).strip()))
            c['passi']+=(xx if xx is not None else azione(m.group(5))); passi.append(c); continue
        m=re.match(r'(?:\*\w\)\* )?Mark \*(\w)\* in the Story Tracker',s)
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
        x=extra(s)
        if x is not None: passi+=x; continue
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
 '85':[{'T':1},{'effetto':'esp','q':2},{'fine_atto':1,'vai':94}],
}
exec(open(os.path.join(os.path.dirname(__file__),'mano2.py')).read())
exec(open(os.path.join(os.path.dirname(__file__),'mano3.py')).read())
exec(open(os.path.join(os.path.dirname(__file__),'mano4.py')).read())
exec(open(os.path.join(os.path.dirname(__file__),'mano5.py')).read())
TR5={}
for _f in sorted(glob.glob(os.path.join(os.path.dirname(__file__),'libro','tr5_*.json'))): TR5.update(json.load(open(_f)))
import glob
TR2={}
for _f in sorted(glob.glob(os.path.join(os.path.dirname(__file__),'libro','tr2_*.json'))): TR2.update(json.load(open(_f)))
ETICHETTE1={
 '8':['Inseguite l’assassino e gridate al guardiano di curare le ferite di Lioreth: avete le migliori possibilità di raggiungere presto il fuggitivo. Il goffo guardiano farà il possibile per tenere in vita la ragazza, ma nessuno darà l’allarme alla città',
  'Inseguite l’assassino e gridate al guardiano di dare l’allarme nel villaggio: avete le migliori possibilità di raggiungere presto il fuggitivo. L’intera città sarà presto allertata, ma la ragazza ferita resterà nelle mani inesperte degli altri avventori',
  'Curate le ferite di Lioreth e mandate il guardiano dietro l’assassino: la ragazza ha le migliori possibilità di sopravvivere e il vecchio guardiano almeno rallenterà l’assassino prima che riusciate a unirvi all’inseguimento. Purtroppo nessuno darà l’allarme nel villaggio',
  'Curate le ferite di Lioreth e gridate al guardiano di dare l’allarme: la ragazza ha le migliori possibilità di sopravvivere e l’intera città sarà presto allertata. Purtroppo il fuggitivo avrà un notevole vantaggio quando potrete unirvi all’inseguimento'],
 '80':['Per giustizia e vendetta: Inid era vostra amica, e la persona più altruista che abbiate mai conosciuto. Non potete lasciare impunito questo crimine né permettere che Valerius si goda il suo nuovo potere senza conseguenze',
  'Per il bene di Blackridge: questa terra è stata la vostra casa per molti mesi e capite quanti uomini, donne e bambini morirebbero di mali che un guaritore con abbastanza Divinum potrebbe curare con facilità. Lioreth deve vivere',
  'Per il potere personale: Inid era un’alleata, e utile per giunta. Non l’avreste mai uccisa per prenderne il potere. Ma questo evento… offre un’occasione unica. Non potete uccidere qualcuno per prendere il Divinum di proposito. Ma se uccidete per errore un fuggitivo, nessuno vi negherà il potere che ne ricavate. E quello era MOLTO potere. Abbastanza per farvi finalmente un nome']}
TR3={}
TR4={}
for _f in sorted(glob.glob(os.path.join(os.path.dirname(__file__),'libro','tr4_*.json'))): TR4.update(json.load(open(_f)))
for _f in sorted(glob.glob(os.path.join(os.path.dirname(__file__),'libro','tr3_*.json'))): TR3.update(json.load(open(_f)))
TR1={}
for _f in sorted(glob.glob(os.path.join(os.path.dirname(__file__),'libro','tr1_*.json'))): TR1.update(json.load(open(_f)))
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
    if not ts:
        if testi and not any(isinstance(p,dict) and 't' in p for p in passi): passi.insert(0,{'t':testi}); return 0
        return len(testi)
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

MANOX={1:MANO,2:MANO2,3:MANO3,4:MANO4,5:MANO5}[ATTO]
if ATTO==3: IDS=list(IDS)+[k for k in MANO3 if k not in IDS]
if ATTO==4: IDS=list(IDS)+[k for k in MANO4 if k not in IDS]
if ATTO==5: IDS=list(IDS)+[k for k in MANO5 if k not in IDS]
out={}; avvisi=[]
for n in IDS:
    if n in TUTORIAL: continue
    if ATTO==4 and n not in TR4 and n not in MANO4: continue
    if ATTO==5 and n not in TR5 and n not in MANO5: continue
    if ATTO==3 and n not in TR3 and n not in MANO3: continue    # solo le voci già riviste e tradotte
    auto=struttura(n)
    if n in MANOX:
        passi=[]
        for p in MANOX[n]:
            if p=='TIRO': passi+=[x for x in auto if 'tiro' in x]
            else: passi.append(json.loads(json.dumps(p)))
    else: passi=auto
    testi=narrativa_it(n)
    TR={1:TR1,2:TR2,3:TR3,4:TR4,5:TR5}[ATTO]
    if n in TR and not (ATTO==1 and n=='9'): testi=TR[n]+TR.get('+'+n,[])    # ritradotto dall'inglese (tools/libro/tr*_*.json)
    elif testi and n!='9': avvisi.append(f'voce {n}: narrativo dalla revisione, senza ritraduzione')
    if ATTO==1 and n=='9':
        tutto=' '.join(pulisci(p['t']) for p in D[n])
        pezzi=re.split(r'Se (?:hai|siete|avete)[^:]{0,60}?(?:leggi|leggete): ?',tutto)[1:]
        if '9' in TR1: pezzi=TR1['9']
        prof=[['Barbaro','Cacciatore'],['Druido','Plasmavita'],['Esecutore','Guerriero'],['Bardo','Furfante'],['Custode','Mago'],['Scudo di Luna','Sacerdote di Omu']]
        if len(pezzi)!=6: avvisi.append('voce 9: %d brani di professione invece di 6'%len(pezzi))
        passi[0]={'professione':[{'chiavi':prof[i],'t':re.sub(r' Vai a 5\.?$','',pezzi[i]).strip()} for i in range(min(6,len(pezzi)))]}
        testi=[]
    avanzo=assegna(passi,testi)
    if avanzo: avvisi.append(f'voce {n}: {avanzo} paragrafi narrativi senza posto')
    # etichette italiane delle opzioni dalla bozza, quando il glossario non le ha
    oi=[] if (ATTO>=2 and n in MANOX) else opzioni_it(n); k=0
    for p in passi:
        if isinstance(p,dict) and 'scelta' in p:
            for o in p['scelta']:
                if k<len(oi) and (o['e']==o.get('e_en') or re.search(r'\b(the|you|and|to)\b',o['e'])): o['e']=oi[k]
                k+=1
                if re.search(r'\b(the|you|your)\b',o['e']): avvisi.append(f'voce {n}: opzione in inglese: {o["e"][:50]}')
    passi=togli_vuoti(passi)
    if ATTO==5 and ('N'+n) in TR5:
        nota={'t':['Nota: '+TR5['N'+n]]}
        ix=next((i for i,q in enumerate(passi) if isinstance(q,dict) and 'scelta' in q),None)
        if ix is not None: passi.insert(ix,nota)
        elif passi and isinstance(passi[-1],dict) and ('vai' in passi[-1] or 'foglio' in passi[-1]) and len(passi[-1])==1: passi.insert(len(passi)-1,nota)
        else: passi.append(nota)
    if ATTO==1 and n=='6': passi[-1]={'vai':19}
    for p in passi:
        if isinstance(p,dict) and 'scelta' in p:
            for o in p['scelta']: o['e']=etichetta(o['e'])
    if ATTO==5 and ('E'+n) in TR5:
        lab=list(TR5['E'+n]); tutte=[]
        def racc5(ps):
            for q in ps:
                if isinstance(q,dict) and 'scelta' in q:
                    for o in q['scelta']: tutte.append(o); racc5(o['passi'])
                if isinstance(q,dict) and 'passi' in q: racc5(q['passi'])
        racc5(passi)
        if len(tutte)!=len(lab): avvisi.append(f'voce {n}: {len(tutte)} opzioni ma {len(lab)} etichette a mano')
        for o,e in zip(tutte,lab): o['e']=e
    if (ATTO==2 and n in ETICHETTE2) or (ATTO==1 and n in ETICHETTE1):
        lab=list((ETICHETTE2 if ATTO==2 else ETICHETTE1)[n]); tutte=[]
        def racc(ps):
            for q in ps:
                if isinstance(q,dict) and 'scelta' in q:
                    for o in q['scelta']: tutte.append(o); racc(o['passi'])
                if isinstance(q,dict) and 'passi' in q: racc(q['passi'])
        racc(passi)
        if len(tutte)!=len(lab): avvisi.append(f'voce {n}: {len(tutte)} opzioni ma {len(lab)} etichette a mano')
        for o,e in zip(tutte,lab): o['e']=e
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
        if v not in out and not (ATTO==2 and v=='90'): avvisi.append(f'voce {n}: rimando a {v} che non è in questo Atto')
en=sum(1 for n in out for p in D.get(n,[]) if p.get('en') and p.get('n'))
json.dump(out,open(f'{base}/data/atto{ATTO}.json','w'),ensure_ascii=False,separators=(',',':'))
print('voci',len(out),'| paragrafi narrativi ancora in inglese nella bozza:',en)
print('\n'.join(avvisi))
