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
def TC(att,diff,chiavi,soglia,**k):
    d={'att':att,'diff':diff,'bonus':[{'q':1,'chiavi':CK(*chiavi)}],'soglia':soglia}; d.update(k); return {'tiro_ciascuno':d}
def SH9(): return {'foglio':109}
def PG(n): return {'gruppo':n}
def AL(n): return {'allerta':n}
def MK(n='qui'): return {'segnalino':n,'se_zero':1}
def SM(n,v): return {'se_segnalino':n,'vai':v}
def DANNO(base,meno,**k):
    d={'perdi_pf_att':base,'meno':meno,'piu_meta':1}; d.update(k); return d
def FERITA(): return {'effetto':'ferita','q':1}
POZZO='Pozzo';BALC='Balcone';SCAL='Scalinata';DIM='Stanza Dimezzata';AFF='Affresco';STAT='Base della Statua';CROLLO='Crollo';DIV='Stanza Divisa';INCR='Incrocio';SEMI='Stanza Semicircolare'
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
# ---------- Atto 4: il Filone (Foglio 9) ----------
V['501']=[T('Raggiungete la fine di un pozzo scavato dai minatori. L’officina dovrebbe essere vicina. Però questi corridoi, abbandonati da tempo, sono incrinati in più punti. La vostra esperienza di minatori vi dice che i sostegni trascurati potrebbero essere instabili, e di recente ci sono state scosse in zona.',
 'Mettete il Foglio 9 nello slot sinistro del Tracciato della Storia. Mettete un segnalino nella casella 0 della traccia Allerta. Mettete il modello del Gruppo nello spazio Pozzo.',
 'All’improvviso, nel silenzio dei corridoi, sentite passi che si avvicinano e grida umane. Sono abbastanza forti da darvi il tempo di reagire.'),{'setup109':1},{'scelta':[
 op('Restate e aspettate',vai(541)),op('Nascondetevi dietro le macerie – Richiede di non avere «Grande»',vai(545),senza_chiavi=CK('Large'))]}]
V['541']=[se(['T'],vai(548)),se(['F'],vai(552)),T('Vedete alcuni minatori correre fuori dalle profondità del corridoio. Si bloccano alla vostra vista.','I minatori si disperdono nel panico.'),{'scelta':[
 op('Inseguiteli – AGI, difficoltà 9, +1 dado: «Atletica»',tiro(['AGI'],9,['Athletics'],[ok(2,vai(552)),ko(T('Non riuscite a raggiungerli. Conoscono la zona troppo bene.'),vai(571))])),
 op('Lasciateli andare – Non dovete perdere altro tempo.',vai(571))]}]
V['542']=[{'se_senza_tempo':1,'vai':565},T('Per un attimo avete pensato di esservelo immaginato, ma dopo un po’ ne siete certi: da qualche parte nelle profondità del Filone c’è un rombo. Le pareti risuonano di tremori e vibrano leggermente. Poi tutto si calma.',
 'Qualunque cosa sia stata, non può essere un buon segno. Dovete sbrigarvi. Togliete il segnalino Tempo dal Tracciato della Storia.'),{'tempo_via':1},SH9()]
V['543']=[T('Prima che possiate reagire, un’esplosione improvvisa nasce dal nulla e vi investe, scagliandovi all’indietro attraverso la tenda ammuffita. Il corridoio davanti a voi crolla, sbarrando la strada.',
 'Ogni Personaggio subisce danni pari a metà di C più 4, ridotti dalla sua FOR. L’Allerta avanza di 2. Segnate Q nel Tracciato della Storia.'),DANNO(4,'FOR'),AL(2),segna('Q'),SH9()]
V['545']=[T('Vedete alcuni minatori correre fuori dalle profondità del corridoio. Non vi notano e corrono nella direzione da cui siete venuti.'),{'scelta':[
 op('Fermateli – Potrebbe valere la pena scoprire perché fuggono.',
  se(['F'],vai(552)),{'tiro':{'att':['CAR'],'diff':8,'bonus':[{'q':1,'chiavi':CK('Athletics')}],'extra_se_segno':['T',2],'esiti':[ok(2,vai(552)),ko(T('Non riuscite a fermarli. Non volevano parlare, e ora sono già lontani.'),vai(571))]}}),
 op('Lasciateli andare – Non dovete perdere altro tempo.',vai(571))]}]
V['547']=[T('Chiunque sia cresciuto sottoterra sa cosa significa questo odore particolare: nei tunnel ristagnano vapori infiammabili. La loro concentrazione è piuttosto bassa, a giudicare dal fatto che non siete ancora svenuti, ma crescerà man mano che scendete.',
 'Potreste provare a far esplodere il gas con una fiamma ben piazzata… se non vi dispiace che un’esplosione annunci il vostro arrivo a chiunque sia nei dintorni.'),{'scelta':[
 op('Accendete il gas – INT, difficoltà 10, +1 dado: «Alchimia», «Fuoco»',tiro(['INT'],10,['Alchemy','Fire'],[ok(2,vai(553)),ko(vai(543))])),
 op('Correte lungo il corridoio',TC(['AGI'],10,['Athletics','Resilience'],1,ferita=1),PG(BALC),SH9()),
 op('Tornate indietro',vai(550))]}]
V['548']=[T('I minatori vi riconoscono come membri della gilda e si disperdono per la paura. Sembra che l’idea di essere presi dalla gilda li terrorizzi più di qualunque cosa li facesse fuggire.'),{'scelta':[
 op('Inseguiteli – AGI, difficoltà 9, +1 dado: «Atletica»',tiro(['AGI'],9,['Athletics'],[ok(3,vai(552)),ko(T('Non riuscite a raggiungerli. Conoscono la zona troppo bene.'),AL(1),vai(571))])),
 op('Lasciateli andare – Non dovete perdere altro tempo.',vai(571))]}]
V['550']=[T('Arrivate in fondo a un ampio pozzo rinforzato con travi e rivestito di pietra: è fin dove sono arrivati i lavori di scavo della zona, e dove dovrebbe trovarsi il rifugio degli uomini di Elmonero. Il pozzo si dirama in tre stretti tunnel. Quello centrale buca un muro e prosegue lungo il corridoio dell’antica struttura originale. Quello di sinistra è sepolto dalle macerie e quello di destra è invaso da strani funghi.'),
 seK(['Affliction'],{'manuale_p':18}),{'scelta':[
 op('Percorrete il corridoio dritto davanti a voi',vai(555)),
 op('Percorrete il corridoio di destra – Richiede il passaggio libero (Q non segnato)',vai(561),senza_segno='Q'),
 op('Esplorate il corridoio di sinistra',vai(567)),
 op('Andate via',SH9())]}]
V['551']=[T('Il corridoio prosegue dritto per un po’, e sul pavimento si vedono chiari segni di qualcosa di pesante trascinato di recente. Cominciate a sospettare cosa sia quando inciampate in un pezzo dell’insolito rivestimento della cassa che ricordate. Purtroppo il tunnel è parzialmente crollato e le tracce si interrompono tra le macerie. Provate a raggiungere l’altro lato, ma i vostri passi smuovono altre pietre. Il tunnel crolla del tutto alle vostre spalle, rendendo impossibile tornare indietro.',
 'L’Allerta avanza di 1. Mettete il modello del Gruppo nello spazio Crollo. Mettete un segnalino nello spazio Crollo.'),AL(1),PG(CROLLO),MK(),SH9()]
V['552']=[T('Riuscite a fermare i minatori e a scambiare qualche parola. Rivelano che un amico li ha convinti a intrufolarsi per derubare un rifugio di mercenari, che pare si trovi in fondo al pozzo. Avevano sentito dire che i mercenari erano senza capo e hanno pensato che sarebbero stati un bersaglio facile. Ma mentre calavano una grande statua lungo una scogliera, il terreno ha tremato e uno di loro è caduto per una buona ventina di metri. Non sanno altro e, temendo un crollo, sono scappati.'),
 se(['S'],T('Caleb sussurra che questo «amico» potrebbe essere stato un membro della banda che li attirava nel rifugio con cattive intenzioni.')),{'scelta':[
 op('Lasciateli andare',vai(571)),
 op('Non lasciate testimoni – Nessuno deve sapere che siete qui. Ogni Personaggio subisce danni pari a metà di C più 2, ridotti dalla sua FOR o AGI. Segnate E.',{'perdi_pf_att':2,'meno':['FOR','AGI'],'piu_meta':1},segna('E'),vai(571))]}]
V['553']=[T('Riuscite a far esplodere i fumi soffocanti da una distanza di sicurezza e guardate una palla di fuoco ruggente avanzare lungo il corridoio. Quando si dissipa, sapete che il fuoco ha consumato i vapori. La via è sicura.','L’Allerta avanza di 2. Mettete un segnalino in questo spazio. Mettete il modello del Gruppo nello spazio Balcone.'),AL(2),MK(),PG(BALC),SH9()]
V['555']=[T('Il corridoio prosegue dritto, scendendo leggermente, e finisce in un portale di pietra che si apre su una magnifica, ampia scalinata che scende in profondità tra le rovine. In cima alle scale notate altri portali che vi arrivano da entrambi i lati e lungo la scalinata.','L’Allerta avanza di 1. Mettete il modello del Gruppo nello spazio Scalinata.'),AL(1),PG(SCAL),SH9()]
V['556']=[T('Il corridoio in cui siete entrati diventa subito un labirinto di strette fessure e cavità angusta, che attraversa le macerie di un soffitto di marmo crollato. Farsi strada tra i frammenti della cupola spezzata richiede tempo ed è snervante.'),{'scelta':[
 op('Continuate a strisciare – a) Ogni Personaggio senza «Piccolo» o «Sotterraneo» ottiene 1 Terrore; chi ha «Grande» ne ottiene 2. b) L’Allerta avanza di 1. c) Mettete il Gruppo nella Stanza Dimezzata. d) Prendete un’Azione dal Foglio 9.',
  {'effetto_senza':{'chiavi':CK('Small','Subterranean'),'tipo':'terrore','q':1,'grande':2}},AL(1),PG(DIM),SH9()),
 op('Tornate indietro',vai(570))]}]
V['557']=[T('Riuscite a far esplodere i fumi soffocanti da una distanza di sicurezza e guardate una palla di fuoco ruggente avanzare lungo il corridoio. Quando si dissipa, sapete che il fuoco ha consumato i vapori. La via è sicura.','L’Allerta avanza di 2. Mettete un segnalino nello spazio Pozzo. Mettete il modello del Gruppo nello spazio Pozzo.'),AL(2),MK(POZZO),PG(POZZO),SH9()]
V['559']=[T('Le statue che sorvegliano l’ingresso a metà della tromba delle scale rappresentano Crefd, dio degli artigiani e dei mercanti. Le parti superiori delle figure sono relativamente intatte, ornate di rame e gemme. Guardando da vicino capite che il metallo è sorprendentemente scadente. Perché un palazzo divino dovrebbe essere decorato con un’arte tanto rozza? Ci pensate mentre staccate alcune pietre preziose ancora incastonate.',
 'Ottenete 3 brill. L’Allerta avanza di 1. Mettete un segnalino in questo spazio.'),{'brill':3},AL(1),MK(),vai(570)]
V['560']=[T('Emergete su un balcone che si affaccia su una camera con una gigantesca statua spezzata a metà. Una figura nell’ombra si trova alla base della statua: forse una persona? Meglio restare vigili, soprattutto se pensate di trovare una via per scendere: la caduta sul pavimento di marmo sarebbe lunga e potenzialmente fatale.'),{'scelta':[
 op('Scendete lungo la statua',vai(566)),
 op('Frugate il balcone – Richiede nessun segnalino in questo spazio. INT, difficoltà 8, +1 dado: «Inganno», «Investigare», «Furtività»',
  tiro(['INT'],8,['Deception','Investigation','Stealth'],[ok(2,vai(569)),ko(MK(),AL(1),SH9())]),senza_segnalino='qui'),
 op('Tornate indietro attraverso il corridoio – Richiede il passaggio libero (Q non segnato)',vai(573),senza_segno='Q'),
 op('Andate via',SH9())]}]
V['561']=[SM('qui',10561),T('Vi fate strada attraverso il groviglio di funghi e seguite il tunnel verso il basso. Scendendo il respiro si accorcia; l’aria si fa rarefatta e il suo odore diventa gradualmente acre e pungente.'),
 seK(['Subterranean'],vai(547)),seK(['Fire'],vai(543)),{'scelta':[
 op('Affrettatevi',TC(['AGI'],10,['Athletics'],1,ferita=1),PG(BALC),SH9()),op('Tornate indietro',vai(550))]}]
V['10561']=[PG(BALC),SH9()]
V['563']=[T('Anche se le scale sono evidentemente rovinate dal tempo, alcuni gradini hanno subito di recente danni molto più grandi e diretti, come se qualcosa di terribilmente pesante fosse stato trasportato, o piuttosto trascinato, su o giù. Le piastrelle sono ridotte in polvere e anche la pietra sottostante è schiacciata, compromettendo l’intera struttura. Le scale reggono a malapena il vostro peso e potrebbero crollare in qualsiasi momento.'),vai(570)]
V['564']=[T('Prima che possiate reagire, un’eruzione improvvisa vi investe, scagliandovi in avanti. Il corridoio alle vostre spalle crolla, ma riuscite a passare.',
 'a) Ogni Personaggio subisce danni pari a metà di C più 4, ridotti dalla sua FOR. b) L’Allerta avanza di 2. c) Segnate Q. d) Mettete il Gruppo nello spazio Pozzo.'),DANNO(4,'FOR'),AL(2),segna('Q'),PG(POZZO),SH9()]
V['565']=[T('Cadete in un’imboscata tesa da un grosso gruppo di mercenari con il simbolo di un elmo nero. Dopo una breve scaramuccia vi sopraffanno e vi trascinano nelle profondità del loro rifugio, nelle zone più remote del Filone, dove vi gettano in una cella buia.',
 'Ogni Personaggio perde tutti i suoi brill. Ogni Personaggio ottiene 2 Terrore.'),{'effetto':'brill','q':-99},ter(2),se(['R'],vai(678)),vai(676)]
V['566']=[T('Potreste scendere lungo la statua spezzata… se riuscite a saltare abbastanza lontano da raggiungerla e ad aggrapparvi alla pietra levigata. Una scivolata, in qualsiasi momento, potrebbe costare cara.'),{'scelta':[
 op('Saltate giù – Ogni Personaggio tira FOR o AGI, difficoltà 11, +1 dado: «Atletica», «Orientamento». Servono 2 successi, altrimenti 2 Ferite. Poi il Gruppo va alla Base della Statua.',TC(['FOR','AGI'],11,['Athletics','Pathfinding'],2,ferita=2),PG(STAT),SH9()),
 op('Fluttuate dolcemente – Richiede «Arcano»',PG(STAT),SH9(),chiavi=CK('Arcana')),
 op('Tornate indietro',vai(560))]}]
V['567']=[T('Dopo tutte le vostre recenti avventure riconoscereste quelle tracce ovunque: gli scavatori hanno curiosato nel sito. I minatori probabilmente hanno fatto crollare questo pozzo di proposito per tagliare fuori le bestie.'),vai(550)]
V['569']=[T('Il balcone è stato frugato a fondo e spogliato di tutto ciò che valeva. Notate però che la struttura di una delle pareti adiacenti è leggermente diversa: qui c’era una porta, ma qualcuno l’ha murata. Non avete i mezzi per abbattere questa barriera ora, quindi potete solo chiedervi cosa ci sia nascosto dietro.','Mettete un segnalino in questo spazio.'),MK(),vai(560)]
V['570']=[T('Scendete lentamente le scale, badando ai passi sulle piastrelle sconnesse. Superate una coppia di portali di pietra dopo l’altra, che qui arrivano da vari livelli dell’antica rovina; la maggior parte, però, è crollata o murata.',
 'A metà scalinata appare un varco diverso dagli altri. È eccezionalmente largo e riccamente ornato, con statue di pietra ai lati. Un altro ingresso altrettanto imponente si trova in fondo alla tromba delle scale, ma senza guardiani di pietra.'),vai(10570)]
V['10570']=[{'scelta':[
 op('Esaminate le piastrelle sulle scale – INT, difficoltà 8, +1 dado: «Arte», «Investigare»',tiro(['INT'],8,['Artistry','Investigation'],[ok(2,vai(563)),ko(AL(1),vai(10570))])),
 op('Esaminate le statue – Richiede nessun segnalino in questo spazio. INT, difficoltà 8, +1 dado: «Alchimia», «Arte»',tiro(['INT'],8,['Alchemy','Artistry'],[ok(2,vai(559)),ko(MK(),vai(10570))]),senza_segnalino='qui'),
 op('Percorrete il corridoio con le statue',vai(556)),
 op('Percorrete il corridoio in fondo alle scale – Richiede nessun segnalino nello spazio Crollo',vai(551),senza_segnalino=CROLLO),
 op('Andate via',SH9())]}]
V['571']=[T('Siete sul bordo del pozzo. Avete fatto molta strada per arrivare qui e ora si tratta solo di trovare il rifugio. Non può essere così difficile, no?'),
 se(['U'],T('Sapete che il rifugio si trova dove arriva la luce del giorno. Tenete d’occhio crepe o pozzi che lascino entrare luce nel Filone.')),
 se(['V'],T('Sapete che l’ingresso al rifugio è in una voragine nel pavimento. Deve essere abbastanza grande da far passare persone, rifornimenti e bottino.')),SH9()]
V['573']=[SM(POZZO,10573),seK(['Subterranean'],vai(576)),seK(['Fire'],vai(543)),T('Nel tunnel ristagnano ancora fumi soffocanti. Se sperate di passare, la vostra unica possibilità è correre prima che l’aria nei polmoni finisca.'),{'scelta':[
 op('Correte lungo il corridoio',TC(['AGI'],10,['Athletics','Resilience'],1,ferita=1),PG(POZZO),SH9()),op('Tornate indietro',vai(560))]}]
V['10573']=[PG(POZZO),SH9()]
V['574']=[T('Scacciate lo stupore inutile e vi concentrate su ciò che davvero avete davanti: un riquadro quadrato della parete che ospita l’affresco è diverso dal resto della struttura. Un tempo qui c’era un passaggio, ora murato e dipinto per fondersi alla perfezione con il resto dell’opera stupefacente. Quanto può distrarre l’arte…',
 'Non avete però alcun mezzo per sfondare il muro ora: servirebbe una settimana di lavoro, senza contare i danni all’affresco. Segnate I nel Tracciato della Storia.'),segna('I'),
 se(['T'],T('La gilda sarebbe grata per l’informazione sul passaggio nascosto: meglio consegnarla finché è fresca, prima che qualcun altro se ne accorga.')),vai(590)]
V['576']=[T('Chiunque sia cresciuto sottoterra sa cosa significa questo odore particolare: nei tunnel ristagnano vapori infiammabili. La loro concentrazione è piuttosto bassa, a giudicare dal fatto che non siete ancora svenuti, ma crescerà man mano che scendete.',
 'Potreste provare a far esplodere il gas con una fiamma ben piazzata… se non vi dispiace che un’esplosione annunci il vostro arrivo a chiunque sia nei dintorni.'),{'scelta':[
 op('Accendete il gas – INT, difficoltà 10, +1 dado: «Alchimia», «Fuoco»',tiro(['INT'],10,['Alchemy','Fire'],[ok(2,vai(557)),ko(vai(564))])),
 op('Correte lungo il corridoio',TC(['AGI'],10,['Athletics','Resilience'],1,ferita=1),PG(POZZO),SH9()),
 op('Tornate indietro',vai(560))]}]
V['577']=[T('Attraversate un ampio corridoio rivestito di lastre levigate, con lo sguardo che scivola sulle pareti decorate da affreschi minori. Il corridoio termina in un incrocio.','Mettete il modello del Gruppo nello spazio Incrocio.'),PG(INCR),SH9()]
V['580']=[se(['U'],se(['V'],vai(582))),T('Questa camera era di dimensioni modeste finché una delle scosse non l’ha spaccata in due, creando una fenditura enorme. Gli scavatori hanno già scavato i loro tunnel nel terreno appena esposto: probabilmente frequentano questo nuovo territorio, quindi meglio restare vigili. Dalla stanza dimezzata parte un altro corridoio, insolitamente stretto. Potreste anche scendere sul fondo della fenditura, ma è una discesa quasi verticale.'),{'scelta':[
 op('Percorrete il corridoio',vai(588)),op('Esaminate le tane',vai(592)),op('Scendete nella fenditura',vai(596))]}]
V['581']=[T('È il Regno Superiore, capite: forse l’unica raffigurazione sopravvissuta della dimora divina in tutto il suo splendore. Percorrete con lo sguardo l’anello dorato, stupefatti, cogliendo sagome di palazzi favolosi e di gazebo ornati. Ogni curva vi riempie il cuore di meraviglia… ma anche di un dolore così immenso che dovete distogliere gli occhi da questo resto di un miracolo perduto per sempre.'),
 {'se_segnalino':'qui','vai':590},{'effetto':'terrore','q':1},{'effetto':'fato','q':1},MK(),vai(590)]
V['582']=[T('Le crepe naturali e le fessure del terreno sono evidenti, ma non scorgete un solo raggio di sole in questa stanza. Non è il posto che cercate: dovete trovarne uno che corrisponda a tutti gli indizi.'),{'scelta':[
 op('Percorrete il corridoio',vai(588)),op('Esaminate le tane',vai(592)),op('Scendete nella fenditura',vai(596))]}]
V['584']=[T('Si svolge davanti ai vostri occhi un raro spettacolo: i fili dorati di Divinum danzano nell’aria e strisciano lungo le pareti rivestite di brillanza, penetrando in qualche modo nella loro struttura solida e svanendo all’interno. Quando l’ultimo serpente tremolante scompare, una delle piastrelle si stacca dalla parete e cade a terra. La brillanza del suo rivestimento sembra diversa ora: è opaca, apparentemente meno assorbente, o forse esaurita. Eppure sembra ancora molto preziosa. Raccogliete la piastrella staccata, ma i tentativi di strappare le altre non portano a nulla. Non c’è più nulla da scoprire in questa stanza.','Ottenete 4 brill.'),{'brill':4},vai(587)]
V['586']=[T('Attraversate l’enorme portale su un’ampia scalinata e scendete con cautela, perché molti degli antichi gradini sono rotti e coperti dai detriti di un soffitto crollato. In fondo alle scale il corridoio si divide.','Mettete il modello del Gruppo nello spazio Incrocio.'),PG(INCR),SH9()]
V['587']=[T('Il corridoio è lungo e stretto, ma ciò che vi fa camminare con cautela è che è rivestito di piastrelle di pura brillanza, incise con strane iscrizioni il cui significato vi sfugge. Il passaggio finisce tra le macerie da un lato e si apre dall’altro in una camera che ospita la gigantesca statua di pietra.'),
 {'se_luogo':STAT,'passi':[PG(CROLLO),SH9()]},{'se_luogo':CROLLO,'passi':[PG(STAT),SH9()]},SH9()]
V['588']=[T('Il corridoio in cui siete entrati diventa subito un labirinto di strette fessure e cavità angusta, che attraversa le macerie di una cupola di marmo crollata. Farsi strada tra i frammenti è lungo e snervante.'),{'scelta':[
 op('Strisciate più avanti – a) Ogni Personaggio senza «Piccolo» o «Sotterraneo» ottiene 1 Terrore; chi ha «Grande» ne ottiene 2. b) L’Allerta avanza di 1. c) Mettete il Gruppo nella Scalinata. d) Prendete un’Azione dal Foglio 9.',
  {'effetto_senza':{'chiavi':CK('Small','Subterranean'),'tipo':'terrore','q':1,'grande':2}},AL(1),PG(SCAL),SH9()),
 op('Tornate indietro',vai(580))]}]
V['589']=[SM('qui',587),T('Il corridoio è lungo e stretto, ma ciò che vi fa camminare con cautela è che è rivestito di piastrelle di pura brillanza, incise con strane iscrizioni il cui significato vi sfugge. Le piastrelle non cedono ai vostri tentativi di strapparle. Proseguendo inciampate in una massiccia lastra incassata nella parete. È fissata in scanalature, probabilmente fatte per farla scorrere di lato.'),{'scelta':[
 op('Proseguite lungo il corridoio – La via è sbarrata dalle macerie, ma sembrano abbastanza sciolte da lasciarvi passare. Mettete il Gruppo nello spazio Crollo.',PG(CROLLO),SH9()),
 op('Spostate la lastra e guardate cosa c’è dietro – L’Allerta avanza di 1 (di 2 se non avete «Grande»). Mettete un segnalino in questo spazio.',
  AL(1),{'se_chiave':CK('Large'),'non':1,'passi':[AL(1)]},MK(),vai(607))]}]
V['590']=[T('Entrate in una sala semicircolare magnificamente alta e capite subito il motivo di questa forma: la parete opposta ospita un affresco monumentale, la cui sola grandezza vi colpisce con soggezione. Raffigura un’enorme sfera circondata da un anello dorato dalla forma irregolare.'),{'scelta':[
 op('Esaminate l’affresco – Richiede «Sapere» o «Erudizione»',vai(581),chiavi=CK('Lore','Scholarship')),
 op('Esaminate l’affresco – Richiede «Arte» o «Sotterfugio»',vai(574),chiavi=CK('Artistry','Subterfuge')),
 op('Tornate indietro attraverso il corridoio',vai(577)),op('Andate via',SH9())]}]
V['592']=[T('Le tane sono scavate di fresco, senza dubbio: puzzano di scavatori, un odore intenso e muschiato che innesca i vostri istinti più primitivi, avvertendovi di un pericolo in arrivo. Dubitate che Elmonero condivida il suo rifugio con le bestie, quindi tornate indietro. Questo di certo non è il posto che cercate.'),
 seK(['Pathfinding','Subterranean'],T('Una delle tane sembra portare direttamente verso il pozzo da cui siete entrati in questa parte del Filone; non avete voglia di tornare indietro ora, ma questa conoscenza potrebbe rivelarsi utile prima o poi.')),
 se(['P'],T('Gli scavatori che scavano i loro tunnel così vicino ai pozzi sono una seria minaccia per i minatori. Dovreste avvisare la gilda. Segnate J nel Tracciato della Storia.'),segna('J')),SH9()]
V['593']=[T('Attaccare il Sacco di Pelle con lo stesso potere a cui questa intera camera sembra eccezionalmente sensibile non è stata una buona idea. Risvegliare il vostro Divinum pare aver superato una soglia critica di concentrazione: prima ancora che colpiate, l’elemento divino comincia a bollire nelle vostre vene, causando un dolore che non pensavate esistesse.',
 'Lo stesso accade alil Sacco di Pelle, ma il suo corpo fragile non regge altro sforzo. Cade senza vita a terra e presto il suo Divinum comincia a filtrare fuori, in cerca di un nuovo ospite.',
 'a) Il Personaggio che ha tirato per uccidere il Sacco di Pelle ottiene 1 Ferita.'),FERITA(),
 se(['S'],T('Con vostra grande sorpresa, i fili dorati si protendono verso Caleb, infondendogli potere. Il Divinum ha scelto e non ha senso discutere.'),vai(587)),
 {'se_div_min':8,'vai':584},{'divinum':1},vai(587)]
V['595']=[T('Vi costringete ad avvicinarvi al cadavere sfracellato per esaminarlo. La natura delle ferite è orribile ma chiara: quest’uomo si è schiantato al suolo con una forza immensa, probabilmente cadendo dal balcone o dalla statua che cercava di scalare. L’armatura dwergen enormemente pesante che indossava ha contribuito all’impatto.',
 'Non potete capire altro da questa poltiglia sanguinolenta. Ogni Personaggio senza Terrore ottiene 1 Terrore. Ogni Personaggio può ottenere 2 Terrore per ottenere l’oggetto Cotta di Scaglie Dwergen.'),{'terrore_se_zero':1},{'terrore_per_oggetto':{'oggetto':'Cotta di Scaglie Dwergen','q':2}},vai(600)]
V['596']=[T('Esaminate la fenditura e concludete che scendere lungo una delle pareti sarebbe una scalata sorprendentemente facile… se non fosse per due fattori. Primo, le rocce mostrano segni freschi di artigli di scavatori, che sapete essere strumenti e armi efficienti. Ancora più allarmanti sono le macchie bianche, leggermente concave, che punteggiano il luogo: la luce mortale del sole potrebbe penetrare più a fondo del colpo di una bestia.'),{'scelta':[
 op('Scendete – AGI, difficoltà 7, +1 dado: «Brillanza», «Orientamento». Se fallite, ogni Personaggio diventa Sunbleached (chi lo è già ottiene 1 Ferita).',
  tiro(['AGI'],7,['Brilliance','Pathfinding'],[ok('C',vai(633)),ko({'effetto':'sunbleached','q':1},vai(633))])),
 op('Tornate indietro',SH9())]}]
V['597']=[{'se_dado_div':1,'vai':593},T('Il corpo senza vita delil Sacco di Pelle cade a terra. Presto il Divinum che conteneva comincia a filtrare fuori, illuminando le piastrelle di brillanza mentre i suoi fili dorati, simili a serpenti, si alzano nell’aria danzando quasi vivi. Non avete mai visto nulla di simile. Il Divinum cerca il suo nuovo ospite…'),
 se(['S'],T('Con vostra grande sorpresa, i fili dorati si protendono verso Caleb, infondendogli potere. Il Divinum ha scelto e non ha senso discutere.'),vai(587)),{'se_div_min':8,'vai':584},{'divinum':1},vai(587)]
V['598']=[T('Di questo gigante di pietra capite soltanto che raffigura una figura umanoide: ogni dettaglio che potesse suggerirne l’identità è stato cancellato dal tempo. La statua si è spezzata all’altezza delle costole e ora la metà superiore è appoggiata a una parete che ospita un balcone sopra di voi. Ma questo offre ben poco sostegno a una struttura così enorme. Qualunque tentativo di scalare la statua, in salita o in discesa, potrebbe rompere il suo fragile equilibrio, facendola cadere e probabilmente facendo crollare l’intera camera di base.'),vai(600)]
V['599']=[T('Avete già visto simili segni di artigli: gli scavatori hanno percorso questo passaggio; i loro tentativi di scavare nelle pareti possono aver causato le onnipresenti crepe.',
 'Seguite il corridoio ed emergete su un’ampia tromba di scale arrotondata, un tempo magnifica ma ora consumata dal tempo. Alcuni gradini sono incrinati e le piastrelle sono sconnesse, quindi dovete camminare con attenzione. Per fortuna notate un portale poco più in alto, a pochi gradini.'),{'scelta':[
 op('Avanzate con cautela – Ogni Personaggio tira AGI, difficoltà 8, +1 dado: «Furtività», «Sopravvivenza». Con un successo prosegue; altrimenti l’Allerta avanza di 1. Poi il Gruppo va nella Stanza Divisa e prende un’Azione dal Foglio 9.',
  {'tiro_ciascuno':{'att':['AGI'],'diff':8,'bonus':[{'q':1,'chiavi':CK('Stealth','Survival')}],'soglia':1,'allerta':1}},PG(DIV),SH9()),
 op('Tornate indietro',SH9())]}]

# ---- il Filone, parte II (600-640) ----
SKIN=lambda ok_,ko_: {'tiro_div':{'att':['FOR','AGI'],'diff':8,'bonus':[],'solo':[],'totale':7,'ok':ok_,'ko':ko_}}
def SKIN_OPS():
    return [op('Convincetelo che non avete cattive intenzioni – CAR, difficoltà 8, +1 dado: «Fascino», «Comando»',tiro(['CAR'],8,['Charm','Leadership'],[ok('C',vai(602)),ko(vai(601))])),
 op('Uccidetelo per impadronirvi del suo Divinum – FOR o AGI, difficoltà 8; potete aggiungere il dado Divinum. Servono almeno 1 successo e successi più dado Divinum pari a 7 o più (il bonus dell’arma scelta non è ancora considerato).',SKIN(597,601)),
 op('Lasciatelo stare',vai(608))]
V['600']=[T('Arrivate alla base della statua e alzate lo sguardo verso il gigante di pietra spezzato che incombe su di voi. La piattaforma del balcone si staglia in alto. Quando lo sguardo torna a terra, notate un corpo sul pavimento, in una pozza di sangue e carne schiacciata. La vista orribile, che vi rivolta lo stomaco, vi costringe a distogliere gli occhi e a concentrarvi su altri dettagli della camera: un enorme portale di pietra su una parete e un tunnel scavato nella roccia nella direzione opposta.'),{'scelta':[
 op('Esaminate la grande statua',vai(598)),op('Esaminate il cadavere',vai(595)),op('Percorrete il corridoio',vai(589)),op('Attraversate il portale',vai(586)),op('Andate via',SH9())]}]
V['601']=[T('Il vostro attacco improvviso non uccide il Sacco di Pelle all’istante. I fulmini che lo avvolgono si intensificano: molti lampi d’oro rimbalzano sul rivestimento di brillanza, caricandolo oltre la sua capacità e illuminando l’intera stanza che comincia a tremare.',
 'L’esplosione vi scaglia via prima che possiate finire ciò che avevate iniziato. A mezz’aria, però, sentite un’ondata di Divinum infondere nuova forza nelle vostre vene. L’impatto deve aver ucciso il Sacco di Pelle. Il Personaggio che ha tirato migliora il suo dado Divinum e ottiene 1 Ferita. Ogni altro Personaggio subisce 8 danni, ridotti dalla sua INT.',
 'Non c’è altro da scoprire in questa camera macabra.'),{'divinum':'scelto'},FERITA(),{'perdi_pf_att':8,'meno':'INT'},vai(587)]
V['602']=[T('Lo scudo di fulmini dorati che avvolge l’uomo si affievolisce piano e la smorfia di tensione sul suo volto si scioglie. Quando capisce finalmente che non siete una minaccia, crolla. Questa tremolante dimostrazione di potere gli ha tolto tutte le forze che gli restavano nel corpo tormentato. Ora potete avvicinarvi al Sacco di Pelle e decidere il suo destino.'),{'scelta':[
 op('Fate una pausa e portatelo con voi – Dopo un breve riposo tornate nel corridoio da cui siete arrivati. Ottenete la carta Compagno: Sacco di Pelle senza nome.',segna('SK'),vai(587)),
 op('Convincete Caleb a portare l’uomo in superficie – Richiede S nel Tracciato della Storia',vai(619),segno='S'),
 op('Uccidetelo di sorpresa per impadronirvi del suo Divinum – FOR o AGI, difficoltà 8; potete aggiungere il dado Divinum. Servono almeno 1 successo e successi più dado Divinum pari a 7 o più.',SKIN(597,601)),
 op('Lasciatelo stare – Mentre vi voltate vedete la fioca luce di speranza spegnersi nello sguardo dell’unico occhio del Sacco di Pelle.',vai(608))]}]
V['604']=[SM(STAT,587),T('Infilarsi nella stretta fessura si rivela meno difficile del previsto. Dall’altra parte scoprite un lungo corridoio stretto rivestito di piastrelle di pura brillanza, incise con strane iscrizioni il cui significato vi sfugge. Le piastrelle non cedono ai vostri tentativi di strapparle.',
 'Proseguendo inciampate in una massiccia lastra incassata nella parete, fissata in scanalature, probabilmente fatta per scorrere di lato.'),{'scelta':[
 op('Proseguite lungo il corridoio – Mettete il Gruppo nella Base della Statua.',PG(STAT),SH9()),
 op('Spostate la lastra e guardate cosa c’è dietro – L’Allerta avanza di 1 (di 2 se non avete «Grande»). Mettete un segnalino nella Base della Statua.',AL(1),{'se_chiave':CK('Large'),'non':1,'passi':[AL(1)]},MK(STAT),vai(607))]}]
V['605']=[T('Le piastrelle di brillanza sembrano reagire intensamente alle scariche di Divinum: è probabile che ogni ulteriore uso di questo potere le carichi del tutto, ma non si può sapere cosa accadrà allora.'),{'scelta':[
 op('Convincetelo che non avete cattive intenzioni – CAR, difficoltà 8, +1 dado: «Fascino», «Comando»; −1 dado: «Grande», «Intimidire»',
  {'tiro':{'att':['CAR'],'diff':8,'bonus':[{'q':1,'chiavi':CK('Charm','Leadership')},{'q':-1,'chiavi':CK('Large','Intimidation')}],'esiti':[ok('C',vai(602)),ko(vai(601))]}}),
 op('Uccidetelo per impadronirvi del suo Divinum – FOR o AGI, difficoltà 8; potete aggiungere il dado Divinum. Servono almeno 1 successo e successi più dado Divinum pari a 7 o più.',SKIN(597,601)),
 op('Lasciatelo stare',vai(608))]}]
V['607']=[T('Spostate con cautela la lastra, rivelando un passaggio verso una camera nascosta rivestita delle stesse strane piastrelle di brillanza. Ciò che scoprite assomiglia più a un macello che a un palazzo. Il pavimento è coperto di sangue e alcuni cadaveri contorti giacciono nella pozza scarlatta. Un altro corpo è appoggiato a una parete… quest’uomo è vivo, capite. Seminudo ed emaciato, ha le braccia amputate con cura e bocca e occhi cuciti. Tremolanti scariche di Divinum lo avvolgono. I fulmini dorati si intensificano al vostro avvicinarsi, schiantandosi contro le piastrelle di brillanza e illuminandole di tutti i colori che conoscete, e di altri ancora.'),
 se(['A'],vai(10607)),se(['B'],vai(10607)),
 T('Non avete mai visto una simile crudeltà, ma ne avete sentito parlare. Quest’uomo è stato catturato, mutilato e riempito di Divinum per diventare ciò che chiamano «Sacco di Pelle»: un recipiente vivente e indifeso, colmo di potere divino, da comprare e consumare da parte di qualche ricco collezionista.'),vai(10607)]
V['10607']=[se(['S'],vai(611)),seK(['Arcana'],vai(605)),{'se_div_min':10,'vai':605},{'scelta':SKIN_OPS()}]
V['608']=[T('La crudeltà di dare speranza a quest’uomo solo per strappargliela finisce per spezzare lo spirito del Sacco di Pelle. I fulmini si intensificano mentre attorno a lui si condensa energia grezza; molti lampi d’oro rimbalzano sul rivestimento di brillanza, caricandolo oltre la sua capacità e illuminando l’intera stanza che comincia a tremare. Riuscite a lasciare la camera un attimo prima dell’eruzione. Quando la polvere si posa, date un’occhiata dentro, ma sia il Sacco di Pelle sia il Divinum che conteneva sono svaniti.'),vai(587)]
V['609']=[T('Riuscite a spaventare gli scavatori prima che si accorgano della vostra posizione vulnerabile e ne approfittino. Le bestie si ritirano nelle loro tane, lasciando libera la via… per ora.'),
 {'se_luogo':DIM,'passi':[PG(DIV),SH9()]},{'se_luogo':DIV,'passi':[PG(DIM),SH9()]},SH9()]
V['610']=[T('Il pavimento qui è coperto di polvere, sollevata dal recente crollo. Questo strato grigio ha conservato chiaramente tracce che portano in tutte le direzioni. Alcune vanno verso un corridoio bloccato da un unico enorme masso. Altre verso un tunnel incrinato, con pareti che portano segni simili a giganteschi artigli. Infine, le ultime tracce si avvicinano al passaggio coperto da un fitto strato di macerie. In mezzo a tutto ciò c’è anche una voragine squarciata nel centro della stanza. Chiunque sia stato qui, non capite dove si sia diretto, ma sapere che qualcuno è passato di qui è già un’informazione preziosa.'),{'scelta':[
 op('Percorrete il corridoio con le crepe',vai(599)),op('Infilatevi nel corridoio bloccato',vai(604)),op('Percorrete il corridoio pieno di macerie',vai(613)),op('Esplorate la voragine',vai(617)),op('Andate via',SH9())]}]
V['611']=[T('Caleb, chiaramente scosso, si scosta e si appoggia alla parete mentre vomita.','«Quello è un Sacco di Pelle», dice, asciugandosi l’angolo della bocca con la manica. «Appena fatto e pronto per il trasporto in superficie. L’hanno cucito per essere sicuri che non usasse il Divinum che gli hanno messo dentro… Immagino che in qualche modo sia riuscito a riaprire un occhio. Non sono sicuro che ci sia un modo per aiutarlo, però…»'),
 seK(['Arcana'],vai(605)),{'se_div_min':10,'vai':605},{'scelta':SKIN_OPS()}]
V['613']=[T('A ogni passo i cumuli di macerie si alzano finché non potete più proseguire. Scavare il crollo richiederebbe moltissimo tempo. Dovete trovare un’altra strada.','Se nello spazio Crollo non c’è un segnalino, mettetene uno.'),MK(CROLLO),vai(610)]
V['614']=[T('Prima che decidiate come agire, un’altra bestia compare all’ingresso della tana. È un vecchio maschio, con le squame striate d’argento e di grigio. Vi guarda dritto negli occhi ed emette un cupo e profondo brontolio. Il resto del branco, che già annusava l’aria in cerca del vostro odore, si ferma di colpo e arretra un poco.','Capite di aver appena ricevuto di nuovo un salvacondotto… Che siano gli scavatori che avete incontrato nella caverna?'),
 {'se_luogo':DIM,'passi':[PG(DIV),SH9()]},{'se_luogo':DIV,'passi':[PG(DIM),SH9()]},SH9()]
V['616']=[T('Scendete sul fondo del bacino per rovistare tra la vegetazione morta e i detriti metallici, ma non trovate nulla di valore. Frustrati, risalite imprecando per il tempo prezioso perso.'),SH9()]
V['617']=[T('La fenditura ha portato alla luce una struttura inferiore della rovina caduta, facendo crollare la volta di uno stretto corridoio sottostante. I detriti bloccano un’estremità, ma potete seguire il passaggio mentre scende in pendenza.'),{'scelta':[
 op('Percorrete il corridoio – Mettete il Gruppo nella Stanza Semicircolare.',PG(SEMI),SH9()),op('Tornate indietro',vai(610))]}]
V['618']=[T('Percorrete un ampio corridoio coperto di grandi lastre di pietra. Le pareti sono ornate di affreschi, benché per lo più crepati. Raffigurano scene di vita quotidiana: un gruppo di esseri che condividono un pasto, indulgendo in poesia e musica. Era così la vita nel Regno Superiore? In fondo al corridoio vedete aprirsi uno spazio più grande.','Mettete il Gruppo nello spazio Affresco.'),PG(AFF),SH9()]
V['619']=[T('A Caleb non piace l’idea di allontanarsi da voi, ma accetta con riluttanza. Un gesto simile è appena una goccia nell’oceano delle riparazioni che deve fare per espiare i suoi errori passati, ma è un inizio.',
 'Mentre scompare nell’oscurità sostenendo con delicatezza il Sacco di Pelle sfinito, tornate nel corridoio che vi ha portato in questo luogo cupo. Togliete S dal Tracciato della Storia. Segnate K.'),{'togli_segno':'S'},segna('K'),vai(587)]
V['620']=[se(['U'],se(['V'],vai(622))),T('Questa spaziosa camera è vittima delle proprie dimensioni. Una delle massicce travi che sostenevano il soffitto è crollata, devastando il pavimento sottostante. Ora riposa appoggiata a una parete punteggiata di macchie bianche leggermente concave: segni di luce solare letale che in qualche modo trova la strada fin qui.',
 'La trave centrale del soffitto è intatta e regge un’unica enorme ciotola d’acciaio appesa a spesse catene. Culla ancora una pianta antica; i suoi germogli pallidi e deboli pendono oltre il bordo della ciotola. Sembrano muoversi e contorcersi.',
 'Un bacino poco profondo divide la camera in due. Sul fondo scoprite i resti di altri giardini pensili: ciotole crepate e catene spezzate coperte da un groviglio di germogli secchi. Il terreno è umido, in certi punti persino paludoso, come se il bacino fosse stato usato come serbatoio d’acqua fino a poco tempo fa. Lo scopo originale della stanza resta un mistero.'),{'scelta':[
 op('Salite fino al passaggio',vai(636)),op('Percorrete il corridoio',vai(628)),
 op('Esaminate la pianta appesa – Richiede nessun segnalino in questo spazio',vai(623),senza_segnalino='qui'),
 op('Esaminate il fondo della spaccatura – L’Allerta avanza di 1.',AL(1),vai(616)),op('Andate via',SH9())]}]
V['621']=[T('Dissipate le ombre che avvolgono il soffitto, rivelando gli affreschi in tutto il loro splendore… e la loro vergogna. Sono gravemente scrostati, con profonde crepe che attraversano l’intera volta come un’immensa, abissale ragnatela. L’intera struttura sembra così fragile che altre scosse potrebbero farla crollare.','Segnate H nel Tracciato della Storia.'),segna('H'),vai(640)]
V['622']=[T('I segni sulle pareti indicano che questa camera subisce davvero una regolare esposizione alla luce del giorno, ma non vedete crepe o fessure naturali che possano servire da ingresso al rifugio di Elmonero. Non è il posto che cercate: dovete trovarne uno che corrisponda a tutti gli indizi.'),{'scelta':[
 op('Esaminate la pianta appesa – Richiede nessun segnalino in questo spazio',vai(623),senza_segnalino='qui'),op('Salite fino al passaggio',vai(636)),op('Percorrete il corridoio',vai(628)),
 op('Esaminate il fondo della spaccatura – L’Allerta avanza di 1.',AL(1),vai(616)),op('Andate via',SH9())]}]
V['623']=[T('Guardandola da vicino, la pianta si rivela ancora più strana di quanto sembrasse. I suoi germogli non si muovono davvero, ma sembrano cambiare stato: da rigidi getti legnosi che si inarcano oltre il bordo della ciotola a flaccidi tentacoli carnosi che penzolano languidi per un momento, per poi irrigidirsi di nuovo. L’unica caratteristica che mantengono, in qualunque stato, sono spine spesse come un pollice.',
 'Questa trasformazione continua dà l’impressione di un respiro debole. Mettete un segnalino in questo spazio.'),MK(),seKn(['Nature'],T('Questa curiosità non ha valore per voi.'),SH9()),
 T('La strana vite sembra fragile: si sta seccando. Versate le vostre scorte d’acqua nel terreno nel tentativo impulsivo di rianimarla, ma è ben lontano dal bastare. Non potete fare altro per salvare questa pianta, ma forse potreste sfruttarla?',
 'Guardate i germogli cambiare forma; una volta staccato dalla pianta madre, ogni getto si fissa in uno stato. Prima di raccogliere il germoglio più lungo e sano, dovete scegliere quale forma preferite che mantenga.'),{'scelta':[
 op('Spezzate il germoglio rigido – Ottenete l’Oggetto Germoglio Rigido.',{'dai_oggetto':'Germoglio Rigido'},SH9()),
 op('Spezzate il germoglio flaccido – Ottenete l’Oggetto Germoglio Flessibile.',{'dai_oggetto':'Germoglio Flessibile'},SH9()),
 op('Rispettate la pianta e lasciatela stare – Ogni Personaggio ottiene 3 Fato.',{'effetto':'fato','q':3},SH9())]}]
V['624']=[T('Questa macchina incredibile deve aver sfondato le pareti durante la caduta… ma perché era qui? A che scopo serviva? Sgomberare i detriti attorno all’artiglio richiederebbe giorni, tempo che non avete. Notate però che l’artiglio è graffiato e ammaccato, come se qualcuno avesse cercato di smontarlo. In un punto trovate le iniziali «A+W» incise in un cuore con qualcosa di affilato. Tutto ciò suggerisce che qualcuno venga qui regolarmente.'),vai(630)]
V['625']=[T('Ripercorrete il corridoio che vi ha portato alla stanza rotonda, poi risalite la spaccatura all’altra estremità, emergendo di nuovo presso le macerie di un crollo recente.','Mettete il Gruppo nello spazio Crollo.'),PG(CROLLO),SH9()]
V['627']=[T('Scendete nello stretto baratro del pavimento spezzato per esplorare, ma non trovate nulla di valore. La risalita lungo il pendio richiede più tempo di quanto valesse l’intera impresa.','L’Allerta avanza di 1.'),AL(1),SH9()]
V['628']=[T('Arrivate a una scala a chiocciola. Alcuni gradini sono incrinati o rotti: dovrete camminare con attenzione. Per fortuna non è una discesa lunga e in fondo alle scale c’è un passaggio che prosegue.'),{'scelta':[
 op('Avanzate con cautela – Ogni Personaggio tira AGI, difficoltà 8, +1 dado: «Furtività», «Sopravvivenza». Servono 2 successi, altrimenti l’Allerta avanza di 1. Poi il Gruppo va nel Crollo e prende un’Azione dal Foglio 9.',
  {'tiro_ciascuno':{'att':['AGI'],'diff':8,'bonus':[{'q':1,'chiavi':CK('Stealth','Survival')}],'soglia':2,'allerta':1}},PG(CROLLO),SH9()),
 op('Tornate indietro',SH9())]}]
V['629']=[T('Il piedistallo ospitava un tempo una statua che è crollata e si è frantumata; i frammenti sono sparsi tutt’attorno. Tra gli intagli sui pezzi rotti riconoscete forme familiari che si ripetono: visi sottili e orecchie a punta di alf. Mettete un segnalino in questo spazio.'),MK(),
 seK(['Elder'],T('Sono di certo tratti alf, ma c’è qualcosa di inadatto in essi, qualcosa di alieno e selvaggio, quasi… innaturale. Ottenete 1 Fato.'),{'effetto':'fato','q':1},segna('y1')),
 seK(['Yawning Depths','Wild'],T('Mentre esaminate i frammenti della statua, cercando di immaginarla intera, una forma che emerge nella vostra mente vi ricorda i totem costruiti dalle genti selvagge che abitano le regioni più remote e ostili di Evershade. Questi volti rappresentano le creature primogenite del mondo. Secondo i selvaggi e le loro leggende, questi esseri sono nati nelle profondità della terra e sono emersi in superficie come schiudendosi da un uovo colossale. Poi si sono diffusi su tutte le terre, plasmando il mondo a loro piacimento e dandogli la forma che ha oggi. Eppure perché un simile totem sarebbe qui, nel cuore delle rovine del Regno Superiore? Non è stato portato qui: si fonde perfettamente con la stanza e si accorda con l’opera d’arte che avete trovato prima. Capite che il totem si ergeva qui, su questo piedistallo, quando la struttura faceva ancora parte dell’anello divino che circondava il sole non ancora spezzato… Ottenete 1 Fato.'),{'effetto':'fato','q':1},segna('y2')),
 seK(['Clergy','Lore','Midlands'],T('Alzando lo sguardo dai frammenti della statua e guardandovi attorno, vi coglie una familiarità inquietante. Avete già incontrato luoghi come questo. Se le macerie fossero sostituite da file di panche, la polvere spazzata via e le pareti addobbate… se solo ci fossero persone sedute qui, rivolte alla statua con tutta la loro umiltà… questa camera somiglierebbe al tempio della Buona Signora Luada a Whitewell. Un luogo di culto nel Regno Superiore! Ma come è possibile? Chi adoravano gli stessi dèi? Ottenete 1 Fato.'),{'effetto':'fato','q':1},segna('y3')),
 se(['y1'],se(['y2'],se(['y3'],vai(10629)))),vai(10630)]
V['10629']=[{'togli_segni':['y1','y2','y3']},vai(637)]
V['10630']=[{'togli_segni':['y1','y2','y3']},vai(640)]
V['630']=[se(['U'],se(['V'],vai(638))),T('Qui si incontrano due ampi corridoi: uno porta alle scale e verso l’alto, l’altro lo incrocia e continua verso il basso. La zona è devastata: una voragine spacca il pavimento a metà e la parete all’incrocio è crollata, sfondata da un enorme meccanismo. Il suo disegno ricorda gli automi che avete già incontrato, i servitori, ma le dimensioni sono incomparabili. Vi chiedete quale fosse il suo scopo…'),{'scelta':[
 op('Esaminate la grande parte del servitore',vai(624)),op('Proseguite lungo il corridoio',vai(618)),op('Salite le scale',vai(632)),op('Esplorate la voragine',vai(635)),op('Andate via',SH9())]}]
V['632']=[T('Entrate in un’ampia scalinata e salite con cautela, perché molti degli antichi gradini sono rotti e coperti dai detriti rocciosi di un soffitto crollato. In cima alle scale si apre un enorme portale.','Mettete il Gruppo nella Base della Statua.'),PG(STAT),SH9()]
V['633']=[T('A metà della scalata vi bloccate. Avete davvero visto qualcosa muoversi nella bocca oscura della tana? Alcune bestie emergono dai tunnel come a confermare il vostro sospetto. Vi aggrappate alla parete sperando che non abbiano ancora sentito il vostro odore. Che fare?'),
 se(['G'],vai(614)),{'scelta':[
 op('Spaventatele – L’Allerta avanza di 1. CAR, difficoltà 9, +1 dado: «Addestrare Animali», «Intimidire», «Luce». Se fallite, ogni Personaggio subisce danni pari a metà di C più 2, ridotti dalla sua FOR; poi prendete un’Azione dal Foglio 9.',
  AL(1),tiro(['CAR'],9,['Animal Handling','Intimidation','Light'],[ok('C',vai(609)),ko(DANNO(2,'FOR'),SH9())])),
 op('Ritiratevi subito – Ogni Personaggio con MOB 6 o meno subisce 5 danni, ridotti dalla sua AGI. Poi prendete un’Azione dal Foglio 9.',{'perdi_pf_att':5,'meno':'AGI','mob_max':6},SH9())]}]
V['634']=[T('La crepa naturale è presente nel sito, ma non vedete nemmeno un raggio di sole in questa stanza. Non è il posto che cercate: dovete trovarne uno che corrisponda a tutti gli indizi.'),{'scelta':[
 op('Esaminate la stanza e il piedistallo – Richiede nessun segnalino in questo spazio',vai(629),senza_segnalino='qui'),
 op('Date un’occhiata alla volta – Richiede «Fuoco» o «Luce»',vai(621),chiavi=CK('Fire','Light')),
 op('Esaminate la voragine',vai(627)),op('Tornate indietro attraverso il corridoio',vai(625))]}]
V['635']=[T('Numerose impronte di stivali pesanti segnano il bordo della spaccatura e sul fondo giacciono matasse di corda: non vi serve altro incoraggiamento per scendere a esplorare.','Il premio si rivela presto: un breve passaggio scende dalla fenditura e termina in un portale marcato con il simbolo di un elmo nero.'),
 se(['S'],T('Fissate il simbolo dell’elmo, poi Caleb, poi di nuovo il simbolo. Lui scrolla le spalle. «È nascosto, no?»')),{'scelta':[
 op('Entrate dal portale',vai(651)),op('Tornate indietro',SH9())]}]
V['636']=[T('Avvicinandovi al passaggio di pietra, non trovate alcun corridoio oltre se non il fondo di un’altra voragine. Esaminate la spaccatura e concludete che risalire una delle pareti sarebbe una scalata sorprendentemente facile… se non fosse per due fattori. Primo, vedete i segni freschi degli artigli degli scavatori, che sapete essere strumenti e armi efficienti. Ancora più allarmanti sono le macchie bianche, leggermente concave, che punteggiano il luogo: la luce mortale del sole potrebbe penetrare più a fondo del colpo di una bestia.'),{'scelta':[
 op('Risalite – AGI, difficoltà 9, +1 dado: «Brillanza», «Orientamento». Se fallite, ottenete la Condizione Sunbleached (se l’avete già, 1 Ferita) e prendete un’Azione dal Foglio 9.',
  tiro(['AGI'],9,['Brilliance','Pathfinding'],[ok('C',vai(633)),ko({'effetto':'sunbleached','q':1},SH9())])),
 op('Tornate indietro',SH9())]}]
V['637']=[T('La consapevolezza vi colpisce con una chiarezza quasi illuminante: il Regno Superiore ospitava un proprio culto, o forse un’intera religione, straordinariamente simile alle credenze primitive e antiche di Evershade. Gli dèi erano più simili a voi di quanto immaginiate? E davvero non si consideravano dèi? Le rovine del Regno Superiore devono ancora custodire molti segreti inimmaginabili.','Ogni Personaggio ottiene 1 Beneficio Maggiore.'),{'effetto':'favori','q':1},SH9()]
V['638']=[T('Questo posto corrisponde di certo a tutti gli indizi! L’ingresso al rifugio di Elmonero dovrebbe essere vicino!'),{'scelta':[
 op('Esaminate la grande parte del servitore',vai(624)),op('Proseguite lungo il corridoio',vai(618)),op('Salite le scale',vai(632)),op('Esplorate la voragine',vai(635)),op('Andate via',SH9())]}]
V['640']=[se(['U'],se(['V'],vai(634))),T('Entrate in una camera oblunga che si arrotonda all’estremità opposta. Al centro di questo spazio semicircolare c’è un piedistallo vuoto e l’alto soffitto a volta sopra di esso è decorato da affreschi; i dettagli vi sfuggono, nascosti dalle ombre.',
 'Un pilastro della camera vicina è crollato con tale forza da sfondare la parete e frantumare il pavimento, creando una spaccatura enorme al centro della stanza.'),{'scelta':[
 op('Esaminate la stanza e il piedistallo – Richiede nessun segnalino in questo spazio',vai(629),senza_segnalino='qui'),
 op('Date un’occhiata alla volta – Richiede «Fuoco» o «Luce»',vai(621),chiavi=CK('Fire','Light')),
 op('Esaminate la voragine',vai(627)),op('Tornate indietro attraverso il corridoio',vai(625))]}]

# __ATTO4__
json.dump(V,open(f'{base}/data/aoh3.json','w'),ensure_ascii=False,indent=0)
print(len(V),'voci')
