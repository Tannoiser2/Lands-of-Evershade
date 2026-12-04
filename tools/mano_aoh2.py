# Ashes of Heavens, Atto 2: costruisce data/aoh2.json. Testo italiano scritto qui a mano dalla fonte inglese (tools/libro/voci_aoh.json).
import json,os,sys
sys.path.insert(0,os.path.dirname(__file__))
from glossario import CHIAVI
base=os.path.join(os.path.dirname(__file__),'..')
def CK(*ks): return [CHIAVI.get(k,k) for k in ks]
def T(*ps): return {'t':list(ps)}
def vai(n): return {'vai':n}
def se(segni,*passi,non=False):
    d={'se_segno':list(segni),'passi':list(passi)}
    if non: d['non']=1
    return d
def seK(chiavi,*passi): return {'se_chiave':CK(*chiavi),'passi':list(passi)}
def esp(q): return {'effetto':'esp','q':q}
def ter(q=1): return {'effetto':'terrore','q':q}
def ok(m,*passi): return {'min':m,'passi':list(passi)}
def ko(*passi): return {'ko':1,'passi':list(passi)}
def op(e,*passi,**rich):
    o={'e':e,'passi':list(passi)}
    if rich: o['rich']=rich
    return o
def tiro(att,diff,chiavi,esiti,**altro):
    b=[{'q':1,'chiavi':CK(*chiavi)}] if chiavi else []
    t={'att':att,'diff':diff,'bonus':b,'esiti':esiti}; t.update(altro); return {'tiro':t}
def segna(x): return {'segna':x}
def F4(): return {'foglio':104}
def SOLE(n=1): return {'sole104':n}
APPR='L’Accesso'; BAZ='Bazar del Relitto Solare'
V={}
# ---------- Viaggio della carovana ----------
V['133']=[se(['V'],vai(131)),seK(['Ice','Ghiaccio'],vai(95)),vai(104)]
V['95']=[T('Al calare del buio la piccola carovana si mette in marcia verso l’Avamposto del Pellicano. Alcuni animali e alcune persone, sfiniti dal caldo, dalla sete e dalla fame, faticano a tenere il passo.',
 'Fate del vostro meglio per rinfrescare e confortare i viaggiatori più provati con i vostri poteri elementali. In questa parte del mondo anche un soffio di freddo e di umidità è un piccolo miracolo. Nivril è colpita, e le vostre cure sembrano aver evitato una brutta lite, almeno per ora.'),vai(131)]
V['104']=[T('Al calare del buio la piccola carovana si mette in marcia verso l’Avamposto del Pellicano. Alcuni animali e alcune persone, sfiniti dal caldo, dalla sete e dalla fame, faticano a tenere il passo.',
 'Presto scoppia una discussione accesa: alcuni vogliono usare la notte per cercare altre fonti d’acqua. Nivril insiste che il pozzo era l’unica fonte nei dintorni e che cercare è una perdita di tempo, e il tempo potrebbe costare caro. Un solo giorno di ritardo nel raggiungere l’avamposto potrebbe costare altre vite.',
 'La tensione sale. Qualcuno porta la mano all’arma. Un ammutinamento sembra imminente!'),{'scelta':[
 op('Intervenite e cercate di convincere i ribelli a seguire il consiglio di Nivril – Sono agitati e pericolosi, ma tenere unita la carovana può giovare alla vostra sicurezza.',
  tiro(['CAR'],10,['Diplomacy','Fadelands','Intimidation','Leadership'],[ok('C',vai(101)),ko(vai(106))])),
 op('Intervenite e cercate di convincere Nivril a lasciar andare i ribelli per conto loro – Dividere la carovana può essere meglio del sangue versato, anche se il vostro gruppo diventerà una preda più facile.',
  tiro(['CAR'],8,['Diplomacy','Fadelands','Intimidation','Leadership'],[ok('C',vai(86)),ko(vai(96))])),
 op('Restate in disparte e non vi immischiate',vai(113))]}]
V['86']=[T('Caleb vi sta accanto, deciso ad aiutare Nivril in cambio di averlo salvato dal sole. Il vostro intervento riesce! Nivril ascolta le vostre ragioni e lascia andare i ribelli.'),segna('U'),vai(173)]
V['96']=[T('Il vostro intervento fallisce! Scoppia una rissa furiosa tra Nivril, i suoi fedeli e un gruppo di ammutinati. Vi trovate in mezzo. Anche Caleb, che si getta a difendere Nivril con il proprio corpo, disperato di ripagarla per averlo salvato.',
 'Quando la polvere si posa, gli ammutinati se ne vanno, indebolendo la carovana.'),segna('U'),{'perdi_pf_att':5,'meno':'FOR'},ter(),vai(173)]
V['101']=[T('Caleb si unisce a voi e difende Nivril con ardore, per gratitudine di essere stato salvato. Il vostro intervento è efficace. I ribelli si lasciano convincere dalle vostre ragioni e decidono di restare con la carovana. Nivril ve ne è molto grata!'),vai(173)]
V['106']=[T('La discussione degenera in rissa. Caleb si schiera con voi e protegge Nivril dagli ammutinati con il proprio corpo.',
 'Dopo un duro scontro, una parte della carovana si separa, decisa a tentare la fortuna da sola.'),segna('U'),{'perdi_pf_att':5,'meno':'FOR'},ter(),vai(173)]
V['113']=[T('Gli ammutinati attaccano Nivril. Caleb si getta in mezzo e la protegge con il proprio corpo, disperato di ripagarla per averlo salvato.',
 'Dopo un’accesa discussione, gli ammutinati se ne vanno, lasciando la carovana più debole.'),segna('U'),vai(173)]
V['131']=[T('La prima notte di viaggio passa tranquilla. Il gruppo avanza con nuovo vigore. I mormorii ribelli di alcuni membri della carovana sono stati zittiti, almeno per ora, dall’acqua e dalle provviste raccolte con il vostro aiuto.',
 'Per questo Nivril è decisa a percorrere più strada possibile al riparo dell’oscurità. All’alba, stanca, rischia di cadere in una fossa di scavatori. Caleb scatta e la salva prima che possiate reagire. Nivril lo ringrazia, e lui arrossisce dicendo che è il suo modo di ripagarla per averlo tirato fuori dal sole aperto.'),vai(173)]
V['173']=[T('Passate il giorno in un’altra conca trovata da Nivril, mentre il Sole Infranto scioglie in silenzio il mondo attorno a voi.',
 'Al calare della notte, mentre il gruppo si prepara a ripartire, Nivril viene a vedere come state. Parlate brevemente dei vostri ricordi confusi e di ciò che Caleb vi ha raccontato finora. È preoccupata dal continuo riferimento a un elmo nero.',
 '«L’Elmo Nero è il marchio di Drughan Elmonero», dice, «il mercenario più spietato di questa parte delle Fadelands. I suoi uomini portano quel simbolo. Non li ho mai incontrati, ma ne ho sentite di cotte e di crude su quella banda.»',
 'Durante la conversazione non potete fare a meno di notare Caleb che lancia occhiate a Nivril. Quando lei torna ai suoi doveri, il ragazzo si avvicina e dice:',
 '«Sapete che mi ha tirato fuori lei stessa dal sole aperto? Mi hanno detto che quando mi hanno visto steso allo scoperto nessun altro voleva andare. Non sarei qui oggi se lei non avesse corso il rischio. Vorrei davvero ripagare la sua gentilezza in qualche modo. Ma… ho pochissima esperienza in queste cose. Voi cosa fareste al mio posto?»'),{'scelta':[
 op('Aiutatelo a creare un bel regalo per Nivril – Con i beni e i materiali delle persone della carovana dovreste riuscire a fare qualcosa di carino. E Caleb è disposto a coprire tutte le spese.',
  tiro(['AGI'],8,['Alchemy','Artistry','Cityborn','Engineering'],[ok('C+2',vai(128)),ok('C',vai(134)),ko(vai(145))])),
 op('Aiutatelo a comporre una bella lettera per Nivril – Un biglietto di ringraziamento ben scritto, con una punta di romanticismo, potrebbe essere proprio ciò che serve a Caleb. Il trucco è non esagerare.',
  tiro(['INT'],8,['Elder','Lore','Noble','Performer'],[ok('C+2',vai(128)),ok('C',vai(134)),ko(vai(145))])),
 op('Rifiutate di aiutarlo – Non avete né tempo né energie per simili futilità!',vai(150))]}]
V['134']=[T('I vostri sforzi hanno successo. Nivril sembra piacevolmente sorpresa: nessuno l’aveva mai trattata così. Anche Caleb è grato. Più tardi vedete i due parlare a lungo ai margini del campo, sotto il cielo stellato. Non sapete di cosa, ma Caleb torna da voi con uno strano luccichio negli occhi.'),segna('R'),vai(150)]
V['145']=[T('Nivril scherza con tono giocoso sulla catastrofe che le presentate, ma sembra apprezzare lo sforzo.',
 'Quando se ne va ai suoi doveri, Caleb dice:','«Be’, poteva andare molto peggio. È davvero straordinaria, vero?»'),ter(),vai(150)]
V['148']=[T('Mentre vi avvicinate alla meta, la tensione nell’aria diventa quasi palpabile.',
 '«Stiamo lasciando il territorio degli scavatori e dei Faderay», dice Nivril chinandosi verso di voi. «Ma le terre attorno all’Avamposto del Pellicano sono la caccia di altri predatori, più pericolosi. E si nutrono di gruppi piccoli come il nostro.» Poco dopo una banda di banditi cenciosi e affamati esce dall’ombra delle rocce vicine e si lancia contro di voi. Hanno gli occhi folli di disperazione, i capelli sbiancati dal troppo tempo passato nelle Fadelands.'),
 {'se_oggetto':'Elmo Nero Danneggiato','vai':176},
 T('La carovana si ferma e organizza in fretta la difesa. Caleb corre in prima fila, con la determinazione dipinta sul volto. Nivril stringe il bastone, lo sguardo concentrato e pronto.',
 'Segue un combattimento disperato tra le bianche nubi di polvere sollevate dai piedi dei combattenti. Con vostra sorpresa notate che Caleb è un combattente eccezionale per la sua età.',
 'I banditi si accorgono presto di essere in svantaggio e si ritirano dopo un po’. Nivril espira a fondo, il sollievo negli occhi. Caleb vi dà una pacca sulla spalla, riconoscendo in silenzio la vittoria condivisa.'),{'perdi_pf_att':5,'meno':'FOR'},ter(),vai(155)]
V['176']=[T('Mentre i banditi si avvicinano vi viene un’idea. Se l’elmo nero apparteneva a un mercenario famigerato, forse questi banditi lo riconosceranno? Indossate l’elmo e vi fate incontro. Sconvolti dalla vostra vista, si fermano a distanza di sicurezza, confabulano e battono in ritirata.',
 'Vi voltate verso Caleb e vedete un brivido percorrerlo.','«Vi prego. Toglietevelo», dice.','Quando lo fate, è visibilmente sollevato.',
 '«La vista di quell’affare risveglia ricordi terribili. Non riesco ancora a dargli un senso, ma non voglio rivederlo mai più.»'),esp(1),vai(155)]
V['155']=[T('Poco prima dell’alba la Distesa del Relitto Solare si apre finalmente davanti a voi: un’enorme pianura costellata di crateri e di rocce cadute dal Regno Superiore, la dimora degli dèi un tempo visibile a occhio nudo come un alone dorato attorno al sole. Nel mezzo si erge una statua colossale, storta e senza testa: il dio pellicano Peliago, che stende le ali su una piccola città fortificata. E accanto alla città vedete un cumulo scintillante di rocce e di architetture dorate in frantumi. Filone Madre! Il più grande frammento noto del Regno Superiore caduto sulla terra.',
 'Avvicinandovi all’ingresso notate molte guardie dal volto torvo con i simboli della Gilda degli Scavi. In alto volteggia un Faderay addestrato e armato. Qui, finalmente, siete al sicuro dai banditi.',
 'Proprio davanti alla porta Nivril si volta per ringraziarvi dell’aiuto durante il viaggio.'),se(['U'],vai(154)),vai(152)]
V['152']=[T('«Grazie a voi siamo riusciti a portare tutti qui sani e salvi. Non avrei mai creduto possibile», dice Nivril, e la sua gratitudine prende la forma di una pesante borsa di monete che vi preme in mano.',
 'Sospettate che sia buona parte della sua stessa paga.'),{'brill':6},vai(156)]
V['154']=[T('Nivril conta con cura la ricompensa promessa. Esita un attimo, poi aggiunge una moneta in più.'),{'brill':3},vai(156)]
V['156']=[se(['R'],se(['S'],se(['U'],vai(178),non=True))),
 T('Mentre state per separarvi, Nivril vi mette in guardia.',
 '«Questa città ospita molti che si approfittano di chi cerca brill, di minatori e viaggiatori. E la Gilda degli Scavi, guidata dalla gildamistress Crisandra, impone regole severe. Ogni notte c’è il coprifuoco: chi non è membro della gilda o non ha un permesso di lavoro rilasciato dalla gilda deve lasciare la città. Non fatevi cogliere dalle guardie per strada dopo il calar della notte!»',
 'Guardate l’ingresso della città, ora aperto. Il sole sta già sorgendo dietro la statua di Peliago, la cui ombra ora vi protegge dai raggi. Se pensate di visitare il mercato per procurarvi provviste o informarvi sugli aggressori, è meglio farlo presto.',
 'Infine è ora di salutarsi. Caleb, spostando il peso da un piede all’altro, annuncia i suoi piani. Ha deciso di restare nelle Fadelands con Nivril. Lei gli ha offerto un posto nel suo piccolo alloggio nel quartiere di Ala Destra.',
 '«Venite a trovarmi quando volete», dice stringendovi la mano. Subito dopo vi ritrovate soli davanti alla porta della città.',
 '*Nuova Pista:* potete far visita a Caleb in qualsiasi momento, a casa sua in Ala Destra.'),vai(183)]
V['178']=[T('Dopo tutto, è il momento di salutarsi. Caleb e Nivril vengono da voi mano nella mano e, un po’ nervosi, rivelano i loro piani. Anche in questo breve viaggio sono diventati molto vicini. Tanto che Nivril ha offerto a Caleb un posto nel suo accogliente alloggio nel quartiere di Ala Destra. Hanno anche intenzione di sposarsi e inizieranno subito a preparare le nozze. Siete invitati a far loro visita ogni volta che potete. Subito dopo si allontanano e vi ritrovate soli davanti alla porta della città, a riflettere sul prossimo passo di questo viaggio in continua evoluzione.',
 '*Nuova Pista:* potete far visita a Caleb e Nivril in qualsiasi momento, a casa loro in Ala Destra.'),vai(183)]
V['183']=[T('Guardando lo strano insediamento capite che dovete agire in fretta, sia che intendiate tornare a Evershade sia che vogliate dare la caccia agli aggressori che hanno derubato la vostra spedizione. Con il tempo i ladri venderanno probabilmente il bottino e, come ha detto Nivril, gli stranieri non sono accolti calorosamente. Fermarsi più di qualche giorno potrebbe attirare attenzioni indesiderate di guardie o gilda.',
 '*Nuovo Obiettivo:* scoprite se gli uomini che vi hanno derubato frequentavano il bazar OPPURE preparatevi lì per un viaggio di ritorno a mani vuote.',
 '*Nota:* dopo il tramonto scatta il coprifuoco. Chi non è membro della Gilda degli Scavi, o non ha un permesso di lavoro rilasciato dalla gilda, sarà allontanato dall’avamposto.'),
 {'setup104':{'gruppo':APPR,'missioni':[BAZ],'giorni':7,'sole':0}},F4()]

# ---------- Foglio 4: Avamposto del Pellicano (giorno) ----------
def NEG(tipo,prezzo): return {'negozio':{'estrai':[['C',tipo]],'prezzo':prezzo}}
V['150']=[T('La terza notte del viaggio è silenziosa. Le provviste si sono ridotte a nulla. Ogni membro rimasto della carovana comprende la posta in gioco. Dovete raggiungere presto l’avamposto!',
 'Quando sorge la luna, che getta un pallido bagliore sul fantasma bianco del paesaggio, Nivril esplora in avanti con ancora più cautela. Dai sussurri degli altri viaggiatori capite che state per entrare in zone frequentate dai banditi.'),se(['U'],vai(148)),vai(155)]
V['230']=[T('Di giorno l’accesso alla città è inondato dalla piena luce del sole. Una manciata di viaggiatori in ritardo si aggrappa all’argine di terra, che offre appena l’ombra sufficiente per percorrere in sicurezza l’ultimo tratto della strada. Esplorare ora le aree esterne sarebbe estremamente pericoloso. Meglio aspettare la notte!'),{'scelta':[
 op('Unitevi a un piccolo gruppo di candidati in attesa della prova d’ammissione alla gilda – Scartate il Foglio attuale con tutti i segnalini e i modelli.',{'scheda':0},vai(305),segno='D',senza_segno='T'),
 op('Unitevi a un gruppo di candidati in attesa della prova di assunzione come minatori – Scartate il Foglio attuale con tutti i segnalini e i modelli.',{'scheda':0},vai(308),segno='E',senza_segno='P'),
 op('Aspettate la notte – Spostate il segnalino della traccia del Sole all’ultima casella.',{'sole104_ultimo':1},vai(275)),
 op('Andate via',F4())]}]
V['245']=[T('Il Sole Infranto brucia le pianure attorno all’Avamposto del Pellicano, dette Distesa del Relitto Solare. Di giorno questa landa bianca e accecante è priva di vita. Strisciate lungo una stretta fascia d’ombra accanto alle mura. In lontananza luoghi intriganti vi chiamano, ma capite che di giorno non c’è modo di raggiungerli. Dovrete tornare di notte.'),F4()]
V['240']=[{'se_sole104':[6,[se(['P','T'],vai(277),non=True)]]},T('Il Bazar del Relitto Solare è il punto in cui convergono tutte le vie principali dell’Avamposto del Pellicano. Di giorno, quando lavorare nei campi e tra le rovine vicine è impossibile, è così affollato che si riesce a stento a farsi largo tra i vicoli stretti, con una mano sulla borsa.',
 'Oltre a innumerevoli bancarelle, grandi e piccole, vedete un negozio gestito da uno shrewick dal naso calvo le cui grida risuonano per tutto il mercato.'),{'scelta':[
 op('Girate per il mercato in cerca di qualcosa di interessante – Ora potete andare dove volete! La traccia del Sole avanza di 1.',SOLE(),vai(252),segno_o=['P','T']),
 op('Cercate informazioni sugli aggressori – Richiede un modello Missione in questo spazio.',vai(235),missione='qui'),
 op('Comprate provviste per il viaggio di ritorno a Evershade – Richiede un modello Missione in questo spazio.',vai(224),missione='qui'),
 op('Avvicinatevi allo shrewick che grida',vai(75)),
 op('Cercate armature – La traccia del Sole avanza di 1. Scegliete il tipo (Testa, Torso o Piedi): pescate un Oggetto a caso e potete comprarlo per 5 brill. Poi tornate all’inizio della voce.',SOLE(),{'scelta':[op('Testa',NEG('Testa',5),vai(240)),op('Torso',NEG('Torso',5),vai(240)),op('Piedi',NEG('Piedi',5),vai(240))]}),
 op('Cercate armi – La traccia del Sole avanza di 1. Pescate un Oggetto a caso: potete comprarlo per 6 brill. Poi tornate all’inizio della voce.',SOLE(),NEG('Mano',6),vai(240)),
 op('Cercate piccoli oggetti – La traccia del Sole avanza di 1. Pescate un Oggetto a caso: potete comprarlo per 4 brill. Poi tornate all’inizio della voce.',SOLE(),NEG('Piccolo',4),vai(240)),
 op('Andate via',F4())]}]
GORMIR_FINE=[{'scelta':[op('Accusate Gormir di imbrogliare',vai(167)),op('Guardate altra merce',vai(75)),op('Andate via',F4())]}]
V['75']=[T('«Meravigliosi cimeli! Oggetti di potere! Qualcosa per ogni viaggiatore.»',
 'Uno shrewick dal muso stranamente calvo fa del suo meglio per rifilare la merce a ogni viandante di passaggio. La maggior parte lo ignora del tutto. Quando vi nota, gli occhi gli brillano più forte.',
 '«Benvenuti, benvenuti, amici. Siete nuovi, vero? Be’, se chiedete in giro, ogni veterano della Distesa vi dirà che non c’è posto migliore per prepararsi del piccolo negozio di Gormir! Guardate voi stessi! Ho merce INDISPENSABILE per chiunque si avventuri oltre questo avamposto.»'),{'scelta':[
 op('Comprate il «Braccialetto Rilevasole» (pagate 1 brill) – Un semplice filo di perline lucenti.',vai(172),paga=1),
 op('Comprate il «Repellente per Scavatori ACME» (pagate 1 brill) – Una boccetta di liquido brunastro.',vai(78),paga=1),
 op('Comprate il «Talismano Salvavita» (pagate 1 brill) – Una moneta antica e strana a forma di uccello, troppo grande per una mano umana, trasformata in collana e adorna di piume colorate.',vai(69),paga=1),
 op('Andate via',vai(240))]}]
V['69']=[T('Gormir vi porge con cura il talismano. Sembra ricavato da un’antica moneta con il segno di un uccello.',
 '«Bella scelta! Questo ciondolo vi salverà la vita! Potreste nemmeno accorgervi di quando farà il suo dovere, proteggendovi da un’imboscata che altrimenti vi ucciderebbe o da una trappola che scomparirà sotto i vostri piedi grazie al suo potere. E se non funziona come promesso, riportatemelo DI PERSONA e sarete risarciti.»',
 'Sospirate. Questa roba non vale niente… o forse sì?'),{'oggetto_unico':'Talismano Salvavita'}]+GORMIR_FINE
V['78']=[T('Gormir vi porge con cura la boccetta.',
 '«Vedo che siete un vero viaggiatore, che sa quanto possano essere pericolosi gli scavatori che vagano per le Fadelands. Be’, non dovete più preoccuparvene, no? Le istruzioni sono qui, sul fondo della boccetta.»',
 'Leggete le scritte minuscole. Il «repellente» va spruzzato attorno a voi mentre state su roccia solida o su un grosso masso, e funziona finché non vi muovete. Non funziona su sabbia, ghiaia, terreno sciolto, limo…','Sospirate. Questa roba non vale niente.'),{'oggetto_unico':'Repellente per Scavatori ACME'}]+GORMIR_FINE
V['172']=[T('Gormir vi porge con cura il braccialetto.',
 '«Bella scelta! Questo gioiellino vi avviserà ogni volta che entrate nel sole mortale delle Fadelands! Le perline brillano forte quando sono esposte alla luce diretta del sole…»',
 'Sospirate. Questa roba non vale niente.'),{'oggetto_unico':'Braccialetto Rilevasole'}]+GORMIR_FINE
V['167']=[T('Lo shrewick arriccia comicamente il naso calvo.',
 '«Osate accusare il povero Gormir di mentire? Scandaloso! Gormir è un mercante rispettato e autorizzato! E l’oggetto che avete comprato funziona esattamente come promesso, se usato secondo le istruzioni. Ora sparite! Prima che chiami le guardie per diffamazione di un onesto shrewick!»'),vai(240)]
V['336']=[{'se_sole104':[6,[vai(277)]]},T('Purtroppo questa zona sembra off-limits a chi non è un lavoratore registrato o un membro della Gilda degli Scavi. Le guardie sorvegliano ogni vostro passo e la maggior parte della gente vi tratta da straniero.',
 '*Nota:* potrete tornare in quest’area ed esplorarne le storie negli Atti successivi, dopo aver ottenuto il permesso di lavoro o l’iscrizione alla Gilda degli Scavi.'),F4()]
SENZA_PASS=lambda: se(['P','T'],vai(336),non=True)
V['250']=[{'se_sole104':[6,[se(['P','T'],vai(277),non=True)]]},
 T('Il Becco Assetato, comodamente situato appena oltre la porta della città, è pieno di locande e taverne pronte a servire i viaggiatori assetati che giungono all’Avamposto del Pellicano dalle sabbie roventi della Distesa del Relitto Solare. Le taverne più in vista circondano l’enorme testa di uccello caduta dalla statua di Peliago: il suo becco spalancato ha dato il nome alla zona.',
 'Il quartiere brulica di visitatori e di abitanti, tutti tenuti d’occhio dalle numerose guardie della Gilda degli Scavi.'),{'scelta':[
 op('Fate visita a Logbor',vai(254),segno='C',senza_segno=['D','E']),
 op('Cercate un gruppo di cacciatori di brill',vai(251),segno='J',senza_segno='K'),
 op('Rilassatevi in una taverna (pagate 1 brill) – La traccia del Sole avanza di 1.',SOLE(),vai(246),paga=1),
 op('Prendete una stanza e riposate (pagate 2 brill) – La traccia del Sole avanza di 3. Fate l’Accampamento. Poi tornate all’inizio della voce.',SOLE(3),{'campo':1},vai(250),paga=2),
 op('Chiedete di persone con il simbolo dell’elmo nero – Se sono passate di qui, qualcuno alla porta o nelle taverne potrebbe ricordarle.',vai(253)),
 op('Andate via',F4())]}]
V['253']=[T('Tutti quelli a cui chiedete delle persone con il simbolo dell’elmo nero cambiano subito argomento o si allontanano in fretta. Non è una conversazione che qualcuno voglia fare in pubblico. Forse una delle tante taverne vicino alla porta ha qualche voce da ascoltare?'),vai(250)]
V['246']=[T('Passate qualche ora rilassante in una delle taverne stracolme del Becco Assetato. La gente del posto parla soprattutto di cose che già sapete: spedizioni di cacciatori di tesori nella Distesa del Relitto Solare, i quartieri della città e i loro mali, il fastidio del coprifuoco.',
 'Gli altri argomenti, quelli non destinati alle orecchie dei forestieri, si discutono in angoli appartati e a bassa voce. Se volete saperne di più dovrete origliare, un’idea piuttosto rischiosa anche mescolandosi alla folla.'),
 {'effetto':'scarta_terrore','q':1},{'effetto':'cura','q':99},{'scelta':[
 op('Origliate le varie conversazioni',tiro(['AGI'],9,['Cityborn','Deception','Investigation','Stealth'],[ok('5',vai(234)),ok('3',vai(236)),ok('1',vai(242)),ko(vai(249))])),
 op('Andate via',F4())]}]
V['251']=[T('Trovate l’ex ciurma del dwerg nella taverna più economica e squallida del Becco. I cacciatori di brill sono brilli e pronti a deridere il loro ex capo, ma quando capiscono che fate sul serio riguardo alla spedizione, l’espressione sui loro volti si fa cupa. «Non conta quello che quel vecchio taccagno pensa che ci sia là fuori, ma quello che SAPPIAMO che c’è», dice infine uno di loro. «Vedete, alcuni scavatori sono usciti e non sono più tornati. Qualcosa li ha presi. Il vecchio Bosen l’ha visto! E potete fidarvi di Bosen: è il miglior cercatore di tesori che esista. Uno spettro, ha detto! Un fantasma furioso uscito dalle rovine. Cose così sono già capitate!»',
 'Si vede che non è una scusa: quelle persone sono davvero terrorizzate. Non torneranno al lavoro finché questo «spettro» si aggirerà per le Sabbie Dorate. Tutto ciò che potete chiedere è dove trovare l’uomo che hanno nominato.',
 'Indicano quello che credevate un mucchio di stracci in un angolo. È Bosen, addormentato, ubriaco fradicio. Scuotete il braccio dell’algrim per svegliarlo e gli chiedete cosa ha visto l’altra notte.',
 '«Un’o-ombra nel buio… Ombra tra le stelle…» mormora. «URLA! Terribili urla che venivano dall’alto…» Mentre Bosen comincia a piangere, capite che mettere insieme la sua storia sarà una sfida, che forse richiede un approccio particolare.'),{'scelta':[
 op('Bevete con lui e date un senso ai suoi vaneggiamenti – La traccia del Sole avanza di 1.',SOLE(),tiro(['FOR'],10,['Bolgrim','Dwerg','Investigation','Resilience','Vigilance'],[ok('C',vai(296)),ko(T('Vi state ubriacando quanto lui! Il Personaggio che tira sposta una delle sue carte Azione dalla Barra Rapida alla Tasca.'),{'ancora':'scelta'})])),
 op('Andate via',F4())]}]
V['252']=[se(['A','B'],T('Non trovate nulla di interessante.'),vai(240)),
 T('Mentre girate per il bazar, un carro dall’aspetto singolare attira la vostra attenzione: è corazzato e completamente chiuso, con strette feritoie al posto dei finestrini. Sosta vicino ad altri carri, pronto a lasciare presto la città in un’altra carovana diretta a Evershade. Quello che vi blocca è un improvviso formicolio nelle vene. Il vostro Divinum sembra reagire al carro. E quello che avete appena intravisto oltre una feritoia era un lembo di pelle pallida? Un blank, forse? Ma perché tenerli chiusi così?',
 'Sentite l’attrazione verso il carro, ma un gruppo di furfanti armati di balestre lo sorveglia. Un attacco diretto e immotivato davanti a tanto pubblico, molti dei quali guardie cittadine, sarebbe un vero suicidio.'),{'scelta':[
 op('Avvicinatevi furtivamente al carro',tiro(['AGI'],8,['Deception','Sleight of Hand','Stealth','Subterfuge'],[ok('C',vai(233)),ko(vai(367))])),
 op('Andate via',vai(240))]}]
V['254']=[T('Trovate Logbor nel suo ufficio, una minuscola stanza sul retro della taverna. È stipata di pile di pergamene e di cimeli di gusto sfarzoso. Logbor ascolta la vostra richiesta senza nemmeno staccare gli occhi da un massiccio registro, indifferente a ogni argomento.',
 '«Se non riescono a guadagnare abbastanza per mantenersi», dice infine, «non sono altro che un peso in più per noi che lavoriamo duro. L’Avamposto del Pellicano non può permettersi scrocconi. Devono andarsene… o morire.»',
 'Logbor alza lo sguardo dalle carte e vi osserva a lungo. Poi allunga il braccio sulla scrivania e posa davanti a voi una piccola borsa di cuoio. Il contenuto tintinna piacevolmente.',
 '«Ma voi non mi sembrate uno scroccone. Sono sicuro che avete questioni più importanti di cui occuparvi, come me. Quindi… finché vi concentrate sul vostro lavoro e non vi immischiate nel mio… siete benvenuti a entrare nei Campi dei Pozzi come vi pare. Ora i miei vi accompagneranno fuori.»',
 'Cosa verrà dopo, vi chiedete: una tassa sull’ombra o sull’aria fresca? Ma tacete: è meglio non dare idee a quest’uomo. Intanto, sulla porta dell’ufficio è comparsa una «scorta» piuttosto numerosa. Che fare?'),{'scelta':[
 op('Dite a Logbor che ha dimenticato i volti dei suoi avi – I bolgrim riservano questo insulto a chi si allontana troppo dalle vie del suo popolo.',vai(257),chiavi=CK('Bolgrim')),
 op('Prendete i soldi di Logbor – Ottenete 4 brill. Segnate E.',{'brill':4},segna('E'),F4()),
 op('Minacciate Logbor di violenza se non lascia in pace i Campi dei Pozzi',vai(256)),
 op('Andate via',F4())]}]
V['256']=[se(['A'],se(['B'],vai(301))),T('Prima ancora che finiate la frase, la gente di Logbor porta la mano alle armi. Sembra che una minaccia diretta fosse proprio ciò che il bolgrim aspettava.',
 'Una scusa giustificata: la legittima difesa.'),vai(267)]
V['257']=[T('Appena sente l’imprecazione, Logbor si irrigidisce da capo a piedi. Per un momento avete la sensazione che chiami le guardie all’attacco. Ma alla fine abbassa il capo, sopraffatto dai ricordi. «Avete ragione, fratello. In questa tana di umani avidi ho dimenticato la mia strada. Vi prego, incontratemi ai Campi dei Pozzi di notte, e lasciate che mi faccia perdonare.»',
 'Annuite e uscite.'),{'togli_segno':'C'},segna('D'),F4()]
V['255']=[T('Quando entrate nell’ufficio, l’annoiato impiegato è visibilmente sorpreso. Presto la sorpresa si trasforma in aperta derisione. Venite a sapere che la gilda è nata quando un gruppo di potenti che sfruttavano la Distesa del Relitto Solare si alleò per bloccare nuovi concorrenti.',
 '«Non si può semplicemente “entrare” nella Gilda degli Scavi», dice l’uomo. «Anche se poteste permettervi la quota d’iscrizione, e ne dubito, il numero di posti nella gilda è fisso. La maggior parte dei membri sceglie un successore che erediti il posto dopo la morte. Potreste aspettare un secolo o due per un posto libero. Ora, siate gentili e sparite!»'),{'scelta':[
 op('Mostrate la tessera di un membro defunto della gilda e dite che siete qui per prenderne il posto',vai(258),segno='K'),
 op('Chiedete invece un normale lavoro da minatore',vai(81)),
 op('Andate via',F4())]}]
V['258']=[T('Per un attimo l’impiegato resta senza parole. Poi comincia a borbottare sottovoce mentre fruga in uno schedario. Dopo una breve ricerca ammette che avete un autentico certificato di iscrizione alla gilda appartenuto a Lady Orza, organista virtuosa scomparsa anni fa mentre guidava gli scavi in un pericoloso nuovo sito lontano dalla città. Non ha lasciato istruzioni per i successori. Significa che siete liberi di prendere il suo posto.',
 '«Naturalmente, c’è anche la questione della quota d’iscrizione…»'),{'scelta':[
 op('Pagate la quota (5 brill)',vai(261),paga=5),
 op('Dimostrate che portate alla gilda una competenza mineraria inestimabile, invece della quota',tiro(['INT'],9,['Engineering','Lore','Scholarship'],[ok('C',vai(261)),ko(vai(259))])),
 op('Lasciate la stanza',vai(265))]}]
V['259']=[T('Le guardie vi picchiano a dovere e vi buttano fuori dal Palazzo della Gilda.'),{'segnalino':'qui'},{'perdi_pf_att':4,'meno':'FOR'},F4()]
V['261']=[T('L’impiegato sembra sorpreso che le cose siano arrivate fin qui. Vi chiede di aspettare, poi torna con una donna alta dal sorriso gelido che si presenta come Crisandra.',
 'Deglutite.','È la capo della gilda e, anche nel vostro breve soggiorno all’Avamposto del Pellicano, avete sentito diverse storie cupe su di lei.',
 'Crisandra esamina tutto e, con un sorriso velenoso, ammette che la vostra domanda è in regola. Ma poiché non avete mai guidato alcuna operazione nelle Fadelands, la gilda non può accettarvi finché non vi sarete messi alla prova.',
 '«E ho proprio il compito che fa per voi», dice. «Nella nostra miniera principale dentro il Filone Madre abbiamo trovato un nuovo corridoio semicrollato. Sembra portare a una specie di camera. Gli sciocchi superstiziosi che lavoravano lì si sono rifiutati di scavare oltre, dicendo di aver sentito strani rumori e tremori sinistri. Andate là, rimettete un po’ d’ordine e finite il lavoro. Allora vi daremo volentieri un posto nella gilda.»',
 ),{'missione_via':'Il Posatoio'},segna('D'),{'scelta':[
 op('Accettate e andate subito',vai(305)),
 op('Dite che dovete prepararvi prima – Quando sarete pronti dovrete andare all’Accesso e entrare nelle miniere. Mettete un modello Missione nello spazio L’Accesso.',{'missione':APPR},F4())]}]
V['265']=[T('Fuori dal Palazzo della Gilda incontrate inaspettatamente Caleb. Come voi, cerca il permesso di fermarsi a lungo all’Avamposto del Pellicano. Senza, rischia di essere separato da Nivril. Un po’ imbarazzato, chiede se può unirsi a voi, e accettate subito. Finora si è rivelato un prezioso alleato e un sostegno nelle trattative fa sempre comodo.',
 'Ammirando gli interni sfarzosi del Palazzo, percorrete l’ampio corridoio principale. Il posto è chiaramente progettato per ricordare ai popolani chi comanda. Lungo la strada incrociate persone che discutono dei problemi della città con i funzionari. Infine notate una fila di operai cenciosi fuori dalla stanza dove si assumono nuovi minatori per molte delle operazioni della gilda. Lì vicino c’è un ufficio molto più bello con la scritta «Domande di Ammissione alla Gilda degli Scavi».'),{'scelta':[
 op('Cercate di entrare nella Gilda degli Scavi',vai(255)),
 op('Chiedete un lavoro da minatore e un permesso di lavoro',vai(81)),
 op('Origliate gli altri visitatori',tiro(['AGI'],9,['Cityborn','Deception','Investigation','Stealth'],[ok('3',vai(351)),ok('1',vai(353)),ko(vai(249))])),
 op('Andate via',F4())]}]
V['260']=[T('Qui, sotto l’ombra protettrice della possente statua del dio pellicano, i ricchi membri della Gilda degli Scavi hanno costruito le loro case. Si trovano qui anche la sede della gilda, simile a un palazzo, e qualche negozio esclusivo.',
 'Nelle Fadelands imprenditori di discreto successo possono possedere più ricchezze di molti re delle Terre di Mezzo. E amano sbatterle in faccia ai semplici minatori e cacciatori di tesori che visitano il quartiere.',
 'Guardando oltre le ville e le case a schiera, verso la massiccia statua di Peliago, notate una lunga scala appesa alla sommità del piedistallo. Ma salirla ora sarebbe inutile: la cima è ancora inondata dalla piena luce del sole…'),
 se(['P','T'],vai(205)),
 T('Molti luoghi di questo quartiere centrale sembrano aperti solo ai membri della Gilda degli Scavi o ai lavoratori con permesso. Dovreste darvi da fare per entrare in uno di questi due gruppi, se volete accedere a tutto ciò che quest’area offre…'),{'scelta':[
 op('Visitate il Palazzo della Gilda',vai(265)),op('Andate via',F4())]}]
V['270']=[T('Per quasi tutto il giorno il quartiere di Ala Destra è protetto dall’ombra dell’ala destra di Peliago. Le case vicine, però, ricevono un’ora di sole pieno. Per questo hanno muri e tetti spessi, sbiancati dal Sole Infranto. Un patchwork di vecchi teloni protegge le vie principali.',
 'In quest’area vive chi non può permettersi un posto all’ombra costante del piedistallo della statua. Nel cuore del quartiere sorge la casa di Nivril, dove ora abita Caleb.'),
 SENZA_PASS(),se(['A','B'],vai(339),non=True),{'scelta':[op('Visitate Nivril e Caleb',vai(289)),op('Andate via',F4())]}]


# ---------- Notte e Atto 2 (parte C) ----------
def F6(): return {'foglio':106}
def NOTTE(gr=None,sole=0):
    d={'scheda':106,'sole':sole}
    if gr: d['gruppo']=gr
    return {'setup104':d}
def TC(att,diff,chiavi,soglia,**k):
    d={'att':att,'diff':diff,'bonus':[{'q':1,'chiavi':CK(*chiavi)}],'soglia':soglia}; d.update(k); return {'tiro_ciascuno':d}
def PISTA(t): return {'pista':t}
V['275']=[T('Il sole tramonta e inizia il coprifuoco. Tutti i negozi chiudono e tutti i commercianti non registrati, i vagabondi e i forestieri lasciano l’Avamposto del Pellicano. Numerosi cacciatori di tesori in cerca di fortuna si avventurano nelle Fadelands per cercare preziosi resti del Regno Superiore. La città ora sembra assopita, ma sarebbe imprudente pensare che sia sicura.'),
 {'giorno104':1},NOTTE(),
 se(['P','T'],T('Non avete diritto di restare all’Avamposto del Pellicano dopo il tramonto. Le guardie vi spingono fuori dalla porta.'),NOTTE(APPR),non=True),F6()]
V['276']=[T('Caleb e Nivril sistemano felici la loro nuova casa. Caleb, però, non ha dimenticato tutto ciò che avete fatto per lui e vi assicura che, se mai avrete bisogno di qualcosa, sarà lì ad aiutarvi.'),F6()]
V['277']=[T('Mentre il Sole Infranto si avvicina all’orizzonte, sorge un altro pericolo al suo posto: il coprifuoco. Solo i membri della Gilda degli Scavi e i loro lavoratori registrati con targhetta numerata possono restare in città di notte. Pattuglie armate percorrono le strade a caccia di intrusi.',
 'Non appartenete a nessuno dei due gruppi privilegiati: dovete lasciare la città interna o nascondervi alle pattuglie finché la folla è ancora relativamente fitta. Ma se vi prendono, risponderete della vostra infrazione.'),{'scelta':[
 op('Tentate di eludere la pattuglia',tiro(['AGI'],9,['Deception','Stealth','Support Magic'],[ok('C',T('Ci riuscite!'),{'sole104':-1},{'vai_qui':1}),ko(vai(281))])),
 op('Lasciate che la pattuglia vi scorti fuori città',vai(282))]}]
V['281']=[T('Avete cercato di superare in astuzia le guardie, ma invano. Vi prendono e dovete subirne le conseguenze: pagare una multa e andarvene in fretta, o farvi sbattere fuori con la forza.'),{'scelta':[
 op('Pagate la multa (2 brill)',vai(282),paga=2),op('Resistete – Ogni Personaggio subisce 4 danni ridotti dalla sua FOR.',{'perdi_pf_att':4,'meno':'FOR'},vai(282))]}]
V['282']=[T('Non avete scelta: dovete unirvi agli altri vagabondi, girovaghi e cacciatori di tesori senza un soldo che vengono cacciati oltre le porte per la notte.'),
 {'setup104':{'scheda':104,'gruppo':APPR,'sole':6}},vai(275)]
V['283']=[T('Quando chiedete il motivo dei loro tentativi disperati, i poveri con gli specchi vi parlano di furfanti che di notte hanno preso il controllo dei Campi dei Pozzi. Bloccano l’accesso ai pozzi e scacciano le masse assetate.',
 '«Ci dicono di bagnarci la gola al Becco Assetato!» esclama uno di loro. «Come se avessimo monete! Possibile che nessuno veda che qui moriamo di sete?!»',
 'Le guardie cittadine restano impassibili e sorde alle sue grida. Gli ordini sono chiari: di giorno nessuno esce. Se volete aiutare quelle persone dovrete tornare di notte.'),
 PISTA('Venite ai Campi dei Pozzi di notte per aiutare la gente comune a raggiungere l’acqua.'),F4()]
V['289']=[{'se_senza_oggetto':'Spadone Nero','vai':358},T('Nivril e Caleb sono ancora abituati allo stile di vita degli avventurieri delle Fadelands: lavorano di notte e dormono di giorno. Non avete buoni motivi per svegliarli ora. Meglio tornare al calar della notte.'),F4()]
V['10289']=[T('Nivril e Caleb sono ancora abituati allo stile di vita degli avventurieri delle Fadelands: lavorano di notte e dormono di giorno. Non avete buoni motivi per svegliarli ora. Meglio tornare al calar della notte.'),F4()]
V['302']=[T('Purtroppo a quest’ora gli alloggi dei minatori sono vuoti. La maggior parte è al lavoro. Dovrete tornare di notte.'),F4()]
V['301']=[T('Prima ancora che finiate la frase, Logbor fa cenno ai suoi di attaccare. È proprio ciò che gli serviva: una scusa giustificata per sbarazzarsi di voi.',
 'Ma i suoi sgherri sono riluttanti a sguainare le armi. «Capo», dice uno, «questi forestieri? Ne abbiamo sentito parlare. Hanno fatto fuori la ciurma di quell’officina losca vicino alla porta. Noi non ci battiamo con loro.»',
 'Uno dopo l’altro i furfanti se la svignano. Presto Logbor resta solo.'),vai(338)]
V['235']=[T('Chiedete in giro per il mercato, ma basta nominare l’elmo nero perché la gente si volti dall’altra parte. È chiaro che nessuno vuole parlarne in pieno giorno con tante orecchie in ascolto.',
 'Proprio mentre state per perdere la speranza, notate qualcosa di inatteso. Ai margini estremi del mercato, tra la collezione di ciarpame e rottami di un robivecchi, vedete un grosso forziere! È crepato e sporco, ma inconfondibilmente è quello dei vostri ricordi.'),vai(237)]
V['224']=[T('Vagate per il mercato cercando provviste e qualcosa che vi ripari dal sole. Purtroppo la corsa all’oro ha fatto salire i prezzi alle stelle. Non volendo spendere tutto quello che avete per qualche giorno di scorte, vi spingete fino al margine del mercato, dove le bancarelle si fanno sempre più povere. Alla fine, proprio in fondo, il vostro sguardo cade sulla bancarella di un robivecchi. Vi bloccate: tra il ciarpame c’è un grosso forziere. È crepato e sporco, ma inconfondibilmente è quello dei vostri ricordi!'),vai(237)]
V['237']=[T('Il mercante nota subito il vostro interesse per il forziere. Capendo che siete più curiosi della sua provenienza che di comprarlo, sul suo volto passa un’espressione scaltra.',
 '«Sì, sì. Posso darvi questa informazione… per il modico prezzo di 100 brill.»','Restate senza fiato. Non potete andare avanti senza quell’informazione. E non c’è modo di portare a quell’uomo tanti brill.'),{'scelta':[
 op('Contrattate offrendo un prezzo più ragionevole (servono 2 brill)',tiro(['CAR'],9,['Charm','Diplomacy'],[ok('C',{'paga':2},vai(243)),ko(vai(232))],extra=2),paga=2),
 op('Minacciatelo',tiro(['FOR'],9,['Fiendish','Intimidation','Outlandish'],[ok('C+2',vai(243)),ko(vai(232))])),
 op('Pedinatelo per scoprire chi lo rifornisce – La traccia del Sole avanza di 1.',SOLE(),vai(239)),
 op('Lasciate l’uomo – Dovrete trovare un altro modo per ottenere questa informazione!',vai(240))]}]
V['232']=[T('È inutile. L’uomo si arrabbia e vi scaccia dalla bancarella. Dovrete trovare un altro modo per ottenere quell’informazione!'),SOLE(),F4()]
V['239']=[T('Dopo un po’ compare un gruppo di monelli di strada che portano manciate di rifiuti e trascinano oggetti più pesanti. Il robivecchi sceglie qualcosa per la sua bancarella e consegna loro qualche spicciolo. Poi corrono via. Raggiungere i nativi di queste strade non sarà facile!'),{'scelta':[
 op('Rincorreteli',tiro(['AGI'],9,['Cityborn','Pathfinding','Small'],[ok('C',vai(226)),ko(T('Dovrete trovare un altro modo per estorcere informazioni sul misterioso forziere e su chi l’ha preso.'),F4())])),
 op('Ignorateli e andate via',T('Dovrete trovare un altro modo per estorcere informazioni sul misterioso forziere e su chi l’ha preso.'),F4())]}]
V['226']=[T('Scoprite il nascondiglio dei monelli di strada. Sono solo bambini, ma guardano il vostro arsenale con vivo interesse. Offrono informazioni sulla provenienza del forziere in cambio di una delle vostre armi.',
 'Dare oggetti taglienti ai ragazzini sembra rischioso… ma forse servirà loro da lezione.'),{'scelta':[
 op('Dategli un’arma – Scartate un Oggetto «Mischia» o «Distanza» a scelta.',{'scarta_scelto':1},vai(247)),
 op('Raccontate un cupo racconto ammonitore sui pericoli di giocare con oggetti taglienti',tiro(['CAR'],8,['Intimidation','Outlandish','Performer'],[ok('C+2',vai(247)),ko(T('Scappano ridendo di voi.'),F4())])),
 op('Convinceteli ad accettare del cibo',tiro(['INT'],8,['Charm','Cityborn','Diplomacy'],[ok('C+2',vai(247)),ko(T('Scappano ridendo di voi.'),F4())])),
 op('Andate via',F4())]}]
V['247']=[T('I ragazzi rivelano che il mercante li manda a rovistare nelle Terre Sbiadite, una discarica dove ogni notte si lasciano rifiuti e morti. Là hanno visto un gruppo di uomini con scudi su cui era dipinto il simbolo dell’elmo nero. Hanno lasciato un forziere vuoto, dall’aria costosa, a sbiadire sotto il sole. I monelli hanno pensato che il robivecchi sarebbe stato interessato a un contenitore così ornato.'),vai(244)]
V['243']=[T('Il mercante rivela che impiega dei bambini che setacciano le Terre Sbiadite, un luogo dove la gente scarica i rifiuti e lascia i propri morti perché li reclami il sole. Ieri notte questi monelli hanno visto un gruppo di uomini con scudi che portavano il simbolo di un elmo nero. Hanno lasciato quel forziere ornato a sparire sotto il sole. Era già vuoto e rotto, ma abbastanza robusto perché i lavoranti del mercante lo prendessero.'),vai(244)]
V['244']=[T('Significa che l’oggetto prezioso che vi è stato sottratto è vicino! E con lui i briganti che vi hanno attaccato!',
 'Mentre vi allontanate, riflettete sui prossimi passi. Trovare quegli uomini o la refurtiva è fondamentale, ma di notte non si può cercare, per via del coprifuoco dell’Avamposto del Pellicano.',
 'Vi serve più tempo qui e l’accesso alle zone riservate, che richiedono l’iscrizione alla Gilda degli Scavi o un permesso di lavoro. Chiedendo in giro scoprite che entrambi si possono ottenere al Palazzo della Gilda, nel quartiere del Posatoio, che funge da municipio.'),
 {'missione_via':BAZ},{'missione':'Il Posatoio'},segna('Q'),
 PISTA('Nuovo Obiettivo: trovate il modo di entrare nella Gilda degli Scavi o di ottenere un permesso di lavoro unendovi alla classe dei minatori. Nuova Pista: visitate di notte le Terre Sbiadite, fuori città, e cercate indizi dove è stato trovato il forziere.'),F4()]
V['233']=[T('Vi avvicinate al carro senza essere notati e sbirciate dentro da una stretta feritoia: una vista inquietante. Dentro c’è qualcuno, ma… gli hanno tagliato le braccia e strappato la lingua. È successo da poco, a giudicare dalle cicatrici fresche sui moncherini… È chiaramente uno schiavo, ma chi vorrebbe averne uno mutilato così? È allora che notate dei segni dorati tremolanti sulla pelle del blank.',
 'Un Sacco di Pelle?',
 'Avete sentito voci su una pratica orribile, ben peggiore della schiavitù «tipica». Le vittime, brutalmente mutilate e infuse di puro Divinum, diventano recipienti indifesi e viventi di Divinum, detti Sacchi di Pelle, e vengono venduti a ricchi di tutta Evershade. Una volta consegnati, sono macellati e svuotati sul posto. Consumati come prodotti freschi…',
 'Che vogliate fermare questo incubo o impadronirvi voi stessi di quel Divinum, tentare di impossessarvi del carro in pieno giorno non finirebbe bene. Dovrete aspettare il tramonto e colpire poco prima che la carovana lasci la città. Molto può accadere nei vicoli bui e stretti che il carro deve percorrere prima di raggiungere le porte…'),
 segna('A'),PISTA('Se volete tendere un’imboscata al trasporto dei Sacchi di Pelle, tornate di notte.'),vai(240)]
V['234']=[T('Cogliete un frammento: l’equipaggio di Elmonero è stranamente silenzioso e fuori vista. Alcuni ipotizzano che qualcosa sia andato storto durante l’ultimo colpo. Elmonero stesso non si vede più.'),PISTA('Drughan Elmonero, un famoso mercenario, sembra scomparso. La sua banda è allo sbando.'),vai(236)]
V['236']=[T('Origliate una conversazione sul Filone Madre, il più grande frammento del Regno Superiore, da cui la città ha prosperato. Dicono che stia cominciando a esaurirsi. La gilda spreme i minatori fino all’osso, eppure la resa cala di giorno in giorno.',
 'Tutti sognano di scoprire un nuovo ricco filone. Di notte le Sabbie Dorate sono piene di cercatori disperati. Si dice che uno di loro faccia sogni profetici che lo guidano.'),
 PISTA('Visitate le Sabbie Dorate di notte se volete partecipare alla corsa al brill.'),vai(242)]
V['242']=[T('Origliate un frammento su uno strano carro corazzato e chiuso vicino al mercato, in attesa di partire per Evershade. Le guardie non lasciano avvicinare nessuno… Deve contenere qualcosa di inestimabile!'),
 PISTA('Cercate il misterioso carro ben difeso da qualche parte nel Bazar del Relitto Solare.'),F4()]
V['249']=[T('Avreste dovuto leggere meglio l’ambiente! Gli abitanti dell’Avamposto del Pellicano sono vigili e chiaramente ansiosi per qualcuno che ficca il naso nei loro affari privati. Vi accusano di spiare per la Gilda degli Scavi, e la pena abituale per questo crimine è il linciaggio.'),SOLE(2),{'perdi_pf_att':5,'meno':'FOR'},F4()]
V['81']=[T('Tu e Caleb vi unite a un cupo gruppo di reclute scalcagnate in attesa di essere assunte. I funzionari della gilda vi scrutano chiedendovi della vostra esperienza. Poi rivelano il compito che deciderà la vostra prova. «Nella nostra miniera principale dentro il Filone Madre abbiamo trovato un nuovo corridoio semicrollato. Sembra portare a una specie di camera. Gli sciocchi superstiziosi che lavoravano lì si sono rifiutati di scavare oltre, dicendo di aver sentito strani rumori e tremori sinistri. Andate là e finite il loro lavoro. Poi potrete prendere il loro posto nella nostra organizzazione.»',
 'Poi vi dicono che tutti i volenterosi di affrontare la prova devono radunarsi alla porta della città, all’Accesso. Qualcuno verrà a prendervi la sera per condurvi nelle miniere.'),segna('E'),{'missione_via':'Il Posatoio'},{'missione':APPR},
 PISTA('Unitevi a un gruppo di altri candidati appena fuori dalle porte della città, all’Accesso.'),F4()]
V['205']=[T('Molti luoghi di questo quartiere centrale sembrano aperti solo ai membri della Gilda degli Scavi o ai lavoratori con permesso. Per fortuna siete tra i pochi fortunati.'),{'scelta':[
 op('Visitate gli Archivi della Gilda',vai(342),segno='T'),
 op('Lavorate per la gilda – Il lavoro di scartoffie, noioso da morire, che riservano ai nuovi membri va bene solo per chi è disperato. La traccia del Sole avanza di 2. Ottenete 2 brill. Scegliete ancora.',SOLE(2),{'brill':2},{'ancora':'scelta'},segno='T',brill_meno=2),
 op('Visitate un alchimista locale',vai(264)),
 op('Andate via',F4())]}]
V['305']=[T('Caleb vi raggiunge presto, visibilmente ansioso.','«Non possiamo fallire. Se fallisco, non potrò restare in città con Nivril. Ed è l’unica cosa che ho, ora che il sole mi ha portato via i ricordi!»',
 'Lo rassicurate, promettendogli il vostro sostegno. Dopo un po’ arriva un osservatore della gilda con un gruppo di guardie, che vi guida attraverso la città fino all’ingresso del Filone Madre.',
 'Entrate nelle caverne e nei pozzi mozzafiato del Filone Madre, un tempo palazzo scavato nella roccia del Regno Superiore, ora una rumorosa miniera. Le guardie vi indirizzano verso una zona di lavori nuova e remota. Lì, tra frammenti di architettura ultraterrena, raggiungete un corridoio crollato. Un gruppo di minatori stanchi e imbronciati riposa qui. Ci si aspetta che guidiate quella banda di straccioni a liberare il corridoio. L’osservatore segnala che è ora di mettersi al lavoro e di guadagnarvi il Lasciapassare della gilda!'),{'scelta':[
 op('Strapazzateli e intimidite i minatori perché lavorino di più',tiro(['FOR'],8,['Close Combat','Intimidation','Leadership'],[ok('C',vai(306)),ko(vai(309))])),
 op('Convinceteli a lavorare raccontando dei tesori che potrebbero essere sul punto di scoprire',tiro(['CAR'],8,['Engineering','Lore','Scholarship'],[ok('C',vai(306)),ko(vai(309))]))]}]
V['308']=[T('Caleb vi raggiunge presto, visibilmente ansioso.','«Non possiamo fallire. Se fallisco, non potrò restare in città con Nivril. Ed è l’unica cosa che ho, ora che il sole mi ha portato via i ricordi!»',
 'Lo rassicurate come meglio potete. Dopo un po’ arriva un osservatore della gilda, scortato da alcune guardie. Guidano il vostro gruppo per le strade silenziose della città fino all’ingresso del Filone Madre.',
 'Entrate nelle caverne e nei pozzi mozzafiato del Filone Madre, un tempo palazzo scavato nella roccia del Regno Superiore, ora una rumorosa miniera. Le guardie vi indirizzano verso una zona di lavori nuova e remota. Lì, tra frammenti di architettura ultraterrena, raggiungete un corridoio crollato. L’osservatore dichiara che il vostro compito è liberare l’ingresso della camera che sperano si trovi dall’altra parte. È ora di guadagnarvi il permesso di lavoro!',
 'Purtroppo il lavoro è faticosissimo e procede lentamente. Gli altri operai sono demotivati e alcuni sono chiaramente spaventati dai misteriosi suoni che echeggiano ripetutamente dalla parete che state cercando di sfondare.'),{'scelta':[
 op('Prendete la guida e scavate voi stessi il buco',tiro(['FOR'],8,['Engineering','Resilience','Rural','Subterranean'],[ok('C',vai(306)),ko(vai(311))])),
 op('Cantate una canzone orecchiabile sullo scavare buche per far lavorare tutti più in fretta',tiro(['CAR'],8,['Charm','Performer'],[ok('C',vai(306)),ko(vai(311))],extra=None))]}]
V['309']=[T('I minatori si ribellano alla vostra tirannia e vi attaccano. Presto arrivano gli esecutori della gilda a sedare i disordini, ma l’osservatore non è colpito.',
 'Avete fallito il compito! La vostra unica possibilità ora è chiedere umilmente un lavoro da semplice manovale.'),NOTTE(APPR,5),F6()]
V['311']=[T('Nulla di ciò che provate sembra funzionare. Il lavoro è sfibrante e il caposquadra non concede riposo. Fare il minatore nella Distesa del Relitto Solare è un destino cupo. Non siete sicuri che il vostro corpo regga.'),
 TC(['FOR'],10,['Medicine','Resilience','Rural','Support Magic','Survival'],2,ferita=1),vai(306)]
V['306']=[T('Successo! I minatori cominciano finalmente a fare progressi. Presto raggiungono la parete da cui provengono suoni inquietanti. Il rumore del lavoro li copre. Alla fine un minatore perde l’equilibrio dopo un colpo e il piccone sfonda in una camera vuota. L’uomo sbircia con cautela dentro la sala, ma barcolla indietro con una creatura dorata simile a un ragno attaccata al volto, le zampe meccaniche che dilaniano la carne.',
 'Prima che possiate correre in aiuto dell’uomo, altri automi si riversano dall’apertura. Siete incappati in una camera piena di servitori attivi del Regno Superiore.','Inizia una battaglia!'),
 {'combatti':{'foglio':105,'vittoria':57,'sconfitta':376}}]
V['334']=[T('Tutti i minatori ora sono scomparsi dal sito di scavo. Sconfiggere il Sovrintendente non era la vostra missione e potreste lasciarlo alla gilda. Potete ritirarvi, ma sapete anche che la camera del mostro è rimasta chiusa dal crollo del Regno Superiore. Potreste essere i primi a esplorarla, ma dovreste sconfiggere l’automa mostruoso.','La decisione è vostra.'),{'scelta':[
 op('Restate e combattete',vai(369)),
 op('Vi ritirate dal sito di scavo e aspettate a distanza di sicurezza',vai(57))]}]
V['346']=[T('I tremori causati dal Sovrintendente e dai servitori fanno cadere una grande sezione del soffitto, che si schianta su di loro. L’impatto solleva una nuvola di polvere che oscura la vista. Mentre cade, vedete che il Sovrintendente e tutte le preziose tecnologie che custodiva sono rimasti schiacciati. È improbabile che riusciate a recuperare qualcosa di valore. Solo deboli fili di Divinum cominciano a uscire dalle macerie e a fondersi con voi…'),esp(1),vai(57)]
V['369']=[T('Aspettate che la parete sia crollata del tutto, poi attaccate il Sovrintendente.','Inizia il Combattimento.'),{'combatti':{'foglio':116,'vittoria':315,'sconfitta':324}}]
V['375']=[T('Tutti i minatori ora hanno lasciato il sito di scavo. Mentre vi preparate ad andarvene, da un buco nella parete notate perché i servitori fossero così aggressivi: la stanza nascosta ospita un Sovrintendente, un antico e raro automa che dirigeva i servitori minori e difendeva il Regno Superiore dagli intrusi.','Sconfiggerlo non era la vostra missione e potreste lasciarlo alla gilda. Ma sapete che il suo rifugio è rimasto chiuso dal crollo del Regno Superiore. Potreste essere i primi a esplorarlo!'),{'scelta':[
 op('Restate e combattete',vai(369)),
 op('Vi ritirate dal sito di scavo',vai(57))]}]
V['363']=[T('Il tremore e le vibrazioni fanno crollare la parete, rivelando un’altra camera. Al centro, avvolto nella polvere, c’è il Sovrintendente: un antico automa che dirigeva i servitori minori e difendeva il Regno Superiore dai visitatori indesiderati. Deve pensare che siate intrusi nel regno degli dèi!','Sarà di certo un avversario ostico, ma sapete anche che il suo rifugio è rimasto chiuso dal crollo del Regno Superiore. Potreste essere i primi a esplorarlo!','Inizia il Combattimento.'),{'combatti':{'foglio':116,'vittoria':315,'sconfitta':324}}]
V['324']=[T('Sconfitta. Il Sorvegliante vi abbatte e seguite il resto della battaglia da terra, quasi incoscienti per il dolore. Dopo un po’ arrivano rinforzi dai pozzi vicini. Insieme, minatori e guardie abbattono il Sorvegliante, ma a caro prezzo…'),ter(2),{'togli_segno':'F'},vai(315)]
V['315']=[T('Il Sorvegliante si ferma.','Ricordava la fondazione del Regno Superiore. Ha vissuto epoche oltre ogni immaginazione. Ha visto i volti degli dèi viventi.','Ma siete stati voi a porre fine alla creatura.',
 'Sul sito dello scavo scende il silenzio. Solo grida lontane e allarmi lo rompono: il crollo del Sorvegliante echeggia in tutto il Filone Madre.',
 'Cercate di riprendervi dalla battaglia. Dalla camera un tempo sigillata escono deboli fili di Divinum, che si fondono con il vostro corpo e lo rafforzano…'),esp(1),{'oggetto_unico':'Aculeo del Sorvegliante'},se(['F'],{'oggetto_casuale':1}),vai(57)]
V['57']=[T('Presto nel corridoio arriva un rappresentante della gilda, affiancato da mercenari pesantemente armati e corazzati. Istintivamente portate la mano all’arma quando li vedete.',
 'Ognuno porta sullo scudo il simbolo di un elmo nero! Dunque è stata la gilda ad assoldare chi ha quasi finito per uccidervi! I mercenari non vi badano; hanno gli occhi fissi su Caleb, come se avessero visto un fantasma. All’improvviso uno di loro si inginocchia davanti al ragazzo e grida:',
 '«Mio signore! Siete tornato! Siamo ai vostri ordini.»'),{'togli_segni':['K','U']},esp(2),{'scheda':0},
 T('CAPITOLO I COMPLETATO! Avete concluso l’Atto 2 del Capitolo I dell’avventura Ashes of Heavens. L’Atto 3 non è ancora disponibile in questa versione.'),{'fine':1}]
V['49']=[T('Gravemente feriti, siete costretti a ritirarvi dall’officina. Viste le botte che avete preso, i proprietari del locale sembrano certi che non tornerete mai più.','Siete ansiosi di dimostrare loro il contrario.'),
 {'effetto':'brill','q':-2},NOTTE('Becco Assetato',2),F6()]
V['310']=[{'se_oggetto':'Pungiglione di Faderay','vai':318},se(['H'],se(['I'],vai(318))),se(['I'],vai(291)),se(['H'],vai(322)),
 T('Di notte le fessure e i buchi nella roccia di Formicaio brillano di fuochi da campo. In queste nicchie e tane rocciose vivono i senza dimora dell’Avamposto del Pellicano: i senzatetto, i malati, i disoccupati. Di giorno si nascondono dalla mortale cascata di luce, guardando il mondo esterno evaporare centimetro per centimetro. Di notte cercano soprattutto qualcosa da mangiare. Di recente la loro vita dura è diventata ancora più pericolosa. Una creatura terrorizza la zona, rapendo la gente direttamente dai rifugi e dalle tane.'),{'scelta':[
 op('Chiedete di un Fungo Profondo – Formicaio è crivellato di caverne profonde. Se questo esemplare si trova da qualche parte, questo è un buon posto per cercarlo.',vai(312),segno='U',senza_segno='V'),
 op('Chiedete della misteriosa creatura che dà la caccia alla gente della zona',vai(298)),
 op('Andate via',F6())]}]
V['312']=[T('Gli abitanti di Formicaio colgono subito l’occasione. Una donna anziana e scaltra vi dice che sanno dove si trova un fungo del genere e che potete averne quanto volete se li aiuterete con il loro problema: di recente diversi membri della loro piccola comunità sono stati vittime di attacchi.',
 'Per primo, un poveretto che viveva in una tana poco profonda ai margini di Formicaio è stato sbranato due giorni fa, in pieno giorno. Hanno sentito le sue grida orribili ma non hanno potuto raggiungerlo a causa della mortale luce del sole. Dopo il tramonto hanno trovato solo un corpo mutilato. Poco dopo due adulti sono spariti da un’altra tana, lasciando solo un bambino traumatizzato che resta in silenzio…'),{'scelta':[
 op('Chiedete di vedere il corpo della vittima',vai(307)),op('Chiedete di essere condotti dal bambino',vai(314)),op('Ignorateli e andate via',F6())]}]
V['314']=[T('Vi portano dal bambino, vittima dell’attacco. È un ragazzino di circa otto anni, rannicchiato a dondolarsi nell’angolo più profondo di un’alcova buia. Un’occhiata al suo stato basta a capire che non sarà facile ottenere informazioni.'),{'scelta':[
 op('Calmate il ragazzino e convincetelo a raccontare la sua storia',tiro(['CAR'],10,['Charm','Clergy','Medicine'],[ok('C',SOLE(),vai(321)),ko(ter(),SOLE(2),F6())])),
 op('Cambiate idea e andate a vedere il cadavere',vai(307)),op('Andate via',F6())]}]
V['321']=[T('Il bambino alla fine si apre e rivela un racconto straziante. Una sera, mentre la famiglia si preparava a dormire, le fauci di un Faderay sono comparse all’improvviso all’ingresso della loro piccola nicchia rocciosa. La bestia ha afferrato la madre e il fratello maggiore e li ha portati via nel buio.'),
 {'se_oggetto':'Pungiglione di Faderay','vai':284},
 T('Consolate il bambino come meglio potete. Girando per la città avete visto Faderay addestrati posarsi di tanto in tanto sulla cima del piedistallo di Peliago. Un paio di volte li avete visti perfino trasportare passeggeri. Potrebbe essere uno di loro a fare strage dei locali? Dovete interrogare i loro addestratori. Ma salire sul piedistallo sarà possibile solo dopo il tramonto.'),
 segna('H'),PISTA('Visitate di notte le Stalle dei Faderay in cima alla statua di Peliago.'),F6()]
V['316']=[T('I risultati dell’autopsia sul corpo in decomposizione sono inquietanti. Il disegno delle ferite e i chiari segni di pasto indicano che è stato un Faderay. Ma è molto strano! I Faderay selvatici di solito cacciano di giorno e non si avvicinano alle abitazioni umane.'),
 {'se_oggetto':'Pungiglione di Faderay','vai':284},
 T('In città avete visto Faderay addestrati posarsi di tanto in tanto sulla cima del piedistallo di Peliago. Un paio di volte li avete visti anche trasportare passeggeri. Potrebbe essere una di queste creature a divorare i locali? Dovete interrogare i loro addestratori. Ma salire sul piedistallo sarà possibile solo dopo il tramonto.'),
 segna('H'),PISTA('Visitate di notte le Stalle dei Faderay in cima alla statua di Peliago.'),F6()]
V['318']=[T('I poveri di Formicaio festeggiano come possono la vittoria sulla creatura che li tormentava. I falò ardono e mandano il fumo in alto nella notte stellata. Risate e musica di strumenti improvvisati riempiono l’aria.','Passa un po’ prima che riusciate a sgattaiolare via dai festeggiamenti.'),SOLE(),{'effetto':'scarta_terrore','q':1},F6()]
V['319']=[T('Uno dei cacciatori di brill spicca tra la folla. Un vecchio dwerg scarmigliato, così dedito al suo lavoro da non aver notato che le sue mani hanno cominciato a sanguinare per il martellare ostinato. Sembra che non sarà la roccia a cedere per prima…'),{'scelta':[op('Controllate come sta',vai(357)),op('Ignoratelo e andate via',F6())]}]
V['320']=[se(['J'],se(['K'],{'se_oggetto':'Pungiglione di Faderay','vai':333},vai(433))),
 se(['J'],se(['K'],vai(337),non=True)),
 se(['J','K'],vai(319),non=True),
 T('Granelli di pura brillanza, intrisi di luce solare, scintillano ancora nelle sabbie anche dopo il tramonto, immergendo il deserto in un debole bagliore dorato. Le cosiddette Sabbie Dorate sono punteggiate di rovine cadute dai Regni Superiori.',
 'Gruppi di cacciatori di brill lavorano qui, e ogni masso più grande è già rivendicato da chi spera di trovarvi dentro un tesoro sepolto. C’è poco da fare per voi qui.'),F6()]
V['322']=[T('Gli abitanti di Formicaio attendono con ansia i vostri progressi sulla bestia che rapisce la gente di notte. Molti hanno troppa paura per dormire e nessun altro ha mostrato interesse. La vostra pista attuale sono le stalle dei Faderay in cima alla statua di Peliago.'),F6()]
V['323']=[T('Al termine della notte, ammaccati ed esausti, andate agli uffici della miniera nel quartiere di Sottofilone. È questa la vita all’Avamposto del Pellicano? Lavoro sfibrante e burocrazia insopportabile? In una sala affollata e rumorosa vi avvicinate a un caposquadra che sta rimproverando un operaio ferito. Gli mostrate il foglio della gilda. Alza gli occhi al cielo e vi porta a un bancone sporco, spazzando via cianfrusaglie. Estrae una lunga pergamena, un calamaio e una penna. «Facciamola finita. La gilda esige che i documenti di ogni lavoratore siano in ordine. Dunque, dove siete nati?»'),vai(295)]


# ---------- Atto 2, parte D: alchimista, archivi, combattimenti, mattino ----------
def FC(): return {'foglio_corrente':1}
def GIORNO(sole=0): return {'setup104':{'scheda':104,'sole':sole}}
V['365']=[T('Spunta l’alba e il sole mortale sorge sulle Fadelands. I cacciatori di tesori affluiscono all’Avamposto del Pellicano e le taverne e i mercati locali si riempiono presto. I minatori vanno al lavoro nell’ombra sicura del Filone Madre. A vegliare su tutto c’è Peliago senza testa, le cui mostruose ali danno ombra vitale alla città sottostante.'),GIORNO(),F4()]
V['358']=[T('Quando Nivril apre la porta noti che è stanca e che chiaramente non dorme da un po’. Vi fa entrare in casa e vi conduce in una piccola stanza dove Caleb siede in uno strano stupore. Quando infine riuscite a strappargli qualche parola, dice di non riuscire a credere a ciò che è successo nella miniera. Da allora, però, ha chiesto in giro e ha scoperto altri due tratti distintivi di Drughan Elmonero: una larga cicatrice sull’avambraccio e una spada con il pomolo a forma di pugno. Caleb vi mostra la cicatrice, poi indica lo spadone sul letto davanti a lui: quello che aveva quando Nivril lo trovò nei deserti. Il pomolo è davvero un pugno chiuso. Caleb lotta con l’idea di essere stato un mostro che ha ucciso e derubato tanta gente. Gli spiegate che quelle azioni appartenevano a una persona completamente diversa. Sembra aiutare un poco. Alla fine della visita Caleb insiste perché prendiate la spada. «Non sopporto di guardarla, sapendo quante vite innocenti ha spezzato. Forse nelle vostre mani farà del bene.»',
 'Nivril vi accompagna alla porta e vi chiede di tornare più tardi, quando Caleb avrà avuto più tempo per riprendersi.'),{'oggetto_unico':'Spadone Nero'},{'segnalino':'qui'},F4()]
V['367']=[T('Le guardie notano il vostro interesse per il carro. Prima ancora che possiate manomettere le porte o dare una migliore occhiata dalla feritoia, alzano le balestre e prendono la mira. Nessun avvertimento, nessuna minaccia: solo quadrelli che volano dritti verso di voi.'),{'perdi_pf_att':4,'meno':'AGI'},SOLE(),FC()]
V['264']=[se(['U'],se(['V'],se(['W'],vai(266)))),se(['U'],vai(263)),
 T('L’alchimista si rivela un allegro fayling che saetta per il suo laboratorio disordinato anche mentre parla. Con commovente onestà ammette di adorare mescolare ingredienti e inventare nuove pozioni. Purtroppo, gli è più difficile ricordare poi cosa ha mescolato e come…',
 'Fruga in un mucchio di fogli sciolti coperti di scarabocchi. Alla fine ne prende uno con un sorriso trionfante.',
 '«Eccola! Questa è uno dei miei best seller. Garantita per rimettere un po’ d’ordine nelle menti sconvolte dal Sole Infranto.»',
 'Poi legge la ricetta e la sua espressione cambia.','«Oh. Oooh! Non va bene.»','Corre a una delle sue credenze, sospira e si volta di nuovo verso di voi.',
 '«Avevo dimenticato che, con questa pazza corsa all’oro che stiamo vivendo in città, questa settimana ho già curato una dozzina di poveretti. La pozione richiede due ingredienti fondamentali che al momento non ho. Per fortuna non sono così difficili da trovare…»',
 'Il fayling vi spiega che per preparare una dose gli serve un fungo locale che cresce in luoghi umidi e bui, come le grotte di Formicaio o i pozzi dei Campi dei Pozzi.',
 'Gli serve anche un oggetto intriso di Divinum selvatico. Se ne trovano in molte rovine. Le Sabbie Dorate sono un buon posto dove cercare, ma dovrebbero esserci altri modi per procurarsi un simile ninnolo.'),
 segna('U'),PISTA('Nuovo Obiettivo: portate all’Alchimista fayling un Fungo Profondo e un oggetto intriso di Divinum selvatico.'),se(['V'],se(['W'],vai(266))),
 T('*Nota:* ci sono molti modi per ottenere ciascuno di questi oggetti dentro e attorno all’Avamposto del Pellicano. Esplorate di più per scoprirli.'),FC()]
V['263']=[T('Il fayling è deluso che non abbiate ancora raccolto tutti gli ingredienti. Avrebbe finito in un attimo se non fosse impegnato a preparare sette diversi infusi contemporaneamente.',
 '«Datevi da fare!» dice. «I vostri ricordi perduti di certo non si schiariranno col tempo!»'),{'scelta':[
 op('Proponete di modificare la formula in modo che usi uno solo degli ingredienti – Richiede «Alchimia» o «Erudizione» e V oppure W.',vai(14),chiavi=CK('Alchemy','Scholarship'),segno_o=['V','W']),
 op('Andate via',FC())]}]
V['266']=[T('Il fayling è felicissimo di vedere che avete tutti gli ingredienti. Vi avverte che, una volta preparata, la pozione va bevuta in fretta. Chiede se deve cominciare a prepararla ora. Ci riflettete un momento. Non è certo cosa farà la pozione ai vostri ricordi o a quelli di Caleb. Se c’è ancora qualcosa di importante da finire, forse è meglio farlo prima…'),{'scelta':[
 op('Dite all’alchimista di procedere – Questa scelta porta la storia oltre il punto di non ritorno. Se c’è ancora qualcosa che volete fare all’Avamposto del Pellicano, andate via e tornate più tardi.',vai(213)),
 op('Dite all’alchimista di aspettare e andate via – Dovrete tornare dall’alchimista fayling per far progredire la storia. Se non c’è un modello Missione nel Posatoio, mettetene uno.',{'missione':'Il Posatoio'},FC())]}]
V['14']=[T('Suggerite a fayling un modo ingegnoso per sostituire uno degli ingredienti con qualcosa dagli scaffali stracolmi del suo laboratorio.','All’inizio sembra perplesso. Poi si illumina.','«Sì. SÌ! Potrebbe funzionare.»',
 'Mentre prende l’ingrediente, vi avverte che l’elisir scade in fretta. Dovete berlo presto dopo la preparazione.','«Siete pronti ad andare fino in fondo?» chiede.',
 'Un attimo di esitazione. L’effetto della pozione sulla memoria, vostra o di Caleb, è incerto. Capite che, se ci sono compiti che volete ancora portare a termine in città, è meglio occuparsene prima.'),{'scelta':[
 op('Dite all’alchimista di procedere – Questa scelta porta la storia oltre il punto di non ritorno. Se c’è ancora qualcosa che volete fare all’Avamposto del Pellicano, andate via e tornate più tardi.',vai(213)),
 op('Dite all’alchimista di aspettare e andate via – Dovrete tornare dall’alchimista fayling per far progredire la storia. Mettete un modello Missione nel Posatoio.',{'missione':'Il Posatoio'},FC())]}]
V['213']=[T('L’alchimista lavora per un po’, i piedi che si trascinano attorno a un grande alambicco. Quando le prime gocce di elisir riempiono una piccola fiala, la ricevete come compenso per i vostri sforzi.',
 '«Vi prego, siate prudenti con quell’elisir! Meglio portarlo in un posto sicuro e con un amico fidato vicino. Potrebbe causare qualche malessere e, be’, un pizzico di follia temporanea. E ricordate: niente rimborsi una volta che è giù per la gola! Non smetterò mai di sottolinearlo perché, dopo averlo bevuto, alcuni riscoprono ricordi che avrebbero preferito lasciare dimenticati. E ricordate la trance… be’, può sembrare piuttosto inquietante. Ma non dovete interromperla! Più dura, più ricordi riuscirà a far riaffiorare!»',
 'Mentre lasciate l’officina, soppesando la fiala, vi chiedete se ci sia qualcuno di cui potete fidarvi che non approfitti della vostra vulnerabilità quando la pozione farà effetto. Vi vengono in mente solo Caleb e Nivril.',
 'Mentre vi dirigete verso la loro casa in Ala Destra, le parole di Fayling vi risuonano in mente. All’improvviso vi viene un’idea audace.',
 'Quando arrivate e Caleb apre la porta, gli mostrate la fiala e spiegate il suo scopo. Caleb capisce subito le implicazioni. Se la beve, ricorderà TUTTO: dove si trova il nascondiglio della sua ciurma, cosa hanno rubato e per chi lavoravano. E, soprattutto, potrebbe fingere di rientrare tra loro aiutandovi in segreto.',
 'Eppure il rischio è innegabile.','Caleb teme che recuperare i ricordi lo trasformi di nuovo in Elmonero. Disprezza quel crudele mercenario e vuole vivere come un semplice artigiano con Nivril. Invitare il vecchio Elmonero a tornare nella sua mente è una prospettiva scoraggiante.',
 'D’altra parte lo avete portato sano e salvo all’Avamposto del Pellicano. Fidandosi del vostro giudizio, lascia a voi la decisione…'),
 {'togli_segni':['Q','R','S','U','V','W']},{'scelta':[
 op('Lasciate che Caleb beva la pozione – Caleb e Drughan Elmonero diventeranno una cosa sola, dandovi facile accesso al nascondiglio dei suoi ex alleati.',vai(268)),
 op('Bevete voi la pozione – Dovrete pescare indizi nelle profondità dei vostri ricordi, sperando di trovare informazioni sufficienti per procedere.',vai(278))]}]
V['268']=[T('Nivril non è convinta del piano, ma Caleb la rassicura. Insieme preparate per lui un letto morbido e una corda per legarlo nel caso si renda conto all’improvviso di essere Drughan Elmonero e decida di uccidervi.',
 'Poi il ragazzo beve la pozione. Subito il suo corpo si tende come una corda d’arco…'),segna('W'),vai(279)]
V['278']=[T('Caleb è visibilmente sollevato che non gli chiediate di ingerire la pozione. Insieme a Nivril vi prepara un letto morbido. E un lungo pezzo di corda, nel caso vi agitaste troppo. La paura vi striscia nell’anima mentre Nivril si avvicina con l’elisir, ma è troppo tardi per tirarsi indietro. Presto le porte dei vostri ricordi si spalancheranno: nel bene o nel male.'),segna('R'),vai(279)]
V['279']=[{'togli_segni':['A','B','C','D','E','H','I','J','K']},{'scheda':0},esp(1),T('Congratulazioni! Avete completato l’Atto 3 del Capitolo II di questa avventura. L’Atto 4 non è ancora disponibile in questa versione.'),{'fine':1}]
V['296']=[T('Vi sedete con Bosen e ascoltate, cercando di dare un senso a ciò che dice. E il senso arriva, lentamente, un sorso alla volta. Qualche notte fa l’algrim lavorava in un frammento remoto delle rovine del Regno Superiore, cercando di scoprire un ingresso sepolto. Un suo compagno scavava dall’altra parte delle macerie, a non più di un paio di passi. Accadde in un lampo: qualcosa si tuffò dal cielo notturno e afferrò l’uomo. Bosen ricorda solo una forma enorme, simile a un aquilone, che risaliva verso le stelle e urla di agonia da qualche punto in alto.'),
 {'se_oggetto':'Pungiglione di Faderay','vai':297},
 T('Cercate di consolare l’algrim traumatizzato, ma potete fare poco per alleviare il suo dolore. Riconoscete però la forma d’aquilone di cui parla Bosen. Avete visto Faderay addestrati posarsi sulla cima del piedistallo di Peliago, a volte anche con dei passeggeri. Avete visto le ombre che proiettano. E avete visto le loro fauci tonde irte di denti. Che una di quelle bestie stia dando la caccia ai cacciatori di brill? Dovreste far visita ai Custodi dei Faderay che risiedono in cima al monumento, ma salire lassù è possibile solo dopo il tramonto.'),
 {'togli_segno':'J'},segna('K'),PISTA('Visitate di notte le stalle dei Faderay in cima alla statua di Peliago.'),F4()]
V['297']=[T('Ora tutto torna. I cacciatori di brill erano tormentati da un Faderay selvatico, lo stesso che infestava i senza nulla di Formicaio. Ma ora la bestia non c’è più.',
 'Tornate dai cacciatori di brill spaventati al Becco Assetato e mostrate loro la punta a forma di pugnale della coda che avete tagliato dalla carcassa del Faderay, come garanzia di sicurezza. Anche se visibilmente sollevati, esitano ancora prima di accettare di aiutare il vecchio prospettore dwerg a inseguire il suo sogno. Alla fine accettano per una notte, non un’ora di più. Dovete incontrarli alle Sabbie Dorate dopo il tramonto.'),
 PISTA('Incontrate di notte il vecchio prospettore e i cacciatori di brill, vicino alle Sabbie Dorate.'),segna('K'),F4()]
V['298']=[T('Gli abitanti di Formicaio implorano il vostro aiuto: di recente diversi membri della loro piccola comunità sono stati vittime di attacchi. Prima un poveretto che viveva in una tana poco profonda ai margini di Formicaio è stato sbranato due giorni fa, in pieno giorno. Hanno sentito le sue grida orribili ma non hanno potuto raggiungerlo per via del sole mortale. Quando vi sono andati dopo il tramonto hanno trovato solo un corpo mutilato. Poco dopo due adulti sono scomparsi da un’altra tana in circostanze simili, lasciando solo un bambino traumatizzato che resta in silenzio…'),{'scelta':[
 op('Chiedete di vedere il corpo della vittima',vai(307)),op('Chiedete di essere condotti dal bambino',vai(314)),op('Ignorateli e andate via',F6())]}]
V['291']=[T('Formicaio è buia e silenziosa. I senzatetto e i poveri si nascondono nelle loro tane, terrorizzati dalla bestia.',
 'Vi sembra di cogliere un’ombra, più scura del cielo stellato, che saetta veloce sopra i deserti…'),{'scelta':[
 op('Attirate giù il Faderay e tendetegli un’imboscata – Inizierà una battaglia.',vai(293)),op('Andate via',F6())]}]
V['293']=[T('L’esca funziona come previsto. Suonate la campanella d’argento e il Faderay tentato compare presto all’orizzonte. Vi gira sopra mentre continuate a suonare, abbassando gradualmente il volo. Alla fine si tuffa dritto su di voi, esattamente come avevate pianificato.'),
 {'combatti':{'foglio':107,'vittoria':317,'sconfitta':331}}]
V['307']=[T('I residenti di Formicaio hanno lasciato il corpo del senzatetto dove l’hanno trovato: in una tana rocciosa poco profonda ai margini delle Fadelands, piena di rifiuti e detriti. Il fetore che esce dalla cavità è così orribile che è difficile costringersi a entrare.'),{'scelta':[
 op('Entrate nel buco e studiate il corpo',tiro(['INT'],10,['Fadelands','Investigation','Medicine','Nature'],[ok('C',ter(),vai(316)),ko(ter(),SOLE(),FC())])),
 op('Cambiate idea e andate dal bambino testimone',vai(314)),op('Andate via',FC())]}]
V['284']=[T('Ora tutto torna. Queste povere persone erano tormentate da un Faderay selvatico, lo stesso che infestava i cercatori di brill delle Sabbie Dorate. Lo rivelate alla gente della zona, presentando la prova della vostra vittoria.',
 'Iniziano i festeggiamenti mentre le fiamme crepitano alte, spargendo scintille nel cielo stellato.',
 'Essendo l’eroe della serata siete obbligati a trattenervi un po’. A un certo punto una donna anziana si avvicina e vi regala un bellissimo fungo dei tunnel più profondi sotto Formicaio, punteggiato di brillanza.'),
 segna('H'),segna('I'),segna('V'),esp(1),{'effetto':'scarta_terrore','q':1},SOLE(2),
 se(['U'],se(['V'],se(['W'],T('Ecco fatto, avete entrambi gli ingredienti! Siete pronti a tornare dall’alchimista fayling. *Nuova Pista:* tornate all’officina dell’alchimista nel Posatoio e create l’elisir che altera i ricordi.')))),F6()]
V['286']=[T('La caduta vi lascia scossi. Ci mettete un attimo a riprendervi. Gli scavatori però non aspettano. Le bestie vi caricano in numero schiacciante: non avete alcuna possibilità. Non puntano subito alla gola: vi trascinano invece nelle profondità dei loro tunnel e verso il nido, ancora sommerso dal ruscello sotterraneo.',
 'L’inondazione vi salva inaspettatamente la vita: quando uno scavatore si tuffa, deve allentare la morsa d’acciaio delle mascelle. In uno di quei momenti ne approfittate per liberarvi e sfuggire sia alla bestia sia all’acqua soffocante.',
 'Feriti e quasi affogati, vi ritrovate nel buio della tana, senza altra scelta che seguirla alla cieca, con gli strilli di un inseguimento folle che risuonano dietro di voi. Perdete ogni senso dello spazio e del tempo vagando nel labirinto umido, finché emergete in un ampio tunnel scavato dall’uomo. Non c’è modo di sapere dove porti: potete solo sperare che non sia di nuovo la caverna e non dritto tra le fauci degli scavatori. Correte avanti.'),
 {'effetto':'ferita','q':1},vai(64)]
V['295']=[T('Vi chiede alcune informazioni di base. Come si chiamavano i vostri genitori? Quanti anni avete? Dove avete imparato il mestiere? Con vostra sorpresa trovare le risposte a domande apparentemente ovvie diventa difficile.',
 'Recuperare ogni informazione è come un viaggio in una fitta nebbia. Solo ora scoprite che il sole ha danneggiato anche i ricordi sepolti più in profondità.',
 'L’uomo aggrotta la fronte per i ritardi, ma poi nota qualcosa. Chinandosi, vi esamina attentamente gli occhi e dice:',
 '«Siete stati toccati dal sole, vero? Dev’esserci molto che non ricordate. Lo Sbiadimento non è uno scherzo. Dovrete badare a voi stessi se volete essere in forma per lavorare. Per fortuna qui c’è un alchimista che prepara una pozione che aiuta chi è stato colpito dal sole. Andate da lui appena potete. Fa un buono sconto ai locali.»',
 'Con ciò vi porge un foglietto con l’indirizzo dell’officina dell’alchimista nel Posatoio. Poi finisce le pratiche, le sigilla e vi stringe la mano.'),
 se(['D'],vai(304)),
 T('Voi e i vostri compagni ricevete ciondoli personalizzati con numeri che vi identificano come minatori registrati dell’Avamposto del Pellicano. Mentre uscite vi investe un’ondata di sollievo. Ora siete liberi di girare e di fermarvi quanto volete. Naturalmente qualcuno finirà per notare che non assolvete a nessun dovere, ma per allora pensate di essere lontani da qui.',
 'Riflettete sulla prossima mossa.',
 'Il permesso dà accesso agli alloggi dei minatori. Poiché gli uomini di Elmonero si sono fatti vedere in miniera, chi vi lavora potrebbe sapere di più su di loro o sul contenuto del vostro forziere rubato.',
 'Potreste anche seguire altre piste scoperte. C’è la questione dell’alchimista, il cui indirizzo stringete ancora. E vale la pena controllare Caleb, che aveva visibilmente difficoltà…'),
 segna('P'),{'missione_via':'Il Posatoio'},{'missione':'Il Posatoio'},NOTTE('Sottofilone',0),F6()]
V['338']=[T('Vedendo quanto è diventata disperata la sua situazione, Logbor cade in ginocchio davanti a voi.',
 '«Pietà, ora lo vedo… È acqua che dovrebbe scorrere all’Avamposto del Pellicano, non sangue. Non versiamone più! I Campi dei Pozzi resteranno aperti a tutti. Incontratemi là dopo il tramonto e vedrete!»'),{'togli_segno':'C'},segna('D'),F4()]
V['342']=[T('Entrate nell’Archivio poco illuminato, l’aria densa di odore di polvere e inchiostro. A una scrivania ingombra di carte il Custode dell’Archivio alza lo sguardo, il peso del lavoro infinito visibile nei suoi occhi stanchi.'),{'scelta':[
 op('Cercate negli archivi della città',tiro(['INT'],9,['Investigation','Scholarship','Vigilance'],[ok('C',vai(345)),ko(SOLE(),FC())])),
 op('Lasciate l’edificio',FC())]}]
V['345']=[T('Non è ciò che c’è nei documenti a infastidirvi, ma ciò che manca. Evidentemente alcune spese, entrate e certe registrazioni della gilda non compaiono nei libri.',
 'Chiedete con aria innocente all’Archivista dove potreste trovare il resto delle spese correnti. Sorride in modo misterioso e vi chiede di aspettare.',
 'Torna affiancato da qualche sgherro torvo e da Crisandra, la gildamistress. Stavolta non sorride. Comincia invece un interrogatorio molto dettagliato, decisa a sapere perché cercate quei dati. Dovete trovare in fretta una storia convincente!'),
 tiro(['CAR'],10,['Charm','Deception','Noble','Outlandish'],[ok('C',vai(355)),ko(vai(343))])]
V['343']=[T('Riuscite a disinnescare la situazione quel tanto che basta per non farvi uccidere dagli scagnozzi della gilda. Tuttavia vi picchiano duramente e, per precauzione, vi confiscano il lasciapassare della gilda. In cambio vi danno una normale tessera di lavoratore. Siete stati retrocessi!'),
 {'effetto':'ferita','q':1},{'togli_segno':'T'},segna('P'),vai(355)]
V['355']=[T('Avete smosso un vespaio, ma almeno siete ancora vivi e potete andarvene liberamente.',
 'Di nuovo in strada capite che cercare informazioni sulle operazioni clandestine della gilda non vi porterà da nessuna parte. Servono nuove piste. Vi chiedete quanta conoscenza resti confusa nella vostra mente, e soprattutto in quella di Caleb, che era il capo della banda di mercenari e lavorava a stretto contatto con la gilda. Forse è ora di procurarsi l’elisir che ripristina la memoria dall’alchimista del Posatoio…'),
 {'missione_via':'Sottofilone'},PISTA('Nuovo Obiettivo: visitate l’alchimista nel Posatoio e ottenete il suo elisir speciale.'),FC()]
V['351']=[T('Un minatore cerca di convincere i funzionari di essere entrato in una camera segreta dentro il piedistallo di Peliago. Afferma di aver visto sale buie, corridoi e porte massicce con una fessura per un disco con il simbolo di un uccello. Non sa però spiegare in modo coerente come sia entrato o uscito. I funzionari lo liquidano come un pazzo e lo buttano fuori.'),
 PISTA('Se il racconto del minatore è vero, cercate un oggetto rotondo a forma di uccello.'),vai(353)]
V['353']=[T('Origliate un uomo cencioso che dice di essere venuto fin da Formicaio, una colonia di mendicanti fuori dalle mura della città, e chiede a gran voce un’udienza con la gildamistress Crisandra. Secondo lui qualcosa rapisce le persone che passano lì la notte.',
 'I funzionari lo liquidano, dicendo che Formicaio è fuori dalla protezione della gilda.'),
 PISTA('Visitate Formicaio di notte se volete aiutarne la gente.'),{'scelta':[
 op('Cercate di entrare nella Gilda degli Scavi',vai(255)),op('Chiedete un lavoro da minatore e un permesso di lavoro',vai(81)),op('Andate via',F4())]}]
V['356']=[T('La donna vi racconta la sua storia.',
 'Un paio d’anni fa il suo amato figlioletto morì in un incidente. Poco dopo trovò un bambino blank che vagava per i deserti, della stessa età di suo figlio. Pensò fosse un segno degli dèi. Lo accolse, lo crebbe tra gli umani e gli diede perfino il nome del figlio defunto: Zaram.',
 'In cambio Zaram lavorò sodo e vissero bene. Purtroppo un giorno andò a lavorare in miniera e non tornò più. Eppure la miniera sostiene che Zaram non si sia mai presentato al turno. La donna ha cercato dappertutto per l’Avamposto del Pellicano il suo ragazzo scomparso. Di recente, al Bazar del Relitto Solare, ha sentito distintamente la sua voce! Purtroppo non si è ripetuta e non è riuscita a trovarne la fonte. Promettete alla donna che terrete d’occhio Zaram.'),
 PISTA('Cercate nel Bazar del Relitto Solare qualsiasi segno di Zaram.'),{'scelta':[op('Visitate Nivril e Caleb',vai(289)),op('Andate via',F4())]}]
V['339']=[T('Un’anziana si aggira per il quartiere, avvicinando chiunque sembri una spada a noleggio. Implorando aiuto, cerca di mettere in mano a chi incontra un paio di monete d’argento ammaccate. La gente la scaccia con disprezzo…'),{'scelta':[
 op('Avvicinate l’anziana',vai(356)),op('Visitate Nivril e Caleb',vai(289)),op('Andate via',F4())]}]


V['241']=[T('Il freddo della notte vi fa rinvenire poco prima di mezzanotte. Giacete, picchiati e legati, tra le macerie che la gente porta in questa discarica perché il sole le divori. In lontananza sentite dei passi: un gruppo di monelli di strada è arrivato per rovistare tra i rifiuti. Nonostante il bavaglio, riuscite ad attirarne l’attenzione. Dopo una bella dose di risate e di scherno per la vostra posizione pietosa, finalmente tagliano le vostre corde.',
 'Vivrete un altro giorno. Tuttavia Logbor di certo non vi darà un’altra occasione di raggiungerlo e di intralciare i suoi «affari» ai Campi dei Pozzi. Sembra che non abbiate altri mezzi per cercare di ripristinare l’accesso libero all’acqua della città, ma restano molte altre piste da seguire.'),
 {'togli_segno':'C'},segna('E'),F6()]
V['304']=[T('Ricevete un decreto ornato che concede a voi e a tutti i vostri compagni, Caleb compreso, i pieni privilegi di membri della gilda. Mentre uscite vi pervade un senso di libertà. Siete liberi di esplorare e di trattenervi quanto volete! Naturalmente qualcuno finirà per notare che non assolvete a nessun dovere, ma per allora pensate di essere lontani…',
 'Riflettete sulla prossima mossa.',
 'L’iscrizione alla gilda dà accesso agli archivi vicini. Poiché la gente di Elmonero lavorava chiaramente per la gilda, gli archivi potrebbero contenere informazioni su di loro, sul loro nascondiglio e sul prezioso carico rubato. Potreste anche seguire altre piste scoperte. C’è la questione dell’alchimista, il cui indirizzo stringete ancora. E vale la pena controllare Caleb, che aveva visibilmente difficoltà con la sconvolgente rivelazione di essere stato Elmonero.'),
 {'togli_segni':['D','E']},segna('T'),esp(1),{'missione':'Il Posatoio'},
 PISTA('Nuovo Obiettivo: visitate di notte l’archivio della gilda nel Posatoio per proseguire l’indagine principale. Potete anche seguire le altre piste trovate finora, visitare l’alchimista nella stessa zona per curare l’esposizione al sole, o controllare Caleb nel suo alloggio in Ala Destra.'),{'scelta':[
 op('Prendete una stanza e riposate (2 brill) – Dopo tutto quello che avete passato meritate una pausa… Mettete il Gruppo al Becco Assetato. Il Sole alla terza casella. Fate l’Accampamento.',{'campo':1},{'setup104':{'scheda':104,'gruppo':'Becco Assetato','sole':2}},F4(),paga=2),
 op('Proseguite senza riposare – Mettete il Gruppo al Posatoio. Il Sole alla prima casella.',{'setup104':{'scheda':104,'gruppo':'Il Posatoio','sole':0}},F4())]}]
V['267']=[T('Valeva la pena ficcare il naso negli angoli bui dell’Avamposto del Pellicano? Sta per scoprirlo a vostre spese. Scoppia una rissa!'),
 {'combatti':{'foglio':108,'vittoria':269,'sconfitta':271}}]
V['269']=[se(['B'],vai(335)),se(['C'],vai(273))]
V['271']=[se(['B'],vai(49)),se(['C'],vai(274))]
V['273']=[T('Quando l’ultimo scagnozzo cade sul pavimento della taverna, l’atteggiamento di Logbor cambia all’istante, come se la sua arroganza fosse morta insieme alla sua guardia.'),esp(1),{'oggetto_casuale':1},{'brill':3},vai(338)]
V['274']=[T('Gravemente feriti, cadete sul pavimento polveroso della taverna. Lottate per non scivolare nel buio, mentre il mondo attorno a voi appare e scompare. Le mani violente degli sgherri di Logbor che vi strappano l’equipaggiamento. La ruvidezza della corda con cui vi legano. Il gelo della notte e gli scossoni della strada mentre vi caricano su un carro e vi portano alle Terre Sbiadite, dove il sole spietato presto cancellerà ogni prova del loro crimine: la vostra stessa esistenza.'),
 {'effetto':'brill','q':-2},NOTTE('Terre Sbiadite',2),vai(241)]
V['186']=[T('Travestiti da facchini e carichi di secchi d’acqua entrate nella cantina e vi trovate in una camera buia e puzzolente. Notate tre schiavi incatenati alle pareti: sono stati trasformati in Sacchi di Pelle da poco, a giudicare dalle ferite aperte dove avrebbero dovuto avere braccia, lingue e occhi. Vene dorate di Divinum guizzano sulla loro pelle tra rivoli di sangue secco. Un gruppo di schiavisti, comandati da un sorvegliante bruto, fa la guardia mentre il cupo plasmavita cura le ferite dei Sacchi di Pelle. In un angolo buio della stanza, coperto da un telo sudicio, giace un mucchio di vasi rotti: i corpi di coloro che non sono sopravvissuti alla «conversione» o forse sono stati giudicati inadatti alla vendita. Siete sconvolti dalla vista e dal fetore, che attira l’attenzione del sorvegliante. Capisce subito che siete intrusi. Al suo comando gli sgherri afferrano le armi e si lanciano avanti. Mentre il plasmavita canta sottovoce, il mucchio di cadaveri in fondo alla stanza comincia a muoversi…',
 'Capite che, se perdete questo scontro, potreste presto unirvi al gruppo di mutilati incatenati alle pareti.'),
 se(['D'],vai(191)),vai(267)]
V['191']=[T('Irrompete, ma i proprietari di questa losca officina sono riluttanti a sguainare le armi.',
 '«Capo», dice uno di loro, «questi forestieri? Ne abbiamo sentito parlare. Si dice che abbiano sbudellato la ciurma di Logbor al Becco Assetato. Noi non ci battiamo con loro!»',
 'Dalla loro uscita segreta sul retro la maggior parte degli sgherri se la svigna. Grazie a questo, il combattimento che segue è molto a senso unico.'),vai(335)]
V['335']=[T('Gli schiavisti non ci sono più e i Sacchi di Pelle approfittano del caos per fuggire.',
 'Perquisite la cantina e capite il suo scopo: non è il laboratorio in cui si creano i Sacchi di Pelle, ma solo un «magazzino» per chi è sopravvissuto al processo e attende il trasporto. La vera officina è ancora da trovare.',
 'Mentre setacciate la camera in cerca di indizi sull’altro luogo, fate una scoperta orribile in uno dei cassetti. È pieno di targhette di lavoratori rilasciate dalla Gilda degli Scavi, alcune visibilmente vecchie… C’è anche una lettera di aspetto recente sigillata con il simbolo di un elmo. «La fortuna continua! Ho due pelli fresche per voi, già infuse: degli sciocchi cacciatori di brill sono incappati in una pozza di Divinum tra le rovine. Le stiamo trattando. Saranno pronte a breve. Luogo e ora dell’incontro restano gli stessi, così come il pagamento: in gemme. D.B.»',
 'Mentre piegate la lettera, riflettendo sul contenuto, un debole bagliore tra il mucchio di targhette di lavoratori attira la vostra attenzione. Una delle targhette dei minatori è incrostata di decine di minuscoli cristalli, ciascuno con una goccia dorata di Divinum. Osservate per un po’ lo scintillio ipnotico. Poi mettete via l’oggetto e lasciate la cantina putrida.'),
 se(['U'],T('Potrebbe essere l’oggetto intriso di Divinum di cui l’alchimista aveva bisogno per finire il lavoro!')),esp(1),{'oggetto_casuale':1},{'brill':3},segna('A'),segna('W'),
 se(['U'],se(['V'],se(['W'],T('Ecco fatto, avete entrambi gli ingredienti! Siete pronti a tornare dall’alchimista fayling. *Nuova Pista:* tornate all’officina dell’alchimista nel Posatoio e create l’elisir che altera i ricordi.')))),FC()]
V['337']=[T('Il vecchio prospettore dwerg aspetta ancora che parliate alla sua squadra di scavo. Potete trovarli in una delle taverne del Becco Assetato durante il giorno.'),FC()]


# ---------- Quartieri (giorno e notte), parte E ----------
V['280']=[SENZA_PASS(),T('Ala Sinistra sta al sicuro all’ombra dell’ala sinistra di Peliago… per gran parte della giornata. Quelle poche ore di sole diretto rendono la zona poco desiderabile, ma chi non ha monete per comprare casa altrove non può lamentarsi. Così fortificano le abitazioni a bunker, in parte interrate, con muri robusti e tetti ancora più robusti.',
 'Ci sono pochi punti di interesse nella zona, tra cui un piccolo tempio di Erid e una porta che collega questo lato dell’Avamposto del Pellicano ai Campi dei Pozzi, l’unica fonte pubblica d’acqua della città. Benché la porta sia chiusa di giorno, alcuni poveri disperati, con specchi e altri oggetti riflettenti, si sono radunati supplicando le guardie di farli accedere ai pozzi. I custodi però sono irremovibili: anche protetti, camminare sotto il sole aperto è troppo pericoloso.'),{'scelta':[
 op('Cercate il luogo descritto dal blank – La traccia del Sole avanza di 2.',SOLE(2),vai(303),senza_segno='A',segno='B'),
 op('Curatevi (1 brill) – Il Personaggio scelto scarta una Condizione Ferita, Sbiancato dal Sole o Trauma. Scegliete ancora.',{'effetto':'scarta_condizione','q':1},{'ancora':'scelta'},paga=1),
 op('Indagate sul trambusto',vai(283)),op('Andate via',F4())]}]
V['290']=[SENZA_PASS(),
 T('Mezzombra è il quartiere più sfortunato dell’Avamposto del Pellicano, una zona pericolosa sotto la punta danneggiata dell’ala di Peliago, esposta ogni giorno a diverse ore di sole diretto. Nessuno sceglierebbe di vivere qui, quindi Mezzombra è la casa dei più poveri. Fanno quel che possono per proteggersi dai raggi mortali, ripararsi in profondi scavi; i più disperati ammucchiano qualunque macerie siano riusciti a trovare per seppellirsi sotto e sopravvivere fino al tramonto. Ancora un giorno, sperano. Un giorno, e quando verrà la notte partiranno di nuovo per la Distesa e questa volta troveranno un tesoro che cambierà finalmente il loro destino.'),
 se(['J'],se(['K'],vai(337),non=True)),se(['J','K'],vai(347),non=True),F4()]
V['300']=[SENZA_PASS(),T('Sottofilone è il quartiere all’ombra del più grande frammento noto del Regno Superiore, il celebre Filone Madre. Questa roccia infranta, ancora adorna di rovine di palazzi dorati, è stata setacciata e scavata a fondo da minatori e cacciatori di tesori.',
 'Chi continua a lavorarci scava per lo più in profondità nella montagna, ma qualcuno vaga anche per le strade e si avvicina discretamente ai viaggiatori, offrendo reliquie e manufatti contrabbandati dalla miniera.'),{'scelta':[
 op('Controllate le reliquie in vendita',vai(359),segnalini_qui=[0,0]),
 op('Mescolatevi ai minatori e chiedete loro degli uomini di Elmonero e del loro nascondiglio',vai(302),segno='P'),
 op('Lavorate in miniera – Questo lavoro orribile e soporifero è solo per i più disperati. La traccia del Sole avanza di 3. Ottenete 1 brill. Scegliete ancora.',SOLE(3),{'brill':1},{'ancora':'scelta'},segno='P',brill_meno=2),
 op('Andate via',F4())]}]
V['359']=[{'segnalino':'qui'},T('Tra le reliquie in vendita qualcosa potrebbe interessarvi.'),{'negozio':{'estrai':[['C','Piccolo']],'prezzo':4}},F4()]
V['330']=[T('A quest’ora il viavai dei viaggiatori si spegne nell’Ala Destra, ma il quartiere è tutt’altro che silenzioso. Si accendono luci in molte case, perché la gente di qui, che di giorno evita il Sole Infranto, tende a condurre una vita notturna.',
 'Da qualche parte al centro della zona c’è la casa di Nivril, dove ora vive Caleb.'),{'scelta':[op('Visitate Nivril e Caleb',vai(272)),op('Andate via',F6())]}]
V['340']=[T('Di notte il Posatoio è tranquillo e pacifico. I cacciatori di tesori si avventurano nella Distesa del Relitto Solare mentre i membri della gilda partono a sorvegliare le spedizioni oltre l’avamposto. Il Palazzo della Gilda è chiuso, ma nella finestra dell’Archivio della Gilda brilla ancora una luce. Dalla vicina officina dell’alchimista giungono suoni di lavoro frenetico.',
 'Una scala di corda che sale al piedistallo della statua ondeggia nella brezza notturna. È una salita lunga e scoraggiante, ma almeno non dovete più temere il sole.'),{'scelta':[
 op('Visitate gli Archivi della Gilda',vai(342),segno='T'),op('Visitate un alchimista locale',vai(264),segno_o=['P','T']),op('Andate via',F6())]}]
V['350']=[T('Qui attorno è tranquillo, tutto il contrario dei vicini Campi dei Pozzi, dove c’è trambusto presso la porta che conduce all’antico letto del fiume. Un gruppo di uomini armati ha sbarrato il passaggio alla folla venuta ai pozzi per placare la sete.'),{'scelta':[op('Andate via',F6())]}]
V['360']=[T('Con la folla vivace di visitatori andata via (non possono restare entro le mura di notte) il mercato non ha nessuno da servire. Il bazar giace assopito e stranamente silenzioso.'),se(['A'],se(['B'],vai(366),non=True)),
 T('Il misterioso carro pesante che sostava ai margini del mercato non c’è più: solo due profondi solchi conducono verso le porte della città.'),F6()]
V['370']=[T('Di notte Mezzombra è vuota e silenziosa.'),F6()]
V['380']=[T('Sottofilone ospita gli alloggi dei minatori e l’ingresso al Filone Madre. A quest’ora la maggior parte dei minatori riposa dopo i lunghi turni.'),{'scelta':[
 op('Mescolatevi ai minatori e chiedete loro degli uomini di Elmonero e del loro nascondiglio',vai(383),segno='P'),op('Andate via',F6())]}]


# ---------- Notte, parte F ----------
ING=lambda: se(['U'],se(['V'],se(['W'],T('Ecco fatto, avete entrambi gli ingredienti! Siete pronti a tornare dall’alchimista fayling. *Nuova Pista:* tornate all’officina dell’alchimista nel Posatoio e create l’elisir che altera i ricordi.'))))
V['390']=[se(['D'],se(['C'],vai(393),non=True)),se(['D'],se(['C'],vai(391))),
 T('Un letto di fiume appena visibile, mezzo sbiadito, serpeggia nel deserto come un pallido serpente, con le rive punteggiate di pozzi. Ogni pozzo scende in profondità per raggiungere quel che resta dell’umidità di questo antico fiume. Sono l’unico accesso pubblico all’acqua potabile dell’Avamposto del Pellicano.',
 'Per un luogo così importante la zona sembra stranamente poco affollata. Ne capite presto la causa: una banda di furfanti blocca l’accesso ai pozzi, respingendo brutalmente ogni povero assetato che tenta di passare. Sono troppi per affrontarli in combattimento. Peggio, le guardie cittadine alla vicina porta non sembrano disturbate dalla loro presenza, il che probabilmente significa che la approvano. Un uomo storpio e denutrito vi afferra per la manica.',
 '«M-mia figlia», gracchia, le labbra screpolate dalla sete. «È malata… Ha bisogno d’acqua. Vi prego, fate qualcosa…»'),{'scelta':[
 op('Pretendete di sapere perché bloccano l’accesso all’acqua fresca',tiro(['CAR'],9,['Intimidation','Large','Leadership','Noble'],[ok(2,vai(396)),ko({'perdi_pf_att':4,'meno':'CAR'},F6())]),senza_segno='E'),
 op('Cercate nei pozzi',vai(386),segno='E'),op('Andate via',F6())]}]
V['391']=[T('Dopo che Logbor ha rinunciato alla sua brillante idea di regolare l’accesso all’acqua potabile, i Campi dei Pozzi pullulano di nuovo delle povere masse dell’Avamposto del Pellicano, che versano il liquido vitale dei pozzi in qualunque oggetto possa servire da recipiente improvvisato.'),F6()]
V['393']=[T('Arrivate giusto in tempo per assistere a uno spettacolo singolare. Le masse assetate si sono radunate come al solito presso la porta della città che dà sui Campi dei Pozzi. Ma i furfanti sono spariti: restano solo due guardie cittadine accanto a un piedistallo di legno eretto davanti alla porta. In cima c’è Logbor, vestito tutto di bianco.',
 '«La notizia della vostra tragica condizione mi ha commosso profondamente!» tuona in modo teatrale. «Negare l’accesso all’acqua fresca… il vostro diritto fondamentale… Scandaloso! Ho giurato di ripristinarlo. E con ciò, l’ho fatto!» Fa un gesto alle guardie, che si scostano. La folla esulta e spinge avanti, riversandosi nei Campi dei Pozzi. Alcuni si chinano a baciare le mani del loro «benefattore» mentre passano, e Logbor non le ritrae dalle loro labbra screpolate. Scuotete la testa incredule, chiedendovi quale nuovo piano subdolo abbia saputo forgiare dalla sua sconfitta. Ma ciò che conta è che nessun altro debba morire di sete all’Avamposto del Pellicano. Anche voi avete la bocca secca, quindi vi avvicinate al pozzo più vicino per riempire la borraccia. Mentre tirate su il secchio, esso raschia le pareti di pietra e rimbalza, versando attorno il prezioso liquido. Chi avrebbe detto che raccogliere acqua è anche un’arte? Quando infine portate il secchio in superficie, trovate dentro alcuni funghi carnosi. State per buttarli via quando notate un luccichio familiare nel tessuto carnoso. Brillanza? È piuttosto strano… Potrebbe valere la pena tenere un esemplare così unico.'),
 esp(1),segna('C'),segna('V'),ING(),F6()]
V['396']=[T('I sedicenti «protettori» dei Campi dei Pozzi hanno più voglia di prendere a pugni i mendicanti che di rispondere alle vostre domande. Tuttavia, annoiato o intimidito dalla vostra insistenza, uno di loro ammette controvoglia di essere stato assunto dal proprietario della taverna più in vista del Becco Assetato, un bolgrim di nome Logbor.',
 'A quanto pare ha concluso che l’acqua fresca dovrebbe essere considerata un servizio più che un diritto, e ha cominciato a venderla, una vecchia moneta arrugginita per brocca. Se volete discutere la sua idea d’affari, dovete andare nell’ufficio di Logbor sul retro della sua taverna durante il giorno.'),
 PISTA('Visitate Logbor nella sua taverna del Becco Assetato di giorno e convincetelo a rinunciare al controllo dei Campi dei Pozzi.'),segna('C'),F6()]
V['386']=[T('Avete la bocca secca, quindi vi avvicinate al pozzo più vicino. Mentre tirate su il secchio, esso raschia le pareti di pietra e rimbalza, versando attorno il prezioso liquido. Chi avrebbe detto che raccogliere acqua è anche un’arte? Quando infine portate il secchio in superficie, trovate dentro alcuni funghi carnosi. State per buttarli via quando notate un luccichio familiare nel tessuto carnoso. Brillanza? È piuttosto strano… Potrebbe valere la pena tenere un esemplare così unico.'),segna('V'),ING(),F6()]
V['383']=[T('Attaccate discorso con i minatori a riposo e partecipate alle loro attività, che consistono soprattutto nel cantare canzoni buffe, giocare d’azzardo e bere vino scadente. Cercate di mimetizzarvi prima di fare le vostre domande. Non riuscite però a scrollarvi di dosso la sensazione che qualcuno vi stia osservando…'),
 se(['F'],T('Dopo le vostre gesta eroiche nelle miniere siete accolti a ogni tavolo di Sottofilone.'),vai(385)),
 tiro(['CAR'],9,['Fadelands','Performer','Resilience','Rural','Sleight of Hand'],[ok('C',vai(385)),ko(T('Nessuno vuole passare del tempo con voi.'),SOLE(3),F6())])]
V['366']=[T('Osservate il carro corazzato mettersi in marcia verso gli stretti vicoli del Becco Assetato. Avanza lentamente, circondato da guardie armate; due balestrieri vigili sono seduti sul tetto. Non potete attaccare direttamente un simile convoglio, ma forse c’è modo di avvicinarsi di soppiatto alla porta chiusa sul retro della carrozza.'),{'scelta':[
 op('Create un blocco stradale davanti al carro – Dovreste riuscire a raggiungere la porta posteriore mentre la squadra è impegnata a sgombrarlo.',tiro(['FOR'],9,['Engineering','Large','Warfare'],[ok('C',vai(368)),ko(vai(367))])),
 op('Avvolgete la strada davanti al carro in una fitta nebbia magica – Dovreste riuscire a raggiungere la porta posteriore mentre cercano la via.',tiro(['INT'],9,['Alchemy','Arcana','Battle Magic','Fire'],[ok('C',vai(368)),ko(vai(367))])),
 op('Cambiate idea e andate via',F6())]}]
V['400']=[T('Di notte i viaggiatori non possono entrare in città, quindi le taverne sono chiuse. Il quartiere è silenzioso e vuoto: qui non c’è nulla da fare…'),{'scelta':[
 op('Chiedete alle guardie della porta di farvi uscire nelle Fadelands – Mettete il Gruppo all’Accesso.',{'setup104':{'scheda':106,'gruppo':APPR,'sole':0}},F6(),segno_o=['P','T']),
 op('Ispezionate la testa della statua di Peliago',vai(403)),op('Andate via',F6())]}]
V['410']=[se(['I','K'],vai(411),non=True),
 T('Siete nella landa desolata, dove i disperati setacciano sabbie già passate al vaglio innumerevoli volte, sperando di trovare anche solo un frammento di brillanza. Dovreste essere davvero disperati per unirvi a loro…'),{'scelta':[
 op('Setacciate le sabbie – La traccia del Sole avanza di 3. Ottenete 1 brill. Scegliete ancora.',SOLE(3),{'brill':1},{'ancora':'scelta'},brill_meno=2),op('Andate via',F6())]}]
V['420']=[T('Le porte dell’Avamposto del Pellicano sono chiuse. Un certo numero di poveri, mendicanti e cercatori di tesori cenciosi sosta fuori, in attesa dell’alba in cui riapriranno. Altri tentano la fortuna nelle terre desolate circostanti…'),{'scelta':[
 op('Unitevi al gruppo di candidati che sta per iniziare la prova di reclutamento – Scartate il Foglio attuale.',{'scheda':0},se(['D'],vai(305)),se(['E'],vai(308)),segno_o=['D','E']),
 op('Chiedete alle guardie di farvi entrare in città – Solo chi ha l’iscrizione alla Gilda degli Scavi o un permesso di lavoro può entrare di notte. Mettete il Gruppo al Becco Assetato.',{'setup104':{'scheda':106,'gruppo':'Becco Assetato','sole':0}},F6(),segno_o=['P','T']),
 op('Aspettate il mattino – Spostate il segnalino del Sole all’ultima casella.',{'sole104_ultimo':1},vai(365)),
 op('Accampatevi – La traccia avanza di 3. Fate l’Accampamento.',SOLE(3),{'campo':1},F6()),
 op('Partite per le terre desolate',F6())]}]
V['430']=[T('La superficie bianca e screpolata delle Terre Sbiadite è completamente priva di ombra di giorno. Questo, unito alla vicinanza alla porta principale, ha spinto la gente dell’Avamposto del Pellicano a usarla come discarica, ripulita ogni giorno dalla luce corrosiva del Sole Infranto.',
 'A quest’ora cominciano ad apparire i primi cumuli di rifiuti. Gruppi di bambini cenciosi li setacciano in cerca di qualcosa di ancora utile.'),{'scelta':[
 op('Cercate indizi sul forziere vuoto – Secondo i monelli e il robivecchi, è stato trovato scartato lungo il margine orientale delle Terre Sbiadite. La traccia del Sole avanza di 1.',SOLE(),tiro(['AGI'],9,['Investigation','Thiefcraft','Vigilance'],[ok('C',vai(428)),ko(SOLE(),ter(),{'ancora':'scelta'})]),segno_o=['Q','Y']),
 op('Andate via',F6())]}]
V['440']=[T('Non dimenticherete mai la salita sul piedistallo della statua di Peliago: una scalata faticosa e inquietantemente lunga su una vecchia scala scricchiolante. Presto lasciate sotto di voi le luci splendenti della città, ormai non più grandi delle stelle che tremolano sopra. Vi aggrappate più forte alla pietra liscia e fredda del monolito, e la statua sopra di voi sembra ora spiegare le ali in un abbraccio di benvenuto.'),
 seK(['Large'],vai(441)),vai(443)]
V['272']=[{'se_segnalino':'qui','vai':10272},se(['P','T'],{'se_senza_oggetto':'Spadone Nero','vai':358}),
 se(['L'],vai(276)),se(['R'],se(['S'],vai(285))),se(['R'],vai(287)),
 T('Caleb si è trasferito in una piccola stanza laterale nel minuscolo appartamento di Nivril. C’è una chiara tensione imbarazzante tra loro. Caleb vi prende da parte, dichiarando di non farcela più! È innamorato di Nivril e vi chiede aiuto per fare il primo passo…'),{'scelta':[
 op('Aiutatelo a creare un bel regalo per Nivril – Con i beni e i materiali delle persone della carovana dovreste riuscire a fare qualcosa di carino. E Caleb è disposto a coprire tutte le spese.',tiro(['AGI'],8,['Alchemy','Artistry','Cityborn','Engineering'],[ok('C',vai(299)),ko(vai(294))])),
 op('Aiutatelo a comporre una bella lettera per Nivril – Un biglietto di ringraziamento ben scritto, con una punta di romanticismo, potrebbe essere proprio ciò che serve a Caleb. Il trucco è non esagerare.',tiro(['INT'],8,['Elder','Lore','Noble','Performer'],[ok('C',vai(299)),ko(vai(294))])),
 op('Rifiutate di aiutarlo – Non avete né tempo né energie per simili futilità!',F6())]}]
V['10272']=[T('Nivril e Caleb non sono pronti a parlare con voi. Dovete tornare più tardi.'),F6()]


# ---------- Notte, parte G ----------
V['385']=[T('Quando passate alle domande specifiche, i vostri compagni si fanno presto silenziosi o perdono interesse. È chiaro che alcune attività della gilda legate agli uomini di Elmonero sono losche e illegali. Presto notate lo strano blank che osserva. Se ne va e torna poco dopo con un paio di cupi esecutori della gilda. Dietro di loro cammina una donna dal sorriso gelido, e i minatori si scostano per lei con timore: Crisandra!',
 'Nel breve tempo trascorso all’Avamposto del Pellicano avete già sentito storie agghiaccianti sulla gildamistress.','Inizia l’interrogatorio. Crisandra vuole sapere perché cercate questo genere di informazioni. Dovete inventare in fretta una storia convincente!'),
 tiro(['CAR'],10,['Charm','Deception','Noble','Outlandish'],[ok('C',vai(355)),ko(vai(377))])]
V['285']=[T('Arrivate alla modesta cerimonia di nozze di Caleb e Nivril. Le persone radunate sono per lo più cacciatori di tesori e mercanti che ricordano Nivril per le molte carovane guidate in salvo attraverso i deserti, ma c’è anche un sacerdote di Omu e un pomposo rappresentante della gilda.',
 'Caleb e Nivril risplendono di felicità mentre si scambiano i voti. Quando vengono dichiarati sposi, un gruppo di bambini li sommerge di petali di fiori: un tocco costoso nelle Fadelands.',
 'Dopo i primi festeggiamenti Caleb vi trova tra gli ospiti. Vi stringe la mano e vi ringrazia ancora per il sostegno nel costruire una nuova vita.','Giura che, se mai avrete bisogno di aiuto nella vostra ricerca, sarà pronto a ricambiare il favore.'),
 esp(1),{'effetto':'scarta_terrore','q':9},segna('L'),{'segnalino':'qui'},F6()]
V['287']=[T('Caleb e Nivril vivono insieme, sempre più vicini e felici di giorno in giorno. Mentre state per concludere la breve visita, Caleb vi prende da parte e rivela il suo piano di chiedere la mano a Nivril. Vi chiede aiuto per rendere l’occasione davvero speciale.',
 '«Vi prego, aiutatemi quest’ultima volta», dice. «Siete letteralmente l’unico amico che ricordo.»'),{'scelta':[
 op('Fornite la musica per la proposta – Un po’ di dolce strimpellare e di voce dovrebbero creare il giusto clima.',tiro(['CAR'],9,['Elder','Lore','Performer'],[ok('C',SOLE(2),vai(292)),ko(SOLE(2),vai(294))])),
 op('Preparate un banchetto sontuoso – Una cena romantica è una buona cornice per ciò che Caleb ha in mente.',tiro(['AGI'],9,['Alchemy','Artistry','Noble'],[ok('C',SOLE(2),vai(292)),ko(SOLE(2),vai(294))])),
 op('Preparate belle decorazioni – Candele, addobbi floreali ed effetti magici dovrebbero rendere speciale il momento.',tiro(['INT'],9,['Arcana','Artistry','Cityborn'],[ok('C',SOLE(2),vai(292)),ko(SOLE(2),vai(294))])),
 op('Rifiutate il vostro aiuto – Non avete né tempo né energie per simili futilità!',F6())]}]
V['294']=[T('«Sarebbe stato un disastro totale!» dice Caleb, vedendo i pessimi risultati dei vostri sforzi congiunti. «Ho una sola possibilità e voglio che sia perfetta. Riproviamo qualche altra volta.»'),ter(),{'segnalino':'qui'},F6()]
V['299']=[T('I vostri sforzi danno frutto. Nivril rivela di sentirsi molto vicina a Caleb e di aver pensato molte volte a come ricambiarlo per il suo sostegno costante durante il viaggio comune nelle Fadelands. Notate che hanno chiaramente molto da dirsi e decidete di andarvene subito, anche se potrebbe essere bene tornare più tardi.'),{'effetto':'scarta_terrore','q':1},segna('R'),{'segnalino':'qui'},F6()]
V['368']=[T('Il diversivo funziona alla perfezione! Mentre le guardie indagano sul problema sulla strada davanti, raggiungete la porta del carro. Dovete ancora occuparvi della serratura per arrivare al blank all’interno. Meglio farlo in fretta, prima che la scorta capisca lo scopo della vostra esca.'),{'scelta':[
 op('Scassinate la serratura',tiro(['AGI'],9,['Artistry','Sleight of Hand','Thiefcraft'],[ok('C',vai(371)),ko(vai(367))])),
 op('Spaccate la serratura – Il modo non sarà discreto, ma dovrebbe funzionare.',tiro(['FOR'],9,['Alchemy','Arcana','Melee'],[ok('C',vai(371)),ko(vai(367))])),
 op('Cambiate idea e andate via',F6())]}]
V['428']=[se(['N'],T('Non trovate nulla di interessante.'),F6()),T('Perlustrate a fondo la zona. Benché ogni giorno il sole cancelli tutto in superficie, qualche detrito sopravvive in piccole fessure o sotto i cumuli più grandi.',
 'Alla fine trovate qualcosa che vi fa battere il cuore. In una crepa del terreno scoprite un pezzo di lavorazione metallica molto simile a quello del vostro forziere. C’è anche un po’ di materiale da imballaggio che doveva proteggerne il contenuto. Tra esso, qualcosa di peculiare: alcuni piccoli componenti e viti di pura brillanza! Non ne conoscete lo scopo, ma potrebbero essere parti di ciò che conteneva il forziere, staccatesi durante il trasporto. Li raccogliete con cura.'),segna('N'),F6()]
V['403']=[T('Ora che le bancarelle e i banchi che circondano la testa di giorno sono stati rimossi, potete osservarla da vicino. È gigantesca!'),{'scelta':[
 op('Guardate dentro il becco',vai(407)),
 op('Arrampicatevi sulla testa per raggiungere l’occhio – L’occhio non è visibile da terra e raggiungerlo richiede di scalare il lato liscio e tondeggiante della testa dell’uccello.',tiro(['FOR'],10,['Athletics','Wild'],[ok('C',vai(409)),ko({'effetto':'ferita','q':1},{'ancora':'scelta'})])),
 op('Andate via',F6())]}]
V['411']=[T('Mentre camminate nella landa desolata, grosse gocce nere cadono all’improvviso proprio davanti a voi. Alzate lo sguardo e vedete una forma scura che oscura per un attimo le stelle. Poi un’altra goccia umida vi cade sulla guancia. La strofinate con le dita e la portate agli occhi.','Sangue!',
 'Sparsi sulla sabbia trovate altre macchie di sangue e pezzi di carne.'),ter(),{'scelta':[
 op('Setacciate le sabbie in cerca di oggetti di valore – La traccia del Sole avanza di 3. Ottenete 1 brill. Scegliete ancora.',SOLE(3),{'brill':1},{'ancora':'scelta'},brill_meno=2),op('Andate via',F6())]}]
V['348']=[T('Si scopre che questa folla ben vestita ma sgarbata è composta da «investitori» seccati: persone che hanno comprato quote dell’impresa mineraria individuale fondata dal dwerg. In qualche modo questo individuo trasandato li ha convinti di conoscere un frammento eccezionalmente ricco delle rovine del Regno Superiore caduto da qualche parte nelle Sabbie Dorate. Ma da molte settimane non riesce a mantenere i profitti promessi. In realtà il dwerg non ha trovato nemmeno un granello di brillanza. Gli investitori sono stufi di essere presi in giro.',
 'Il vostro intervento allenta un po’ la tensione e il dwerg dalla lingua d’oro riesce in qualche modo a negoziare un’altra notte per recuperare il tesoro. Mentre il gruppo di riccastri se ne va, volta verso di voi la testa spettinata.'),
 seK(['Dwerg'],vai(349)),vai(352)]
V['357']=[T('Il dwerg ci mette un po’ a notare la borraccia che gli offrite, ma quando lo fa beve avidamente. Si asciuga la bocca barbuta con uno straccio e un largo sorriso illumina il suo volto stanco. «Grazie. A volte mi esalto tanto da dimenticare di bere… Vedete, so che un grande tesoro è nascosto da qualche parte nelle Sabbie Dorate. Un frammento molto speciale del Regno Superiore… Lo troverò. Ma gli investitori che finanziano la mia impresa mineraria sono così impazienti… Mi accusano di frode!»',
 'All’improvviso vi guarda dritto negli occhi, con lo sguardo stanco che brilla di rinnovata speranza.'),seK(['Dwerg'],vai(349)),vai(352)]
V['349']=[T('Un largo sorriso illumina il viso sporco del dwerg.',
 '«Ma voi!» dice afferrandovi per la spalla. «Voi sapete com’è! È nel nostro sangue dwerg sentire ricchi giacimenti e tesori sepolti… sognarli! Sì, l’ho visto con i miei occhi chiusi, molte volte! Un pezzo del Regno Superiore, un palazzo fluttuante caduto dal cielo… Splendente di Divinum grezzo e pieno di manufatti di pura brillanza… E so che è caduto nelle Sabbie Dorate.»',
 'Il suo sguardo assente torna al presente, il sorriso ancora più largo di prima.',
 '«Dev’essere una delle due rovine che non ho ancora esplorato. Con il vostro aiuto potrei finalmente trovarlo. Basta una notte! Che ne dite di una società, mio buon amico? Posso concedervi una quota gratuita della mia impresa mineraria. Che ne dite?»',
 'L’entusiasmo del dwerg sembra così puro che è difficile non credergli. Ma l’unica pista che ha è un sogno…'),{'scelta':[op('Accettate e stringetegli la mano',vai(354)),op('Rifiutate e andate via',FC())]}]
V['352']=[T('Un largo sorriso illumina il viso sporco del dwerg.',
 '«Ma voi!» dice afferrandovi per la spalla. «Quei riccastri non capiscono, ma ho il sospetto che voi sì. Vedete, è nel mio sangue dwerg sentire ricchi giacimenti e tesori sepolti… sognarli! Sì, l’ho visto con i miei occhi chiusi, molte volte! Un pezzo del Regno Superiore, un palazzo fluttuante caduto dal cielo… Splendente di Divinum grezzo e pieno di manufatti di pura brillanza… E so che è caduto nelle Sabbie Dorate.»',
 'Il suo sguardo assente torna al presente, il sorriso ancora più largo di prima.',
 '«Dev’essere una delle due rovine che non ho ancora esplorato. Mi basta una notte! Posso offrirvi una quota della mia impresa mineraria a un prezzo specialissimo: un brill. Che ne dite?»',
 'L’entusiasmo del dwerg sembra così puro che è difficile non credergli. Ma l’unica pista che ha è il suo sogno…'),{'scelta':[op('Investite nella sua impresa mineraria (1 brill)',vai(354),paga=1),op('Andate via',FC())]}]
V['378']=[T('Spiegate al dwerg la sua condizione unica. Per qualche ragione è eccezionalmente suscettibile all’influenza di misteriose entità del Regno Superiore, intrappolate nelle rovine. Lo usano per riconquistare la libertà. Significa non solo che non si arricchirà, ma che potrebbe liberare in questo mondo qualcosa che sarebbe meglio tenere rinchiuso.',
 'Il dwerg annuisce cupo.','«Potreste avere ragione… Spiega molte cose. Grazie.» Sospira pesantemente. «Ma come diavolo pago ora i miei investitori?»'),vai(341)]
V['379']=[T('Riuscite a persuadere il dwerg che inseguire il sogno di qualche tesoro celeste del Regno Superiore non pagherà mai. Non è mai stata una buona idea e non è la prima volta che fallisce. È ora di lasciar perdere.',
 'Il dwerg annuisce cupo.','«Potreste avere ragione…» sospira, «ma come diavolo pago ora i miei investitori?»'),vai(341)]
V['341']=[T('Il vecchio prospettore dwerg se ne va.',
 'Prima di andarvene date un’ultima occhiata alla camera vuota. Qualcosa brilla debolmente nella polvere, solo una perla di luce… Ma quando la portate agli occhi notate fili dorati di Divinum intrappolati dentro il gioiello. È un ninnolo che vale la pena tenere.'),
 se(['W'],esp(1),non=True),segna('W'),ING(),F6()]
V['333']=[T('Accompagnati dai cacciatori di brill vi inoltrate nel deserto. Il vecchio dwerg scarmigliato fa strada, serpeggiando tra le rovine cadute della dimora divina. Alla fine si ferma presso una delle strutture. A prima vista non sembra diversa dalle altre.',
 '«È questo! È il palazzo che ho visto nei miei sogni!» grida eccitato.',
 'La ciurma, per nulla impressionata, si mette al lavoro. Vi unite alla fatica, colpendo la pietra che ha resistito alla caduta dai cieli. Dopo ore di lavoro estenuante, finalmente cede, scoprendo l’ingresso di una piccola camera, apparentemente vuota a parte mucchi di macerie e qualche pezzo di brillanza poco appariscente sparso attorno. Mentre state per entrare nella cavità sentite un improvviso soffio d’aria, come se qualcosa di invisibile fosse appena volato sopra la vostra testa verso il deserto aperto. Era una risatina eco quella che avete appena sentito?',
 'Il dwerg si lascia cadere pesantemente, si appoggia alla pietra e nasconde il volto peloso tra le mani. Dopo aver pagato i cacciatori di brill gli restano solo una manciata di pezzi di brillanza piegati. Ve ne porge qualcuno: la vostra parte della compagnia.',
 '«Sapete che c’è, amico mio?» All’improvviso scatta in piedi con nuova energia. «Farò un altro sogno. Vedrò un’altra rovina, proprio come ho visto tutte le altre. Erano tutte vere! E la prossima… forse la prossima mi farà ricco.»'),{'scelta':[
 op('Spiegategli che è usato da entità che vogliono liberarsi dalle macerie',vai(378),chiavi=CK('Arcana','Battle Magic','Support Magic')),
 op('Convincetelo a smettere di sprecare la vita inseguendo sogni',tiro(['CAR'],9,['Charm','Cityborn','Diplomacy'],[ok('C',vai(379)),ko(T('Si rifiuta di crederci!'),vai(341))])),
 op('Lasciate che decida da solo il suo destino',vai(341))]}]
V['364']=[T('Hogra è grata per il vostro aiuto e accetta di prestarvi quello del Capitolo. Poco dopo assalite la cantina con forza schiacciante.'),vai(335)]
V['344']=[T('Alla fine individuate un piccolo santuario addossato al muro del quartiere. Dentro trovate una bolgrim dai capelli grigi con un’armatura da Scudo di Luna malconcia e un dwerg sbiancato dal sole, con la pelle coperta di macchie bianche come la neve.',
 '«Mi chiamo Hogra», dice la donna. «E quello che vedete è due terzi del ramo delle Fadelands del Capitolo.»',
 'Poi rivela che negli ultimi anni i fondi e le provviste che dovrebbero ricevere da Evershade ogni due mesi si sono misteriosamente esauriti. E come se non bastasse, diversi fratelli sono morti o rimasti feriti cercando di proteggere la gente nei deserti, lasciando solo lei, il dwerg e un esploratore che è andato sotto copertura per seguire la pista delle provviste scomparse.',
 'Spiegate perché siete venuti e il volto di Hogra si incupisce. «Non mi aspettavo che un simile male mettesse radici all’Avamposto del Pellicano. Eppure, se dobbiamo agire, prima ci serve il vostro aiuto.»'),{'scelta':[
 op('Date al capitolo delle Fadelands parte del vostro equipaggiamento – Con parte del vostro equipaggiamento potrebbero tornare in lotta in un attimo. Potete scartare C+1 Oggetti non di Missione né di base di almeno due tipi diversi per andare alla 364. Altrimenti scegliete ancora.',{'scarta_scelto':1},vai(364)),
 op('Fate una grossa donazione al capitolo delle Fadelands – Con abbastanza denaro Hogra potrebbe assoldare mercenari per svolgere parte del lavoro del capitolo finché non riceve rinforzi (10 brill).',vai(364),paga=10),
 op('Aiutate Hogra a organizzare una campagna di reclutamento per rimpolpare i ranghi – Ci vorrà un giorno intero! Il segnalino Tempo avanza di 1.',{'giorno104':1},vai(364)),
 op('Cambiate idea e assalite voi stessi la cantina – Inizierà una battaglia.',vai(186)),
 op('Andate via',F6())]}]


# ---------- Notte, parte H ----------
V['377']=[T('Riuscite a disinnescare la situazione in modo che i furfanti della gilda non vi uccidano.',
 'Tuttavia vi picchiano duramente per aver ficcanasato, fermandosi solo quando gli altri minatori mormorano scontenti.',
 'Di nuovo in strada capite che cercare informazioni sulle operazioni clandestine della gilda non porterà a nulla. Servono nuove piste. Vi chiedete quanta conoscenza resti confusa nelle vostre menti, e soprattutto in quella di Caleb, che guidava la banda di mercenari e lavorava a stretto contatto con la gilda. Forse è il momento di cercare l’elisir che restituisce i ricordi presso l’alchimista del Posatoio…'),
 PISTA('Visitate l’alchimista nel Posatoio e ottenete il suo elisir speciale.'),{'effetto':'ferita','q':1},F6()]
V['292']=[T('I vostri sforzi danno frutto. Nivril è piacevolmente sorpresa e accetta di sposare Caleb. Cominciano subito a pianificare le nozze e vi chiedono di tornare tra un po’.'),
 {'effetto':'scarta_terrore','q':1},segna('S'),{'segnalino':'qui'},F6()]
V['354']=[T('Il vecchio dwerg vi stringe vigorosamente la mano e vi porge un pezzo di carta spiegazzato che conferma che possedete una quota della sua impresa mineraria. Solo allora l’espressione del suo viso cambia, facendosi più seria.',
 '«C’è una sola questione da risolvere prima di arrivare al tesoro, amico mio», ammette. «Vedete, spaccare i frammenti più grandi delle rovine non è un lavoro per un uomo solo. Serve un’intera squadra. I miei cacciatori di brill se ne sono andati quando ho finito le monete. Ho offerto di pagarli in quote, ma quegli stolti senza fantasia non erano interessati! Ora passano le serate in qualche pessima bettola del Becco Assetato. Potreste convincerli a fare una notte di onesto lavoro? Una notte è tutto ciò che chiedo! Quando avrete il loro aiuto, incontratemi alle Sabbie Dorate dopo il tramonto.»'),
 segna('J'),PISTA('Visitate i cacciatori di brill nel Becco Assetato di giorno e convinceteli a dare una mano un’ultima volta.'),FC()]
V['371']=[T('Tirate fuori dal carro lo Skinbag sorpreso e lo trascinate in un vicolo buio. Per fortuna il blank non oppone resistenza. Insieme seminate l’inseguimento e trovate un nascondiglio in una baracca abbandonata. Vi lasciate cadere per riprendere fiato e ordinare i pensieri. Ci sono così tante cose che vorreste sapere dello Skinbag, ma così pochi modi per comunicare! Intanto il blank percorre la stanza polverosa, faticando a mantenere l’equilibrio, chiaramente non abituato alle sue menomazioni… È in stato di shock? Solo allora ricordate che la mancanza di occhi non significa che i blank non possano vedere. Sta cercando qualcosa!',
 'Lo aiutate a frugare tra cesti e casse che sceglie. Alla fine trovate un vecchio pennello. Quando il blank si china e lo prende in bocca capite le sue intenzioni: è così che potete comunicare! Trovate in fretta un po’ di fuliggine e mettete il blank davanti a un muro. Poi cominciate a fare domande e, molto lentamente, ottenete le risposte.',
 'È venuto dalle Fadelands molto tempo fa. Una brava donna di Ala Destra lo ha accolto trattandolo come il figlio defunto. Gli ha persino dato lo stesso nome: Zaram. Per mantenere la nuova famiglia il blank si è fatto assumere come minatore. Una notte ha trovato qualcosa di raro: una pozza di Divinum selvaggio che si è legata a lui all’istante. Le voci sulla sua «fortuna» si sono diffuse subito per Filone Madre…',
 'Lo hanno preso mentre tornava dal turno. Un gruppo di sgherri lo ha assalito in un cunicolo buio e lo ha steso. Dopo, quasi tutto ciò che Zaram ricorda è dolore. Gli hanno portato via le braccia, strappato la lingua e lo hanno lasciato incatenato in una stanza buia. C’erano altri, mutilati come lui. Alcuni sono morti. Alcuni sono ancora lì. Sospetta che altri Skinbag siano tenuti da qualche parte nell’Ala Sinistra, perché ricorda di aver visto un cancello laterale attraverso una crepa nel muro. Zaram vi supplica di aiutarli.',
 'Mentre la vernice della tragedia di Zaram si asciuga, vi chiedete che fare di lui.'),
 {'togli_segno':'A'},segna('B'),{'scelta':[
 op('Uccidete Zaram e prendete il suo Divinum',vai(382)),
 op('Riportate Zaram alla sua «madre» nell’Ala Destra',vai(384))]}]
V['407']=[T('Entrate nel becco, ma una puzza orrenda vi respinge subito. Gli abitanti del distretto del Becco Assetato hanno trasformato la bocca aperta della divinità in una latrina pubblica…'),vai(403)]
V['409']=[T('Salite fino in cima alla testa e notate una luce blu che dall’occhio aperto di Peliago brilla verso le stelle. Avvicinandovi con cautela all’occhio scoprite che è in realtà un ingresso nella testa.',
 'Dentro trovate una vasta camera coperta di strane lettere e simboli debolmente luminosi. Sentite un ronzio particolare. Ascoltando attentamente capite che sono parole in una lingua straniera.',
 'La vostra mente comincia a riempirsi di strane immagini…'),vai(401)]
V['441']=[T('La vostra stazza imponente si è spesso rivelata un grande vantaggio nei viaggi, ma stavolta diventa un pericolo. Uno dei pioli consumati cede sotto il vostro peso e si spezza. Penzolate impotenti appesi alle mani, supplicando in silenzio che il piolo rimasto regga. Guardare giù non vi calma, ma di certo vi motiva a tirarvi su. Vi prendete un momento per riprendere fiato e continuate la salita. Ogni Personaggio con «Large» ottiene 1 terrore.'),vai(443)]
V['443']=[T('La cima del piedistallo è bianca e liscia, bruciata da secoli di esposizione al Sole Infranto. Dovete badare ai passi su questa superficie vitrea, soprattutto quando vi distrae la vista mozzafiato dell’Avamposto del Pellicano sotto di voi e dell’infinita vastità che si stende oltre. In una nicchia ombrosa e sicura tra i piedi della statua notate una baracca malandata e una fila di grossi pali conficcati saldamente nel terreno. O almeno così sperate, dato che vi sono legati diversi Faderay addestrati.'),
 se(['O'],vai(447)),
 T('Una delle bestie, la più grande del branco, è visibilmente a disagio. Si divincola dai legacci, tirando le corde che la fissano ai pali, e… geme? Non avete mai sentito un suono simile, a metà tra un corno grave e un fischio, ma percepite in esso una nota di dolore.'),{'scelta':[
 op('Avvicinatevi al Faderay più grande',vai(445),senza_segno='O'),op('Studiate il panorama',vai(405)),op('Andate alla costruzione',vai(444)),op('Andate via',F6())]}]
V['447']=[{'scelta':[op('Studiate il panorama',vai(405)),op('Andate alle costruzioni',vai(444)),op('Andate via',F6())]}]
V['405']=[T('Ammirate lo splendido panorama dell’Avamposto del Pellicano di notte. All’improvviso notate un pallido bagliore azzurrognolo nell’orbita della testa gigante e staccata di Peliago che giace nel distretto del Becco Assetato. La luce non somiglia a una torcia né a una lampada. Vi chiedete che cosa stia accadendo laggiù…'),PISTA('Visitate la testa della statua di Peliago di notte.'),vai(443)]
V['433']=[T('Questa notte la zona è stranamente silenziosa: i cacciatori di brill hanno abbandonato il lavoro, spaventati dalle voci sullo «Spettro». Alzando lo sguardo, le stelle appena sopra l’orizzonte sembrano svanire per un attimo, oscurate da un’ombra che scivola silenziosa nel cielo.'),{'scelta':[
 op('Attirate a terra il Faderay e tendetegli un’imboscata – Inizierà una battaglia.',vai(293)),op('Andate via',F6())]}]


# ---------- Notte, parte I ----------
V['382']=[T('In un lampo sferrate il colpo letale e guardate il volto privo di tratti del blank contorcersi dal dolore mentre cade a terra. Era sorpreso, vi chiedete? O non si aspettava altro? Quando i fili dorati di Divinum cominciano a spuntare dal corpo morto e a fluire verso le vostre vene, dimenticate tutto di Zaram e della sua misera vita.'),{'divinum':'tutti'},vai(389)]
V['384']=[T('Lasciate riposare Zaram per un po’ e poi lo riaccompagnate a casa, dalla donna che lo ha accolto. La sua «madre» trasale vedendo quel guscio mutilato sulla porta.',
 '«Zaram? Figlio mio! Che cosa ti hanno fatto?» grida abbracciandolo.',
 'Parlano a lungo usando una tavoletta d’argilla, e la donna versa più lacrime a ogni parola scritta. Alla fine annuisce e va a prendere da un’altra stanza una piccola scatola di quercia. Dentro c’è una fiala.',
 '«L’ho comprata per me quando ho perso il mio primo figlio», spiega, sollevando la fiala davanti agli occhi. «Senza di lui non mi restava nulla in questo mondo… poi ho trovato Zaram. Fragile come un bambino smarrito… Il mio povero, dolce ragazzo.»',
 'Accarezza la guancia di Zaram e gli porge la fiala, e capite che cosa sta per fare il blank. Cercate di convincerlo a cambiare idea.',
 '«Quale vita potrebbe avere che valga la pena di essere vissuta?» interviene la madre, trattenendo le lacrime. «È una sua decisione, l’ultima forma di indipendenza che gli resta. Dovete rispettarla!»',
 'Si dicono gli addii e si versano altre lacrime. Poi Zaram beve il veleno. Presto fili dorati di Divinum cominciano a spuntare dal suo corpo morto, in cerca di un nuovo contenitore, e si legano al vostro corpo.',
 '«Grazie», sussurra la donna, coprendo il viso immobile del figlio con un pezzo di stoffa. «Avete restituito la vita a Zaram, anche se solo per un poco…»',
 'Ve ne andate, decisi a trovare gli autori della tragedia a cui avete appena assistito.'),
 {'divinum':'scelto'},SOLE(),{'setup104':{'scheda':106,'gruppo':'Ala Destra','sole':0}},vai(389)]
V['389']=[T('Avete segnato il destino del blank, ma all’Avamposto del Pellicano ci sono altri Skinbag. Esiste anche un luogo in cui avviene la loro orribile trasformazione in gusci mutilati. Ci sono persone che la eseguono… Se volete trovarle, dovete indagare nella zona di giorno, quando è più facile nascondersi tra la folla.'),
 PISTA('Visitate l’Ala Sinistra di giorno e cercate di trovare il covo dei mercanti di schiavi.'),se(['U'],vai(392)),F6()]
V['392']=[T('Un laboratorio progettato per trasformare le persone in contenitori di Divinum sembra un posto dove trovare anche oggetti carichi di potere. Proprio ciò che ha menzionato l’alchimista…'),F6()]
V['355']=[T('Avete smosso un vespaio, ma almeno siete ancora vivi e liberi di andarvene.',
 'Di nuovo in strada capite che cercare informazioni sulle operazioni clandestine della gilda non porterà a nulla. Servono nuove piste. Vi chiedete quanta conoscenza resti confusa nelle vostre menti, e soprattutto in quella di Caleb, che guidava la banda di mercenari e lavorava a stretto contatto con la gilda. Forse è il momento di cercare l’elisir che restituisce i ricordi presso l’alchimista del Posatoio…'),
 PISTA('Visitate l’alchimista nel Posatoio e ottenete il suo elisir speciale.'),FC()]
V['435']=[T('I Custodi dei Faderay vi liquidano. Tuttavia il lieve irrigidirsi delle loro posture e l’occhiata rapida che si scambiano suggeriscono che c’è qualcosa che non vogliono farvi sapere. Tornano al loro gioco, il popolare «Poker di Dadi delle Fadelands». Mentre i dadi rotolano e le monete tintinnano sul tavolo, pensate a come estorcere le informazioni. Attaccare o anche solo minacciare membri della Gilda degli Scavi è fuori questione…'),{'scelta':[
 op('Offrite di giocare a dadi per le informazioni e giocate onestamente – Il gioco sembra semplice, ma potreste perdere qualche moneta se i dadi non vi assistono.',vai(436)),
 op('Offrite di giocare a dadi per le informazioni e barate – Sembrano giocatori esperti. Sarà molto difficile truffarli.',vai(438)),
 op('Andate via',F6())]}]
V['436']=[T('Prendete nove dadi D12 e dividetene in tre gruppi da tre. Uno è il vostro, gli altri due sono dei custodi. Tirate e confrontate: tris, scala, coppia, dado più alto. (Nella versione digitale il round è risolto con una prova.)'),
 {'tiro':{'att':['CAR'],'diff':9,'bonus':[],'esiti':[ok('C',vai(437)),ko(T('Perdete il round e 1 brill.'),{'brill_perdi':1},vai(10436))]}}]
V['10436']=[{'scelta':[op('Giocate un altro round',vai(436)),op('Tentate invece di barare',vai(438)),op('Andate via',vai(443))]}]
V['438']=[T('I Custodi dei Faderay vi osservano da vicino: un gioco di prestigio non sarà facile sotto una simile sorveglianza…'),tiro(['AGI'],10,['Deception','Sleight of Hand','Thiefcraft'],[ok('C',vai(437)),ko(vai(439))])]
V['439']=[T('Vi beccano con le mani nel sacco! Scoppia una brutta rissa, dopo la quale decidete che è meglio lasciare la zona per un po’.'),{'perdi_pf_att':4,'meno':'FOR'},SOLE(2),{'setup104':{'scheda':104,'gruppo':'Il Posatoio','sole':0}},F4()]
V['437']=[T('Quando l’ultimo dado smette di rotolare, segnando la sconfitta dei Custodi dei Faderay, quelli serrano i pugni e digrignano i denti. Ma onorano la loro parte della scommessa.',
 '«Di recente abbiamo portato un piccolo da addestrare», spiega uno dei custodi. «Un animale dannatamente intelligente. Ma due volte più cattivo degli altri! Quel furbo imparò tutti i trucchi in un attimo, ma fingeva solo di essere addestrato per ottenere ciò che voleva.» Il custode si arrotola la manica, mostrando una ferita infetta. «E quello che voleva era assaggiare la pelle di noi custodi. Cattivi morsicatori, quelle razze. Quando quel diavolo piatto ha inghiottito intero uno dei nostri amici, abbiamo deciso di abbatterlo… Ma è scappato e non è più tornato.»',
 'Potrebbe darsi che il Faderay fuggito abbia preso gusto alla carne, o che cerchi vendetta per l’addestramento, certo fatto a colpi di frusta.',
 '«Volete prendere quel bastardo?» Il custode vi porge una piccola campanella d’argento. «Provate questa. Faceva parte dell’addestramento della razza. Suonate e dovrebbe venire in cerca di vendetta.»'),
 se(['K'],se(['J'],vai(454),non=True)),se(['H'],se(['I'],vai(452),non=True)),F6()]

V['442']=[T('Vi scacciano con risate crudeli, e uno di loro dice: «Gli sta bene, a quella dannata bestia. L’ho nutrita da quando era più piccola della mia mano. E guardate come mi ha ripagato!»','Agita verso di voi il moncone della mano sinistra.','«Se credete che queste creature abbiano un briciolo di compassione, ho una statua di Peliago da vendervi!»','Ridono tutti, senza interrompere la partita.'),{'segnalini_via_qui':1},{'scelta':[op('Chiedete loro del Faderay ribelle',vai(435),segno_o=['H','K']),op('Andate via',vai(443))]}]
V['444']=[T('Vi avvicinate alla baracca. Dentro è buio, ma notate due Custodi dei Faderay sdraiati a un tavolo traballante a giocare a dadi. Le loro mani e i loro volti sono pieni di cicatrici, e le uniformi impolverate portano i sigilli della Gilda degli Scavi.','Vi lanciano un’occhiata ostile ma non interrompono la partita.'),{'scelta':[
 op('Chiedete del Faderay ribelle che minaccia Formicaio',vai(435),segno='H',senza_segno='I'),
 op('Chiedete del Faderay ribelle che minaccia i cacciatori di brill',vai(435),segno='K',senza_segno='J'),
 op('Dite loro che il loro animale più grande soffre',vai(442),segnalino='qui'),
 op('Giocate d’azzardo con loro – Il gioco si chiama Poker di Dadi delle Fadelands, e sembra un bel modo di perdere qualche moneta!',vai(900)),
 op('Chiedete ai custodi un passaggio su uno dei Faderay (1 brill) – Non c’è modo più rapido per spostarsi per l’avamposto! Mettete il Gruppo in qualsiasi spazio tranne Filone Madre.',F6(),paga=1),
 op('Andate via',vai(443))]}]
V['445']=[T('Il Faderay inquieto indossa un complicato insieme di imbracature. Nell’ombra vicina vedete una piattaforma di legno con una pesante balestra montata su un cuscinetto girevole che sembra adattarsi all’imbracatura. Questo Faderay non è un semplice animale da soma, capite: è una macchina da guerra!',
 'Osservando meglio l’imbracatura scoprite il motivo dell’agitazione della bestia: una delle catene, distesa sul dorso e sotto le ali, è stretta troppo. Anelli di metallo penetrano alla base della sua pinna enorme ma delicata, facendo soffrire l’animale a ogni movimento.',
 'Il Faderay ferito sibila un avvertimento mentre cercate di avvicinarvi di lato. Sapete bene che, senza le catene, vi inghiottirebbe intero.'),{'segnalino':'qui','se_zero':1},{'scelta':[
 op('Mostrate al Faderay che non intendete fargli del male e alleviate il suo dolore',SOLE(),tiro(['CAR'],9,['Animal Handling','Medicine','Nature','Rural'],[ok(4,vai(446)),ok(2,T('Tenta di mordere! Ritraete le mani e ve ne andate appena in tempo.'),vai(443)),ko(T('Vi morde!'),{'perdi_pf_att':4,'meno':'AGI'},vai(443))])),
 op('Andate via',vai(443))]}]
V['446']=[T('Vi avvicinate con cautela alla bestia e allungate lentamente la mano verso l’imbracatura per slacciarla. Il Faderay sbatte nervosamente le ali, ansimando di dolore, ma si calma subito quando allentate la presa della catena. Guardando nei suoi occhi scuri e imperscrutabili non sapete se il Faderay capisca il vostro gesto o abbia alcuna idea di concetti come la gratitudine.'),segna('O'),{'segnalini_via_qui':1},vai(443)]
V['401']=[T('Vedete quello che sembra un alone dorato posato su un pezzo di stoffa scura e scintillante con una gemma radiosa al centro. Poi, quando la scala di questa visione vi colpisce, capite di guardare gli ultimi minuti del Regno Superiore. L’alone attorno al sole simile a una gemma è fatto di palazzi collegati degli dèi, giardini lussureggianti e templi magnifici. Tutto sta morendo, le strutture cadono a pezzi e si sciolgono nella luce selvaggia del Sole Infranto. Mentre il Regno Superiore muore, alcune sue parti si staccano e sfrecciano verso il mondo lontano: il vostro mondo. Vedete dèi sepolti in sarcofagi protetti dalla magia sfrecciare nel vuoto. Vedete giganteschi costrutti meccanici portare in salvo preziosi profughi.',
 'Poi la visione cambia. Siete in profondità sottoterra, davanti a una porta intricata che custodisce qualcosa di importante. Un viaggiatore stanco la chiude e rimuove dal meccanismo di apertura un oggetto tondo a forma di uccello.',
 'Intravedete la strana serratura: un piccolo labirinto con servitori meccanici ancora più piccoli che spingono e tirano sfere magnetiche verso quattro fori.','Poi la visione finisce. Siete di nuovo nella testa vuota del dio, stranamente rinvigoriti.'),SOLE(),
 {'se_segnalini_meno':1,'passi':[{'effetto':'favori','q':1}]},{'segnalino':'qui','se_zero':1},vai(403)]
V['900']=[T('Mettete 3 brill in questo spazio. Prendete nove dadi D12 e dividetene in tre gruppi. (Nella versione digitale il round è risolto con una prova.)'),
 {'tiro':{'att':['CAR'],'diff':9,'bonus':[],'esiti':[ok('C',{'brill':1},vai(10900)),ko(T('Perdete il round.'),{'brill_perdi':1},vai(10900))]}}]
V['10900']=[{'scelta':[op('Giocate ancora',vai(900)),op('Andate via',vai(443))]}]


# ---------- lotto J ----------
V['452']=[T('Avete tutte le informazioni che vi servono: è probabile che il Faderay fuggito, intelligente e vendicativo, sia quello che tormenta la gente dell’Avamposto del Pellicano. Con la campanella dei custodi in tasca, un piano prende forma quasi subito. È ora di tornare a Formicaio!'),
 {'togli_segno':'H'},segna('I'),PISTA('Tornate a Formicaio e cercate di attirare e sconfiggere il Faderay selvatico.'),F6()]
V['454']=[T('Sapete tutto ciò che c’è da sapere: lo «Spettro» che tormenta i cacciatori di brill è probabilmente il Faderay fuggito. Con la campanella dei custodi in tasca, un piano prende forma quasi subito. È ora di tornare alle Sabbie Dorate e affrontare la bestia!'),
 segna('J'),PISTA('Andate alle Sabbie Dorate e attirate il Faderay ribelle perché vi attacchi!'),vai(443)]
V['448']=[T('Il Faderay si rivela un nemico temibile, ma niente che non possiate gestire. Presto giace immobile nella sabbia, come un gigantesco specchio tra le dune. Tagliate la punta della sua coda, un aculeo che farebbe un ottimo pugnale. Vi servirà come prova della vittoria. Poco dopo entrate nella pessima taverna del Becco Assetato e gettate il trofeo del Faderay sul tavolo davanti ai cacciatori di brill. Sono così sorpresi che non badano alle bevande rovesciate. Meglio battere il ferro finché è caldo, quindi, prima che possano inventare una scusa, li accompagnate in fretta dal prospettore dwerg alle Sabbie Dorate.'),
 esp(1),{'effetto':'cura','q':0},{'effetto':'scarta_terrore','q':1},{'dai_oggetto':'Pungiglione del Faderay'},{'oggetto_casuale':1},SOLE(),vai(333)]


# ---------- lotto K ----------
V['325']=[T('Siete in un freddo corridoio di Filone Madre, barcollanti per la stanchezza. Poco fa siete sopravvissuti a una battaglia pericolosa e avete scoperto che Caleb e Drughan Elmonero sono la stessa persona. Caleb non prende bene la notizia. Improvvisamente pallido, fa qualche passo indietro, lontano dai suoi ex scagnozzi inginocchiati davanti a lui. Poi corre, fuggendo tra la folla di minatori attirata dal rumore. I suoi uomini sono sorpresi e confusi. Prima che decidano di seguirlo, scompare nel labirinto di Filone Madre.',
 'Intanto un rappresentante della gilda sbircia nello scavo in cui avete appena combattuto. Sospira e dice:','«Le divinazioni indicavano un grosso filone qui. Ma il Sovrintendente deve aver falsato le nostre letture. Non c’è nulla di valore.» Poi vi guarda con aria di giudizio…'),
 se(['D'],se(['F'],vai(326))),se(['D'],vai(327)),se(['E'],se(['F'],vai(328))),se(['E'],vai(329))]
V['326']=[T('Il membro della gilda non è colpito dalle vostre azioni. Pur avendo completato il compito, avete anche rischiato inutilmente la vita per salvare qualche minatore.',
 '«Non so se tenevate davvero alle loro vite o volevate solo mettervi in mostra, ma la gilda non incoraggia nessuna delle due cose. Dovreste guidare da dietro e usare risorse più economiche al vostro posto. Passate, ma spero che mettiate presto a posto le vostre priorità.» Vi porge un piccolo tagliando e continua:',
 '«Ecco la conferma del superamento della prova. Potete tornare alla Sala della Gilda per reclamare l’iscrizione.»'),vai(313)]
V['327']=[T('L’osservatore della gilda è soddisfatto. Benché l’area che avete scoperto non sia particolarmente promettente, avete completato il compito in modo ammirevole.',
 '«Ecco un premio speciale», dice l’uomo. «E non preoccupatevi per i minatori morti. La Gilda degli Scavi apprezza chi sa guidare da dietro e sacrificare risorse più economiche. Ed ecco la conferma del superamento della prova. Potete tornare alla Sala della Gilda per reclamare l’iscrizione.»'),{'brill':3},vai(313)]
V['328']=[T('L’osservatore della gilda è soddisfatto! Benché l’area che avete scoperto non sia particolarmente promettente, avete completato il compito in modo ammirevole.',
 '«La gilda apprezza sempre quando un semplice lavoratore si fa avanti e si assume una responsabilità maggiore. Il vostro lavoro ha messo in imbarazzo le nostre guardie molto più pagate e ha aiutato a risparmiare le risorse della gilda. Ecco un premio speciale. Ed ecco la conferma del superamento del periodo di prova. Ora potete andare all’ufficio minerario a reclamare il permesso di lavoro.»'),{'brill':1},vai(323)]
V['329']=[T('L’osservatore della gilda non è molto colpito. L’area che avete scoperto non è particolarmente promettente e il vostro gruppo ha perso molte persone per raggiungerla.',
 '«Superate in via condizionale il periodo di prova. Ma la gilda si aspetta di meglio in futuro. Perdite simili in un compito così semplice non sono davvero sostenibili, sapete? Comunque, ora potete andare all’ufficio minerario a reclamare il permesso di lavoro.»'),vai(323)]
V['317']=[se(['I'],se(['H'],vai(332),non=True)),se(['J'],se(['K'],vai(448)))]
V['331']=[T('Il Faderay si rivela un nemico temibile, più di quanto foste pronti ad affrontare. Giacete sconfitti nella sabbia, guardando la bestia che si prepara a divorarvi vivi. Le sue fauci spalancate si avvicinano sempre più… All’improvviso sentite grida e forti botti. Alcuni curiosi che avevano assistito allo scontro da lontano hanno ora trovato il coraggio di intervenire. Riescono a scacciare il Faderay con le torce e a trascinarvi, impotenti, al riparo. Vi medicano le ferite, facendo tutto il possibile per rimettervi in piedi, in parte per gratitudine per il vostro tentativo di sconfiggere la creatura, in parte per il senso di colpa di non essersi uniti allo scontro.',
 'Il Faderay si aggira però ancora nella notte…'),{'effetto':'cura','q':1},{'brill_perdi':1},SOLE(2),F6()]
V['332']=[T('Alla fine il Faderay precipita al suolo duro. Trascinate la sua carcassa davanti a Formicaio, dove i poveri escono acclamando il vostro nome.',
 'Cominciano i festeggiamenti, con fiamme che scoppiettano alte e mandano scintille nel cielo stellato.',
 'Da eroi della serata dovete trattenervi un po’. A un certo punto un’anziana si avvicina e vi dona un bel fungo delle gallerie più profonde sotto Formicaio, screziato di brillanza. Ricevete anche un aculeo affilato di Faderay come ricordo della vittoria.'),
 segna('H'),segna('V'),ING(),esp(1),{'effetto':'scarta_terrore','q':1},{'dai_oggetto':'Pungiglione del Faderay'},{'oggetto_casuale':1},SOLE(2),{'brill':2},F6()]
V['347']=[T('Seguite un coro di voci alzate e ne trovate l’origine. Un gruppo di uomini e donne chiaramente irritati circonda un vecchio dwerg scarmigliato, strattonando i suoi stracci polverosi e sventolandogli sotto il naso vari fogli di carta.'),{'scelta':[
 op('Intervenite e smorzate la situazione',tiro(['CAR'],9,['Charm','Diplomacy','Leadership','Noble'],[ok('C',vai(348)),ko(SOLE(),ter(),F4())])),
 op('Ignorate il trambusto',F4())]}]
V['376']=[T('Siete sconfitti!','Osservate il resto della battaglia da terra, appena coscienti per il dolore. Dopo un po’ cominciano ad arrivare rinforzi dai vicini siti di scavo. Insieme sconfiggono i servitori, ma le grida di vittoria vengono presto interrotte. Una parete fratturata crolla, rivelando la camera che dovevate scoprire. Dentro c’è un Sovrintendente, uno degli antichi automi che dirigevano i servitori e difendevano il Regno Superiore dagli ospiti indesiderati. Segue una seconda battaglia, ancora più letale. Insieme minatori e guardie abbattono infine il Sovrintendente, ma a caro prezzo… Ogni Personaggio ottiene 2 terrore.'),
 ter(2),{'togli_segno':'F'},vai(315)]
V['303']=[T('Vi mescolate alla folla che vaga per il distretto, fingendo di curiosare tra negozi e bancarelle. Intanto cercate un posto che corrisponda alla storia del blank mutilato: un luogo con una vista aperta sulla porta che conduce ai Campi dei Pozzi. Alla fine scoprite una casa all’angolo di un vicolo anonimo, con una cantina sotto. Non un luogo che si penserebbe bisognoso di una guardia, eppure un uomo grosso e annoiato sta di fronte alla porta. Potrebbe essere qui che tengono gli Skinbag?',
 'Osservate il posto per alcune ore, annotando chi entra e chi esce. Un Alf dal volto cupo, molto probabilmente un plasmavita, sembra al comando. Curiosamente porta il sigillo della Gilda degli Scavi… Ci sono anche altre guardie che si danno il cambio di vedetta alla porta. Due volte al giorno arriva un facchino, che porta acqua e cibo schifoso, probabilmente destinati agli schiavi dentro. Quando se ne vanno, i secchi non sono vuoti: sono pieni di stracci insanguinati.',
 'Potrebbe essere il vostro modo di entrare: prendere il posto del facchino successivo e colpire una volta dentro. Un simile colpo di mano resta un’impresa rischiosa, dato che la gilda non solo conosce l’affare degli Skinbag ma probabilmente lo gestisce. Forse avete alleati in altre organizzazioni influenti che potrebbero sostenere la vostra causa?'),{'scelta':[
 op('Cercate gli Scudi di Luna e chiedete il loro aiuto – Dicono che gli Scudi di Luna lavorino sotto copertura in tutte le parti di Evershade. Forse ne trovate qualcuno anche in questo posto remoto?',vai(344)),
 op('Entrate nella cantina fingendo di portare acqua – Inizierà una battaglia.',vai(186)),
 op('Andate via',F4())]}]

V['313']=[T('Ammaccati ed esausti, tornate alla Sala della Gilda. È questa la vita all’Avamposto del Pellicano? Lavoro massacrante e burocrazia ancora più scoraggiante?',
 'Almeno stavolta il funzionario a cui siete indirizzati è molto più cordiale. Un elfo dai capelli grigi e con gli occhiali osserva che sono almeno cinque anni che non registra un nuovo membro della gilda! Distende vari documenti sul suo scrittoio intagliato e intinge una penna nel calamaio.',
 '«Per compilare le pratiche ci servono alcuni dati. Primo: dove siete nati?»'),vai(295)]
json.dump(V,open(f'{base}/data/aoh2.json','w'),ensure_ascii=False,indent=0)
print(len(V),'voci')
