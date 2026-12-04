# Ashes of Heavens, Atti 3-6: costruisce data/aoh3.json. Testo italiano scritto qui a mano dalla fonte inglese (tools/libro/voci_aoh.json).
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
def seKn(chiavi,*passi): return {'se_chiave':CK(*chiavi),'non':1,'passi':list(passi)}
def F6(): return {'foglio':106}
def FC(): return {'foglio_corrente':1}
def PISTA(t): return {'pista':t}
V={}
# ---------- Atto 3: la trance di Caleb (498-540) ----------
V['498']=[T('Dopo aver visto ciò che avete passato, nessuno ha voglia di bere la pozione. Eppure è evidente che avete imparato poco. Guardate la fiala che ne contiene ancora e vi chiedete se valga la pena rischiare di nuovo.'),{'scelta':[
 op('Chiedete a Caleb di bere la pozione – Ci sono ancora cose che pensate di poter scoprire così.',segna('W'),vai(505),senza_segno='W'),
 op('Bevete voi la pozione – Dovrete pescare indizi nelle profondità dei vostri ricordi, sperando di trovarne abbastanza per andare avanti.',segna('R'),vai(505),senza_segno='R'),
 op('Proseguite senza che nessun altro beva la pozione – Avete ancora le informazioni raccolte finora: gli sgherri di Elmonero hanno base da qualche parte nel Filone. Deve bastare.',vai(500))]}]
V['499']=[T('La trance svanisce piano…','Siete di nuovo nella capanna di Caleb e Nivril, circondati dagli amici, con il corpo dolorante per aver tirato le corde.',
 '«Grazie agli dèi!» dice Nivril. «Stavamo per svegliarvi. Sembravate sul punto di morire…»',
 'Mentre vi liberano dai legacci, raccontate loro tutto ciò che avete scoperto. Scartate il segnalino di Attivazione bianco dal ritratto. Ogni Personaggio con la Condizione «Sunbleached» la scarta.'),
 {'sunbleached_via':1},{'limbo_azzera':1},se(['U'],vai(511)),se(['V'],vai(511)),vai(498)]
V['500']=[T('Ringraziate Caleb e Nivril per l’aiuto.','«Dovremmo andare presto al Filone», dice Caleb. «Più tempo diamo a questi briganti per organizzarsi e usare il contenuto della vostra cassa, peggio sarà.»',
 'Annuite. Ha ragione, ma c’è un’altra domanda: vi fidate ancora di lui, per portarlo con voi?',
 '«Non pensate nemmeno di lasciarmi qui», dice Caleb, vedendovi esitare. «Erano i miei uomini. Li ho spinti io al male che ora tentano. Devo esserci, per fermarli!»'),
 {'togli_segno':'R'},{'scelta':[op('Portate Caleb con voi',vai(503)),op('Lasciate Caleb indietro',vai(508))]}]
V['503']=[T('È sollevato dalla vostra decisione.','«Non ve ne pentirete», dice. Insieme preparate le vostre cose, salutate Nivril e partite per il Filone.',
 'All’alba vi mescolate alla folla di minatori diretta al lavoro nell’imponente massa del Filone. Una volta dentro, vi separate con discrezione dal gruppo e vi dirigete verso le sezioni profonde e deserte della miniera dove, secondo le vostre informazioni, si trova il nascondiglio segreto: il luogo in cui gli uomini di Drughan Elmonero hanno portato l’oggetto della vostra cassa.'),segna('S'),vai(501)]
V['508']=[T('Caleb non accetta bene la decisione. Discutete a lungo e, quando capisce che non cambierete idea, vi caccia da casa sua.',
 'Sapendo chi era e che cosa ha fatto, non pensereste mai di scendere con lui nelle profondità mortali del Filone. Senza Caleb, però, ciò che sapete su dove cercare una volta dentro è molto vago…',
 'All’alba vi mescolate alla folla di minatori diretta al lavoro nell’imponente massa del Filone. Una volta dentro, vi separate con discrezione dal gruppo e vi dirigete verso le sezioni profonde e deserte della miniera dove, secondo le vostre informazioni, si trova il nascondiglio segreto: il luogo in cui gli uomini di Drughan Elmonero hanno portato l’oggetto della vostra cassa.'),vai(501)]
V['504']=[T('Caleb beve la pozione. Il suo corpo si tende subito come una corda d’arco. Gli occhi si rovesciano, mostrando solo il bianco. È uno spettacolo cupo.',
 'Nivril si preoccupa e vi chiede di svegliarlo. Ma ricordate le istruzioni di Fayling: chi è in trance non va disturbato il più a lungo possibile…'),{'scelta':[
 op('Calmatela – CAR, difficoltà 9, +1 dado: «Fascino», «Diplomazia», «Anziano»',
  tiro(['CAR'],9,['Charm','Diplomacy','Elder'],[ok(2,vai(507)),ko(vai(510))])),
 op('Trattenete anche lei – FOR, difficoltà 9, +1 dado: «Intimidire», «Grande», «Comando»',
  tiro(['FOR'],9,['Intimidation','Large','Leadership'],[ok(2,vai(507)),ko(vai(510))]))]}]
V['505']=[se(['W'],vai(504)),T('Nivril e Caleb ricontrollano i vostri legacci e vi danno l’elisir da bere. Gli avvertimenti di Fayling vi risuonano nelle orecchie: la trance può essere brutale, ma più a lungo la sopportate, più ricordi riprenderete.',
 'Mettete un segnalino di Attivazione bianco su uno dei ritratti. Questo Personaggio beve la pozione. D’ora in poi, finché il Libro delle Storie non dice altrimenti, solo il giocatore che controlla questo Personaggio fa le scelte, e ne subisce le conseguenze.'),{'limbo_azzera':1},vai(521)]
V['506']=[se(['U'],vai(536)),T('Seguendo i fili tenui dei ricordi, arrivate all’inizio di questa sfortunata avventura. Vi vedete…'),{'scelta':[
 op('Mentre conducete trattative delicate con un barone predone delle Terre di Confine – Dovete recitare la parte di un mercenario esperto, bilanciando complimenti astuti e un pizzico di minaccia perché non vi calpesti.',vai(516)),
 op('Mentre curate i preparativi di un grande viaggio nelle Fadelands – Ogni parte dei preparativi è sulle vostre spalle: pozioni e balsami per sopravvivere alla distesa, animali da soma, carri da ispezionare, vecchi registri di viaggio, mance a vari funzionari.',vai(519)),
 op('Mentre esplorate da soli la discesa migliore da Evershade alle Fadelands – Richiede un lungo, faticoso viaggio solitario in cui sfidare gli elementi, sopportare disagi e tenere gli occhi aperti sui pericoli della frontiera.',vai(522)),
 op('Mentre cercate disperatamente di svegliarvi – Le visioni vi hanno provato. È ora di tornare al mondo reale!',vai(499))]}]
V['507']=[T('Le convulsioni di Caleb peggiorano. Il suo corpo si surriscalda e geme di dolore. Cominciate a chiedervi se non si sia andati troppo oltre…'),{'scelta':[
 op('Cercate di raffreddarlo e alleviare il dolore – INT, difficoltà 8, +1 dado: «Alchimia», «Arcano», «Medicina», «Natura»',
  tiro(['INT'],8,['Alchemy','Arcana','Medicine','Nature'],[ok('C',vai(509)),ko(vai(510))])),
 op('Svegliatelo',vai(510))]}]
V['509']=[T('Inaspettatamente i legacci di Caleb si spezzano. Si libera e comincia a dimenarsi per la stanza, scalciando alla cieca, combattendo nemici invisibili e gridando ordini con una voce non sua, con un ghigno sadico. Eppure i suoi occhi restano vuoti: non ha interrotto la trance.'),segna('U'),{'scelta':[
 op('State fuori dalla sua strada e spostate gli oggetti perché non si faccia male – AGI, difficoltà 9, +1 dado: «Addestrare Animali», «Atletica», «Gioco di Mano»',
  tiro(['AGI'],9,['Animal Handling','Athletics','Sleight of Hand'],[ok('C',vai(513)),ko(vai(510))])),
 op('Svegliatelo',vai(510))]}]
V['510']=[T('La trance svanisce piano…'),se(['U'],se(['V'],vai(515))),se(['U'],vai(520)),se(['V'],vai(520)),vai(525)]
V['511']=[T('Avete scoperto altri indizi sulla vostra missione segreta e sulla posizione del nascondiglio di Drughan. E considerato quello che avete passato, non ha senso far correre agli altri lo stesso rischio e la stessa agonia.',
 'Gettate via il resto della pozione. Ogni Personaggio ottiene 1 Esperienza.'),esp(1),vai(500)]
V['512']=[seK(['Close Combat','Warfare'],T('Di lotta e di combattimento sapete molto. La visione è vivida, reale. Ci giocate per un po’, poi decidete che è ora di andare avanti. Ci sono molti altri frammenti interessanti di memoria da esplorare.'),vai(506)),
 T('Di combattimento sapete poco. Mentre provate ad aggiungere dettagli, la visione diventa subito sfocata e goffa.'),vai(526)]
V['513']=[T('Poi Caleb crolla in ginocchio al centro della stanza, alternando singhiozzi e parole in una voce completamente straniera. Chi è diventato? Nivril non regge e corre ad abbracciarlo.',
 'Caleb alza gli occhi verso di lei: hanno uno strano sguardo alieno. Poi estrae un pugnale dalla cintura e si getta su di lei.'),segna('V'),
 tiro(['AGI'],10,['Close Combat','Large','Support Magic','Vigilance'],[ok(2,vai(514)),ko(vai(517))])]
V['514']=[T('Per fortuna reagite in tempo e parate il colpo. Pochi istanti dopo lo sguardo di Caleb torna normale.','Le gambe di Caleb cedono e vi precipitate a sostenerlo.'),vai(510)]
V['515']=[T('Un successo pieno!','Caleb vomita, ma presto si riprende. Sono riemersi ricordi che non avrebbe mai voluto vedere, ma ne è valsa la pena: ora ricorda tutto. Riprendendo fiato, racconta con voce rotta ciò che ha rivisto.',
 'Sembra che il vostro gruppo trasportasse un carico di valore incredibile: un’intera Armatura di Brillanza! La Gilda degli Scavi lo aveva saputo grazie alla sua rete di spie e aveva assoldato Drughan per catturarla.',
 'Con l’armatura la gilda voleva aprire un caveau nascosto nei corridoi inesplorati sotto il piedistallo di Peliago, sperando di trovare nuovi depositi di brillanza che sostituissero il Filone esaurito e assicurassero il futuro dell’Avamposto del Pellicano.',
 'Ma Drughan aveva un piano suo. Non intendeva consegnare l’armatura: voleva nasconderla nella sua base nei profondi tunnel del Filone, attivarla e imparare a usarla lui stesso, poi aprire il caveau al posto della gilda.',
 'Poiché gli uomini di Elmonero hanno ottenuto l’armatura senza consegnarla alla gilda, stanno portando avanti il suo piano. Inoltre l’armatura probabilmente non è ancora del tutto operativa: altrimenti l’avrebbero già usata.',
 'Caleb ricorda l’area del Filone dove si trovava l’ingresso nascosto del rifugio: aveva accesso alla luce diretta del sole e l’ingresso era celato in una larga crepa nel pavimento. Dovete raggiungere quel posto in fretta: non vorrete certo affrontare un’armatura pienamente operativa.'),vai(500)]
V['516']=[seK(['Charm','Deception','Diplomacy','Intimidation','Investigation','Leadership','Performer'],
 T('Le trattative con l’uomo chiamato Vimeron di Halfcairn sono davvero dure e vi costringono a tirare fuori molti trucchi e a recitare ruoli diversi. Ma finiscono con un successo. Chiudete un accordo: ricchezze incredibili per un compito incredibilmente pericoloso, guidare una spedizione degli uomini di Vimeron alla città dwergen nascosta fuori da Evershade, specializzata nella forgiatura della brillanza. Là dovete ritirare un’arma segreta e potente e portarla a Halfcairn.',
  'Vimeron vi avverte che il compito può essere pericoloso. Ha saputo che la potente Gilda degli Scavi della Distesa del Relitto Solare ha una spia tra i fabbri e potrebbe conoscere l’oggetto…'),segna('Z'),vai(534)),
 T('Provate a immaginare di affrontare questo barone predone in una trattativa all’ultimo sangue, ma avete poca esperienza reale di cose simili. La visione diventa subito goffa e surreale.'),vai(526)]
V['517']=[T('Non reagite in tempo! Caleb, o meglio Drughan Elmonero, affonda il coltello nel petto di Nivril. I suoi occhi si spalancano e una lacrima le scivola sulla guancia. Poi crolla senza vita. Pochi istanti dopo il volto di Drughan torna quello di Caleb. Vede la strage, fissa le mani insanguinate ed emette un lamento disperato e gutturale. Cercate di fermarlo, ma è sostenuto da una forza formidabile e inumana. Si pianta il pugnale nel collo e resta immobile.',
 'Non solo non avete ottenuto informazioni nuove, ma avete contribuito alla morte di due giovani. Con disgusto versate il resto della pozione.',
 'La storia di Caleb e Nivril finisce qui e vi lascia una sola disperata opzione: addentrarvi nelle vaste profondità del Filone, sperando contro ogni speranza di trovare il rifugio di Drughan senza indizi. All’alba vi mescolate alla folla di minatori diretta al lavoro. Una volta dentro, vi separate con discrezione dal gruppo e vi dirigete verso le sezioni profonde e deserte della miniera dove, secondo le vostre informazioni, si trova il nascondiglio segreto.'),segna('R'),vai(501)]
V['518']=[seK(['Marksmanship','Nature','Subterfuge'],T('Di tracce, natura selvaggia e caccia sapete molto. La visione è vivida, reale. Ci giocate per un po’, poi decidete che è ora di andare avanti. Ci sono molti altri frammenti interessanti di memoria da esplorare…'),vai(506)),
 T('Di caccia nelle terre selvagge sapete pochissimo. Mentre provate ad aggiungere dettagli, la visione diventa subito sfocata e goffa.'),vai(526)]
V['519']=[seK(['Alchemy','Animal Handling','Artistry','Engineering','Lore','Medicine','Sleight of Hand'],
 T('Passo dopo passo completate tutti i preparativi: procurate scorte e medicine, costruite alcuni attrezzi specializzati, accudite gli animali da soma, preparate la logistica e corrompete i funzionari per i permessi giusti. Presto la spedizione è pronta: dovete guidare gli uomini di un nobile di nome Vimeron, di Halfcairn, alla città di forgia dwergen fuori da Evershade specializzata nella brillanza. Là dovete ritirare un’arma segreta e potente e portarla a Halfcairn. Vimeron vi avverte prima della partenza che potreste trovare un’opposizione inattesa. Ha saputo da poco che la potente Gilda degli Scavi della Distesa del Relitto Solare ha una spia tra i fabbri e potrebbe conoscere l’oggetto…'),segna('Z'),vai(534)),
 T('Provate a immaginare di fare preparativi così completi per una spedizione simile, ma sembrate avere pochissima esperienza in materia. La visione diventa subito goffa e surreale.'),vai(526)]
V['520']=[T('Caleb, ancora malfermo e vomitante, dice che ha rivissuto cose che avrebbe voluto non vedere mai. Ma sembra valerne la pena, perché ora sa quasi tutto. Ansimando, racconta ciò che ha ricordato:',
 'Il vostro gruppo trasportava qualcosa di incredibilmente prezioso e pericoloso. Drughan Elmonero era stato assoldato per prenderlo per conto della gilda, ma in segreto lo voleva per sé. Poiché gli uomini di Elmonero hanno catturato l’oggetto senza consegnarlo alla gilda, stanno portando avanti il suo piano.',
 'Caleb ricorda vagamente l’ingresso nascosto del rifugio di Drughan, da qualche parte nel profondo del Filone, dove di giorno arriva qualche raggio di sole.','Non resta che andare là e cercare.'),vai(500)]
V['521']=[T('Vi tuffate in uno strano sogno lucido. Frammenti sfocati del vostro passato vi vorticano attorno: se vi concentrate su uno, siete lì, e tutto è vivido e vivo. In questo sogno potete fare scelte e muovere il corpo.',
 'Presto capite che certe azioni vi tirano più a fondo nella visione, mentre altre provocano dolore e vi strappano via. Quali strane regole la governano?',
 'Il primo a emergere è un ricordo della prima infanzia. Vi vedete assorbiti da qualcosa di affascinante. Ma tutto attorno resta confuso e sfocato. Provate a immaginare di…'),{'scelta':[
 op('Lottare e fare a botte con altri ragazzini',vai(512)),op('Attraversare in silenzio la natura selvaggia, con gli occhi sulle tracce a terra',vai(518)),
 op('Deliziare gli amici con i vostri astuti giochi di monete in una taverna malfamata',vai(524)),op('Studiare uno strano libro in uno studio illuminato dalle candele',vai(528))]}]
V['522']=[seK(['Arcana','Athletics','Pathfinding','Resilience','Stealth','Survival','Vigilance'],
 T('Non è facile trovare un buon percorso per carri e animali da soma da Evershade alle Fadelands. Dopo anni di erosione le distese bianche stanno ora al di sotto delle terre protette da Luada, dietro una linea di creste bruciate dal sole e di pendii resi di vetro scivoloso dal Sole Infranto. Eppure ci riuscite. Ma è solo il primo passo del vostro compito. Ora dovete guidare una spedizione da Halfcairn, nelle Terre di Confine, alla città di forgia dwergen fuori da Evershade specializzata nella brillanza. Là dovete ritirare un’arma segreta e potente e portarla a Halfcairn. Come se non bastasse, l’uomo che vi ha assoldato, un barone predone di nome Vimeron, avverte che potreste incontrare un’opposizione inattesa. Ha saputo da poco che la potente Gilda degli Scavi della Distesa del Relitto Solare ha una spia tra i fabbri e potrebbe conoscere l’oggetto…'),
 se(['Z'],{'effetto':'fato','q':1}),se(['Z'],vai(534)),segna('Z'),vai(534)),
 T('Provate a immaginare di sfidare da soli il bordo di Evershade, esplorando il terreno, ma non è davvero qualcosa per voi. La visione diventa subito goffa e surreale.'),vai(526)]
V['524']=[seKn(['Subterfuge','Support Magic','Thiefcraft'],T('Non avete esperienza in trucchi da furfante. Mentre provate ad aggiungere dettagli, la visione diventa subito sfocata e goffa.'),vai(526)),
 T('Di inganni ne sapete molto. La visione è vivida, reale. Ci giocate per un po’, poi decidete che è ora di andare avanti. Ci sono molti altri ricordi semisbiaditi nella vostra testa.','Scegliete qualcosa di più vicino al momento presente.'),vai(506)]
V['525']=[T('Caleb si sveglia dalla trance e vomita subito. Ci mette molto a riprendersi. Quando ci riesce, ammette di aver recuperato solo pochi ricordi, soprattutto cose che avrebbe preferito lasciare dimenticate.',
 'Sa solo che il vostro gruppo trasportava qualcosa di incredibilmente prezioso e pericoloso. Drughan era stato assoldato per catturarlo per conto della gilda.',
 'Caleb ricorda vagamente un rifugio nel profondo del Filone, dove avevano in programma di nascondere l’oggetto una volta preso. Purtroppo ha pochissime informazioni per aiutarvi a individuarlo con precisione.'),vai(500)]
V['526']=[T('Cadete in un doloroso limbo. Mettete un segnalino sul vostro ritratto. Contate tutti i segnalini sul ritratto:','1 – Vai al 506. 2 – Il viaggio comincia a farsi sentire: 2 Terrore. 3 – Nel mondo reale il vostro corpo si contorce e spinge contro i legacci, facendovi male: 1 Ferita. 4 – Avete convulsioni. Il dolore diventa così forte che entra nelle visioni: vi svegliate! 1 Ferita, poi al 499.'),{'limbo':1,'vai':506,'svegli':499}]
V['528']=[seK(['Battle Magic','Scholarship','Support Magic'],T('Avete passato molto tempo a studiare in biblioteche ammuffite. La visione è vivida, reale. Ci giocate per un po’, poi decidete che è ora di andare avanti. Ci sono molti altri ricordi semisbiaditi nella vostra testa.','Scegliete qualcosa di più vicino al momento presente.'),vai(506)),
 T('Libri? Non li avete quasi mai toccati. Mentre provate ad aggiungere dettagli, la visione diventa subito sfocata e goffa.'),vai(526)]
V['529']=[seK(['Animal Handling','Artistry','Charm','Diplomacy','Leadership','Pathfinding','Performer'],
 T('Minacciati dall’attacco imminente, spingete senza sosta la testa della colonna, usando tutto ciò che avete per motivare uomini e animali e tenere i carri in movimento. Purtroppo non basta. All’improvviso un corno d’allarme risuona in lontananza. Gli uomini di Drughan attaccano!'),vai(540)),
 T('Vi immaginate di spingere persone e animali in ogni modo, cercando di sfuggire agli uomini di Drughan. Ma sapete poco di come far fare un passo in più a viaggiatori stanchi o di cambiare ruote rotte. La visione diventa subito goffa e surreale.'),vai(526)]
V['534']=[T('Emerge un altro ricordo! Ora state bevendo birra amara con un caposquadra dwergen, con i fuochi della forgia che vi scaldano la schiena, guardando la distesa bianca oltre il profondo canyon che ha dato riparo alla sua città.',
 '«Abbiamo preso il topo di cui ci avete parlato», dice il dwerg. «Un giovane sciocco, appena un centinaio d’anni. Usava gufi messaggeri per riferire sui nostri progressi a un certo Drughan Elmonero. Questo Drughan sembra assolutamente certo che catturerà il vostro carico. Secondo i messaggi ha già un’intera officina pronta, in attesa del pezzo che abbiamo fatto per voi. Il suo rifugio si trova da qualche parte in fondo al Filone, ma con accesso alla luce diretta del sole.»',
 '«Che ne sarà del ragazzo?» Provate a cambiare discorso. «Alimenterà i fuochi, pezzo per pezzo. Le sue urla risuoneranno nei tubi per molte ore, mentre la sua anima si dissolve nella grande forgia. Ma non vi riguarda. Dovrebbe riguardarvi il fatto che gli uomini di Elmonero verranno a prendervi. E a prendere questo.»',
 'Il caposquadra indica la cassa ornata che viene caricata su uno dei vostri carri. Poi continua:',
 '«Naturalmente sapevamo che qualcuno poteva interessarsi a un oggetto di questo valore. Per questo abbiamo incorporato… alcune protezioni. Attivare l’oggetto per la prima volta richiederà passaggi aggiuntivi che abbiamo inviato con un piccione viaggiatore al vostro committente. Posso mostrarvi anch’io la procedura, ma non posso darvene copia scritta, nel caso foste catturati.»',
 'Annuite, guardando la pianura bianca apparentemente infinita davanti a voi. Drughan o no, là fuori sarete un ago in un pagliaio. Gli uomini di Drughan dovrebbero volare come uccelli per trovarvi. Il ricordo si dissolve.'),segna('U'),vai(536)]
V['536']=[T('Il debole filo dei ricordi vi porta all’inizio di una feroce battaglia nel mezzo delle Fadelands. Nel momento in cui i briganti vestiti di nero attaccano la vostra carovana, voi state…'),{'scelta':[
 op('Interrogando un esploratore ferito del nemico – L’avete sorpreso a gironzolare nel vostro accampamento ieri sera. Da allora avete provato di tutto, dai sieri della verità alle sonde magiche al buon vecchio interrogatorio, per scoprire forze e piani del nemico.',vai(502)),
 op('Incalzando la testa della spedizione – Da quando ieri sera è stato catturato un esploratore nemico, avete deciso di raddoppiare il passo. Ora cercate di tenere il ritmo, motivando uomini e animali, riparando in fretta i guasti e trovando le strade più brevi.',vai(529)),
 op('Cercando di preparare una postazione di tiro nascosta per uccidere il loro Faderay addestrato – Quella maledetta bestia con il cavaliere continua a darvi la caccia, probabilmente segnalando la vostra posizione ai nemici. Il piano è lasciare la spedizione per un po’, scalare una delle guglie bianche scivolose e mortali e costruire in cima una postazione celata, poi aspettare non visti finché non arriva a tiro.',vai(538)),
 op('Cercando di svegliarvi – Queste visioni vi hanno provato. È ora di tornare al mondo reale!',vai(499))]}]
V['538']=[seK(['Athletics','Deception','Engineering','Resilience','Stealth','Survival','Vigilance'],
 T('Scalate con abilità la roccia quasi verticale e scivolosa, con attrezzi e materiali al seguito. Sulla stretta sommità costruite un riparo perfettamente nascosto e aspettate l’imboscata. Purtroppo arrivate troppo tardi. Un corno d’allarme risuona in basso. Gli uomini di Drughan stanno già attaccando il vostro gruppo!'),vai(540)),
 T('Provate a immaginarvi mentre scalate la roccia quasi verticale e scivolosa con attrezzi e materiali, e costruite un riparo nascosto sulla stretta cima della colonna di pietra. Purtroppo è ben oltre le vostre capacità. La visione diventa subito goffa e surreale.'),vai(526)]
V['502']=[seK(['Alchemy','Arcana','Intimidation','Investigation','Lore','Medicine','Sleight of Hand'],
 T('L’esploratore di Drughan vi ride in faccia, nonostante tutto ciò che provate. Esasperati, gli chiedete perché mostri tanta lealtà a un bandito sanguinario. Ride e vi racconta alcune storie su Drughan che vi fanno accapponare la pelle. Proprio mentre sta per finire, un corno d’allarme risuona in lontananza. Gli uomini di Drughan attaccano!'),vai(540)),
 T('Provate a immaginare vari trucchi fisici e magici per estorcergli le informazioni, ma non avete mai interrogato una persona così. La visione diventa subito goffa e surreale.'),vai(526)]
V['540']=[T('Un nuovo ricordo scorre, pieno di urla e spade che lampeggiano. Lo afferrate e all’improvviso siete trasportati nel mezzo di una battaglia perduta.',
 'Siete sulla superficie bianca delle Fadelands, poco prima dell’alba. Gli uomini con il simbolo di un elmo nero dipinto sugli scudi attaccano da tre direzioni, e dall’alto, perché uno di loro passa sopra di voi su un Faderay addestrato. I vostri alleati cadono uno a uno. E anche se riuscite a sparare con una balestra montata sul carro e ad abbattere il Faderay, non potete cambiare le sorti.',
 'Presto giacete ferito sulla superficie stranamente liscia e bianca della distesa. Sentite i nemici forzare il lucchetto del carro che scortavate. Un uomo imponente con un elmo nero guarda dentro: «Bene. Prendetelo e andate», ordina ai guerrieri. «Portatelo al Filone, all’officina. Attenti quando lo calate nella voragine. E fate in modo che la gilda non sappia nulla. Non fermatevi e state attenti: il sole sarà presto alto. Noi ripuliamo qui e vi raggiungiamo.»',
 'Mentre state per perdere i sensi, un guerriero con un mantello intessuto di brillanza, uno dei protettori del carro, balza fuori da dietro la cassa e attacca l’uomo con l’elmo nero. Colpisce l’avversario sorpreso, gettandolo da cavallo. L’elmo, con il sottogola rotto, rotola verso una crepa nel terreno. Fissate il volto scoperto del nemico. Il volto di Caleb. La visione cambia.'),segna('V'),vai(499)]
json.dump(V,open(f'{base}/data/aoh3.json','w'),ensure_ascii=False,indent=0)
print(len(V),'voci')
