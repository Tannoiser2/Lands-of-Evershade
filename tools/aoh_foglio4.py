# Genera data/aoh_foglio4.json (giorno) e data/aoh_foglio6.json (notte): Fogli 4 e 6 di Ashes of Heavens, immagini 2048x2028.
# Le adiacenze sono lette a occhio dalle linee bianche delle mappe (ipotesi).
import json,os
d=os.path.join(os.path.dirname(__file__),'..','data')
# nome: (x,y,cerchio, voce giorno, voce notte)
N={'L’Accesso':(903,1697,0,230,420),'Becco Assetato':(1007,1383,1,250,400),'Mezzombra':(669,1342,1,290,370),'Bazar del Relitto Solare':(938,1124,1,240,360),
 'Ala Destra':(588,990,1,270,330),'Il Posatoio':(790,925,1,260,340),'Ala Sinistra':(1190,945,1,280,350),'Sottofilone':(1236,1260,1,300,380),
 'Formicaio':(390,780,0,245,310),'Sabbie Dorate':(1190,650,0,245,320),'Campi dei Pozzi':(1390,830,0,245,390),'Distesa Orientale':(390,1440,0,245,410),
 'Terre Sbiadite':(1476,1610,0,245,430),'Filone Madre':(1560,1290,0,0,0),'Statua di Peliago':(870,640,0,0,440)}
ADJ=[('L’Accesso','Becco Assetato'),('Becco Assetato','Mezzombra'),('Becco Assetato','Sottofilone'),('Becco Assetato','Bazar del Relitto Solare'),
 ('Mezzombra','Bazar del Relitto Solare'),('Mezzombra','Ala Destra'),('Ala Destra','Bazar del Relitto Solare'),('Ala Destra','Il Posatoio'),
 ('Il Posatoio','Bazar del Relitto Solare'),('Il Posatoio','Ala Sinistra'),('Ala Sinistra','Bazar del Relitto Solare'),('Ala Sinistra','Sottofilone'),
 ('Sottofilone','Bazar del Relitto Solare'),('Ala Destra','Formicaio'),('Formicaio','Sabbie Dorate'),('Il Posatoio','Sabbie Dorate'),('Sabbie Dorate','Campi dei Pozzi'),
 ('Ala Sinistra','Campi dei Pozzi'),('Campi dei Pozzi','Filone Madre'),('Sottofilone','Filone Madre'),('Sottofilone','Terre Sbiadite'),('Terre Sbiadite','L’Accesso'),
 ('Terre Sbiadite','Filone Madre'),('Mezzombra','Distesa Orientale'),('Distesa Orientale','L’Accesso'),('Distesa Orientale','Formicaio')]
ADJN=ADJ+[('Statua di Peliago','Il Posatoio'),('Statua di Peliago','Formicaio'),('Statua di Peliago','Sabbie Dorate')]
def scrivi(nome,notte):
    luoghi={n:{'x':v[0]/2048,'y':v[1]/2028,'voce':v[4 if notte else 3],'cerchio':v[2]} for n,v in N.items() if not (n=='Statua di Peliago' and not notte)}
    json.dump({'luoghi':luoghi,'adiacenze':[list(a) for a in (ADJN if notte else ADJ)]},open(os.path.join(d,nome),'w'),ensure_ascii=False,indent=1)
scrivi('aoh_foglio4.json',False); scrivi('aoh_foglio6.json',True)
