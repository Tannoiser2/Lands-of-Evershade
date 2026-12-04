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
V['71']=[{'t':['Uno sciame di Scavatori in arrivo vi costringe ad agire in fretta.']},{'scelta':[op('Seguite l’esemplare più anziano',vai(74),),op('Affrontate lo sciame')]},T(71,1,3),se(['O'],vai(83)),{'combatti':{'foglio':103,'vittoria':66,'sconfitta':228}}]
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
def DEL(): return {'segnalini_via_qui':1}
def SEG(n): return {'segnalino':N(n)}
def MARC(): return {'segnalini_qui':[1,9]}
V['136']=[T(136),gr(140),SC,F2]
V['137']=[T(137),{'segna':'P'},F2]
V['138']=[T(138),gr(80),F2]
V['139']=[T(139,0,2),{'scelta':[
 op('Spingete il carrello verso ovest',DEL(),SEG(160),gr(160),F2,segnalini_qui=[1,9]),
 op('Decidete di saltare oltre il baratro',tiro(['CAR'],10,['Large','Leadership'],[
   ok('C',DEL(),SEG(190),gr(190),TT('Capite appieno il rischio solo quando siete in aria. Gli Scavatori vicini sono disturbati dal rumore del vostro atterraggio brutale sull’altro lato.'),ter(),SC,F2),
   ko(TT('Capite il rischio solo quando siete già in aria. Un po’ troppo tardi.'),ter(),vai(144))]),segnalini_qui=[1,9]),
 op('Andate via',vai(170))]}]
V['140']=[T(140),{'scelta':[op('Esplorate il vecchio accampamento',vai(137)),op('Esaminate i carrelli',vai(127)),op('Esaminate l’ascensore',vai(119)),op('Esplorate le tane',vai(132)),op('Andate via',F2)]}]
V['141']=[T(141,0,1),{'scelta':[
 op('Accelerate con la polvere',tiro(['INT'],9,['Engineering','Large','Resilience'],[
   ok(2,TT('Un’esplosione di polvere dwergen fa infuriare gli Scavatori mentre il carrello corre lungo i binari. Poi prende il volo…'),vai(94)),
   ko(TT('Un’esplosione di polvere dwergen fuori tempo spinge il carrello fuori dai binari!'),ter(),ferita())]),segno='H'),
 op('Decidete di salire sul carrello',tiro(['CAR'],10,['Large','Leadership'],[
   ok('C',TT('Il carrello corre lungo i binari, scricchiolando terribilmente e spaventando gli Scavatori. Poi vola…'),vai(121)),
   ko(vai(98))])),
 op('Vi tirate indietro',ter())]},F2]
V['142']=[{'scelta':[
 op('Guardate la cascata',vai(135),senza_segno='F'),
 op('Guardate il lago',vai(91),senza_segno='D'),
 op('Saltate nel lago',vai(129)),
 op('Andate via',vai(170))]}]
V['143']=[tiro(['INT'],8,['Investigation','Subterranean'],[ok(2,{'segna':'J'},vai(164)),ko(SC,F2)])]
V['144']=[T(144),DEL(),SEG(220),gr(220),F2]
V['146']=[T(146),{'scelta':[op('Entrate nella tana',vai(136)),op('Andate via',vai(170))]}]
V['147']=[T(147,0,1),{'scelta':[
 op('Rimettete il carrello sui binari',tiro(['FOR'],8,['Large','Resilience'],[
   ok(2,{'segnalino':'qui'},vai(147)),
   ko(TT('Rimettere il carrello sui binari ha fatto un bel baccano.'),{'segnalino':'qui'},SC,F2)]),senza_segnalino='qui'),
 op('Spingete il carrello verso est',DEL(),SEG(170),gr(170),SC,F2,segnalini_qui=[1,9]),
 op('Andate via',vai(160))]}]
V['149']=[T(149),{'scelta':[
 op('Spingete il carrello verso ovest',DEL(),SEG(190),gr(190),F2,segnalini_qui=[1,9]),
 op('Mettete in atto il piano',vai(141),missione='qui',segnalini_qui=[1,9]),
 op('Andate via',F2)]}]
V['151']=[T(151,0,2),se(['E'],T(151,2,3),non=True),{'segna':'N'},vai(67)]
V['153']=[T(153,0,1),{'scelta':[
 op('Cercate di riposare',{'scavatori':2},{'campo':1},F2),
 op('Scendete lungo il ruscello fin dentro il tunnel',TT('Non c’è nessuna zattera per voi, ma quei carrelli da miniera sembrano promettentemente galleggianti…'),vai(166)),
 op('Andate via',vai(160))]}]
V['157']=[T(157),{'scelta':[
 op('Bevete un po’ di nettare – Il Personaggio scelto scarta una Condizione Ferita. Muovete gli Scavatori.',{'cura_ferita':1},SC,vai(157)),
 op('Esaminate il fiore',vai(162),chiavi=CK('Lifeshaper')),
 op('Andate via',vai(160))]}]
V['160']=[T(160),{'scelta':[op('Arrampicatevi sul fiore',vai(157)),op('Esaminate il ruscello',vai(153)),op('Esaminate i binari',vai(147)),op('Andate via',F2)]}]
V['161']=[T(161),{'scelta':[
 op('Fate saltare il ruscello',tiro(['INT'],10,['Alchemy','Engineering','Fire'],[ok(3,vai(211)),ko(vai(179))]),segno='H'),
 op('Andate via',F2)]}]
V['162']=[T(162),{'effetto':'cura','q':99},{'effetto':'scarta_terrore','q':9},TT('Ogni Personaggio guarisce tutti i PF e il Terrore e ottiene 1 Benedizione Maggiore (non ancora tracciata in questa versione).'),SC,F2]
V['163']=[T(163,0,3),{'missione_via':'qui'},se(['E'],TT('Rumori di trambusto risuonano dalle tane: le bestie sono consapevoli della vostra presenza e non ne sono contente.'),SC,non=True),vai(130)]
V['164']=[T(164),{'scelta':[op('Valutate la possibilità di deviare il corso del ruscello',vai(161)),op('Andate via',F2)]}]
V['165']=[T(165),{'scavatori':2},vai(221)]
V['166']=[T(166),{'scelta':[
 op('Navigate più avanti',vai(174)),
 op('Cercate di fermarvi',tiro(['FOR'],9,['Athletics','Reach','Survival'],[ok('C',gr(210),vai(222)),ko({'perdi_pf':4},vai(174))]))]}]
V['168']=[T(168),{'scavatori':2},vai(71)]
V['169']=[T(169),TT('Il suono dell’organo vi cambia: gli effetti dell’organo non sono ancora tracciati in questa versione.'),{'scavatori':1},vai(221)]
V['170']=[T(170),{'scelta':[
 op('Esplorate le tane',vai(146)),op('Ammirate la cascata',vai(142)),op('Esaminate i binari',vai(139)),
 op('Scendete lungo la parete fino al fondo della caverna',tiro(['AGI'],8,['Stealth','Vigilance'],[
   ok('C',gr(70),SC,F2),ko(ferita(),gr(70),SC,F2)],extra=None)),
 op('Andate via',F2)]}]
def CIA(att,diff,chiavi,**k):
    d={'att':att,'diff':diff,'bonus':[{'q':1,'chiavi':CK(*chiavi)}],'soglia':1}; d.update(k); return {'tiro_ciascuno':d}
V['174']=[T(174),CIA(['FOR'],8,['Athletics','Reach'],ferita=1),gr(180),SC,F2]
V['175']=[T(175),{'segnalino':'qui'},vai(185)]
V['177']=[T(177),{'effetto':'scarta_terrore','q':1},SC,vai(221)]
V['179']=[T(179),{'gruppo':''},vai(71)]
V['180']=[T(180),{'scelta':[
 op('Esaminate il ruscello',vai(189)),
 op('Arrampicatevi usando l’attrezzatura giusta',vai(185),segno='P'),
 op('Arrampicatevi',tiro(['FOR'],10,['Athletics','Pathfinding','Subterranean'],[ok('C',vai(185)),ko(ferita(),SC,F2)])),
 op('Andate via',F2)]}]
V['181']=[T(181),{'effetto':'terrore','q':2},vai(221)]
V['182']=[T(182),SC,vai(221)]
V['184']=[seK(['Fadelands'],vai(227)),T(184),{'scelta':[
 op('Tirate ancora una volta',vai(229)),op('Tirate due volte',vai(238)),op('Tirate tre volte',vai(248)),
 op('Arrampicatevi sulla corda',vai(187)),
 op('Agganciate le casse rimaste',{'segna':'V'},vai(218))]}]
V['185']=[T(185,0,2),{'scelta':[
 op('Decifrate il diario',tiro(['INT'],9,['Arcana','Elder','Lore'],[ok(3,vai(193)),ok(2,vai(197)),ok(1,vai(202)),ko(vai(175))]),senza_segnalino='qui'),
 op('Raccogliete l’attrezzatura',TT('Tra i rifiuti trovate una grossa corda.'),{'segna':'P'},vai(185),senza_segno='P'),
 op('Scendete dalla sporgenza',{'scavatori':2},F2)]}]
V['187']=[se(['V'],vai(214)),T(187),CIA(['FOR'],10,['Athletics','Stealth','Survival'],ferita=1),vai(114)]
V['188']=[T(188),SC,vai(221)]
V['189']=[T(189,0,1),seK(['Artistry','Investigation'],T(189,1,3)),vai(180)]
V['190']=[{'se_missione':'qui','vai':225},T(190),{'scelta':[
 op('Ispezionate la struttura',vai(194),senza_segno='G'),op('Esaminate i cumuli di pietre',vai(199)),
 op('Esaminate i binari',vai(203)),op('Esaminate l’ascensore',vai(206)),op('Ammirate la cascata',vai(215)),op('Andate via',F2)]}]
V['192']=[T(192),vai(208)]
V['193']=[se(['O'],{'segna':'O'},non=True),vai(197)]
V['194']=[T(194,0,1),CIA(['AGI'],8,['Pathfinding','Stealth','Vigilance'],danni=4),se(['O'],vai(219)),T(194,1,2),vai(9194)]
V['9194']=[{'scelta':[
 op('Guardatevi attorno',vai(209)),
 op('Prendete una lanterna',{'oggetto_unico':'Lanterna'},vai(9194)),
 op('Esaminate gli organi',vai(221)),
 op('Salite al primo piano',vai(196)),
 op('Andate via',vai(190))]}]
V['195']=[T(195),{'se_oggetto':'Elmo Nero Danneggiato','vai':9195},{'oggetto_unico':'Elmo Nero Danneggiato'},SC,F2]
V['9195']=[{'brill':1},SC,F2]
V['196']=[se(['K'],TT('Qui non c’è altro da trovare.'),vai(194)),T(196),{'segna':'K'},{'brill':2},vai(194)]
V['197']=[T(197),vai(202)]
V['198']=[T(198),{'perdi_pf_att':7,'meno':'FOR'},{'segna':'H'},SC,vai(222)]
V['199']=[T(199),{'scelta':[
 op('Pregate – Ogni Personaggio con «Chierico» o «Scudo di Luna» perde 1 Terrore. Muovete gli Scavatori.',{'effetto':'scarta_terrore','q':1},SC,F2,senza_segno='I'),
 op('Scavate',vai(223),senza_segno='I'),
 op('Andate via',vai(190))]}]
V['200']=[T(200,0,1),{'scelta':[op('Esaminate la corda e le casse',vai(208)),op('Esaminate la mano',vai(216))]}]
V['201']=[T(201,0,1),se(['D'],vai(195)),T(201,1,2),{'brill':2},SC,F2]
V['202']=[vai(175)]
V['203']=[T(203),{'scelta':[op('Spingete il carrello verso est',DEL(),SEG(110),gr(110),F2,segnalini_qui=[1,9]),op('Andate via',vai(190))]}]
V['204']=[T(204,0,2),{'scelta':[
 op('Tuffatevi',{'segna':'E'},tiro(['FOR','AGI'],9,['Athletics','Resilience'],[ok(3,vai(201)),ko(TT('Il forte tonfo che producete inquieta gli Scavatori.'),SC,F2)])),
 op('Usate lo strumento giusto',tiro(['FOR'],8,['Reach','Rural','Survival'],[ok(2,vai(201)),ko(TT('Il forte tonfo che producete inquieta gli Scavatori.'),SC,F2)]),segno='P'),
 op('Andate via',F2)]}]
V['206']=[T(206),{'scelta':[
 op('Arrampicatevi',tiro(['FOR','AGI'],10,['Athletics','Cityborn','Vigilance'],[ok('C',gr(140),SC),ko(ferita())],diff_se_segno=['P',8])),
 op('Andate via')]},F2]
V['207']=[T(207,0,2),SC,{'segna':'E'},F2]
V['208']=[T(208),{'scelta':[
 op('Chiamate, per vedere se c’è qualcuno lassù',vai(192)),op('Tirate la corda',vai(184)),
 op('Agganciate le casse rimaste',{'segna':'V'},vai(218)),op('Arrampicatevi sulla corda',vai(187))]}]
V['209']=[T(209,0,2),seK(['Investigation','Vigilance'],TT('Gli Scavatori non hanno mai frugato in questo posto; evitano chiaramente tutto ciò che riguarda i minatori.')),seK(['Animal Handling','Rural'],T(209,3,4)),vai(194)]
V['210']=[T(210),{'scelta':[
 op('Salite il pendio fino al ripiano medio',gr(170),F2),op('Salite il pendio fino al fondo della caverna',gr(70),F2),
 op('Seguite il sentiero',gr(190),F2),
 op('Scendete nel tunnel',tiro(['AGI'],10,['Athletics','Pathfinding','Subterranean'],[ok('C',vai(222)),ko(ferita(),vai(222))],diff_se_segno=['P',8]))]}]
V['211']=[T(211),{'segna':'M'},esp(1),vai(64)]
V['212']=[T(212),vai(220)]
V['214']=[T(214),{'scelta':[
 op('Arrivate in cima',vai(103)),
 op('Saltate giù e agganciate le provviste rimaste',tiro(['FOR'],9,['Athletics','Sleight of Hand','Stealth'],[ok(4,vai(114)),ok(2,ferita(),vai(114)),ko(vai(286))]))]}]
V['215']=[T(215),{'segna':'F'},{'scelta':[op('Seguite il sentiero',gr(210),SC,F2),op('Tornate indietro',vai(190))]}]
V['216']=[T(216,0,1),seK(['Medicine'],TT('La mano è ancora tiepida: la persona è morta da non più di qualche ora.')),seK(['Animal Handling','Survival'],T(216,2,3)),vai(218)]
V['217']=[T(217),ter(),vai(220)]
V['218']=[T(218),{'scelta':[op('Tirate la corda con furia',vai(248)),op('Arrampicatevi sulla corda',vai(187))]}]
V['219']=[T(219,0,1),{'scelta':[
 op('Guardatevi attorno',vai(209)),
 op('Prendete una lanterna',{'oggetto_unico':'Lanterna'},vai(219)),
 op('Esaminate gli organi',vai(221)),
 op('Fate crollare la struttura',tiro(['INT'],11,['Arcana','Engineering'],[ok(3,TT('L’avamposto crolla, seppellendo tutto ciò che contiene, compresi gli organi che sembrano turbare tanto gli Scavatori.'),{'segna':'G'},SC,F2),ko(vai(168))],diff_se_segno=['H',7])),
 op('Salite al primo piano',vai(196)),
 op('Andate via',F2)]}]
V['220']=[T(220),{'scelta':[
 op('Remate fino al centro del lago',vai(204),segnalini_qui=[1,9]),
 op('Guardate l’acqua',tiro(['INT'],11,['Arcana','Fadelands','Investigation'],[ok(1,vai(212)),ko(vai(217))])),
 op('Fate un bagno',vai(207)),
 op('Andate via',F2)]}]
V['221']=[T(221),{'scelta':[
 op('Suonate un canto di ringraziamento',vai(188),chiavi=CK('Clergy','Lore','Performer')),
 op('Suonate una canzone sconcia dwergen',vai(182),chiavi=CK('Dwerg','Intimidation','Performer')),
 op('Suonate una marcia militare',vai(177),chiavi=CK('Leadership','Performer')),
 op('Suonate una ninna nanna',vai(181),chiavi=CK('Animal Handling','Charm','Performer')),
 op('Improvvisate',vai(169)),
 op('Suonate suoni a caso',vai(165)),
 op('Andate via',F2)]}]
V['222']=[T(222),{'scelta':[
 op('Controllate i barili',tiro(['INT'],8,['Alchemy','Engineering','Subterranean'],[ok(2,vai(231)),ko(vai(198))]),senza_segno='H'),
 op('Salite lungo il pozzo',vai(210),segno='P'),
 op('Scendete il ruscello in zattera',vai(174))]}]
V['223']=[T(223),{'oggetto_unico':'Elmo da Minatore'},{'segna':'I'},SC,F2]
V['225']=[T(225),{'missione_via':'qui'},{'missione':N(110)},TT('Nuova pista: accelerando un carrello da miniera dalla zona con il segnalino Missione, dovreste raggiungere l’uscita della caverna, visibile sul ripiano più alto.'),vai(190)]
V['227']=[T(227),{'scelta':[
 op('Agganciate le casse rimaste e tirate due volte',{'segna':'V'},vai(238)),
 op('Tirate tre volte',vai(248)),op('Arrampicatevi sulla corda',vai(187))]}]
V['229']=[T(229),vai(218)]
V['231']=[T(231),{'segna':'H'},SC,vai(222)]
V['238']=[se(['V'],vai(214),non=True),T(238),{'perdi_pf_att':6,'meno':'AGI'},vai(114)]
V['248']=[se(['V'],vai(114)),T(248),vai(103)]
V['135']=[T(135,0,1),tiro(['INT'],10,['Deception','Investigation'],[ok(1,vai(158)),ko(TT('Non notate nulla.'),SC,F2)])]
V['158']=[T(158),{'segna':'F'},vai(142)]
V['83']=[T(83),{'combatti':{'foglio':103,'vittoria':66,'sconfitta':228,'rumore':True}}]
V['150']=[T(150,0,1),vai(85)]
def FINE_SC(): return [{'effetto':'esp','q':1},{'segna':'Q'},{'segnalini_via_qui':1}]
V['66']=[T(66),esp(1),{'segna':'Q'},{'oggetto_unico':'Ghette del Cacciatore di Scavatori'},{'brill':2},{'gruppo_ripristina':1},{'se_senza_gruppo':79},{'pericolo_zero':1},F2]
V['84']=[T(84),esp(1),{'segna':'Q'},{'gruppo_ripristina':1},{'se_senza_gruppo':79},{'pericolo_zero':1},F2]
V['87']=[T(87),esp(1),{'segna':'Q'},{'gruppo_ripristina':1},{'se_senza_gruppo':79},{'pericolo_zero':1},F2]
V['89']=[T(89),{'segna':'O'},{'combatti':{'foglio':103,'vittoria':66,'sconfitta':228,'rumore':True}}]
V['228']=[T(228),{'gruppo_ripristina':1},vai(64)]
V['85']=[T(85),esp(1),{'togli_segni':['A','B','C','D','E','F','H','I','J','L','N','O','P','Q','W']},{'campo':1},{'t':['Congratulazioni! Avete completato l’Atto 1 del Capitolo I di Ashes of Heavens. L’Atto 2 non è ancora disponibile in questa versione.']},{'fine':1}]
V['93']=[T(93),vai(85)];V['108']=[T(108),vai(85)];V['120']=[T(120),vai(85)];V['125']=[T(125),vai(85)]
json.dump(V,open(f'{base}/data/aoh1.json','w'),ensure_ascii=False,indent=0)
print(len(V),'voci')
