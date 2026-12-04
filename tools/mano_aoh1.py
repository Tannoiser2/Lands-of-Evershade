# Ashes of Heavens, Atto 1: costruisce data/aoh1.json.
# Il testo narrativo viene da tools/libro/trA1_*.json (liste allineate ai paragrafi «n» di voci_aoh.json),
# le regole (tiri, scelte, segni, Foglio 1) sono scritte qui a mano dalla fonte inglese.
import json,os,re,sys
sys.path.insert(0,os.path.dirname(__file__))
from glossario import CHIAVI
base=os.path.join(os.path.dirname(__file__),'..')
TR={}
for f in ['trA1_0.json','trA1_1.json','trA1_2.json']:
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

NOMI=json.load(open(f'{base}/data/aoh_foglio2.json'))['nomi']
def N(n): return NOMI[str(n)]
F2={'foglio':102}
SC={'scavatori':1}
def gr(n): return {'gruppo':N(n)}
def seK(chiavi,*passi): return {'se_chiave':CK(*chiavi),'passi':list(passi)}
def ter(): return {'effetto':'terrore','q':1}
def ferita(): return {'effetto':'ferita','q':1}
def TT(txt): return {'t':[txt]}
V['48']=[T(48),SC,F2]
V['59']=[T(59,0,1),se(['G'],vai(76)),{'se_traccia_min':[3,[vai(71)]]},{'se_segnalino':'qui','vai':48},T(59,2,3),{'scelta':[
 op('Avvicinatevi e accarezzateli',vai(68)),
 op('Attaccateli – Avete la sensazione che prima o poi si getteranno su di voi. Forse è meglio colpire per primi.',vai(71)),
 op('Cercate di capire perché non attaccano',vai(73),chiavi=CK('Animal Handling')),
 op('Andate via senza disturbarli – Ogni Personaggio guadagna 1 Terrore. Muovete gli Scavatori.',ter(),SC,F2)]}]
V['64']=[T(64),{'scheda':0},vai(112)]
V['67']=[T(67),F2]
V['68']=[T(68,0,1),{'effetto':'terrore','q':2},SC,F2]
V['70']=[T(70),{'scelta':[op('Arrampicatevi sulle strane, spesse radici',vai(88)),op('Arrampicatevi sulla parete bagnata vicino alla cascata',vai(92)),op('Andate via',F2)]}]
V['71']=[T(71,0,1),TT('Questa parte dell’avventura (lo scontro con gli Scavatori sul Foglio 3) non è ancora disponibile: la campagna si ferma qui.'),{'fine':1}]
V['73']=[vai(59)]
V['74']=[T(74),vai(64)]
V['76']=[T(76),{'scelta':[op('Seguite lo scavatore nei tunnel',vai(74)),op('Restate dove siete – Muovete gli Scavatori.',SC,F2)]}]
V['77']=[T(77),{'segna':'F'},{'gruppo':N(210)},vai(210)]
V['79']=[T(79),vai(64)]
V['80']=[T(80),{'scelta':[
 op('Valutate le possibilità di arrampicata',vai(102)),
 op('Esaminate le tane',tiro(['INT'],9,['Fadelands','Animal Handling','Wild'],[ok(2,vai(109)),ko(vai(123))],extra=None)),
 op('Entrate nella tana',vai(118)),
 op('Andate via',F2)]}]
V['82']=[T(82),{'scelta':[op('Continuate a salire',gr(170),F2),op('Saltate oltre la cascata',gr(210),vai(210))]}]
V['88']=[T(88),gr(160),SC,F2]
V['90']=[T(90),{'scelta':[op('Controllate la tenda',vai(97)),op('Esaminate la zattera',vai(116),senza_segno='L'),op('Andate via',F2)]}]
V['91']=[T(91,0,1),{'segna':'D'},seK(['Alchemy','Arcana','Fadelands'],T(91,1,2)),vai(142)]
V['92']=[se(['F'],vai(82)),T(92,0,1),{'tiro':{'att':['FOR'],'diff':10,'diff_se_segno':['P',8],'bonus':[{'q':1,'chiavi':CK('Athletics','Pathfinding','Subterranean')}],
 'esiti':[ok('C+2',{'segna':'F'},vai(82)),ok('C',gr(170),F2),ko(T(92,1,2),ferita(),vai(77))]}}]
V['94']=[T(94),{'perdi_pf':4},ter(),gr(190),SC,F2]
V['97']=[T(97),{'scelta':[op('Riposate – Si apre la Fase di Accampamento. Muovete gli Scavatori due volte.',{'campo':1},{'scavatori':2}),op('Andate via')]},F2]
V['98']=[T(98),{'segnalini_via_qui':1},{'segnalino':N(220)},ter(),ferita(),{'segna':'E'},gr(220),SC,F2]
V['99']=[T(99),{'setup102':1},F2]
V['100']=[TT('Il Personaggio con l’oggetto Elmo Nero Danneggiato può scartarlo.'),vai(115)]
V['102']=[{'scelta':[
 op('Arrampicatevi',tiro(['FOR'],10,['Athletics','Pathfinding','Subterranean'],[ok('C',gr(190),SC),ko(SC)],diff_se_segno=['P',7])),
 op('Andate via')]},F2]
V['103']=[T(103),{'scheda':0},vai(112)]
V['105']=[T(105),vai(115)]
V['107']=[T(107),F2]
V['109']=[T(109,0,1),seK(['Animal Handling','Wild'],TT('Sono stati portati via dalla tana sopra? Se è così, e il nido principale è allagato, gli scavatori potrebbero non sopravvivere a lungo.')),SC,F2]
V['110']=[T(110),{'scelta':[op('Indagate sul pozzo crollato',vai(122)),op('Esaminate le tracce',vai(149)),op('Andate via',F2)]}]
V['111']=[T(111),gr(170),se(['E'],SC,non=True),F2]
V['112']=[T(112),se(['Y'],vai(105)),vai(115)]
V['114']=[T(114),{'scheda':0},se(['V'],{'segna':'V'},non=True),esp(1),vai(112)]
V['115']=[{'t':['Dopo un breve risveglio, Caleb ricade nel suo torpore da insolazione. Prima che torniate al campo, Nivril vi prende da parte: «Cosa pensate di fare ora? Voi e… il ragazzo?»']},{'scelta':[
 op('Dite che volete tornare a Evershade – La vostra missione qui è chiaramente fallita e non volete passare altro tempo nelle mortali distese delle Fadelands.',vai(120)),
 op('Dite che volete dare la caccia agli aggressori – Avete qualche indizio su chi ha attaccato il vostro gruppo e quasi vi ha uccisi, e volete saldare il conto.',vai(108),segno='X'),
 op('Dite che volete recuperare il prezioso carico che vi è stato rubato – Tutti gli indizi dicono che il contenuto del forziere decorato era preziosissimo, e non lascerete sfuggire un premio simile.',vai(125),segno='Y'),
 op('Dite che volete portare a termine il compito che vi ha condotti nelle Fadelands – Sapete di essere venuti qui con un incarico importantissimo e intendete portarlo a termine.',vai(93),segno='Z')]}]
V['116']=[T(116),{'scelta':[
 op('Riparate la zattera',tiro(['AGI'],9,['Artistry','Engineering','Survival'],[ok(1,{'segnalino':N(220)},{'segna':'L'}),ko(SC)]),senza_segno='L'),
 op('Capite a cosa serve la zattera',tiro(['INT'],9,['Investigation','Survival'],[ok(1,vai(107)),ko(SC)])),
 op('Andate via')]},F2]
V['117']=[T(117),vai(150)]
V['118']=[T(118,0,1),{'scelta':[
 op('Arrampicatevi',tiro(['AGI'],9,['Athletics','Pathfinding','Subterranean'],[ok('C',vai(126)),ko(TT('Scivolate di nuovo alla base del tunnel; gli scavatori, irritati dal rumore, si fanno più vicini.'),gr(190),SC)])),
 op('Andate via')]},F2]
V['119']=[T(119),{'scelta':[
 op('Scendete più in basso',tiro(['AGI'],8,['Stealth','Vigilance'],[ok('C',gr(190),SC),ko(ferita(),gr(190),SC)],extra=None)),
 op('Andate via',F2)]},F2]
V['121']=[T(121),{'perdi_pf':2},ter(),gr(200),SC,F2]
V['122']=[T(122),seK(['Engineering'],TT('Sembra che il pozzo sia stato fatto crollare di proposito dall’altra parte. Alcune rocce portano i segni di tentativi disperati di liberare il passaggio. Qualcuno è rimasto indietro?')),vai(110)]
V['123']=[T(123),{'scavatori':2},F2]
V['124']=[T(124),{'scelta':[
 op('Esaminate i resti',vai(151),senza_segno='N'),op('Esaminate le tane',vai(138)),op('Valutate la possibilità di deviare il corso del torrente',vai(161)),op('Andate via',F2)]}]
V['126']=[T(126),gr(130),se(['E'],SC,non=True),F2]
V['127']=[T(127),{'scelta':[
 op('Gettate il carrello dalla scogliera',tiro(['FOR'],8,['Large','Reach','Resilience'],[ok(2,{'segnalino':N(190)},SC),ko(SC)])),
 op('Andate via')]},F2]
V['128']=[T(128),{'segna':'R'},{'segna':'S'},se(['U'],vai(117),non=True),vai(150)]
V['129']=[T(129),{'segna':'E'},gr(220),SC,F2]
V['130']=[se(['J'],vai(124)),{'se_missione':'qui','vai':163},T(130,0,1),{'scelta':[
 op('Esplorate le tane',vai(138)),op('Esaminate la cavità',vai(143)),op('Esaminate i resti – Forse troverete qualcuno della vostra carovana.',vai(151),senza_segno='N'),op('Andate via',F2)]}]
V['132']=[{'scelta':[op('Entrate nella tana',vai(111)),op('Andate via',vai(140))]}]
V['136']=[T(136),gr(140),SC,F2]
V['137']=[T(137),{'segna':'P'},F2]
V['138']=[T(138),gr(80),F2]
V['140']=[T(140),{'scelta':[op('Esplorate il vecchio accampamento',vai(137)),op('Esaminate i carrelli',vai(127)),op('Esaminate l’ascensore',vai(119)),op('Esplorate le tane',vai(132)),op('Andate via',F2)]}]
V['85']=[T(85),esp(1),{'togli_segni':['A','B','C','D','E','F','H','I','J','L','N','O','P','Q','W']},{'campo':1},{'t':['Congratulazioni! Avete completato l’Atto 1 del Capitolo I di Ashes of Heavens. L’Atto 2 non è ancora disponibile in questa versione.']},{'fine':1}]
V['93']=[T(93),vai(85)];V['108']=[T(108),vai(85)];V['120']=[T(120),vai(85)];V['125']=[T(125),vai(85)]
json.dump(V,open(f'{base}/data/aoh1.json','w'),ensure_ascii=False,indent=0)
print(len(V),'voci')
