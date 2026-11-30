# Traduzione delle righe "di formula" dello Storybook in italiano canonico (quello che il gioco sa interpretare).
import re
from glossario import CHIAVI,LUOGHI,ATT,ETICHETTE
def k(m): return '«'+CHIAVI.get(m.group(1),m.group(1))+'»'
def luogo(m): return '_'+LUOGHI.get(m.group(1),m.group(1))+'_'
def att(m): return '*'+ATT.get(m.group(1),m.group(1))+'*'
REGOLE=[
 (r'Go to (\d+)',r'Vai a \1'),(r'go to (\d+)',r'vai a \1'),
 (r'Roll for \*(STR|AGI|INT|CHA)\* or \*(STR|AGI|INT|CHA)\* ',lambda m:'Tira su *%s* o *%s* '%(ATT[m.group(1)],ATT[m.group(2)])),
 (r'Roll for \*(STR|AGI|INT|CHA)\* and \*DIV\* ',lambda m:'Tira su *%s* e *DIV* '%ATT[m.group(1)]),
 (r'Roll for \*(STR|AGI|INT|CHA)\* ',lambda m:'Tira su *%s* '%ATT[m.group(1)]),
 (r'\+(\d) dice: ',r'+\1 dadi: '),(r'\+1 die: ',r'+1 dado: '),(r'-1 die: ',r'-1 dado: '),
 (r'Move the Enemy twice and ',r'Muovi il Nemico due volte e '),(r'Move the Enemy twice',r'Muovi il Nemico due volte'),
 (r'Move the Enemy and roll again',r'Muovi il Nemico e ripeti il tiro'),(r'Move the Enemy and ',r'Muovi il Nemico e '),(r'Move the Enemy',r'Muovi il Nemico'),
 (r'[Cc]hoose again',lambda m:'scegliete di nuovo' if m.group(0)[0]=='c' else 'Scegliete di nuovo'),
 (r'Then, choose:',r'Poi scegliete:'),(r'^Choose:$',r'Scegliete:'),(r' Choose:$',r' Scegliete:'),
 (r'\(Requires the Danger model in your space\)',r'(Richiede il modello Pericolo nel vostro spazio)'),
 (r'\(Requires no marker (?:in|on) the _([^_]+)_ space\)',lambda m:'(Richiede nessun segnalino nello spazio _%s_)'%LUOGHI.get(m.group(1),m.group(1))),
 (r'\(Requires ((?:«[^»]+»(?:, | or )?)+)\)',lambda m:'(Richiede '+m.group(1).replace(' or ',' o ')+')'),
 (r'Place the Danger model in the _([^_]+)_ space(?: on Sheet \*(\d+)\*)?',lambda m:'Metti il modello Pericolo nello spazio _%s_'%LUOGHI.get(m.group(1),m.group(1))),
 (r'Place a marker in the _([^_]+)_ space',lambda m:'Metti un segnalino nello spazio _%s_'%LUOGHI.get(m.group(1),m.group(1))),
 (r'Move the Party model to the _([^_]+)_ space',lambda m:'Muovi il modello del Gruppo nello spazio _%s_'%LUOGHI.get(m.group(1),m.group(1))),
 (r'If there’s a marker in the _([^_]+)_ space, ',lambda m:'Se c’è un segnalino nello spazio _%s_, '%LUOGHI.get(m.group(1),m.group(1))),
 (r'If there’s a marker in this space, ',r'Se c’è un segnalino in questo spazio, '),
 (r'If you have ((?:«[^»]+»(?:, | or )?)+), ',lambda m:'Se avete '+m.group(1).replace(' or ',' o ')+', '),
 (r'Mark \*([A-Z])\* in the Story Tracker',r'Segna *\1* nel Registro della Storia'),
 (r'On Sheet \*(\d+)\*:',r'Sulla Scheda *\1*:'),
 (r'Each Character gains (\d+) \{ter\}',r'Ogni Personaggio ottiene \1 {ter}'),(r'Each Character gains (\d+) \{fato\}',r'Ogni Personaggio ottiene \1 {fato}'),
 (r'Each Character gains an «Injury» Condition',r'Ogni Personaggio ottiene una Condizione «Ferita»'),
 (r'Each Character gains (\d+) \*ATT\* Boons?',r'Ogni Personaggio ottiene \1 Favori *ATT*'),
 (r'Each Character gains (\d+) \*Exp\*',r'Ogni Personaggio ottiene \1 *Esp*'),(r'Each Character heals (\d+) HP',r'Ogni Personaggio guarisce \1 PF'),
 (r'Start the Combat',r'Inizia il Combattimento'),
 (r'If the lowest \*MOB\* among all Characters is \*(\d)\*, ',r'Se la *MOB* più bassa fra tutti i Personaggi è *\1*, '),
 (r'Then, vai a',r'Poi vai a'),
]
def formula(s):
    """Restituisce (testo, residuo): il residuo sono le parole inglesi non tradotte."""
    t=s
    t=re.sub(r'\*([^*]+)\*(?: \*([^*]+)\*)?(?= –)',lambda m:('*'+ETICHETTE[(m.group(1)+' '+(m.group(2) or '')).strip()]+'*') if (m.group(1)+' '+(m.group(2) or '')).strip() in ETICHETTE else m.group(0),t)
    for a,b in REGOLE: t=re.sub(a,b,t)
    t=re.sub(r'«([^»]+)»',k,t)
    t=re.sub(r'_([^_]+)_',luogo,t)
    t=re.sub(r'\*(STR|AGI|INT|CHA)\*',att,t)
    # residuo: togli i pezzi italiani noti
    r=t
    for pat in [r'«[^»]+»',r'_[^_]+_',r'\*[^*]+\*',r'\{[^}]*\}',r'Vai a \d+',r'vai a \d+',r'Tira su',r'\+\d dad[oi]:',r'-1 dado:',r'Muovi il Nemico( due volte)?',r'ripeti il tiro',
        r'[Ss]cegliete di nuovo',r'Poi scegliete:',r'Scegliete:',r'\(Richiede[^)]*\)',r'Metti il modello Pericolo nello spazio',r'Metti un segnalino nello spazio',
        r'Muovi il modello del Gruppo nello spazio',r'Se c’è un segnalino (nello|in questo) spazio',r'Se avete',r'Segna',r'nel Registro della Storia',r'Sulla Scheda',
        r'Ogni Personaggio (ottiene|guarisce)',r'una Condizione',r'Favori',r'PF',r'Inizia il Combattimento',r'Se la',r'più bassa fra tutti i Personaggi è',r'Poi',r'\b[oe]\b',r'[a-m]\)',r'\d+']:
        r=re.sub(pat,' ',r)
    r=re.sub(r'[\s,.:;–◆•►()\-+]+',' ',r).strip()
    return t,r
