# Voci dell'Atto 3 scritte a mano (struttura dalla fonte inglese). Usa gli aiuti di mano2.py.
_F5={'foglio':5}
_ASSENTE=lambda l:l
_CIT=chiavi('«Cityborn» «Deception»')
_ANTICIPO=_op('Tirate sul prezzo per ottenere un anticipo in denaro',{'vai':119},chiavi=_CIT)
_CHIEDI=_op('Chiedetegli in cambio tutto ciò che ha taciuto: perché è in lutto? Che cosa vuole esattamente che troviate laggiù?',{'vai':121},segnalini_qui=[1,99])
_CARISMA=['Diplomacy','Human','Leadership','Noble']
_INT3=lambda d:_tiro(['INT'],d,chiavi('«Lore» «Midlands» «Noble»'),[_ok(1,{'vai':111}),_ko({'vai':112})])
MANO3={
 '90':[{'T':1},{'scheda':5},{'gruppo':'Villa di Cazad'},{'ora_imposta':-1},
       {'scelta':[_op('Avvicinatevi al tavolo',{'vai':105}),_op('Continuate a osservare il panorama: sperate che non sia un affronto per l’impaziente patrizio',{'vai':102})]}],
 '102':[{'T':1,'k':2},{'se_chiave':chiavi('«Midlands» «Lore»'),'vai':103},{'T':1},{'vai':106}],
 '103':[{'T':1},{'pista':'Un’esecuzione avrà luogo nella piazza, verso mezzogiorno.'},{'vai':106}],
 '105':[{'se_chiave':['Dwerg'],'vai':107},{'T':1},_INT3(9)],
 '106':[{'se_chiave':['Dwerg'],'vai':107},{'T':1},_INT3(11)],
 '107':[{'T':1},_INT3(10)],
 '111':[{'T':1},{'segnalino':'qui'},{'vai':112}],
 '112':[{'T':1},{'scelta':[
        _op('Dite tutta la verità: rivelerete l’intera storia dell’omicidio commesso da Valerius e del furto del Divinum, poi gli chiederete di aiutarvi a portare Valerius davanti alla giustizia',{'vai':115}),
        _op('Dite una parte della verità: gli direte solo di avere la prova di un crimine commesso da uno degli altri patrizi e di volere il suo aiuto per presentare un’accusa ufficiale',{'vai':116}),
        _op('Rifiutate di dirgli qualcosa: in cambio dei vostri servigi gli chiederete la promessa di un favore, non difficile né costoso, che nominerete al vostro ritorno',{'vai':117})]}],
 '113':[{'T':1},{'vai':115}],
 '115':[{'T':1},{'segna':'O'},{'scelta':[_op('Accettate il patto',{'vai':120}),_CHIEDI,_ANTICIPO]}],
 '116':[{'T':1},_tiro(['CAR'],10,chiavi('«Diplomacy» «Human» «Leadership» «Noble»'),[_ok(2,{'vai':123}),_ok(1,{'vai':118}),_ko({'vai':117})])],
 '117':[{'T':1},_tiro(['CAR'],10,chiavi('«Diplomacy» «Human» «Leadership» «Noble»'),[_ok('C',{'vai':118}),_ko({'vai':113})])],
 '118':[{'T':1},{'scelta':[_op('Accettate il patto',{'vai':120}),_CHIEDI,_ANTICIPO]}],
 '119':[_tiro(['CAR'],8,chiavi('«Charm» «Diplomacy» «Midlands»')+[],[_ok(1,{'brill_succ':1})],solo=_CIT),{'vai':120}],
 '120':[{'T':1},{'effetto':'esp','q':1},{'missione':'Area di Raduno'},{'ora_imposta':0},{'se_chiave':['Human'],'vai':122},_F5],
 '121':[{'T':1},{'pista':'Dopo essere scesi nel pozzo, cercate tracce del figlio di Desmod.'},
        {'scelta':[_op('Accettate il patto',{'vai':120}),_ANTICIPO]}],
 '122':[{'T':1},{'pista':'Un’altra spedizione partirà la stessa notte: forse conviene controllarla prima di incontrarla.'},{'segna':'B'},_F5],
 '123':[{'T':1},{'pista':'Dopo essere scesi nel pozzo, cercate tracce del figlio di Desmod.'},
        {'scelta':[_op('Stringetegli la mano',{'vai':120}),_ANTICIPO]}],
}
_F51=[_F5]
_FINE_MERCATO=[{'se_segno':['F'],'non':1,'passi':[{'se_segnalino':'qui','vai':3001},{'vai':301}]},_F5]
MANO3.update({
 '293':[{'T':1},{'scelta':[_op('Accettate',{'vai':295}),_op('Rifiutate',{'vai':294})]}],
 '294':[{'T':1},{'segna':'N'},_F5],
 '295':[{'T':1},{'vai':296}],
 '296':[{'scelta':[_op('Riferitele il crimine commesso da Valerius',{'vai':299}),
        _op('Chiedetele perché non mandi i suoi Scudi di Luna a cercare nei corridoi',{'vai':297}),
        _op('Andate via: accettate di tenere gli occhi aperti su qualsiasi cosa possa aiutare il suo ordine',{'segna':'N'},_F5)]}],
 '297':[{'T':1},{'vai':296}],
 '299':[{'T':1},{'vai':296}],
 '300':[{'segreto':'Eredità','p':14},{'se_segno':['N'],'non':1,'passi':[{'se_chiave':['Scudo di Luna','Clero'],'vai':293}]},{'T':1},{'vai':3000}],
 '3000':[{'scelta':[
        _op('Comprate attrezzatura e provviste da speleologo: ricevete la Torcia (pagate 1 brill)',{'dai_oggetto':'Torcia'},{'vai':3000},paga=1),
        _op('Comprate cianfrusaglie: prendete un Oggetto piccolo a vostra scelta (pagate 1 brill)',{'negozio':{'tutti':['C','Piccolo'],'prezzo':1,'una_volta':True}},{'vai':3000}),
        _op('Cercate informazioni sull’altro gruppo (richiede il segno B)',{'vai':302},segno='B'),
        _op('Raccogliete voci: il Tempo avanza di 1',{'ora':1},{'vai':303}),
        _op('Comprate armature: il Tempo avanza di 1. Estraete un Oggetto casuale di Testa, uno di Torso e uno di Piedi: potete comprarli per 2 brill ciascuno',{'ora':1},{'negozio':{'estrai':[['C','Testa'],['C','Torso'],['C','Piedi']],'prezzo':2}},{'vai':3000}),
        _op('Comprate armi: il Tempo avanza di 1. Estraete 2 Oggetti casuali di Mano: potete comprarli per 2 brill ciascuno',{'ora':1},{'negozio':{'estrai':[['C','Mano'],['C','Mano']],'prezzo':2}},{'vai':3000}),
        _op('Vendete i vostri Oggetti: ogni Oggetto non base e non di Missione vale 1 brill',{'vendi':1},{'vai':3000}),
        _op('Lasciate il mercato',*_FINE_MERCATO)]}],
 '3001':[_F5],
 '301':[_tiro(['INT'],7,chiavi('«Deception» «Investigation» «Vigilance»'),[_ok('C',{'vai':304}),_ko(_F5)])],
 '302':[{'T':1},{'vai':3000}],
 '303':[{'T':1},{'segna':'C'},{'pista':'Visitate il Distretto degli Artigiani per sapere che fine ha fatto il gruppo precedente.'},{'pista':'Fra alcuni giorni ci sarà una festa importante in Piazza.'},{'vai':3000}],
 '304':[{'T':1},{'segnalino':'Mercato'},{'scelta':[_op('Seguite l’uomo: il Tempo avanza di 1',{'ora':1},{'vai':305}),_op('Andate via',_F5)]}],
 '305':[{'T':1},_tiro(['AGI'],7,chiavi('«Investigation» «Sleight of Hand» «Stealth»'),[_ok('C',{'vai':551}),_ko({'vai':306})])],
 '306':[{'T':1},{'gruppo':'Distretto degli Artigiani'},{'segnalino':'Distretto degli Artigiani'},_F5],
 '307':[{'T':1},{'segnalino':'qui'},{'scelta':[_op('Affrontatelo',{'vai':309}),_op('Andate via',_F5)]}],
 '309':[{'T':1},{'scelta':[_op('Stare al gioco',{'vai':312}),_op('Dirgli che lo trovate semplicemente sospetto',{'vai':317})]}],
 '312':[{'T':1},{'scelta':[_op('Consegnate la tavoletta alle autorità e pretendete una ricompensa',{'brill':2},{'segna':'L'},_F5),_op('Lasciate la tavoletta nascosta nel vicolo',_F5)]}],
 '317':[{'T':1},{'scelta':[_op('Consegnate lui e la tavoletta alla Graywatch e pretendete una ricompensa',{'brill':2},{'segna':'L'},_F5),_op('Lasciatelo andare',_F5)]}],
})
MANO3.update({
 '400':[{'segreto':'Voglia','p':8},{'se_segno':['N'],'non':1,'passi':[{'se_chiave':['Scudo di Luna'],'vai':293}]},{'se_chiave':['Alf','Erudizione'],'vai':403},{'vai':402}],
 '401':[{'T':1},{'segna':'D'},{'scelta':[_op('Continuate gli acquisti',{'vai':402}),_op('Andate via',_F5)]}],
 '402':[{'T':1},{'scelta':[
        _op('Comprate la Mazza della Luce Divina (pagate 5 brill)',{'dai_oggetto':'Mazza della Luce Divina'},{'vai':402},paga=5),
        _op('Comprate la Tavoletta del Volo (pagate 3 brill)',{'dai_oggetto':'Tavoletta del Volo'},{'vai':402},paga=3),
        _op('Comprate il Diadema di Fiamma (pagate 3 brill)',{'dai_oggetto':'Diadema di Fiamma'},{'vai':402},paga=3),
        _op('Comprate oggetti piccoli: ricevete 1 Oggetto disponibile (pagate 1 brill)',{'negozio':{'tutti':['C','Piccolo'],'prezzo':1,'una_volta':True}},{'vai':402}),
        _op('Chiedete di un oggetto venuto dal basso (richiede il segno C)',{'vai':401},segno='C'),
        _op('Andate via',_F5)]}],
 '403':[{'se_segno':['D'],'passi':[{'vai':402}]},{'T':1},{'vai':401}],
 '450':[{'se_ora':1,'fino':2,'passi':[{'se_segnalini_meno':2,'vai':451}]},
        {'se_segno':['N'],'non':1,'passi':[{'se_chiave':['Scudo di Luna','Clero'],'vai':293}]},{'T':1},
        {'se_segnalini_meno':1,'passi':[{'se_chiave':['Cittadino','Furtività','Vigilanza'],'vai':307}]},_F5],
 '451':[{'T':1},{'segnalino':'qui'},{'segnalino':'qui'},{'scelta':[_op('Continuate a guardare',{'vai':452}),_op('Tornate indietro e andate via',{'vai':453})]}],
 '452':[{'effetto_senza':{'tipo':'terrore','q':1,'chiavi':['Cittadino','Demoniaco','Terre di Mezzo']}},{'T':1,'k':3},
        {'se_segno':['B','M','S'],'passi':[_F5]},{'T':1},
        {'scelta':[_op('Correte a prendere il cesto',_tiro(['AGI'],10,chiavi('«Athletics» «Sleight of Hand»'),[_ok(2,{'vai':454}),_ko({'vai':455})])),
                   _op('Andate via: tanto fra poco si dimenticherà di averlo perso',_F5)]}],
 '453':[{'T':1},{'scelta':[_op('Seguite l’uomo: il Tempo avanza di 1',{'ora':1},{'vai':551}),_op('Andate via',_F5)]}],
 '454':[{'T':1},{'pista':'Un’altra spedizione partirà la stessa notte: forse conviene controllarla prima di incontrarla.'},{'segna':'B'},_F5],
 '455':[{'T':1},_F5],
})
MANO3.update({
 '500':[{'T':1,'k':1},{'se_segnalino':'qui','vai':3001},{'T':1},{'scelta':[_op('Avvicinatevi a lui',{'vai':501}),_op('Andate via',_F5)]}],
 '501':[{'T':1},{'scelta':[_op('Accettate di aiutarli',{'vai':502}),_op('Andate via',_F5)]}],
 '502':[{'T':1,'k':1},{'tiro_ciascuno':{'att':['FOR'],'diff':10,'bonus':[{'q':1,'chiavi':['Grande','Tempra']}],'soglia':1,'danni':5,'meno':'AGI'}},
        {'segnalino':'qui'},{'T':1},{'se_chiave':['Medicina','Natura'],'vai':504},{'vai':505}],
 '503':[{'effetto':'brill','q':1},{'segna':'D'},_F5],
 '504':[{'T':1},{'pista':'Cercate nel pozzo erbe e piante curative per i sacerdoti del Ricovero del Marciume Fioco.'},{'vai':503}],
 '505':[{'T':1},{'vai':503}],
 '506':[{'T':1},_F5],
 '550':[{'se_segno':['F'],'passi':[{'vai':554}]},{'se_segnalino':'qui','vai':506},{'T':1},
        {'scelta':[_op('Cercate il nascondiglio dell’altra squadra: ci vorrà del tempo! (richiede il segno B)',_tiro(['INT'],10,chiavi('«Investigation» «Subterfuge» «Vigilance»'),[_ok(1,{'vai':552}),_ko({'vai':553})]),segno='B'),_op('Andate via',_F5)]}],
 '551':[{'T':1},{'gruppo':'Magazzini'},{'scelta':[_op('Entrate nel magazzino',{'vai':200}),_op('Andate via',_F5)]}],
 '552':[{'ora':3,'meno_succ':1},{'se_segnalino':'Distretto degli Artigiani','vai':506},{'T':1},{'scelta':[_op('Entrate nel magazzino',{'vai':200}),_op('Andate via',_F5)]}],
 '553':[{'ora':1},{'scelta':[_op('Cercate ancora: ci vorrà del tempo!',_tiro(['INT'],9,chiavi('«Investigation» «Subterfuge» «Vigilance»'),[_ok(1,{'vai':552}),_ko({'vai':553})])),_op('Andate via',_F5)]}],
 '554':[{'T':1},_F5],
})
MANO3.update({
 '600':[{'p_se_ha':'Fascia di Erid','p':27},{'T':1},
        {'scelta':[_op('Ungete qualche mano per sapere le ultime voci (pagate 1 brill; richiede Cittadino o Terre di Mezzo)',{'vai':601},paga=1,chiavi=['Cittadino','Terre di Mezzo']),
                   _op('Visitate il sopravvissuto della spedizione precedente (richiede D, e che M e S non siano segnati)',{'vai':603},segno='D',senza_segno=['M','S']),
                   _op('Andate via',_F5)]}],
 '601':[{'T':1},{'segna':'D'},
        {'scelta':[_op('Visitate il sopravvissuto della spedizione precedente (richiede che M e S non siano segnati)',{'vai':603},senza_segno=['M','S']),_op('Andate via',_F5)]}],
 '603':[{'T':1},{'scelta':[
        _op('Convincetelo a deporre l’arma',_tiro(['INT','CAR'],8,chiavi('«Charm» «Cityborn» «Diplomacy»'),[_ok(1,{'vai':605}),_ko({'vai':606})])),
        _op('Disarmatelo',_tiro(['FOR','AGI'],8,chiavi('«Intimidation» «Large» «Leadership»'),[_ok(1,{'vai':605}),_ko({'vai':606})])),
        _op('Andate via',_F5)]}],
 '605':[{'T':1},{'segna':'C'},{'scelta':[
        _op('Riportate Sil alla villa di Cazad davanti al signore: ha tradito la fiducia del figlio di Cazad e ne ha probabilmente causato la morte, e un crimine va punito (il Tempo avanza di 1)',{'ora':1},{'vai':607}),
        _op('Rifiutate la sua richiesta e lo lasciate: avete i vostri problemi e non potete essere visti ad aiutare un fuorilegge',_F5),
        _op('Accettate e consegnate il messaggio: ha affrontato grandi pericoli per costruire un futuro per sé e per Brigi, e meritano di stare insieme (il Tempo avanza di 1)',{'ora':1},{'vai':608})]}],
 '606':[{'T':1},{'perdi_pf_att':5,'meno':'CAR'},_F5],
 '607':[{'T':1},{'gruppo':'Villa di Cazad'},{'se_segno':['O'],'passi':[{'togli_segno':'O'}]},{'segna':'S'},{'effetto':'brill','q':1},_F5],
 '608':[{'T':1},{'gruppo':'Villa di Cazad'},{'effetto':'scarta_terrore','q':2},{'effetto':'favori','q':1},{'segna':'M'},_F5],
})
MANO3.update({
 '200':[{'T':1},{'gruppo':'Magazzini'},{'tiro':{'att':['AGI'],'diff':8,'bonus':[{'q':1,'chiavi':chiavi('«Stealth» «Vigilance»')}],'esiti':[_ok('C',{'vai':201}),_ko({'vai':204})]}}],
 '201':[{'T':1},{'tmp':{'bianchi_piu':2,'goons':1}},{'vai':205}],
 '204':[{'T':1},{'tmp':{'goons':2}},{'vai':205}],
 '205':[{'T':1},{'scelta':[
        _op('Convinceteli ad arrendersi senza combattere',_tiro(['CAR'],11,chiavi('«Intimidation» «Large» «Leadership»'),[_ok(1,{'vai':206}),_ko({'vai':207})])),
        _op('Attaccateli',{'vai':202})]}],
 '206':[{'T':1},{'tmp_succ':'goons_meno'},{'vai':202}],
 '207':[{'T':1},{'tmp':{'neri_piu':1}},{'vai':202}],
 '202':[{'T':1},{'tiro':{'att':['INT'],'diff':8,'bonus':[{'q':1,'chiavi':chiavi('«Alchemy» «Engineering» «Subterranean»')}],'esiti':[_ok(2,{'vai':208}),_ko({'vai':210})]}}],
 '208':[{'T':1},{'tmp':{'barili_bloccati':1}},{'vai':210}],
 '210':[{'combatti':{'foglio':6,'goons':2,'bianchi':1,'neri':3,'riduci':0,'vittoria':211,'sconfitta':212}}],
 '211':_DOPO+[{'T':1},{'effetto':'esp','q':1},{'effetto':'brill','q':1},{'oggetto':'Tavoletta della Fiamma'},{'segna':'F'},
        {'pista':'Non vi resta che prepararvi alla discesa ed essere all’Area di Raduno al momento giusto.'},{'segreto':'Patto','p':9},_F5],
 '212':_DOPO+[{'T':1},{'effetto':'fato','q':2},{'brill':'via'},{'gruppo':'Distretto Squallido'},{'ora':1},_F5],
})
MANO3.update({
 '350':[{'se_ora':2,'passi':[{'vai':357}]},{'T':1},{'segreto':'Sweetheart','p':10},
        {'scelta':[_op('Aspettate… (il Tempo avanza di 1)',{'ora':1},{'vai':350}),_op('Andate via',_F5)]}],
 '700':[{'T':1},{'vai':357}],
 '357':[{'T':1},{'gruppo':'Area di Raduno'},{'se_segno':['M'],'passi':[{'se_segno':['F'],'passi':[{'vai':367}]}]},{'T':2},{'vai':360}],
 '360':[{'T':1},{'scheda':7},{'scelta':[
        _op('Gettatevi nella mischia',{'tmp':{'bianchi_piu':1}},{'vai':361}),
        _op('Correte verso le assi dell’abbordaggio e provate a respingerle',
            _tiro(['FOR'],9,chiavi('«Athletics» «Close Combat» «Large»'),[_ok(2,{'vai':363}),_ok(1,{'vai':364}),_ko({'vai':365})]))]}],
 '363':[{'tmp':{'pericolo_alto':1,'pericolo_basso':1,'bianchi_piu':1}},{'vai':361}],
 '364':[{'tmp':{'pericolo_alto':1}},{'vai':361}],
 '365':[{'tmp':{'neri_piu':1}},{'vai':361}],
 '361':[{'combatti':{'foglio':7,'bianchi':1,'neri':3,'vittoria':362,'sconfitta':229}}],
 '362':_DOPO+[{'T':1},{'oggetto_casuale':1},{'effetto':'esp','q':1},{'vai':366}],
 '229':_DOPO+[{'T':1},{'effetto':'fato','q':1},{'vai':366}],
 '367':[{'T':1},{'vai':366}],
 '366':[{'effetto':'esp','q':1},{'T':1},{'fine_atto':3,'vai':380}],
})
ETICHETTE3={}
