# Genera data/aoh_foglio1.json: spazi, ombre e collegamenti del Foglio 1 di Ashes of Heavens
# (semplificazione letta a occhio dall'immagine tools/libro/fogli_aoh/1_9.webp, coordinate in pixel dell'immagine 2048x2028).
import json,math,os
from PIL import Image,ImageDraw
N=[ # nome, x, y, ombra (0 = nessuna, 9 = infinita), voce
 ("Partenza",330,1390,0,0),
 ("Pianura Sud-Ovest",650,1330,0,0),
 ("Rocce Franate",880,1200,0,0),
 ("Pietraia",1103,1290,0,15),
 ("Landa Sud",1330,1250,0,0),
 ("Cuneo Occidentale",347,997,2,0),
 ("Carro Distrutto",498,1018,0,20),
 ("Ombra del Carro",575,1022,3,0),
 ("Roccia del Carro",690,880,2,0),
 ("Costone Basso",980,1073,2,0),
 ("Ombra Bassa",1269,1099,3,0),
 ("Ombra del Costone",1016,906,3,0),
 ("Roccia Centrale",1031,765,2,0),
 ("Roccia Rossa",1031,608,1,0),
 ("Baratro",1267,641,0,30),
 ("Pendio Est",1267,941,4,0),
 ("Pendio Alto",1397,801,4,0),
 ("Guglia Est",1575,522,2,0),
 ("Guglia Nord",1357,503,1,0),
 ("Cavallo Pallido",1110,370,0,40),
 ("Roccione Nord",1420,370,9,0),
 ("Piana Est",1620,680,0,0),
 ("Rupe Est",1641,828,9,0),
 ("Rupe Sud-Est",1569,973,9,0),
 ("Faderay",1805,413,0,50),
]
R=330
adj=[]
for i,a in enumerate(N):
    for j,b in enumerate(N):
        if j>i and math.hypot(a[1]-b[1],a[2]-b[2])<=R: adj.append([a[0],b[0]])
out={"luoghi":{n:{"x":x/2048,"y":y/2028,"ombra":o,"voce":v} for n,x,y,o,v in N},"adiacenze":adj,"partenza":"Partenza","meta":"Faderay"}
json.dump(out,open(os.path.join(os.path.dirname(__file__),'..','data','aoh_foglio1.json'),'w'),ensure_ascii=False,indent=1)
# BFS
from collections import deque
g={}
for a,b in adj: g.setdefault(a,[]).append(b); g.setdefault(b,[]).append(a)
d={"Partenza":0};q=deque(["Partenza"])
while q:
    x=q.popleft()
    for y in g.get(x,[]):
        if y not in d: d[y]=d[x]+1;q.append(y)
print('distanza Faderay',d.get("Faderay"),'isolati',[n for n,*_ in N if n not in d])
im=Image.open(os.path.join(os.path.dirname(__file__),'libro/fogli_aoh/1_9.webp')).convert('RGB');dr=ImageDraw.Draw(im)
P={n:(x,y) for n,x,y,o,v in N}
for a,b in adj: dr.line([P[a],P[b]],fill=(255,60,60),width=4)
for n,x,y,o,v in N: dr.ellipse([x-14,y-14,x+14,y+14],fill=(60,200,255)); dr.text((x+16,y-10),f"{n[:14]} {o or ''}",fill=(255,255,0))
im.crop((250,200,2048,1550)).resize((1348,1012)).save('/tmp/w/f1.jpg')
