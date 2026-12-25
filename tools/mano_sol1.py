# Song of Luada, Prologo e Foglio 1 «Cuore Piangente»: costruisce data/sol1.json.
# Testo italiano scritto qui a mano dalla fonte inglese (tools/libro/voci_sol.json). Voi plurale per il Gruppo.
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
def fato(q=1): return {'effetto':'fato','q':q}
def segna(x): return {'segna':x}
def op(e,*passi,**rich):
    o={'e':e,'passi':list(passi)}
    if rich: o['rich']=rich
    return o
def F1(): return {'foglio':201}
def METEO(sereno=None,pioggia=None,tempesta=None):
    d={}
    if sereno is not None: d['sereno']=sereno
    if pioggia is not None: d['pioggia']=pioggia
    if tempesta is not None: d['tempesta']=tempesta
    return {'se_meteo':d}
def TEMPO(n=1): return {'tempo_sol':n}
def PF(n): return {'perdi_pf':n}
V={}
V['1']=[T('Di recente qualcosa è cambiato in Evershade.',
 'I più hanno notato il cambiamento solo come una sensazione vaga: un sapore diverso nel vento, la pelle d’oca sulla nuca quando si guardano i cieli scuri.',
 'Solo pochi, fra chi è dotato di Divinum, ne comprendono la fonte.',
 'Luada ora canta. La sua musica risuona dal cielo, una melodia ossessiva in una lingua più antica del Regno Superiore. Chi la ode non trova pace nemmeno nell’abbraccio gentile della notte. Il Canto va e viene come le maree, ma non tace mai. Invade i pensieri e costringe chi lo sente a fare qualcosa di importante. Ma cosa? Nessuno vivo conosce la lingua del Regno Superiore. Nessuno comprende il Canto né il suo significato.',
 'Anche voi avete iniziato a sentire questa melodia estranea una notte, mentre vi riposavate dopo l’ultima avventura. E ora capite che non riposerete più, a meno che non troviate il modo di comprendere il Canto.'),
 {'imprese_sol':1},seK(['Clergy'],vai(7)),vai(2)]
V['2']=[T('Vi rivolgete a vecchi contatti e amici, cercando informazioni da chiunque vi sia debitore. Presto diventa chiaro che non si tratta solo di voi e di un paio di altri sfortunati portatori di Divinum. Molti re, arcisacerdoti, eroi leggendari e capi di culti sentono lo stesso Canto e aprono i loro forzieri in cerca di una soluzione al tormento. Giocatori molto più potenti di voi sono entrati in partita. Gruppi ben organizzati ed esperti inseguono ogni briciola di informazione. Tutti si spiano a vicenda.',
 'E mentre la gran parte della gente non sente il Canto, i preparativi di chi lo sente non sono passati inosservati. Girano voci selvagge, quasi tutte intorno all’idea che Luada stia per cedere. Basta questo a far precipitare il delicato equilibrio politico di Evershade. Nel frattempo voi, tormentati dalle notti insonni, vi rivolgete a un vecchio alleato.'),
 {'scelta':[
 op('Contattate l’Ordine degli Scudi della Luna',vai(4),imprese_una=['Alleato degli Scudi della Luna']),
 op('Contattate la società dei Livellatori',vai(8),imprese_una=['Agente dei Livellatori']),
 op('Contattate la Mente Sovrana delle Terre Marce',vai(10),imprese_una=['Spia della Mente Sovrana']),
 op('Contattate i vostri amici nel sottomondo',vai(12),imprese_una=['Compagno di Kestrel']),
 op('Contattate le persone che avete salvato',vai(14),imprese_una=['Salvatore delle Terre di Mezzo','Salvatore delle Terre di Confine','Salvatore delle Fadelands']),
 op('Cercate di trovare chiunque sia disposto ad aiutarvi',vai(5))]}]
V['4']=[T('Poco dopo l’inviato mandato a prendervi vi scorta al luogo dell’incontro: una delle cattedrali monumentali che gli Scudi della Luna hanno innalzato in tutta Evershade, dedicate a Luada e insieme luoghi di culto e fortezze.',
 'Un uomo dai capelli argentei come l’armatura vi accoglie con riservata cortesia e si presenta come il siniscalco dell’Ordine degli Scudi della Luna, incaricato di risolvere il mistero del Canto che risuona dal cielo. Le ombre sotto i suoi occhi tradiscono che è fra coloro che lo sentono.',
 '«Sono lieto che siate giunti in fretta», dice, notando la stanchezza sul vostro volto. «Soprattutto date le… condizioni sfavorevoli che alcuni di noi hanno dovuto sopportare. Credo che potremo aiutarci a vicenda, e con noi ogni anima che vive all’ombra di Luada e, soprattutto, la dea stessa. Non so perché alcuni sentano il Canto e altri no, ma so che non tutti i prescelti hanno intenzioni pure. Il tempo stringe: gli indegni sono già al lavoro.»'),
 segna('A'),vai(20)]
V['5']=[T('È una meraviglia che siate sopravvissuti a tante avventure pericolose senza allearvi con nessuna delle fazioni che governano Evershade. Ma ora, avendolo fatto, capite di non avere nessuno a cui rivolgervi. Disperati di sapere, vi mettete alla ricerca da soli. Spulciate biblioteche e chiedete consiglio a potenti portatori di Divinum, mentre il Canto vi spinge ogni notte più vicino al limite.',
 'Infine, cacciati dalla torre di un ennesimo arcimago, vi ritrovate sulla soglia mentre uno sconosciuto si avvicina e vi chiede il nome. Alzate gli occhi e vedete…'),
 ter(2),{'dado_tab':8,'tab':[
 {'da':1,'a':2,'passi':[T('Un burbero ufficiale degli Scudi della Luna.'),vai(4)]},
 {'da':3,'a':4,'passi':[T('Un servitore dallo sguardo di sfida.'),vai(8)]},
 {'da':5,'a':6,'passi':[T('Una mendicante, con evidenti segni di Marciume Fioco sul corpo.'),vai(10)]},
 {'da':7,'a':8,'passi':[T('Un uomo riservato, avvolto in un mantello con cappuccio.'),vai(12)]}]}]
V['7']=[T('Grazie al vostro legame con Luada e alla profonda conoscenza dei suoi misteri, il Canto comincia lentamente a svelare i suoi segreti. Capite che non è una maledizione, ma un richiamo. La Signora della Luna vi sta chiedendo di fare qualcosa di importante, anche se non ne comprendete i dettagli.',
 'Eppure già il pensiero che non sia un incantesimo maligno pensato per farvi impazzire vi risolleva. La dea ha un piano per voi. Ed è un pensiero confortante.'),
 {'nota':'Ogni Personaggio ottiene 1 Dono a scelta (da annotare: i Doni non sono ancora nel gioco).'},vai(2)]
V['8']=[T('Poco dopo l’inviato mandato a prendervi vi scorta in un luogo d’incontro del tutto inatteso: la lussuosa residenza di uno dei patrizi di Whitewell. Restate in guardia, certi di essere caduti in una trappola tesa da qualche nobile i cui intrighi avete sventato in passato… ma non vedete nobili. Anzi, in giro ci sono solo servitori: corrono per i saloni, parlano a bassa voce, siedono al lungo tavolo pesante e mangiano prelibatezze arrosto con posate d’argento…',
 '«Perché vi stupite di vedere un uomo cenare?», dice una voce alle vostre spalle, strappandovi dallo sconcerto. «I suoi abiti non si addicono al pasto? Dovrebbe andare in cucina a mangiare farinata, o in guardaroba a vestirsi come si conviene al piatto? Con quale metro giudicate?»',
 'Vi voltate e un uomo magro e nerboruto si avvicina. La stretta della sua mano segnata dal lavoro è salda.',
 '«Nemmeno Luada tratta tutti allo stesso modo: canta a uno e non all’altro.» Sorride con amarezza. «Eppure questo Canto significa che qualcosa in Evershade sta per cambiare, e i Livellatori sanno quale forma quel cambiamento dovrebbe avere. Mi dicono che potete aiutarci a spingere le cose in quella direzione.»',
 'A questo Livellatore non importa se vi muove il dolore o una fede condivisa. Sa che le persone possono cambiare, come ha fatto la patrizia proprietaria di questa casa, che si è unita in segreto ai Livellatori e ha donato tutta la sua ricchezza alla causa.'),segna('B'),vai(20)]
V['10']=[T('Poco dopo l’inviato mandato a prendervi vi scorta al luogo dell’incontro: un ospizio isolato del Marciume Fioco. Non è certo il posto dove ci si aspetterebbe di trovare la Mente Sovrana delle Terre Marce, ma il mistero si chiarisce quando varcate i cancelli dell’edificio, consumato dal tempo e dal sole: i «malati» non sono rinchiusi in celle ma vagano liberi, e nel chiostro si leva un fungo gigante. L’ospizio è stato ormai conquistato proprio da ciò che doveva contenere, capite. L’ex badessa, con le vesti ricoperte di funghi, vi saluta con un cenno e si presenta come l’Araldo della Mente Sovrana.',
 '«Siamo sempre lieti di vedere un alleato», dice. «Come potete immaginare, ne abbiamo pochi. Pochi, fra chi non è legato alla Mente Sovrana, capiscono che la nostra condizione non è una malattia. A m-me…» Notate che parlare di sé al singolare non le viene facile. «…ci è voluto molto per vederlo. Ma Luada canta anche per noi, e noi risponderemo al suo richiamo.»',
 'Poi inclina il capo, in ascolto del messaggio della Mente Sovrana che deve consegnarvi.'),segna('C'),vai(20)]
V['12']=[T('Poco dopo l’inviato mandato a prendervi vi scorta in un luogo d’incontro alla periferia di una delle metropoli delle Terre di Mezzo. Siete bendati, ma il naso vi dice senza ombra di dubbio quando entrate nelle fogne della città. Continuate a scendere, finché il fetore di pozzo nero svanisce; dopo un po’ sentite solo polvere, secoli di inerzia accumulata, finché l’aria intorno a voi si gonfia all’improvviso di un miscuglio ribollente di aromi che potete paragonare solo a un bazar: spezie, sudore, fumo… e polvere da sparo? Ci sono anche persone intorno a voi. È come essere entrati in un’altra città, sotto quella che conoscete.',
 'Quando mani gentili tolgono la benda, vedete decine di occhi immobili che vi fissano. Ci vuole un momento per capire che sono tatuaggi sul volto pallido e privo di tratti di un blank. Dev’essere uno dei Boss di Kestrel, i capi del suo sindacato del crimine.',
 '«Non è forse la mia nuova amante?», dice con un ghigno. «Voi, il vostro insieme unico di abilità e io abbiamo un lavoro da fare. La Regina vuole che la pietra nel cielo la smetta di parlare. Cioè, dopo aver scoperto perché la dea è diventata di colpo così dannatamente chiacchierona. E naturalmente il sindacato è l’unico detentore di un’informazione tanto preziosa. Ecco cosa farete, dolcezza…»'),segna('D'),vai(20)]
V['14']=[T('Poco dopo l’inviato mandato a prendervi vi scorta al luogo dell’incontro: un campo profughi. Negli ultimi tempi ne sono nati molti in tutta Evershade, ma attraversare questo vi rattrista profondamente. Vi sembra di aver aiutato proprio queste persone solo ieri. Il loro destino avrebbe dovuto essere migliore… Eppure qualcosa non quadra; lo capite lentamente, a ogni volto familiare che riconoscete tra la folla. Alla fine il pensiero si fa chiaro: questo non è un campo profughi, ma una spedizione in incognito.',
 '«Vedo che la nostra copertura funziona bene», dice una giovane Alf, ridendo davanti al vostro sconcerto. «Qui non siamo a casa, quindi dobbiamo essere prudenti… Vi stupisce che abbiamo deciso di partecipare? E che altra scelta abbiamo, in fondo? Forze molto più forti di noi possono essere all’opera, ma presto tutti questi imperi, clan e ordini potenti si getteranno gli uni contro gli altri. Lo fanno sempre. E mentre lo fanno, la nostra gente ne approfitterà, perché noi abbiamo un vantaggio.» Si ferma e vi studia da vicino. Nei suoi occhi non c’è ombra di sospetto.',
 '«Sono così lieta che non ci abbiate dimenticati. Così tante persone hanno garantito per voi che mi sembra quasi di conoscervi. So di potermi fidare di voi per questo…»'),segna('E'),vai(20)]
V['20']=[T('Dal vostro nuovo alleato apprendete che la comparsa del Canto sta alimentando un disagio crescente. Molti potenti lo ritengono un segno della fine. Si armano e si preparano alla prossima frattura del disco, perché ogni crepa passata in Luada ha mandato ondate di profughi e carestie in tutta Evershade.',
 'Per fortuna il vostro alleato ha una buona pista legata al Canto. Gli serve solo qualcuno abbastanza ingegnoso e audace da seguirla. Prima di dire altro, vi chiede di giurare sul vostro Divinum di tenere nascosto agli altri ciò che sta per rivelarvi. Nessuno vuole dare un vantaggio alla concorrenza in questa corsa. Giurate, e il vostro alleato vi mostra un messaggio di una spia all’interno dell’Ordine del Cuore della Signora della Luna, un enigmatico convento femminile nascosto al centro di Evershade, avvolto nell’oscurità e in una pioggia perenne. La spia riferisce che la badessa di questo ordine isolato ospita un misterioso saggio che sta facendo grandi progressi nella decifrazione del Canto.',
 'Il vostro compito è raggiungere il convento, entrarvi e parlare con questo mistico prima di chiunque altro. Il vostro committente ha disposto che una guida locale vi aiuti ad attraversare l’ostile regione del Weeping Heart. A voi spetterà solo raggiungere il monastero stesso e convincere il saggio a condividere ciò che ha scoperto.'),
 seK(['Clergy','Lore'],vai(23)),vai(26)]
V['23']=[T('Scoppiate a ridere e dite:','«SOLO raggiungere il monastero? Il Weeping Heart non è un posto in cui si entra a passeggio. È un inferno verde e buio, dimora di flora e fauna pericolose che prosperano nell’oscurità più totale. Tutto cerca di divorarvi. Il tempo è imprevedibile. Le piene improvvise cancellano intere città. E scalare cime altissime rese scivolose dalla pioggia è pura follia.»','Il vostro alleato annuisce lentamente.','«Sì. Non sarà facile. C’è qualcosa che possa aiutarvi?»'),
 {'scelta':[
 op('Chiedete un anticipo in denaro – Ogni Personaggio ottiene 5 brill. Andate al 26.',{'effetto':'brill','q':5},vai(26)),
 op('Chiedete armi e armature in più – Ottenete 1 Oggetto casuale e 1 Oggetto casuale. Andate al 26.',{'oggetto_casuale':2},vai(26)),
 op('Chiedete un buon equipaggiamento da avventura – Segnate R nel Tracciato della Storia. Andate al 26.',segna('R'),vai(26)),
 op('Non chiedete nulla – Siete certi di farcela da soli. Volevate solo che capissero la portata della sfida. Ogni Personaggio guadagna 1 Fato. Andate al 26.',fato(1),vai(26))]}]
V['26']=[T('Presto concludete i preparativi e partite per un lungo viaggio.',
 'Raggiungere il Weeping Heart richiede più tempo del previsto: il Canto ha causato molto scompiglio e molte terre hanno chiuso i confini ai visitatori o sono cadute nel caos. Quando finalmente arrivate al confine e trovate il luogo dove vi aspettava la guida, lui è tutt’altro che contento. «Avete preso il vostro bel tempo, brightling», dice l’uomo. Dall’insulto e dai tatuaggi tribali luminosi capite che appartiene a una delle tribù del Weeping Heart. «La Stagione delle Tempeste sta per cominciare. E quando arriverà, le muraglie di pioggia e i fulmini continui saranno l’ultimo dei nostri problemi. Ah, nel frattempo è arrivato questo per voi.»',
 'L’uomo vi porge un messaggio ricevuto mentre aspettava. Secondo le spie del vostro committente, il mistico del monastero ha già compiuto notevoli progressi nella decifrazione del Canto. Il tempo stringe molto più di quanto pensaste!',
 'Nota: ogni spazio di questo Foglio ha un simbolo che indica se si trova in Terreno Alto o in Terreno Basso. Essere in uno spazio di Terreno Basso quando piove è pericoloso a causa delle piene improvvise. Essere in uno spazio di Terreno Alto quando arriva una tempesta espone a letali fulmini.'),
 {'setup_sol1':0},F1()]
V['27']=[T('Qui non c’è niente.'),F1()]
V['11']=[T('La guida lancia uno sguardo diffidente al cielo, con l’espressione cupa. «La stagione delle tempeste è quasi qui», dichiara. «Presto tempeste tropicali e inondazioni si porteranno via questi sentieri.»',
 'Insiste: dovete raggiungere il monastero molto presto, prima che ogni viaggio nel Weeping Heart si fermi per lunghe settimane di tifoni tropicali.'),
 {'giorni_sol_avanza':1},ter(1),F1()]
V['13']=[T('Per fortuna conoscete già il segreto per trattare queste piante pericolose. Vi ungete con il succo, conservato con cura, dei loro bulbi. Dopo di che potete avvicinarvi alla vittima senza attirare l’attenzione dei Lurelight che la circondano.'),vai(33)]
V['15']=[T('Il corso superiore del fiume Moonveil è avvolto di nebbia e leggende. Si dice che le lacrime della stessa Luada siano cadute dai cieli scuri su questa regione, formando ruscelli che si sono uniti e ingrossati fino a diventare il fiume più largo che si conosca in Evershade. La valle sacra dove confluiscono le acque del Moonveil è piena di una fitta giungla di piante bioluminescenti che gettano una luce sinistra e tingono le montagne vicine di colori ultraterreni. Qui si scoprono spesso nuove specie sorprendenti, ognuna più adatta alla vita nella penombra della precedente. Non riuscite a scrollarvi di dosso la sensazione di essere la specie invasiva di quello strano ecosistema.'),
 METEO(pioggia=[T('Provate a esplorare la zona, ma durante la pioggia l’acqua sale in fretta e allaga l’intero sottobosco. Vi ritirate: dovete aspettare tempo migliore.'),F1()],
       tempesta=[T('Fra schianti assordanti, i fulmini colpiscono le cime rocciose e gli alberi in quota. Qui nella valle siete al sicuro da loro, ma c’è un altro problema: l’acqua che sale. Fiumi e ruscelli si gonfiano e allagano l’intero sottobosco. Per esplorare dovete aspettare tempo migliore.'),F1()],
       sereno=[T('La foresta è quieta e tranquilla. Raggiungete la riva senza difficoltà e scoprite qualcosa di interessante.'),vai(24)])]
V['16']=[T('La statua sorge in un luogo singolare, senza rovine di templi intorno. Perché costruirla qui, sul bordo del fiume? Strizzate gli occhi e scrutate la sponda opposta. Sì! La vostra intuizione era giusta. Un’altra statua sorge sull’altra riva della corrente, vicino a un santuario a sud-est di qui. Un tempo formavano una specie di portale, prima che piene e piogge torrenziali le separassero. L’altra statua sembra in condizioni migliori, ma il suo scudo d’argento non si vede da nessuna parte.'),
 {'scelta':[op('Prendete il disco – Siete abbastanza certi che la dea in frantumi non avrà niente in contrario. Segnate Q nel Tracciato della Storia.',segna('Q')),op('Andate via')]},F1()]
V['18']=[METEO(pioggia=[T('La vetta è alta, ma sotto la pioggia incessante da qui si capisce ben poco.'),F1()],
 tempesta=[T('I fulmini si abbattono furiosi intorno a voi. È davvero il momento sbagliato per restare sulla cima più alta della zona.'),ter(1),F1()],
 sereno=[T('Siete arrivati in uno dei rari momenti di sereno nel cielo del Weeping Heart. Dal vostro punto di osservazione vedete la valle del fiume Moonveil che taglia la zona in due. Attraversare le sue acque impetuose in questa stagione è impossibile. Restano due strade: un lungo, precario ponte di corda a sud e, più avanti, una diga circondata da tende e fumo di fuochi da campo.','La guida vi avverte: «Dovremmo evitare il ponte con il maltempo; l’ultima tempesta mi è quasi costata la vita. E non attardatevi sulle alture quando cominciano i fulmini. Sento già che si sta preparando una tempesta.»'),F1()])]
V['24']=[T('Sulla riva sinistra del fiume scoprite una statua di Luada, risalente a quando era soltanto una dea lunare poco conosciuta. La scultura di pietra è malconcia e crepata, ma il disco d’argento, il simbolo lunare che teneva fra le mani, sembra intatto. La domanda è: la dea avrà qualcosa in contrario se lo prendete?'),
 seK(['Clergy','Lore','Vigilance'],vai(16)),
 {'scelta':[op('Prendete il disco',segna('Q')),op('Andate via')]},F1()]
V['25']=[T('Il bacino del fiume Moonveil è un fitto tratto di giungla fradicia di pioggia, solcato da ruscelli impetuosi che scendono dalle alture circostanti.'),
 METEO(pioggia=[T('Vi spingete più in là nella giungla, ma i ruscelli si allargano a ogni istante e allagano il sottobosco. Presto l’acqua è così alta che dovete arrampicarvi su un albero. Appollaiati fra i rami, fradici e tremanti, aspettate che si ritiri.'),TEMPO(1),PF(1),F1()],
       tempesta=[T('I fulmini colpiscono furiosi le cime rocciose intorno a voi. Giù nelle valli siete al sicuro da loro, ma qui c’è un altro problema: le masse d’acqua che scendono dalle alture gonfiano ruscelli e fiumi e allagano la foresta. Alla fine l’acqua è così alta che dovete salire sugli alberi.'),TEMPO(1),
         {'perdi_pf_chiavi':{'chiavi':CK('Resilience','Survival'),'con':1,'senza':2,'terrore_senza':1}},F1()],
       sereno=[T('Vi spingete più in là nella giungla, guadando paludi e ruscelli veloci.'),vai(28)])]
V['28']=[se(['P'],vai(27)),T('Più avanti nella giungla sentite un debole grido di aiuto pieno di dolore. Seguendo il suono, scoprite che viene da un boschetto pieno di Lurelight carnivori.','Più precisamente: da un Lurelight in particolare, gonfio come se avesse catturato da poco una preda.','Per ora le piante non sembrano accorgersi di voi. Ma non c’è dubbio: se vi avvicinate ancora, vi tratteranno come il prossimo pasto.'),
 se(['G'],vai(13)),
 {'scelta':[op('Entrate nel boschetto dei Lurelight per salvare la loro preda – Molto probabilmente vi attaccheranno! Andate al 95.',vai(95)),op('Andate via',F1())]}]
V['33']=[T('Ricordando le grida disperate sentite poco fa, tagliate con metodo il bulbo della pianta. Ne cade un piccolo fayling, con l’uniforme di una lontana città delle Terre di Confine. Prende a calci la pianta contorta e morente, furioso:','«Pianta cattiva! Sei maleducata e hai delle maniere a tavola pessime.» Poi vi porge una mano, ancora viscida di succhi, e vi saluta. Scoprite che viene da un campo allestito dalla sua unità subito a sud della roccia piena di buchi che si trova poco lontano. Vi invita a passare a trovarlo: troverà il modo di ricambiare il salvataggio.'),segna('P'),F1()]
V['3']=[T('L’accampamento è deserto.'),F1()]
V['99']=[T('Purtroppo siete arrivati troppo tardi. La stagione delle tempeste è giunta: gli abitanti del Weeping Heart si ritirano nel profondo delle loro case. Trovate un riparo di fortuna e cercate di aspettare che il sentiero verso il monastero torni transitabile. Ma invece della pausa sperata, arrivano la fame e la malattia. Settimane dopo, quando il cielo si calma finalmente, i cacciatori del posto vi trovano a malapena vivi in un accampamento in rovina. Vi portano all’infermeria vicino al monastero di Luada, dove le sorelle issano il vostro corpo semicosciente su per la scogliera con il loro montacarichi. Lì si prendono cura di voi fino alla guarigione, detraendo dai vostri averi un’adeguata offerta.',
 'Quando siete abbastanza forti per camminare, lasciate l’infermeria e vi dirigete verso l’edificio principale del monastero, pronti a proseguire la missione.'),
 {'nota':'Perdete C brill e ogni Personaggio scarta 1 Oggetto a scelta (da gestire a mano).'},{'fine':1}]
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'mano_sol2.py')).read())
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'mano_sol3.py')).read())
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'mano_sol4.py')).read())
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'mano_sol5.py')).read())
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'mano_sol6.py')).read())
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'mano_sol7.py')).read())
exec(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'mano_sol8.py')).read())
json.dump(V,open(f'{base}/data/sol1.json','w'),ensure_ascii=False,indent=0)
print(len(V),'voci')
