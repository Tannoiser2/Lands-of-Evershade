# Voci dell'Atto 2 scritte a mano (struttura dalla fonte inglese): preparazioni che il gioco fa da solo,
# tiri particolari, combattimenti, Accampamento, Segreti Personali. {'T':n} è un punto di testo narrativo.
def _tiro(att,diff,chiavi,esiti,**altro):
    t={'att':att,'diff':diff,'bonus':[{'q':1,'chiavi':chiavi}] if chiavi else [],'esiti':esiti}; t.update(altro); return {'tiro':t}
def _ok(m,*passi): return {'min':m,'passi':list(passi)}
def _ko(*passi): return {'ko':1,'passi':list(passi)}
def _op(e,*passi,**rich):
    o={'e':e,'passi':list(passi)}
    if rich: o['rich']=rich
    return o
_F3={'foglio':3}
_SEDE=[{'se_segno':['W','R'],'passi':[{'vai':156}]},{'vai':165}]
def _scontro(goons,neri,salva=True,riduci=0,capi='rombi'):
    return {'combatti':{'foglio':4,'goons':goons,'neri':neri,'salva':salva,'riduci':riduci,'capi':capi,'vittoria':138,'sconfitta':139}}
_DOPO=[{'fine_scontro':1}]
_UCCIDI=_op('Uccidete Lioreth nel sonno (serve l’accordo di tutti i giocatori)',{'vai':158})
_OFFERTA=_op('Fate un’offerta alla Signora: lasciate 1 brill in questo spazio',{'offerta':1},{'ancora':'scelta'},paga=1)
MANO2={
 '74':[{'T':1},{'scelta':[_op('Continuate ad aspettare',{'vai':2}),_op('Scappate!',{'vai':89},segno='S')]}],
 '83':[{'T':1},{'effetto':'esp','q':1},{'fine_atto':2,'vai':90}],
 '93':[{'vai':92}],
 '100':[{'T':1},{'effetto':'favori','q':2},{'vai':135}],
 '104':[{'T':1},{'brill':'via'},{'effetto':'fato','q':1},{'segna':'I'},{'segna':'R'},{'pericolo':''},{'missione_via':L('Foothills Camp')},{'gruppo':L('New Inn')},_F3],
 '108':[{'T':1},{'t':['Nota: Lands of Evershade è un gioco da tavolo e di ruolo insieme. Perciò, se voi e gli altri giocatori siete d’accordo, potete rendere l’esperienza più coinvolgente introducendo elementi di gioco di ruolo, per esempio parlando «nei panni» del Personaggio, raccontandovi storie sul suo passato e discutendo le scelte non solo in termini di gioco, ma dal suo punto di vista. Se volete provare, questo è un buon momento per raccontarvi perché siete venuti a Blackridge e che cosa facevate prima di incontrare Inid.']},{'vai':109}],
 '109':[{'T':1},{'segna':'E'},{'campo_carte':['C01','C07','C10','C24','ItW C01']},{'vai':114}],
 '114':[{'campo':1,'tutorial':1},_F3],
 '126':[{'T':1},{'scelta':[_op('Scegliete insieme chi riceve il Divinum (serve l’accordo di tutti i giocatori)',{'divinum':'scelto'}),
        _op('Lasciate che sia il Divinum a scegliere: un Personaggio a caso',{'divinum':'caso'})]},{'campo':1},_F3],
 '124':[{'T':1,'k':2},{'perde':'Lioreth, the Wounded Apprentice'},{'segna':'T'},{'se_giorni':2,'vai':133},{'T':1,'k':2},{'se_segno':['Y'],'passi':[{'vai':100}]},{'vai':135}],
 '136':[{'T':1},{'brill':4},{'oggetto_casuale':1},{'effetto':'esp','q':1},{'segna':'W'},{'segna':'S'},{'segna':'I'},{'pericolo':''},{'missione_via':L('Foothills Camp')},{'segreto':'Patto','p':9},_F3],
 '138':_DOPO+[{'T':59},{'se_missione':L('Foothills Camp'),'vai':136},{'T':88},{'brill':2},{'segna':'W'},{'segna':'I'},{'pericolo':''},{'oggetto_casuale':1},{'effetto':'esp','q':1},{'segreto':'Patto','p':9},_F3],
 '139':_DOPO+[{'T':174},{'se_missione':L('Foothills Camp'),'vai':104},{'T':300},{'brill':'via'},{'effetto':'fato','q':1},{'pericolo':'Bear Peak'},{'gruppo':L('New Inn')},_F3],
 '140':[{'T':1},{'scelta':[
        _op('Tirate all’ombra: a questa distanza e con poca luce serve una potenza superiore a guidarvi la mano',
            {'tiro_div':{'att':['AGI'],'diff':9,'bonus':[{'q':1,'chiavi':['Cacciatore','Vigilanza']}],'solo':['Distanza'],'totale':5,'ok':91,'ko':92}},chiavi=['Distanza']),
        _op('Lasciate i carri e inseguite l’ombra',_tiro(['AGI','FOR'],8,['Atletica','Selvaggio'],[_ok('C',{'vai':141}),_ko({'vai':142})])),
        _op('Proseguite per la vostra strada',{'segna':'F'},{'vai':145})]}],
 '141':[{'T':1},{'scelta':[
        _op('Lasciate andare la giovane spia: fingete che il ragazzo vi abbia gettati a terra e lo lasciate correre via',{'segna':'J'},{'vai':153}),
        _op('Consegnate la giovane spia ai mercanti di grano: lo legano e vi ricompensano con qualche moneta',{'brill':1},{'vai':145})]}],
 '143':[{'T':1},_scontro(2,3,capi='alti')],
 '146':[{'T':1},_scontro(2,4)],
 '154':[{'T':1},_scontro(1,3,riduci=5,capi='alti')],
 '203':[{'T':1},_scontro(2,3,salva=False)],
 '150':[{'segna':'D'},{'se_piu':1,'vai':155},{'T':1},{'segreti':2},{'vai':129}],
 '155':[{'T':1},{'segreti':1},{'vai':161}],
 '151':[{'T':1},{'effetto':'esp','q':1},{'oggetto':'Mantello del Viandante'},{'segnalino':L('Foothills Camp')}]+_SEDE,
 '158':[{'T':1},{'tempo_via':1},{'perde':'Lioreth, the Wounded Apprentice'},{'se_piu':1,'vai':126},{'divinum':1},{'se_segno':['Z'],'passi':[{'vai':216}]}],
 '160':[{'T':1},{'segnalino':'qui','se_zero':1},{'pericolo':'Bear Peak'},
        {'t':['Sul Foglio 3 avete tre Azioni. Esplora: leggete la voce dello spazio in cui siete. Riposa: il segnalino Tempo avanza di 1 e la giornata finisce. Viaggia: spostate il Gruppo in uno spazio collegato; se lì c’è già un segnalino potete agire ancora, altrimenti il Tempo avanza di 1 e la giornata finisce con la Fase di Accampamento.']},_F3],
 '161':[{'T':1},{'t':['A partire da chi ha il segnalino Decisione, ogni giocatore racconta agli altri qualcosa del proprio Personaggio. La storia può essere vera o inventata, esatta o no. Siete liberi di rivelare una parte del vostro Segreto Personale, o anche tutto. Siete liberi anche di mentire e di inventare quanto volete.']},{'vai':129}],
 '167':[{'T':1},{'scelta':[_op('Comprate la sua mappa',{'vai':169},paga=1),_op('Fate altro',*_SEDE)]}],
 '168':[{'T':1},{'scelta':[_op('Indicategli la via di casa',{'vai':151},segno='G'),
        _op('Convincetelo a dimenticare il passato e a occuparsi del presente',_tiro(['CAR'],8,['Fascino','Diplomazia','Sapere'],[_ok('C',{'vai':157}),_ko({'tempo':1},_F3)])),
        _op('Lasciatelo stare, per ora',*_SEDE)]}],
 '176':[{'se_segno':['N'],'passi':[{'vai':177}]},_tiro(['INT'],9,['Selvaggio'],[_ok('1',{'vai':177}),_ko({'segnalino':'qui'})],solo=['Dwerg','Orientamento']),{'T':1},{'vai':175}],
 '182':[{'T':1},_tiro(['FOR'],10,['Comando','Arte della Guerra'],[],libero=1),{'ferite_divise':1},{'segna':'I'},{'vai':184}],
 '187':[{'T':1},{'perdi_pf':6,'meno_succ':1},{'gruppo':L('Ruined Mansion')},_F3],
 '188':[{'T':1},{'perdi_pf':4,'meno_succ':1},{'gruppo':L('Ruined Mansion')},_F3],
 '189':[{'scelta':[_op('Comprate piccoli oggetti: ottenete un Oggetto',{'oggetto_casuale':1},{'ancora':'scelta'},paga=2),_op('Andate via',_F3)]}],
 '192':[{'T':1},{'tiro_ciascuno':{'att':['AGI'],'diff':9,'bonus':[{'q':1,'chiavi':['Armatura','Magia da Battaglia','Magia di Supporto','Arte della Guerra']}],'soglia':1,'danni':5,'meno':'FOR'}},_F3],
 '194':[{'T':1},{'se_missione':'qui','vai':179},_F3],
 '195':[{'se_due':'qui','passi':[_F3]},{'T':1},{'segnalino':'qui','se_zero':1},{'se_segno':['K'],'non':1,'passi':[{'se_chiave':['Clero'],'vai':196}]},_F3],
 '196':[{'T':330},{'se_senza_tempo':1,'vai':243},{'T':420},{'scelta':[_OFFERTA,_op('Pregate la Signora perché aiuti Lioreth',{'vai':197}),
        _op('Pregate la Signora perché vi conceda il suo favore',{'vai':244}),_op('Andate via',_F3)]}],
 '197':[_tiro(['CAR'],10,['Scudo di Luna','Sapere'],[_ok('C',{'vai':198}),_ko({'vai':199})],solo=['Clero'],piu_offerte=1)],
 '213':[{'T':1},{'segnalino':'Crocevia','se_zero':1},{'scelta':[_op('Comprate una barca',{'vai':223},paga='C'),_op('Andate via',_F3)]}],
 '214':[{'T':1},{'se_missione':'qui','vai':179},_F3],
 '217':[{'T':1},{'scelta':[
        _op('Evocate uno scudo protettivo per fermare i colpi',_tiro(['INT'],10,['Arcano','Magia di Supporto'],[_ok('2',{'vai':194}),_ko({'vai':209})])),
        _op('Sfondate la porta e scappate',_tiro(['FOR'],10,['Atletica','Grande'],[_ok('2',{'vai':193}),_ko({'vai':209})])),
        _op('Tenete duro e proteggetevi come potete',{'tiro_ciascuno':{'att':['FOR'],'diff':9,'bonus':[{'q':1,'chiavi':['Armatura','Arte della Guerra']}],'soglia':2,'danni':6,'meno':'AGI'}},{'vai':194})]}],
 '216':[{'T':1},{'effetto':'favori','q':2}],
 '218':[{'T':1},{'scelta':[_op('Accettate: Ilsi promette di non dare fastidio e sale sul carro',{'ottieni_carta':'Ilsi, Child Beggar'},{'segna':'L'},{'vai':222}),
        _op('Fate una donazione generosa',{'vai':219},paga=2),_op('Rifiutate: la donna è rattristata',{'vai':222})]}],
 '221':[{'T':1},{'scelta':[_op('Accettate: Ilsi sembra spaventata, ma sale sul carro senza una parola di protesta',{'ottieni_carta':'Ilsi, Child Beggar'},{'segna':'L'},{'vai':222}),
        _op('Chiedete perché manca il cibo',{'vai':218}),_op('Fate una donazione generosa',{'vai':219},paga=2),_op('Rifiutate: la donna è rattristata',{'vai':222})]}],
 '222':[{'T':1},{'scelta':[_op('Comprate una barca',{'vai':223},paga='C'),
        _op('Commerciate: molti qui sono disperati e affamati, e vendono i cimeli di famiglia a chiunque abbia oro da spendere',{'vai':189}),
        _op('Chiedete delle terre vicine',{'vai':213}),_op('Andate via',_F3)]}],
 '223':[{'T':1},{'segnalino':L('Lakeside Village'),'se_zero':1},{'segnalino':L('Upper Riverland'),'se_zero':1},{'segnalino':L('Lower Riverland'),'se_zero':1},_F3],
 '231':[{'T':1},{'se_segno':['M'],'non':1,'passi':[{'missione':L('Decrepit Inn')}]},_F3],
 '239':[{'T':1},_F3],
 '243':[{'T':1},{'scelta':[_OFFERTA,_op('Pregate la Signora perché vi conceda il suo favore',{'vai':244}),_op('Andate via',_F3)]}],
 '244':[{'se_offerte_meno':'C','vai':199},{'T':1},{'segnalini_via':'qui'},{'effetto':'favori','q':1},_F3],
 '250':[{'T':1},{'se_giorni':5,'vai':251},{'se_giorni':2,'vai':261},{'vai':271}],
 '251':[{'T':1},{'scelta':[_UCCIDI,_op('Lasciate che Lioreth vi curi: un Personaggio scarta una Ferita',{'cura_ferita':1}),_op('Andate via')]}],
 '261':[{'T':1},{'scelta':[_op('Curate le ferite di Lioreth',{'segna':'H'},_tiro(['INT','AGI'],10,['Medicina','Sopravvivenza'],[_ok('C',{'tempo':-1}),_ko()]),senza_segno='H'),
        _UCCIDI,_op('Andate via')]}],
 '271':[{'T':1},{'scelta':[_UCCIDI,_op('Andate via')]}],
 '246':[{'T':1},{'scelta':[_op('Chiedete alla vecchia di curare Lioreth',{'vai':248},paga=1,carta='Lioreth, the Wounded Apprentice'),
        _op('Vendete Lioreth alla vecchia per 5 brill',{'brill':5},{'vai':247}),_op('Andate via',_F3)]}],
}
# Etichette delle opzioni corrette a mano (nella revisione 03 hanno errori di lingua), nell'ordine in cui compaiono nella voce.
ETICHETTE2={
 '131':['Pagate il funerale','Rifiutate di pagare: il sacerdote annuisce cupo e dice che il corpo di Lioreth finirà nelle fosse dove ogni settimana si seppelliscono mendicanti, vagabondi e criminali'],
 '144':['Combatteteli','Date loro tutte le vostre monete','Avvertiteli','Convinceteli che anche voi siete gente semplice al servizio del bene comune'],
 '145':['Correte ad aiutare i mercenari','Fuggite'],
 '147':['Attaccate lui e i suoi uomini','Chiedetegli in che cosa sono migliori dei mercanti, se vendono il grano per denaro','Ditegli che la città ha un bisogno disperato di grano','Promettete di smettere di aiutare i mercanti di grano'],
 '156':['Commerciate: con tanta gente che va e viene lungo la pista, qui si trova molta attrezzatura quasi nuova','Cercate gli amici del cercatore','Avvicinate lo strano uomo dai capelli bianchi','Andate via'],
 '159':['Partite subito','Chiedete altro tempo: i mercenari sbuffano, ma i mercanti accettano di aspettarvi'],
 '162':['Accettate di aiutare','Rifiutate: lei spera che cambierete idea e tornerete'],
 '165':['Avvicinate i mercanti di grano','Mescolatevi ai viaggiatori','Commerciate: con tanta gente che va e viene lungo la pista, qui si trova molta attrezzatura quasi nuova','Cercate gli amici del cercatore','Avvicinate lo strano uomo dai capelli bianchi','Andate via'],
 '170':['Fate una corda nuova con i resti della scala di corda e legatela in cima alla rupe','Studiate il paesaggio oltre la rupe','Seguite la voce','Andate via'],
 '171':['Fate una corda nuova con i resti della scala di corda e legatela in cima alla rupe','Studiate il paesaggio oltre la rupe','Andate via'],
 '175':['Esplorate il torrente','Frugate fra le rovine','Andate via'],
 '177':['Scendete il fiume in barca','Andate via'],
 '178':['Accettate','Rifiutate'],
 '180':['Attaccate i fuorilegge','Avvicinate i fuorilegge','Avvertite i fuorilegge','Andate via'],
 '185':['Entrate nella villa','Andate via'],
 '215':['Avvicinatevi alla vecchia locanda','Giratele al largo'],
 '220':['Sì','No: lei se ne va delusa'],
 '224':['Avvicinatevi alla locanda con cautela','Andate via'],
 '227':['Studiate il paesaggio oltre la rupe','Seguite la voce','Andate via'],
 '228':['Studiate il paesaggio oltre la rupe','Andate via'],
 '230':['Restate per un po’ alla locanda','Scambiate il vostro carro con cavalli veloci','Andate via'],
 '240':['Comprate una barca','Andate via'],
 '245':['Fermatevi alla capanna','Andate via'],
}
