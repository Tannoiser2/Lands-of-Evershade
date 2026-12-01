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
ETICHETTE3={}
