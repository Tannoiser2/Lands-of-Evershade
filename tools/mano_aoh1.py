# Ashes of Heavens, Atto 1: costruisce data/aoh1.json.
# Il testo narrativo viene da tools/libro/trA1_*.json (liste allineate ai paragrafi «n» di voci_aoh.json),
# le regole (tiri, scelte, segni, Foglio 1) sono scritte qui a mano dalla fonte inglese.
import json,os,re,sys
sys.path.insert(0,os.path.dirname(__file__))
from glossario import CHIAVI
base=os.path.join(os.path.dirname(__file__),'..')
TR={}
for f in ['trA1_0.json','trA1_1.json']:
    TR.update(json.load(open(f'{base}/tools/libro/{f}')))
RULE=re.compile(r'\s*(Ogni Personaggio senza|Ogni Personaggio guadagna|Andate al|Muovete gli|Segnate|Scartate il|Collocate il|Posizionate la|Prendete un).*$')
def pulisci(p):
    p=re.sub(r'\{[^}]*\}','',p)
    p=p.replace('_','').replace('*','')
    return re.sub(r'\s+',' ',RULE.sub('',p)).strip()
def T(i,a=None,b=None):
    L=[pulisci(x) for x in TR[str(i)]]
    L=[x for x in L if x]
    if a is not None: L=L[a:b]
    return {'t':L}
def CK(*ks): return [CHIAVI.get(k,k) for k in ks]
def tiro(att,diff,chiavi,esiti,extra=None,**altro):
    b=[{'q':1,'chiavi':CK(*chiavi)}] if chiavi else []
    if extra: b=[{'q':extra,'chiavi':CK('Cityborn')}]+[{'q':1,'chiavi':[c for c in CK(*chiavi) if c!='Cittadino']}]
    t={'att':att,'diff':diff,'bonus':b,'esiti':esiti}; t.update(altro); return {'tiro':t}
def ok(m,*passi): return {'min':m,'passi':list(passi)}
def ko(*passi): return {'ko':1,'passi':list(passi)}
def op(e,*passi,**rich):
    o={'e':e,'passi':list(passi)}
    if rich: o['rich']=rich
    return o
F1={'foglio':101}
SOLE={'sole':1}
def vai(n): return {'vai':n}
def se(segni,*passi,non=False):
    d={'se_segno':list(segni),'passi':list(passi)}
    if non: d['non']=1
    return d
def esp(q): return {'effetto':'esp','q':q}
V={}
V['1']=[T(1),{'segna':'A'},{'segna':'B'},{'segna':'C'},vai(2)]
V['2']=[T(2),{'setup101':1},vai(3)]
V['3']=[T(3),{'scelta':[
 op('Rinunciate ai ricordi dell’attacco – Il debole ricordo di chi vi ha attaccati e di ciò che è successo dopo andrà perso.',vai(4)),
 op('Rinunciate ai ricordi della vostra carovana – Il debole ricordo del vostro gruppo di viaggio, di tutto e di tutti quelli che avevate con voi al momento dell’attacco andrà perso.',vai(6)),
 op('Rinunciate ai ricordi della meta e della missione – Il debole ricordo di dove eravate diretti prima dell’attacco e di cosa dovevate fare lì andrà perso.',vai(8)),
 op('Lasciate andare tutto. Pensate solo al qui e ora – Siete in pericolo di morte! Usare tutti i pensieri per trovare una soluzione vi porterà al riparo più in fretta. Ogni Personaggio guadagna 1 Fato.',
    {'effetto':'fato','q':1},{'togli_segni':['A','B','C']},vai(5))]}]
V['4']=[T(4),{'togli_segno':'A'},vai(5)]
V['6']=[T(6),{'togli_segno':'B'},vai(5)]
V['8']=[T(8),{'togli_segno':'C'},vai(5)]
V['5']=[T(5),{'setup101':2},F1]
V['10']=[T(10),{'sole_zero':1},{'scelta':[
 op('Rinunciate ai ricordi dell’attacco',{'togli_segno':'A'},vai(11),segno='A'),
 op('Rinunciate ai ricordi del vostro carico',{'togli_segno':'B'},vai(11),segno='B'),
 op('Rinunciate ai ricordi della vostra destinazione',{'togli_segno':'C'},vai(11),segno='C'),
 op('Diventate Sunbleached – Ogni Personaggio ottiene la Condizione «Sunbleached»; chi ce l’ha già ottiene invece una Condizione «Ferita». Ogni Personaggio guadagna 1 Fato.',
    {'effetto':'sunbleached','q':1},{'effetto':'fato','q':1},vai(11))]}]
V['11']=[T(11),{'ombre_riduci':1},F1]
V['12']=[T(12),{'segna':'P'},F1]
V['15']=[se(['Z'],vai(17)),T(14,6,9),{'effetto':'fato','q':1},{'scelta':[
 op('Provate a interrogarlo',tiro(['INT'],8,['Charm','Deception','Leadership','Rimlands'],[
   ok('C+2',vai(16)),ok('C',SOLE,vai(16)),ko(SOLE,F1)])),
 op('Lasciate perdere',F1)]}]
V['16']=[T(16),{'segna':'Z'},F1]
V['17']=[{'t':['Qui non c’è altro da trovare.']},F1]
V['20']=[se(['Y'],vai(17)),T(20),{'scelta':[
 op('Cercate con cura nella zona',tiro(['INT'],9,['Cityborn','Investigation','Lore','Vigilance'],[
   ok('C',vai(21)),ok(1,SOLE,vai(12)),ko(SOLE)],extra=2)),
 op('Andate via')]},F1]
V['21']=[T(21),{'segna':'Y'},F1]
V['30']=[se(['O'],vai(17)),T(30),{'scelta':[
 op('Restate all’ombra e osservate il fondo del baratro (serve un’ombra in questo spazio)',vai(35),segnalini_qui=[1,9]),
 op('Restate al sole e osservate il fondo del baratro – Aggiungete 1 segnalino alla traccia Esposizione al Sole.',SOLE,vai(35)),
 op('Andate via',F1)]}]
V['35']=[T(35),{'segna':'O'},F1]
V['40']=[se(['X'],vai(17)),T(40),{'scelta':[
 op('Calmatevi e avvicinatevi al cavallo',tiro(['CAR'],8,['Animal Handling','Rural','Small','Stealth'],[
   ok('C+2',vai(41)),ok('C',SOLE,vai(41)),ko(SOLE,F1)])),
 op('Andate via',F1)]}]
V['41']=[T(41),{'segna':'X'},F1]
V['50']=[T(50,0,2),{'scelta':[
 op('Squarciate il Faderay e infilatevi nella sua pelle – Questo macabro lavoro traumatizzerà chi non è abituato al sangue.',vai(51)),
 op('Infilatevi nelle fauci del Faderay – Lo spazio stretto e le file di denti affilati rendono la sosta scomoda.',vai(52)),
 op('Strisciate sotto la carcassa del Faderay – La creatura è pesantissima e rischia di schiacciare i più delicati.',vai(53))]}]
V['51']=[T(51),{'effetto_senza':{'tipo':'terrore','q':1,'chiavi':CK('Medicine','Rural','Survival')}},vai(55)]
V['52']=[T(52),{'effetto_senza':{'tipo':'terrore','q':1,'chiavi':CK('Small')}},vai(55)]
V['53']=[T(53),{'effetto_senza':{'tipo':'terrore','q':1,'chiavi':CK('Large')}},vai(55)]
V['55']=[T(55),{'se_segni_min':[4,[vai(54)]]},{'se_segni_min':[2,[vai(58)]]},vai(56)]
V['54']=[T(54),esp(2),vai(60)]
V['58']=[T(58),esp(1),vai(60)]
V['56']=[T(56),esp(1),vai(60)]
V['60']=[se(['A','X'],vai(61)),se(['B','Y'],vai(62)),se(['C','Z'],vai(63)),vai(65)]
V['61']=[T(61),se(['X'],{'segna':'X'},non=True),se(['B','Y'],vai(62)),se(['C','Z'],vai(63)),vai(65)]
V['62']=[T(62),se(['Y'],{'segna':'Y'},non=True),se(['C','Z'],vai(63)),vai(65)]
V['63']=[T(63),se(['Z'],{'segna':'Z'},non=True),vai(65)]
V['65']=[T(65),se(['O'],{'effetto':'terrore','q':1},non=True),vai(99)]
V['99']=[{'t':['La caverna degli scavatori (Foglio 2) non è ancora disponibile in questa versione: la campagna si ferma qui.']},{'fine':1}]
json.dump(V,open(f'{base}/data/aoh1.json','w'),ensure_ascii=False,indent=0)
print(len(V),'voci')
