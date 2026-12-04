# Genera data/aoh_foglio2.json: Foglio 2 «Caverna» di Ashes of Heavens (coordinate in pixel dell'immagine 2048x2028).
import json,os
NODI=[ # numero voce, nome, x, y, posto nell'anello degli Scavatori (0 = fuori anello)
 (200,'Pozzo di Luce',694,350,0),(140,'Avamposto Minerario',1102,419,7),(130,'Tana degli Scavatori',1532,507,8),
 (170,'Mensola Ovest',572,663,6),(190,'Mensola Centrale',1152,721,0),(110,'Mensola Est',1680,875,1),
 (160,'Radici',235,933,5),(210,'Cascata',843,993,0),(70,'Riva Ovest',514,1094,4),(220,'Stagno',933,1258,0),
 (80,'Pendio Est',1484,1251,2),(180,'Cunicolo Est',1765,1184,0),(90,'Accampamento',1111,1449,3)]
nome={n:f"{d} {n}" for n,d,x,y,a in NODI}
ADJ=[(70,210),(70,220),(210,220),(220,90),(220,80),(90,80),(90,180),(80,180),(160,170),(170,190),(190,110),(200,140),(140,130)]
anello=[nome[n] for a in range(1,9) for n,d,x,y,r in NODI if r==a]
out={'luoghi':{nome[n]:{'x':x/2048,'y':y/2028,'voce':n,'anello':a} for n,d,x,y,a in NODI},
     'adiacenze':[[nome[a],nome[b]] for a,b in ADJ],'anello':anello,'nomi':{str(n):nome[n] for n in nome}}
json.dump(out,open(os.path.join(os.path.dirname(__file__),'..','data','aoh_foglio2.json'),'w'),ensure_ascii=False,indent=1)
print(anello)
