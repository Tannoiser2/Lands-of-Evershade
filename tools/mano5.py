# Voci dell'Atto 5 (città in rivolta, Foglio 11) scritte a mano dalla fonte inglese. Usa gli aiuti di mano2.py.
_F11={'foglio':11}
MANO5={
 '507':[{'vai':498}],
 '510':[{'T':1},{'scelta':[
        _op('Comprate armature: pescate 3 Oggetti casuali, potete comprarli a 2 brill ciascuno, poi scegliete di nuovo',{'segnalino':'qui','se_zero':1},{'oggetto_casuale':1},{'ancora':'scelta'},paga=2,senza_segnalino='qui'),
        _op('Comprate armi: pescate 2 Oggetti casuali, potete comprarli a 2 brill ciascuno, poi scegliete di nuovo',{'segnalino':'qui','se_zero':1},{'oggetto_casuale':1},{'ancora':'scelta'},paga=2,senza_segnalino='qui'),
        _op('Raccogliete voci',{'vai':511}),
        _op('Ispezionate la macchina dwergen',{'vai':512}),
        _op('Vendete equipaggiamento: ogni Oggetto non base e non di Missione vale 1 brill, poi scegliete di nuovo',{'vendi':1},{'ancora':'scelta'}),
        _op('Andate via',_F11)]}],
 '511':[{'T':1},{'segna':'A'},_F11],
 '512':[{'T':1},{'scelta':[_op('Volate con loro (pagate 4 brill)',{'vai':513},paga=4),_op('Tornate al mercato',{'vai':510})]}],
 '513':[{'T':1},{'vola11':1},_F11],
 '521':[{'T':1},{'scelta':[_op('Consegnate il Vestigiale agli Scudi di Luna',{'vai':522},oggetto='Mappa Vestigiale',segnalini_qui=[1,9]),_op('Andate via',_F11)]}],
 '522':[{'T':1,'k':2},{'segnalini_via_qui':1},{'missione':'Piazza'},{'se_segno':['K'],'non':1,'passi':[{'effetto':'esp','q':1}]},{'segna':'K'},{'oggetto':'Berretto di Pelliccia Cerimoniale'},
        {'t':['Nota: Ora potete entrare nei festeggiamenti dell’anniversario nel palazzo accanto alla Piazza.']},
        {'scelta':[_op('Andateci subito',{'gruppo':'Piazza'},{'vai':392}),_op('Fate prima qualcos’altro',_F11)]}],

 '530':[{'T':1,'k':3},{'se_missione':'qui','non':1,'vai':564},{'se_due':'qui','passi':[{'vai':533}]},{'se_uno':'qui','vai':565},{'se_segno':['Compagno Darien'],'passi':[{'vai':531}]},{'se_segno':['X'],'passi':[{'vai':532}]},{'vai':534}],
 '531':[{'T':1,'k':5},{'se_segno':['O'],'passi':[{'vai':533}]},{'vai':565}],
 '532':[{'T':1,'k':2},{'se_segno':['O'],'passi':[{'vai':533}]},{'vai':565}],
 '533':[{'T':1},{'scelta':[_op('Accettate',{'vai':535}),_op('Ditegli che prima volete finire una cosa',{'segnalini_due_se_zero':1},{'vai':536})]}],
 '534':[{'T':1,'k':2},{'scelta':[_op('Dategli il Vestigiale',{'vai':561},oggetto='Mappa Vestigiale'),_op('Ditegli che l’avete trovato nell’archivio, ma l’avete distrutto perché era pericoloso per lui',{'vai':562},segno='R'),_op('Ditegli che avete solo informazioni che potrebbero aiutare altri gruppi diretti nel pozzo',{'vai':563})]}],
 '535':[{'T':1,'k':3},{'se_segno':['X','Compagno Darien'],'passi':[{'vai':538}]},{'se_segno':['P'],'passi':[{'se_ha':'Mappa Vestigiale','vai':539}]},{'vai':540}],
 '536':[{'T':1},_F11],
 '538':[{'T':1,'k':3},{'missione_via':'qui'},{'missione':'Zona Industriale'},{'t':['Nota: Cercate un altro potere a Whitewell che possa sostenervi contro Valerius.']},_F11],
 '541':[{'T':1,'k':2},{'tiro_ciascuno':{'att':['AGI'],'diff':10,'bonus':[{'q':1,'chiavi':_CK('«Athletics» «Stealth» «Support Magic» «Survival» «Wild»')}],'soglia':1,'ferita':1}},{'vai':542}],
 '542':[{'T':1,'k':2},{'missione':'Zona Industriale'},{'missione_via':'qui'},{'t':['Nota: Cercate un altro potere a Whitewell che possa sostenervi contro Valerius.']},_F11],
 '543':[{'T':1,'k':3},{'segna':'D'},{'perdi_pf_att':5,'meno':'AGI'},{'missione_via':'qui'},{'t':['Nota: Cercate un altro potere a Whitewell che possa sostenervi contro Valerius.']},_F11],
 '544':[{'T':1},{'gruppo':'Quartiere Centrale'},{'se_pericolo':1,'vai':432},_F11],
 '545':[{'T':1,'k':2},{'scelta':[
        _op('Cercate informazioni sul vostro Vestigiale (pagate 1 brill)',_tiro(['INT'],7,_CK('«Investigation» «Midlands» «Scholarship»'),[_ok('C',{'vai':546}),_ko({'ancora':'scelta'})]),paga=1,missione='qui'),
        _op('Cercate informazioni sui patrizi di Whitewell (pagate 1 brill)',_tiro(['INT'],7,_CK('«Investigation» «Midlands» «Scholarship»'),[_ok('C',{'vai':511}),_ko({'ancora':'scelta'})]),paga=1),
        _op('Cercate informazioni sul vostro amuleto (pagate 1 brill)',_tiro(['INT'],7,_CK('«Investigation» «Midlands» «Scholarship»'),[_ok('C',{'manuale_p':5}),_ko({'ancora':'scelta'})]),paga=1,chiavi=['Legacy']),
        _op('Usate la cima delle mura per aggirare gli incendi',{'vai':548}),
        _op('Andate via',_F11)]}],
 '546':[{'T':1,'k':2},{'effetto':'esp','q':1},{'missione_via':'qui'},{'missione_via':'Distretto degli Artigiani'},{'segna':'P'},_F11],
 '548':[{'T':1},_tiro(['AGI'],7,_CK('«Deception» «Small» «Stealth»'),[_ok('C',{'vai':544}),_ko({'vai':549})])],
 '549':[{'T':1},{'perdi_pf_att':6,'meno':'AGI'},_F11],
 '561':[{'T':1},{'perdi_oggetto':'Mappa Vestigiale'},{'segna':'R'},{'vai':565}],
 '562':[{'T':1,'k':2},{'se_segno':['O'],'passi':[{'vai':533}]},{'vai':565}],
 '563':[{'T':1},{'missione_via':'qui'},{'missione':'Zona Industriale'},{'perdi_pf_att':3,'meno':'AGI','piu_pg':1},{'t':['Nota: Cercate un altro potere a Whitewell che possa sostenervi contro Valerius.']},_F11],
 '564':[{'T':1},_F11],
 '565':[{'T':1,'k':2},{'segnalino':'qui','se_zero':1},{'scelta':[_op('Accettate e prendete l’invito',{'vai':566}),_op('Ditegli che dovete pensarci',{'segnalino':'qui','se_zero':1},{'vai':536})]}],
 '566':[{'T':1,'k':1},{'missione_via':'qui'},{'missione':'Piazza'},{'se_segno':['K'],'non':1,'passi':[{'effetto':'esp','q':1}]},{'segna':'K'},{'oggetto':'Cerchietto alla Moda'},
        {'t':['Nota: Ora potete entrare nei festeggiamenti dell’anniversario nel palazzo accanto alla Piazza.']},
        {'scelta':[_op('Andateci subito',{'gruppo':'Piazza'},{'vai':392}),_op('Fate prima qualcos’altro',_F11)]}],

 '480':[{'T':1},{'scelta':[
        _op('Tornate sui vostri passi verso il distretto dei magazzini',{'gruppo':'Magazzini'},_F11),
        _op('Trovate qualcuno che sappia qualcosa del Vestigiale',_tiro(['CAR'],8,_CK('«Cityborn» «Craftsmanship» «Investigation»'),[_ok(2,{'vai':481}),_ko({'vai':482})]),missione='qui'),
        _op('Andate via',_F11)]}],
 '481':[{'T':1},{'se_chiave':_CK('«Alf»'),'vai':484},_tiro(['INT'],6,_CK('«Arcana» «Cityborn» «Deception» «Elder»'),[_ok('C',{'vai':483}),_ko()]),
        {'scelta':[_op('Accettate: cedete la Mappa Vestigiale e guadagnate 2 brill',{'perdi_oggetto':'Mappa Vestigiale'},{'brill':2},{'missione_via':'qui'},_F11),_op('Andate via',_F11)]}],
 '482':[{'T':1},{'effetto':'terrore','q':1},{'perdi_pf':1},{'viaggio11':1},_F11],
 '483':[{'T':1},{'scelta':[_op('Ditegli che sapete che mente',{'vai':485}),
        _op('Accettate: cedete la Mappa Vestigiale e guadagnate 2 brill',{'perdi_oggetto':'Mappa Vestigiale'},{'brill':2},{'missione_via':'qui'},_F11),_op('Andate via',_F11)]}],
 '485':[{'T':1},{'effetto':'esp','q':1},{'missione_via':'qui'},{'missione_via':'Grande Biblioteca'},{'segna':'P'},_F11],
 '486':[{'T':1},{'segna':'C'},{'segnalino':'qui'},{'perdi_pf_att':3,'meno':'FOR','piu_pg':1},_F11],
 '487':[{'T':1},{'missione_via':'qui'},_F11],
 '489':[{'T':1,'k':4},{'scelta':[
        _op('Accettate',{'vai':522}),
        _op('Rifiutate e andate a casa di Aelian',{'vai':491},senza_segnalino='qui'),
        _op('Rifiutate e consultate i sacerdoti di Erid',{'manuale_p':16},chiavi=['Touch']),
        _op('Rifiutate e visitate un cimitero',{'manuale_p':54},chiavi=['Memories']),
        _op('Andate via',_F11)]}],
 '490':[{'T':1,'k':2},{'se_segno':['N'],'passi':[{'se_ha':'Mappa Vestigiale','vai':489}]},{'scelta':[
        _op('Avvicinatevi alla casa del patrizio',{'vai':491},senza_segnalino='qui'),
        _op('Tornate dagli Scudi di Luna',{'vai':521},segnalini_qui=[1,9]),
        _op('Consultate i sacerdoti di Erid',{'manuale_p':16},chiavi=['Touch']),
        _op('Visitate un cimitero',{'manuale_p':54},chiavi=['Memories']),
        _op('Andate via',_F11)]}],
 '491':[{'T':1},{'scelta':[_op('Dimostrate che la vostra faccenda è straordinaria',{'vai':492},oggetto='Mappa Vestigiale'),_op('Andate via',_F11)]}],
 '492':[{'T':1,'k':2},{'se_segno':['P'],'passi':[{'vai':493}]},{'scelta':[
        _op('Mentite dicendo che lo sapete',_tiro(['CAR'],8,_CK('«Elder» «Deception» «Diplomacy» «Outlandish»'),[_ok('C',{'vai':496}),_ko({'vai':495})])),
        _op('Ammettete di non saperlo',{'vai':494})]}],
 '493':[{'scelta':[_op('Dite che lo sapete',{'vai':496}),
        _op('Mentite dicendo che non lo sapete',_tiro(['CAR'],8,_CK('«Elder» «Deception» «Diplomacy» «Outlandish»'),[_ok('C',{'vai':494}),_ko({'vai':495})]))]}],
 '494':[{'T':1,'k':2},{'scelta':[_op('Accettate e consegnate il Vestigiale',{'vai':497}),_op('Rifiutate e tenete il Vestigiale',{'vai':486})]}],
 '495':[{'T':1,'k':2},{'vai':486}],
 '496':[{'T':1},{'segna':'P'},{'scelta':[
        _op('Dite ad Aelian che deve sostenere la vostra accusa contro Valerius, altrimenti mostrerete l’oggetto agli altri patrizi',{'vai':498}),
        _op('Giurate ad Aelian che distruggerete il Vestigiale se sosterrà la vostra accusa contro Valerius',{'vai':499}),
        _op('Dite ad Aelian che volete denaro e ricchezze, altrimenti mostrerete l’oggetto agli altri patrizi',{'vai':507})]}],
 '497':[{'T':1},{'segnalino':'qui','se_zero':1},{'segna':'R'},{'perdi_oggetto':'Mappa Vestigiale'},_F11],
 '498':[{'T':1,'k':2},{'vai':486}],
 '499':[{'T':1,'k':3},{'segnalino':'qui'},{'missione':'Piazza'},{'se_segno':['K'],'non':1,'passi':[{'effetto':'esp','q':1}]},{'segna':'K'},{'oggetto':'Scarpe Eleganti'},
        {'t':['Nota: Ora potete entrare nei festeggiamenti dell’anniversario nel palazzo accanto alla Piazza.']},
        {'scelta':[_op('Andateci subito',{'gruppo':'Piazza'},{'vai':392}),_op('Fate prima qualcos’altro',_F11)]}],
 '470':[{'se_segnalino':'qui','vai':441},{'T':1},{'scelta':[_op('Cercate il nascondiglio dei Livellatori',{'vai':475},missione='qui'),_op('Andate via',_F11)]}],
 '473':[{'T':1},{'missione_via':'qui'},{'missione':'Piazza'},{'se_segno':['K'],'non':1,'passi':[{'effetto':'esp','q':1}]},{'segna':'K'},{'oggetto':'Veste Formale'},
        {'t':['Nota: Ora potete entrare nei festeggiamenti dell’anniversario nel palazzo accanto alla Piazza.']},
        {'scelta':[_op('Andateci subito',{'gruppo':'Piazza'},{'vai':392}),_op('Fate prima qualcos’altro',_F11)]}],
 '476':[{'T':1},{'effetto':'terrore','q':1},{'perdi_pf':1},{'se_segno':['F'],'passi':[{'vai':474}]},{'vai':472}],
 '460':[{'T':1},{'se_chiave':chiavi('«Dwerg» «Midlands» «Noble»'),'vai':461},{'scelta':[
        _op('Aprirvi un varco fra le fiamme per raggiungere il Distretto degli Artigiani',{'vai':462}),
        _op('Visitate il magazzino dove avete combattuto',{'vai':469},segno='F'),
        _op('Andate via',_F11)]}],
 '461':[{'T':1},{'scelta':[
        _op('Cercate fra i magazzini in rovina l’ingresso dei tunnel',{'vai':463}),
        _op('Aprirvi un varco fra le fiamme per raggiungere il Distretto degli Artigiani',{'vai':462}),
        _op('Usate il passaggio segreto',{'vai':466},segnalini_qui=[1,9]),
        _op('Visitate il magazzino dove avete combattuto',{'vai':469},segno='F'),
        _op('Andate via',_F11)]}],
 '469':[{'T':1,'k':2},{'scelta':[
        _op('Parlategli',{'vai':444},senza_segno='J'),
        _op('Esplorate il resto del distretto',{'vai':460}),
        _op('Andate via',_F11)]}],
 '436':[{'T':1},{'scelta':[_op('Vendete le erbe (guadagnate 4 brill)',{'perdi_oggetto':'Erbe'},{'brill':4},{'vai':447},oggetto='Erbe'),_op('Tenete le erbe',{'vai':447})]}],
 '440':[{'T':1},{'scelta':[
        _op('Comprate una Tavoletta del Volo',{'oggetto':'Tavoletta del Volo'},_F11,paga=4),
        _op('Comprate un’armatura saccheggiata, appena macchiata del sangue del precedente proprietario: ottenete 1 Oggetto a caso, poi scegliete di nuovo',{'oggetto_casuale':1},{'ancora':'scelta'},paga=2),
        _op('Comprate un’arma saccheggiata, con ancora appeso all’impugnatura il gancio che la teneva alla parete di casa di qualche nobile: ottenete 1 Oggetto a caso, poi scegliete di nuovo',{'oggetto_casuale':1},{'ancora':'scelta'},paga=2),
        _op('Vendete i vostri Oggetti: ogni Oggetto non base e non di Missione vale 1 brill, poi scegliete di nuovo',{'vendi':1},{'ancora':'scelta'}),
        _op('Andate via',_F11)]}],
 '441':[{'T':1},{'scelta':[_op('Accettate e prendete l’invito',{'vai':473}),_op('Rifiutate e andate via: la loro offerta resta valida, se mai cambiaste idea',{'segnalino':'qui','se_zero':1},_F11)]}],
 '422':[{'T':1},{'pericoli_sposta':['Distretto Squallido','Terrazze di Fango','Quartiere Centrale','Casa della Guarigione','Piazza']},_F11],
 '425':[{'T':1},{'se_brill_max':4,'vai':440},{'vai':432}],
 '435':[{'T':1},{'perdi_pf_att':4,'meno':'AGI','piu_pg':1},{'segna':'E'},_F11],
}

# ---------- Palazzo (Foglio 12) ----------
_T6=json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'libro','tr5_6.json')))
def LB(n,i): return _T6['E%s'%n][i]
_S=lambda x:{'segna':x}
_D=lambda x:{'togli_segno':x}
_TP={'tempo':1}
_V={'servitori_verso':1}
_F12={'foglio':12}
_MAPPA='Mappa Vestigiale'; _SIG='Noble’s Signet'
_SQ=lambda a=1,b=9:{'segnalini_qui':[a,b]}
_NO='senza_segnalino'
def _nob2(t):
    t['tiro']['bonus'].insert(0,{'q':2,'chiavi':_CK('«Noble»')}); return t
def _tirocheck(d):
    return {'se_servitori_qui':2,'passi':[_nob2(_tiro(['CAR'],d,chiavi_nob(),[_ok(1),_ko({'vai':956})]))]}
def chiavi_nob(): return _CK('«Deception» «Intimidation»')
def _festa(extra_cand, d, ridist=True, tempo_candele=True):
    r=[{'T':1}]
    if tempo_candele: r.append({'candele':3})
    r+= [_V, _tirocheck(d)]
    r.append({'servitori_ridistribuisci':1})
    r.append(_F12); return r
_NOB=_CK('«Noble»')
MANO5.update({
 '877':[{'T':1},{'scelta':[_op(LB(877,0),{'vai':847},**_SQ()),_op(LB(877,1),{'vai':887},senza_segnalino='qui'),_op(LB(877,2),{'vai':882}),
        _op(LB(877,3),{'t':['Nota: riorganizzate l’Equipaggiamento di ciascun Personaggio.']},{'ancora':'scelta'}),_op(LB(877,4),_F12)]}],
 '878':[{'T':1},{'se_segno':['S'],'passi':[{'se_dado':{'facce':6,'min':5,'vai':881}}]},{'scelta':[
        _op(LB(878,0),{'vai':829},paga=1),
        _op(LB(878,1),_tiro(['AGI'],8,_CK('«Sleight of Hand» «Thiefcraft»'),[_ok(3,{'brill':1}),_ok(1,{'brill':1},_TP),_ko(_TP,_V)])),
        _op(LB(878,2),_F12)]}],
 '879':[{'T':1},_tiro(['CAR'],8,_CK('«Clergy»'),[_ok('C',{'vai':884}),_ko(_TP,{'vai':884})])],
 '880':[{'T':1},_S('2'),_TP,_V,_F12],
 '881':[{'T':1},{'perdi_pf_att':4,'meno':'AGI','piu_pg':1},_F12],
 '882':[{'T':1},{'scelta':[_op(LB(882,0),{'vai':888}),_op(LB(882,1),{'vai':861},senza_segnalino='qui'),_op(LB(882,2),{'vai':878},**_SQ()),_op(LB(882,3),_F12)]}],
 '883':[{'T':1},{'scelta':[_op(LB(883,0),_tiro(['AGI'],8,_CK('«Charm» «Leadership»'),[_ok(2,{'gruppo_adiacente':1},{'vai':886}),_ko({'servitori_raccogli':1})])),_op(LB(883,1))]},_F12],
 '884':[{'T':1},{'scelta':[_op(LB(884,0),_S('B'),_TP,_F12),_op(LB(884,1),{'vai':899})]}],
 '885':[{'T':1},_tiro(['CAR'],8,_CK('«Diplomacy» «Intimidation»'),[_ok('C',_S('2'),_TP),_ko({'vai':956})]),_V,_F12],
 '886':[{'T':1},_F12],
 '887':[{'se_chiave':_CK('«Arcana»'),'vai':892},{'T':1},{'scelta':[_op(LB(887,0)if False else 'Scassinate con discrezione il portone d’ingresso',_tiro(['AGI'],11,_CK('«Reach» «Sleight of Hand» «Thiefcraft»'),[_ok(3,_S('H')),_ok(2,_S('H'),_V),_ko({'vai':950})])),_op('Andate via')]},_F12],
 '888':[{'T':1},{'oggetto':'Erbe'},_F12],
 '889':[{'T':1},{'scelta':[_op(LB(889,0),{'vai':894},oggetto='Berretto di Pelliccia Cerimoniale'),_op(LB(889,1),_F12)]}],
 '890':[{'T':1},_S('2'),_S('7'),_TP,_V,_F12],
 '891':[{'T':1},{'scelta':[_op(LB(891,0),_tiro(['AGI'],11,_CK('«Engineering» «Sleight of Hand» «Thiefcraft»'),[_ok(2,{'brill':5},{'missione':'Biblioteca'},_TP),_ko({'vai':950})]),senza_missione='qui'),_op(LB(891,1))]},_F12],
 '892':[{'T':1},{'scelta':[
        _op(LB(892,0),_tiro(['AGI'],11,_CK('«Arcana» «Artistry» «Engineering»'),[_ok(3,_S('H')),_ok(2,_S('H'),_V),_ko({'vai':950})])),
        _op(LB(892,1),_tiro(['INT'],8,_CK('«Arcana» «Fiendish» «Support Magic»'),[_ok(3,_S('H')),_ok(2,_S('H'),_V),_ko(_V,_TP)])),
        _op(LB(892,2))]},_F12],
 '893':[{'T':1},{'scelta':[
        _op(LB(893,0),{'vendi':0},{'oggetto_casuale':1},_TP),
        _op(LB(893,1),_tiro(['CAR'],9,_CK('«Alf» «Investigation»'),[_ok(1,{'vai':896}),_ko(_TP)])),
        _op(LB(893,2))]},_F12],
 '894':[{'T':1},_S('5'),_TP,_V,_F12],
 '895':[{'T':1},_F12],
 '896':[{'T':1},_S('L'),_F12],
 '897':[{'T':1},{'scelta':[_op(LB(897,0),{'vai':943},segno='A'),_op(LB(897,1),_F12)]}],
 '898':[{'T':1},{'scelta':[_op(LB(898,0),{'effetto':'fato','q':1},_TP,_F12),_op(LB(898,1),_F12)]}],
 '899':[{'T':1},{'scelta':[_op(LB(899,0),_S('B'),_TP,_F12),_op(LB(899,1),{'vai':904}),_op(LB(899,2),{'vai':956})]}],
 '900':[{'T':1},_F12],
 '901':[{'se_servitori_tot':{'3':908,'4':921,'5':928,'6':931,'altro':931}}],
 '902':[{'T':1},{'scelta':[
        _op(LB(902,0),{'vai':835},alt=[{'chiavi':_CK('«Scholarship»')},{'oggetto':'Insegne Preziose'},{'segno':'8'}]),
        _op(LB(902,1),{'vai':875},segnalini_qui=[2,9]),
        _op(LB(902,2),{'vai':933},**_SQ()),
        _op(LB(902,3),{'vai':907}),_op(LB(902,4),_F12)]}],
 '903':[{'se_segno':['10'],'passi':[{'vai':916}]},{'T':1},{'scelta':[_op(LB(903,0),{'vai':906}),_op(LB(903,1),{'vai':916}),_op(LB(903,2),_F12)]}],
 '904':[{'T':1},_tiro(['FOR'],9,_CK('«Athletics» «Large» «Reach»'),[_ok(2,_S('C'),_TP,_F12),_ko({'vai':956})])],
 '905':[{'T':1},{'scelta':[_op(LB(905,0),_tiro(['INT'],9,_CK('«Deception» «Diplomacy»'),[_ok(2,{'vai':910}),_ko(_TP,{'vai':910})])),_op(LB(905,1),{'vai':910},chiavi=_CK('«Artistry» «Investigation»'))]}],
 '906':[{'T':1,'k':2},{'scelta':[_op(LB(906,0),{'vai':913},oggetto=_SIG),_op(LB(906,1),_S('J'),{'vai':913}),
        _op(LB(906,2),_tiro(['CAR'],10,_CK('«Diplomacy» «Intimidation»'),[_ok('C',{'vai':913}),_ko(_TP)])),_op(LB(906,3))]},_F12],
 '907':[{'T':1},{'scelta':[_op(LB(907,0),{'vai':861},senza_segnalino='qui'),_op(LB(907,1),{'vai':878},**_SQ()),_op(LB(907,2),{'vai':898})]}],
 '908':_festa(0,8)[:0]+[{'se_chiave':_CK('«Scholarship»'),'vai':911}]+_festa(0,8),
 '909':[{'T':1},_S('5'),_TP,_V,_F12],
 '910':[{'T':1},{'scelta':[_op(LB(910,0),{'vai':880},segno='P',oggetto=_MAPPA),_op(LB(910,1),{'vai':885},oggetto=_SIG),_op(LB(910,2),{'vai':890},segno='B'),_op(LB(910,3),{'vai':895}),_op(LB(910,4),_F12)]}],
 '911':[{'T':1},{'candele':3},{'scelta':[_op(LB(911,0),{'vai':918},chiavi=_CK('«Arcana»')),
        _op(LB(911,1),_tiro(['INT'],8,_CK('«Diplomacy» «Lore»'),[_ok(2,{'vai':918}),_ko(_TP,_F12)])),
        _op(LB(911,2),_tiro(['AGI'],10,_CK('«Deception» «Stealth»'),[_ok(2,{'vai':918}),_ko({'vai':956})]))]}],
 '912':[{'T':1},{'scelta':[_op(LB(912,0),{'vai':915},alt=[{'chiavi':_NOB},{'segno':'8'}]),_op(LB(912,1),{'vai':883},**_SQ()),_op(LB(912,2),{'vai':917}),
        _op(LB(912,3),{'effetto':'scarta_terrore','q':1},_TP,_F12),_op(LB(912,4),_F12)]}],
 '913':[{'T':1},_S('10'),_TP,_F12],
 '914':[{'se_ha':'Scarpe Eleganti','vai':919},{'T':1},_F12],
 '915':[{'se_segno':['3'],'passi':[{'vai':940}]},{'T':1},{'scelta':[_op(LB(915,0),{'vai':930},missione='qui'),_op(LB(915,1),{'vai':925},segno='P',oggetto=_MAPPA),
        _op(LB(915,2),{'vai':920},oggetto=_SIG),_op(LB(915,3),{'vai':930},att_min=['DIV',8]),_op(LB(915,4),{'vai':935}),_op(LB(915,5),_F12)]}],
 '916':[{'T':1},_F12],
 '917':[{'T':1},{'scelta':[_op(LB(917,0),{'vai':868},senza_segnalino='qui'),_op(LB(917,1),{'vai':878},**_SQ()),_op(LB(917,2),{'vai':848})]}],
 '918':[{'T':1},_V,_tirocheck(8),{'servitori_ridistribuisci':1},_F12],
 '919':[{'T':1},{'scelta':[_op(LB(919,0),{'vai':924}),_op(LB(919,1),_F12)]}],
 '920':[{'T':1},{'scelta':[_op(LB(920,0),_S('3'),segni_tra={'tra':['1','2','4','5','6'],'min':2}),_op(LB(920,1))]},_V,_F12],
 '921':_festa(0,9),
 '922':[{'T':1},{'scelta':[_op(LB(922,0),{'vai':866},chiavi=_CK('«Elder» «Leadership»')),_op(LB(922,1),{'vai':934}),_op(LB(922,2),{'vai':815}),_op(LB(922,3),{'vai':927}),_op(LB(922,4),{'vai':932}),_op(LB(922,5),_F12)]}],
 '923':[{'vai':913}],'926':[{'vai':913}],
 '924':[{'T':1},{'scelta':[_op(LB(924,0),{'perdi_oggetto':_MAPPA},_S('R'),{'vai':852},oggetto=_MAPPA),_op(LB(924,1),{'vai':929}),_op(LB(924,2),_F12)]}],
 '925':[{'T':1},{'vai':930}],
 '927':[{'T':1},{'scelta':[_op(LB(927,0),{'vai':878},**_SQ()),_op(LB(927,1),{'vai':888}),_op(LB(927,2),{'vai':858}),_op(LB(927,3),{'vai':848})]}],
 '928':_festa(0,10),
 '929':[{'T':1},_D('5'),{'vai':852}],
 '930':[{'T':1},{'missione':'qui'},{'scelta':[_op(LB(930,0),{'missione_via':'qui'},_S('3'),oggetto='Draining Dagger'),_op(LB(930,1))]},_V,_F12],
 '931':[{'se_ha':'Veste Formale','vai':938},{'T':1,'k':1},{'se_segno':['H'],'passi':[{'se_segno':['F'],'non':1,'passi':[{'vai':948}]}]},{'T':1,'k':1},{'vai':941}],
 '932':[{'T':1},{'scelta':[_op(LB(932,0),{'vai':852}),_op(LB(932,1),_F12)]}],
 '933':[{'se_chiave':_CK('«Cityborn»'),'vai':936},{'T':1},{'scelta':[
        _op(LB(933,0),_tiro(['CAR'],10,_CK('«Leadership» «Noble»'),[_ok(1,{'servitori_in':{'n':1,'verso':['Cucina','Sala del Banchetto']}},_TP),_ko(_TP)])),
        _op(LB(933,1),_tiro(['FOR'],6,_CK('«Large» «Resilience»'),[_ok(3,{'servitori_in':{'n':1,'verso':['Cucina','Sala del Banchetto']}},_TP),_ko({'effetto':'terrore','q':1})])),
        _op(LB(933,2),_tiro(['AGI'],8,_CK('«Deception» «Sleight of Hand»'),[_ok(2,{'servitori_in':{'n':2,'verso':['Cucina','Sala del Banchetto']}},_TP),_ko(_TP)])),
        _op(LB(933,3))]},_F12],
 '934':[{'se_segno':['6'],'passi':[{'vai':939}]},{'se_segno':['D'],'passi':[{'vai':944}]},{'se_segno':['X'],'passi':[{'vai':949}]},{'T':1},{'scelta':[_op(LB(934,0),{'vai':846}),_op(LB(934,1),_F12)]}],
 '935':[{'T':1},_F12],
 '936':[{'T':1},{'servitori_in':{'n':2,'verso':['Cucina','Sala del Banchetto']}},_TP,_F12],
 '937':[{'T':1},{'scelta':[_op(LB(937,0),{'vai':945},senza_segnalino='qui'),_op(LB(937,1),{'vai':893},alt=[{'chiavi':_CK('«Arcana»')},{'senza_segnalino':'qui'}]),_op(LB(937,2),{'vai':903},senza_chiavi=_CK('«Scholarship»')),_op(LB(937,3),{'vai':942}),_op(LB(937,4),_F12)]}],
 '938':[{'T':1,'k':1},{'se_segno':['H'],'passi':[{'se_segno':['F'],'non':1,'passi':[{'t':[_T6['938'][1]]},{'effetto':'ferita','q':1},{'vai':959}]}]},
        {'se_segno':['H'],'passi':[{'t':[_T6['938'][2]]},{'effetto':'ferita','q':1},{'vai':959}]},{'se_segno':['H'],'non':1,'passi':[{'se_segno':['F'],'non':1,'passi':[{'t':[_T6['938'][2]]},{'effetto':'ferita','q':1},{'vai':959}]}]},
        {'t':[_T6['938'][3]]},{'vai':941}],
 '939':[{'se_ha':'Cerchietto alla Moda','vai':863},{'T':1},_F12],
 '940':[{'T':1},_F12],
 '941':[{'T':1},{'vai':852}],
 '942':[{'T':1},{'scelta':[_op(LB(942,0),{'vai':891},senza_segnalino='qui'),_op(LB(942,1),{'vai':878},**_SQ()),_op(LB(942,2),{'vai':858})]}],
 '943':[{'se_segno':['N'],'passi':[{'t':['La cameriera non è più in cucina.']},_F12]},{'se_segno':['S'],'passi':[{'vai':946}]},{'T':1},{'scelta':[_op(LB(943,0),{'vai':832}),_op(LB(943,1),{'vai':842}),_op(LB(943,2),_F12)]}],
 '944':[{'T':1},{'scelta':[_op(LB(944,0),{'perdi_oggetto':_MAPPA},_S('6'),_S('R'),_TP,_V,_F12,oggetto=_MAPPA),_op(LB(944,1),{'vai':833})]}],
 '945':[{'se_segno':['4'],'passi':[{'vai':864}]},{'T':1},{'se_segno':['N'],'passi':[{'vai':859}]},{'scelta':[_op(LB(945,0),{'vai':834}),_op(LB(945,1),{'vai':839},segno='8'),_op(LB(945,2),{'vai':849},segno='A'),_op(LB(945,3),{'vai':844},oggetto='Veste Formale'),_op(LB(945,4),_F12)]}],
 '946':[{'T':1},_tiro(['FOR'],9,_CK('«Athletics» «Vigilance»'),[_ok(4,_D('S'),_TP,_F12),_ok(2,_TP,_F12),_ko({'vai':956})])],
 '947':[{'se_segno':['C'],'passi':[{'vai':841}]},{'T':1},{'scelta':[_op(LB(947,0),{'vai':869},segnalini_in=['Sala del Banchetto',2]),_op(LB(947,1),{'vai':838}),_op(LB(947,2),_F12)]}],
 '948':[{'T':1},{'se_luogo':'Atrio','passi':[{'effetto':'ferita','q':1}]},{'vai':941}],
 '949':[{'T':1},{'scelta':[_op(LB(949,0),{'vai':836}),_op(LB(949,1),_F12)]}],
 '950':[{'se_segno':['8'],'passi':[{'vai':952}]},{'T':1},{'scelta':[
        _op(LB(950,0),_nob2(_tiro(['AGI'],10,_CK('«Small» «Stealth»'),[_ok(1,{'vai':954}),_ko({'vai':956})]))),
        _op(LB(950,1),_tiro(['CAR'],8,_CK('«Deception» «Diplomacy»'),[_ok(2,{'vai':954}),_ko({'vai':956})]))]}],
 '952':[{'T':1},_TP,_F12],
 '954':[{'servitori_ridistribuisci':0},_F12],
 '956':[{'T':1},{'scelta':[_op(LB(956,0),{'vai':862}),_op(LB(956,1),{'vai':953})]}],
})

_SOST={'se_sostegno':{'ok':867,'no':872}}
_SQN='Noble’s Signet'
_NOTE_DIA='Nota: Ottenete l’Oggetto Draining Dagger.'
MANO5.update({
 '831':[{'T':1},{'togli_segno':'Compagno Darien'},_F12],
 '832':[{'T':1},_tiro(['FOR'],9,_CK('«Poison» «Ranged»'),[_ok('C',_S('N'),_TP,_F12),_ko({'vai':956})])],
 '833':[{'T':1},{'vai':956}],
 '834':[{'T':1},_tiro(['CAR'],8,_CK('«Charm» «Diplomacy» «Performer»'),[_ok('C',{'vai':839}),_ko({'vai':824})])],
 '835':[{'se_segno':['1'],'passi':[{'vai':865}]},{'se_segno':['E'],'passi':[{'vai':870}]},{'T':1},{'scelta':[
        _op('Mostrategli la mappa e rivelate il vostro piano di usarla come leva sugli altri patrizi',{'vai':840},segno='P',oggetto=_MAPPA),
        _op('Mostrategli l’anello di Valerius, prova materiale del suo crimine',{'vai':845},oggetto=_SIG),
        _op('Ammettete di non avere prove materiali',{'vai':850}),_op('Andate via',_F12)]}],
 '836':[{'se_ha':_MAPPA,'vai':843},{'T':1},_TP,_F12],
 '837':[{'T':1},_S('N'),{'ottieni_carta':'Nellia'},_TP,_F12],
 '838':[{'T':1},{'scelta':[_op('Avvicinate i servitori',{'vai':878},**_SQ()),_op('Controllate le piante in vaso',{'vai':888}),_op('Controllate ogni angolo e gli spazi dietro le tende',{'vai':848}),_op('Andate via',_F12)]}],
 '839':[{'T':1},_S('A'),_TP,_F12],
 '840':[{'T':1},{'scelta':[_op('Ditegli che avete già ottenuto il sostegno',_S('1'),_TP,_F12,segno_o=['2','3']),_op('Andate via',_F12)]}],
 '841':[{'T':1},{'scelta':[_op('Parlategli',{'vai':875},segnalini_in_max=['Sala del Banchetto',2]),_op('Perlustrate la terrazza',{'vai':838}),_op('Andate via',_F12)]}],
 '842':[{'T':1,'k':2},{'scelta':[
        _op('Convincetela a lasciare la città',{'scelta':[_op('Pagate 4 brill',_S('N'),paga=4),_op('Tirate per convincerla',_tiro(['CAR'],8,_CK('«Intimidation» «Noble»'),[_ok('C',_S('N')),_ko(_TP)]))]}),
        _op('Convincetela a unirsi al vostro campo',_tiro(['CAR'],10,_CK('«Charm» «Leadership»'),[_ok(2,{'vai':837}),_ko(_TP)])),]},_F12],
 '843':[{'T':1},{'scelta':[_op('Distruggete la mappa',{'perdi_oggetto':_MAPPA},_S('6'),_S('R'),_TP,_V,_F12),_op('Rifiutate',{'vai':833})]}],
 '844':[{'T':1,'k':3},_S('4'),_D('9'),_TP,_V,_F12],
 '845':[{'T':1},{'scelta':[_op('Promettetegli una parte del Divinum di Valerius',_S('1'),_S('I'),_TP),_op('Andate via')]},_V,_F12],
 '846':[{'se_segno':['R'],'passi':[{'vai':853}]},{'se_ha':_SIG,'vai':856},{'T':1},{'vai':833}],
 '847':[{'T':1},{'scelta':[_op('Facendo valere la vostra autorità, ordinate loro di andare altrove',{'servitori_muovi':{'n':3,'k':1}},_TP,_F12,segno='2'),
        _op('Con aria sicura, dite a un servitore di andarsene',{'servitori_muovi':{'n':1,'k':2}},_TP,_F12,chiavi=_CK('«Leadership»')),_op('Andate via',_F12)]}],
 '848':[{'T':1},{'se_chiave':_CK('«Investigation» «Stealth»'),'non':1,'passi':[_TP]},_V,_F12],
 '849':[{'T':1},{'scelta':[_op('Accettate',{'vai':839}),_op('Rifiutate',{'vai':854})]}],
 '850':[{'T':1},{'scelta':[_op('Dategli dei preziosi (pagate 3 brill)',{'vai':855},paga=3),_op('Convincetelo a condividere le informazioni',_tiro(['CAR'],10,_CK('«Charm» «Noble» «Scholarship»'),[_ok('C',{'vai':855}),_ko({'vai':860})])),_op('Andate via',_F12)]}],
 '852':[{'T':1},{'scelta':[_op('Rivelate la mappa dell’archivio',{'vai':857},segno='P',oggetto=_MAPPA),_op('Accusate Valerius, raccontando ciò che è accaduto a Nightbloom Crossing',{'vai':862})]}],
 '853':[{'T':1},_TP,_F12],
 '854':[{'T':1},_tiro(['CAR'],9,_CK('«Intimidation» «Large»'),[_ok(3,_S('4'),_TP),_ok(1,_S('4'),_S('9'),_TP),_ko({'vai':956})]),_V,_F12],
 '855':[{'T':1},_S('A'),_F12],
 '856':[{'T':1},{'scelta':[_op('Dategli il sigillo',{'perdi_oggetto':_SIG},_TP,_F12),_op('Rifiutate',{'vai':833})]}],
 '857':[{'T':1,'k':3},_S('O'),_D('4'),_D('5'),{'ter12':['4','5','6']},{'vai':862}],
 '858':[{'T':1},{'se_chiave':_CK('«Scholarship»'),'passi':[{'effetto':'favori','q':1}]},{'se_chiave':_CK('«Arcana» «Lore»'),'non':1,'passi':[_TP,_V]},_F12],
 '859':[{'T':1},_S('4'),_TP,_V,_F12],
 '860':[_TP,_F12],
 '861':[{'T':1},{'se_chiave':_CK('«Artistry» «Diplomacy»'),'non':1,'passi':[_TP]},_V,_F12],
 '862':[{'T':1,'k':6},_SOST],
 '863':[{'T':1},{'scelta':[_op('Accusate pubblicamente Valerius',{'vai':852}),_op('Andate via',_F12)]}],
 '864':[{'T':1},_F12],
 '865':[{'T':1},_S('A'),_F12],
 '866':[{'se_segno':['8'],'passi':[{'t':['Non avete nulla da discutere con il mezzelfo.']},_F12]},{'T':1},{'scelta':[
        _op('Raccontategli come avete sconfitto i banditi che controllavano le strade verso Whitewell',{'vai':873},segno='W'),
        _op('Raccontategli come avete salvato la guaritrice di Nightbloom Crossing, Lioreth, e l’avete portata in città',{'vai':876},segno='T'),_op('Andate via',_F12)]}],
 '867':[{'T':1},{'effetto':'esp','q':1},{'se_segno':['Y','Z'],'non':1,'passi':[{'vai':256}]},{'vai':255}],
 '868':[{'T':1},{'se_segno':['10'],'passi':[{'vai':871}]},{'scelta':[_op('Recuperate l’oggetto con discrezione',_tiro(['AGI'],8,_CK('«Investigation» «Sleight of Hand»'),[_ok('C',{'vai':871}),_ko(_TP,_V)])),_op('Andate via')]},_F12],
 '869':[{'se_segno':['5'],'passi':[{'vai':914}]},{'T':1},{'se_segno':['7'],'passi':[{'vai':909}]},{'scelta':[
        _op('Mostrategli il sigillo di Valerius',{'vai':874},oggetto=_SIG),_op('Rivelategli alcune delle informazioni che avete raccolto',{'vai':889},segno='L'),
        _op('Cercate di convincerlo che fate sul serio',{'vai':879}),_op('Chiedetegli le «informazioni sensibili» che ha citato',{'vai':884}),_op('Andate via',_F12)]}],
 '870':[{'T':1},{'vai':956}],
 '871':[{'T':1,'k':2},{'oggetto':'Draining Dagger'},_TP,_F12],
 '872':[{'T':1},{'servitori_via':1},{'segnalini_via':1},{'scelta':[_op('Rivelate le vostre prove: il sigillo di Valerius',_tiro(['INT','CAR'],11,_CK('«Diplomacy» «Intimidation» «Leadership»'),[_ok('C',_S('K'),{'vai':867}),_ko({'vai':953})]),oggetto=_SIG),_op('Fate del vostro meglio per convincerli',{'vai':953})]}],
 '873':[{'T':1},_S('8'),_TP,_F12],
 '874':[{'T':1,'k':2},{'scelta':[_op('Dategli il sigillo',{'perdi_oggetto':_SIG},_S('5'),_TP),_op('Andate via')]},_V,_F12],
 '875':[{'se_segno':['2'],'passi':[{'vai':900}]},{'se_chiave':_CK('«Cityborn»'),'vai':905},{'T':1},{'scelta':[
        _op('Mostrategli la mappa dell’archivio',{'vai':880},segno='P',oggetto=_MAPPA),_op('Mostrategli che avete prove solide: l’anello di Valerius',{'vai':885},oggetto=_SIG),
        _op('Ricattatelo con le vostre informazioni sul grano',{'vai':890},segno='B'),_op('Cambiate argomento con qualcosa di meno serio',{'vai':895}),_op('Andate via',_F12)]}],
 '876':[{'T':1},_S('8'),_TP,_F12],
})

_ITEMS=[('Scarpe Eleganti',395),('Insegne Preziose',396),('Berretto di Pelliccia Cerimoniale',397),('Cerchietto alla Moda',398),('Veste Formale',399)]
def _catena(da):
    return [{'se_ha':n,'vai':v} for (n,v) in _ITEMS if v>da]+[{'vai':405}]
MANO5.update({
 '393':[{'T':1,'k':3},{'togli_segni':['Compagno Darien'] if False else []},{'fine_atto':5,'vai':408}],
 '408':[{'T':1,'k':2},{'gruppo':'Atrio'},{'t':['Nota: poiché i Personaggi sono modelli separati, possono Supportarsi solo nello stesso spazio. In questa versione il Gruppo si muove unito.']}]+
       [{'se_ha':n,'vai':v} for (n,v) in _ITEMS]+[{'vai':405}],
 '395':[{'T':1},_S('5')]+_catena(395),
 '396':[{'T':1},_S('1')]+_catena(396),
 '397':[{'T':1}]+_catena(397),
 '398':[{'T':1},_S('6')]+_catena(398),
 '399':[{'T':1},{'vai':405}],
 '405':[{'se_segno':['A'],'passi':[{'t':['Abbiamo informazioni sulla relazione fra la patrizia Lucia Stillwater e la sua cameriera, che ora ricatta la sua ex padrona.']}]},
        {'se_segno':['B'],'passi':[{'t':['Sappiamo che Corvus Thom ruba il grano destinato ai cittadini di Whitewell.']}]},
        {'se_segno':['C'],'passi':[{'t':['A causa dei recenti eventi, Aelian Mirev non partecipa alla festa.']}]},
        {'se_segno':['D'],'passi':[{'t':['Desmod si è scontrato con Valerius mentre cercava di ottenere un Vestigiale. Forse possiamo approfittare della situazione.']}]},
        {'se_segno':['E'],'passi':[{'t':['Ci siamo fatti un nemico di Garrick Waylen. Meglio stargli alla larga.']}]},
        {'se_segno':['L'],'passi':[{'t':['La sicurezza sembra estremamente rigida, con guardie e servitori che controllano con cura ogni visitatore. Gli ospiti sono impazienti e chiedono perché ci voglia più del solito. Vi chiedete se sia per le informazioni vendute alla Guardia Grigia.']},{'servitori_pone':{'Atrio':1}}]},
        {'se_segno':['Compagno Darien'],'passi':[{'t':['Darien annuncia di essere molto lusingato dalla vostra compagnia, ma a questo punto deve separarsi da voi e prepararsi per i festeggiamenti.']},{'togli_segno':'Compagno Darien'}]},
        {'T':1},{'servitori_pone':{'Cucina':2,'Sala del Banchetto':1}},{'togli_segni':['H','I','J','K','L','M','N','O']},{'candele':3},_F12],
 '815':[{'T':1},{'se_missione':'Sala da Ballo','vai':817},_F12],
 '817':[{'T':1},_F12],
 '824':[{'T':1},_S('9'),{'vai':839}],
 '829':[{'T':1},_F12],
 '953':[{'T':1,'k':3},{'servitori_via':1},{'candele':-1},{'t':['Nota: lo scontro armato per fuggire dal palazzo (Fogli 13 e 16) non è ancora disponibile in questa versione: viene risolto con una prova di gruppo.']},
        _tiro(['AGI','FOR'],10,_CK('«Athletics» «Stealth» «Leadership»'),[_ok('C',{'vai':951}),_ko({'vai':955})])],
 '955':[{'T':1,'k':3},{'segna':'J'},{'brill':'via'},{'vai':805}],
 '951':[{'T':1,'k':2},{'effetto':'esp','q':1},{'vai':805}],
 '959':[{'T':1},_S('M'),_SOST],
})


# ---------- Foglio 14, il Palazzo che Crolla ----------
_T9=json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'libro','tr5_9.json')))
_F14={'foglio':14}
_B=lambda n:{'bordo_apri':n}
_VUOTO={'vuoto_qui':1}
_OLTRE=lambda n:{'gruppo_oltre':n}
_LASCIA='Andate via'
def _k(n): return len(_T9[str(n)])
def _t14(n): return {'T':1,'k':_k(n)}
_LEAVE=lambda: _op(_LASCIA)
MANO5.update({
 '255':[_t14(255),{'servitori_via':1},{'setup14':1},{'scheda':14},_F14],
 '256':[_t14(256),{'effetto':'favori','q':2},{'vai':255}],
 '257':[_t14(257),{'scelta':[_op('Arrampicatevi lungo il muro esterno',_tiro(['AGI'],9,_CK('«Athletics» «Pathfinding» «Wild»'),[_ok(4,_OLTRE(257)),_ok(2,_OLTRE(257),_TP),_ko(_TP)])),_LEAVE()]},_F14],
 '259':[_t14(259),{'scelta':[_op('Uccidetelo e usate la corda',{'sopr_perdi':1},_OLTRE(259),_B(259)),
        _op('Convincetelo a lasciarvi usare la corda',_tiro(['CAR'],9,_CK('«Charm» «Elder» «Performer»'),[_ok(2,_B(259)),_ko(_TP)])),_LEAVE()]},_F14],
 '260':[{'collisione14':'sempre'},_F14],
 '262':[_t14(262),{'scelta':[_op('Passate attraverso le fiamme',_tiro(['AGI'],8,_CK('«Athletics» «Fiendish» «Resilience»'),[_ok(4,_OLTRE(262)),_ok(2,_OLTRE(262),_TP),_ko(_TP)])),_LEAVE()]},_F14],
 '264':[_t14(264),{'scelta':[_op('Superate le guardie ed entrate nei giardini',_tiro(['INT'],9,_CK('«Cityborn» «Subterfuge»'),[_ok(3,_B(264)),_ok(2,_B(264),_TP),_ko(_TP)])),_LEAVE()]},_F14],
 '265':[_t14(265),{'crolla14':1},{'collisione14':'se'},_F14],
 '266':[_t14(266),{'scelta':[_op('Neutralizzate il fuoco alchemico',_tiro(['INT'],9,_CK('«Alchemy» «Arcana» «Scholarship»'),[_ok(3,_B(266)),_ok(2,_B(266),_TP),_ko({'effetto':'terrore','q':2},_B(266),_TP)])),_LEAVE()]},_F14],
 '267':[_t14(267),{'tiro_ciascuno':{'att':['FOR'],'diff':8,'bonus':[{'q':1,'chiavi':_CK('«Athletics» «Large»')}],'soglia':2,'ferita':1}},_TP,_F14],
 '268':[_t14(268),{'scelta':[_op('Disperdete i curiosi',_tiro(['FOR'],9,_CK('«Intimidation» «Leadership» «Outlandish»'),[_ok(3,_B(268)),_ok(2,_B(268),_TP),_ko(_TP)])),_LEAVE()]},_F14],
 '273':[_t14(273),{'scelta':[_op('Costruite una rampa con le macerie e salite',_tiro(['AGI','INT'],9,_CK('«Craftsmanship» «Engineering» «Rural»'),[_ok(3,_B(273)),_ok(2,_B(273),_TP),_ko(_TP)])),_LEAVE()]},_F14],
 '275':[_t14(275),{'scelta':[_op('Risolvete l’enigma',_tiro(['CAR','INT'],9,_CK('«Cityborn» «Lore» «Midlands»'),[_ok(3,_B(275)),_ok(2,_B(275),_TP),_ko({'vai':267})])),_LEAVE()]},_F14],
 '320':[{'se_vuoto_qui':321},_t14(320),{'scelta':[_LEAVE(),_op('Aiutate il mago a riparare la struttura',_tiro(['INT'],9,_CK('«Arcana» «Artistry» «Engineering»'),[_ok(2,{'vai':322}),_ko(_TP)]))]},_F14],
 '321':[_t14(321),_F14],
 '322':[_t14(322),{'sopr_pool_chiedi':1},{'tempo':-1},_VUOTO,_F14],
 '325':[{'se_vuoto_qui':321},_t14(325),{'scelta':[_LEAVE(),_op('Cercate di riportare un po’ di ordine',_tiro(['CAR'],10,_CK('«Leadership» «Noble» «Performer»'),[_ok('C2',{'vai':326}),_ko(_VUOTO,_TP)]))]},_F14],
 '326':[_t14(326),{'sopr_pool':3},_VUOTO,_TP,_F14],
 '330':[_t14(330),{'se_sopr_tot':[
        {'da':0,'a':2,'passi':[{'effetto':'ferita','q':1},{'effetto':'terrore','q':2}]},
        {'da':3,'a':4,'passi':[{'effetto':'terrore','q':2}]},
        {'da':5,'a':7,'passi':[]},
        {'da':8,'a':9,'passi':[{'effetto':'fato','q':1}]},
        {'da':10,'a':11,'passi':[{'effetto':'favori','q':1},{'effetto':'fato','q':1}]},
        {'da':12,'a':14,'passi':[{'effetto':'favori','q':2},{'effetto':'fato','q':1}]},
        {'da':15,'a':99,'passi':[{'effetto':'favori','q':2},{'effetto':'fato','q':1},{'oggetto_casuale':1}]}]},
        {'setup14':0},{'vai':805}],
 '331':[{'se_vuoto_qui':321},_t14(331),{'scelta':[_LEAVE(),_op('Aiutate la medica',_tiro(['INT'],10,_CK('«Alchemy» «Medicine» «Survival»'),[
        _ok(2,{'scelta':[_op('Aggiungete 2 Sopravvissuti alla riserva',{'sopr_pool':2}),_op('Ogni Personaggio scarta 1 Ferita',{'effetto':'scarta_condizione'})]},_VUOTO),_ko(_VUOTO)]))]},_F14],
})

# ---- Torre, Sala del Trono ed epilogo (803-999) ----
_T10=json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)),'libro','tr5_10.json')))
def _k10(n): return len(_T10[str(n)])
def _t10(n): return {'T':1,'k':_k10(n)}
_RIPOSA=lambda: _op('Riposate',{'vai':804},segno='B')
_SU=lambda: _op('Salite al piano di sopra',{'vai':961})
_GIU=lambda e: _op(e,{'vai':806})
_IJ=[{'togli_segno':'IJ'},{'se_segno':['I'],'non':1,'passi':[{'segna':'IJ'}]},{'se_segno':['J'],'non':1,'passi':[{'segna':'IJ'}]}]
_AX=lambda n:{'segna':n}
_DIV1={'div_piu':1}
_DIV2={'div_piu':2}
_ESP=lambda q:{'effetto':'esp','q':q}
MANO5.update({
 '803':[_t10(803),{'vai':961}],
 '804':[_t10(804),{'segna':'B'},{'campo':1},{'se_segno':['M','A'],'passi':[{'vai':809}]},{'vai':806}],
 '805':[_t10(805),{'T':1,'k':3},{'togli_segno':'A'},{'togli_segno':'B'},{'togli_segno':'C'},{'vai':806}],
 '806':[_t10(806),{'scelta':[_RIPOSA(),_op('Esplorate la villa',{'vai':807}),_SU()]}],
 '807':[_t10(807),{'scelta':[
        _op('Usate il pugnale di Valerius per aprire la porta segreta',{'vai':808},oggetto='Draining Dagger'),
        _op('Provate a scassinare la serratura',_tiro(['AGI'],10,_CK('«Engineering» «Sleight of Hand» «Subterranean»'),[_ok(1,{'vai':808}),_ko({'vai':803})])),
        _op('Ignorate la porta e andate via',{'vai':806})]}],
 '808':[_t10(808),{'segna':'A'},_ESP(1),{'vai':809}],
 '809':[_t10(809),{'scelta':[_SU(),_RIPOSA()]}],
 '961':[_t10(961),{'scheda':15},{'combatti':{'foglio':15,'bianchi':1,'neri':3,'vittoria':966,'sconfitta':967,'testo2':_T10['960'],'testo965':_T10['965'],'testo962':_T10['962']}}],
 '966':[_t10(966),{'oggetto_casuale':1},{'vai':975}],
 '967':[_t10(967),{'se_segno':['M','K'],'passi':[{'vai':970}]},{'vai':978}],
 '968':[{'T':1,'k':1},{'tiro':{'att':['CAR'],'diff':10,'bonus':[{'q':1,'chiavi':_CK('«Diplomacy» «Intimidation»')}],'esiti':[_ok(3,{'vai':969}),_ko({'vai':971})]}}],
 '969':[_t10(969),_DIV2,{'vai':995}],
 '970':[_t10(970),_ESP(2),{'vai':990}],
 '971':[_t10(971),{'vai':984}],
 '972':[{'se_segno':['Y'],'passi':[{'vai':974}]},{'se_segno':['Z'],'passi':[{'vai':977}]},_t10(972),{'vai':983}],
 '973':[{'se_segno':['Terrore di Valerius'],'passi':[{'vai':999}]},_t10(973),{'segna':'Gratitudine di Ilsi'},{'vai':999}],
 '974':[_t10(974),{'vai':983}],
 '975':[_t10(975),{'scelta':[_op('Finitelo',{'vai':972}),_op('Fatelo processare per i suoi crimini',{'vai':976})]}],
 '976':[{'se_segno':['Y'],'passi':[{'vai':979}]},{'se_segno':['Z'],'passi':[{'vai':981}]},_t10(976),_ESP(2),{'vai':985}],
 '977':[_t10(977),_ESP(2),_DIV1,{'segna':'Q'},{'vai':985}],
 '978':[_t10(978),{'segna':'Impresa: Distruttore delle Terre di Mezzo'},{'segna':'Impresa: Terrore di Valerius'},{'segna':'Terrore di Valerius'},{'vai':999}],
 '979':[_t10(979),_ESP(2),{'vai':985}],
 '981':[_t10(981),_ESP(2),{'vai':985}],
 '982':[_t10(982),{'segna':'V'},_DIV1,{'vai':995}],
 '983':[_t10(983),_DIV2,{'se_segno':['T'],'passi':[{'vai':996}]},{'vai':993}],
 '984':[_t10(984),_DIV1,{'vai':995}],
 '985':[_t10(985),{'se_segno':['Q'],'non':1,'passi':[{'vai':990}]},{'vai':995}],
 '986':[_t10(986),{'vai':988}],
 '987':[_t10(987),{'segna':'Impresa: Agente dei Livellatori'},{'vai':988}],
 '988':[_t10(988),{'se_segno':['U'],'passi':[{'vai':973}]},{'vai':999}],
 '989':[_t10(989),{'segna':'Impresa: Alleato degli Scudi della Luna'},{'se_segno':['U'],'passi':[{'vai':973}]},{'vai':999}],
 '990':[_t10(990),{'se_segno':['K'],'passi':[{'se_segno':['O'],'passi':[{'vai':992}]}]},{'vai':994}],
 '991':[_t10(991)]+_IJ+[{'scelta':[
        _op('Chiedete di procedere con l’esecuzione',{'vai':984}),
        _op('Chiedete che il Divinum di Valerius torni a Blackridge',{'vai':982},segno='T'),
        _op('Pretendete il Divinum di Valerius per voi',{'vai':968},segno='IJ')]}],
 '992':[_t10(992),{'vai':991}],
 '993':[_t10(993),{'segna':'Impresa: Rovina delle Terre di Mezzo'},{'se_segno':['K'],'passi':[{'se_segno':['O'],'passi':[{'vai':997}]}]},{'vai':998}],
 '994':[_t10(994),{'vai':991}],
 '995':[_t10(995),{'se_segno':['V'],'passi':[{'vai':996}]},{'vai':993}],
 '996':[_t10(996),{'segna':'Impresa: Salvatore delle Terre di Mezzo'},{'se_segno':['O'],'passi':[{'vai':997}]},{'vai':998}],
 '997':[_t10(997),{'se_segno':['K'],'passi':[{'se_segno':['M'],'passi':[{'vai':987}]}]},{'se_segno':['O'],'passi':[{'se_ha':'Berretto di Pelliccia Cerimoniale','vai':989}]},{'vai':986}],
 '998':[_t10(998),{'se_segno':['K'],'passi':[{'se_segno':['M'],'passi':[{'vai':987}]}]},{'se_segno':['O'],'passi':[{'se_ha':'Berretto di Pelliccia Cerimoniale','vai':989}]},{'vai':986}],
 '999':[_t10(999),{'fine_avventura':1}],
})
