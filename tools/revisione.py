# Ripulisce la revisione italiana dello Storybook (voci estratte dal PDF con estrai_libro.py e paragrafi_libro.py)
# e scrive data/libro_itw.json. Il testo narrativo non viene riscritto: si tolgono i difetti dell'impaginazione
# e si uniformano i termini di gioco, che nella revisione compaiono in più varianti.
#   python3 tools/revisione.py voci_revisione.json [libro_xxx.json]
import json,re,os,sys,collections
sys.path.insert(0,os.path.dirname(__file__))
from glossario import CHIAVI,LUOGHI
base=os.path.join(os.path.dirname(__file__),'..')
conta=collections.Counter()

REGOLA=re.compile(r"^(?:n )?[*_]?(?:◆|•|►|■|–|-|\{|[a-m]\)|\d\)|Vai a|Vai all|Scegli|Tir[ao]|Lanci|Segna|Marca|Sull[ao] |Sul |Su Foglio|Metti|Mettete|Posiziona|Colloca|Piazza|"
 r"Ogni Personaggio|Ogni giocatore|Tutorial|Importante|Nota:|Se ci sono solo|Se avete|Se hai|Con |Prendi|Prendete|Esegui|Eseguite|Ottieni|Ottenete|Guadagn|Altrimenti|Avanza|Progredi|Scarta|Rimuovi|Muovi|Sposta|Inizia|Continua)",re.I)

# varianti -> termine unico (solo nelle righe di regole)
TERMINI=[
 (r'\b(?:Vai|Andate|Vada|Andare) (?:al paragrafo|alla voce|all[’\']|al|a) ?(\d+)',r'Vai a \1'),(r'\bvai (?:al paragrafo|alla voce|all[’\']|al) ?(\d+)',r'vai a \1'),
 (r'\b(?:Tiro|Tira|Tirate|Lancia|Lanciate|Lancio|Effettua un Tiro|Effettuate un Tiro)(?: per| su| di)? \*?(STR|FOR|AGI|INT|CHA|CAR)\b\*?',lambda m:'Tira su '+{'STR':'FOR','CHA':'CAR'}.get(m.group(1),m.group(1))),
 (r'\b(?:Marca|Marcate|Segnate|Segnala|Segnare|Segna) \*?([A-Z])\*? (?:nel|sul|nella|sulla) (?:Tracciato|Registro|Tracker) della Storia',r'Segna \1 nel Tracciato della Storia'),
 (r'\bRegistro della Storia\b','Tracciato della Storia'),(r'\bStory Tracker\b','Tracciato della Storia'),
 (r'\b(?:Plancia|Scheda|Carta|Sheet) (\*?\d+\*?)',r'Foglio \1'),(r'\bsulla Plancia\b','sul Foglio'),(r'\bSulla Plancia\b','Sul Foglio'),(r'\bla Plancia\b','il Foglio'),(r'\bdella Plancia\b','del Foglio'),
 (r"\bMuov(?:i|ete) l[’']Avversario",'Muovi il Nemico'),(r'\bMuovete il Nemico','Muovi il Nemico'),(r"\bl[’']Avversario\b",'il Nemico'),(r"\bdell[’']Avversario\b",'del Nemico'),
 (r'\bAvversari\b','Nemici'),(r'\bAvversario\b','Nemico'),
 (r'\b[Ss]cegli(?:ete)? di nuovo','scegliete di nuovo'),(r'^(\*?)Scegli:','\\1Scegliete:'),(r'\b(?:tira|tirate|lancia|lanciate) di nuovo','ripeti il tiro'),
 (r'\bOgni Personaggio (?:guadagna|riceve)\b','Ogni Personaggio ottiene'),(r'\bDestino\b','Fato'),
 (r'\bSTR\b','FOR'),(r'\bCHA\b','CAR'),(r'\bHP\b','PF'),
]
OVUNQUE=[(r'\bMudlings\b','Melmosi'),(r'\bMudling\b','Melmoso'),(r'\boutlaws\b','fuorilegge')]

def pulisci(t):
    a=t
    t=re.sub(r' ?\b\d{1,3} LANDS OF EVERSHADE\b ?',' ',t); t=re.sub(r' ?\b(?:INTO THE WHITEWELL|ASHES OF HEAVENS|SONG OF LUADA)(?: \d{1,3})?\b ?',' ',t)   # intestazioni di pagina
    if t!=a: conta['intestazioni di pagina tolte']+=1
    a=t; t=t.replace('\u00ad','')
    if t!=a: conta['trattini morbidi tolti']+=1
    a=t; t=re.sub(r'_([^_\s])_',r'\1',t); t=re.sub(r'_([«»"“”])_',r'\1',t)
    if t!=a: conta['lettere isolate dal corsivo ricucite']+=1
    t=re.sub(r'([a-zàèéìòù])- ([a-zàèéìòù])',r'\1\2',t)
    t=re.sub(r' +([,.;:!?»])',r'\1',t)
    return re.sub(r'\s+',' ',t).strip()

def chiavi_it(t):
    def k(m):
        w=m.group(0)
        return CHIAVI.get(w,w)
    nomi=sorted([x for x in CHIAVI if x not in ('Divinum','Trauma','Boss','Alf','Dwerg','Bolgrim','Blank','Fayling','Shrewick','Algrim')],key=len,reverse=True)
    return re.sub(r'\b('+'|'.join(re.escape(x) for x in nomi)+r')\b',k,t)

def voce(pars):
    out=[]
    for p in pars:
        narr=p.startswith('n '); t=pulisci(p[2:] if narr else p)
        if not t: continue
        regola=bool(REGOLA.match(t)) or re.search(r'\{[A-Z@]|[Vv]ai a(?:l|ll.)? ?\d+',t) is not None
        # paragrafo spezzato dal cambio di colonna o di pagina: si ricuce
        if out and not out[-1]['r'] and not regola and not re.search(r'[.!?»”":…)_*]$',out[-1]['t']) and re.match(r'[_«"“]?[a-zàèéìòù]',t):
            out[-1]['t']+=' '+t; conta['paragrafi spezzati ricuciti']+=1; continue
        if regola:
            a=t
            for x,y in TERMINI: t=re.sub(x,y,t)
            # i luoghi restano come nella revisione; le parole chiave dopo «dado:» e «Richiede» vanno nel termine italiano del gioco
            t=re.sub(r'((?:dad[oi]|Richiede|Con|Se avete|Se hai)[^.{]*)',lambda m:chiavi_it(m.group(1)),t)
            if t!=a: conta['righe di regole uniformate']+=1
        for x,y in OVUNQUE: t=re.sub(x,y,t)
        out.append({'t':t,'r':regola})
    return [({'t':o['t']} if o['r'] else {'t':o['t'],'n':1}) for o in out]

if __name__=='__main__':
    R=json.load(open(sys.argv[1])); out={k:voce(v) for k,v in R.items()}
    EN=set('the and you your of to is with that this for from are was his her they have not but'.split())
    IT=set('il la che di e un una per con non si è del della le gli vi voi sono ha più ma'.split())
    ing=[]
    for k,ps in out.items():
        for p in ps:
            w=re.findall(r"[a-zàèéìòù]+",re.sub(r'\{[^}]*\}','',p['t']).lower())
            if len(w)>6 and sum(x in EN for x in w)>sum(x in IT for x in w): p['en']=1; ing.append(k)
    json.dump(out,open(f'{base}/data/'+(sys.argv[2] if len(sys.argv)>2 else 'libro_itw.json'),'w'),ensure_ascii=False,separators=(',',':'))
    print('voci',len(out),'paragrafi',sum(len(v) for v in out.values()),'di cui narrativi',sum(1 for v in out.values() for p in v if p.get('n')))
    for a,b in conta.most_common(): print(' ',b,a)
    print('  paragrafi ancora in inglese:',len(ing),'nelle voci',sorted(set(int(x) for x in ing)))
