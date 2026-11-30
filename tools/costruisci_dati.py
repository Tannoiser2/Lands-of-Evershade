# Costruisce data/libro_<avv>.json: per ogni voce i paragrafi in italiano (dove tradotti) con l'inglese originale.
import json,re,sys,os
sys.path.insert(0,os.path.dirname(__file__))
from traduci import formula
def costruisci(voci_json,trad_json,dest,rapporto=False):
    V=json.load(open(voci_json)); T=json.load(open(trad_json)) if os.path.exists(trad_json) else {}
    out={}; manc=0; tot=0; err=[]
    for n,pars in V.items():
        man=list(T.get(n,[])); res=[]; im=0; need=[]
        for p in pars:
            narr=p.startswith('n '); en=p[2:] if narr else p
            en=re.sub(r' ?\d+ LANDS OF EVERSHADE ?',' ',en).replace('INTO THE WHITEWELL','').strip()
            if not en: continue
            t,r=formula(en); tot+=1
            if not narr and r=='':
                res.append({'t':t})
            else:
                need.append(en)
                if im<len(man): res.append({'t':man[im],'n':1} if narr else {'t':man[im]}); im+=1
                else: res.append({'t':t,'en':1,'n':1} if narr else {'t':t,'en':1}); manc+=1
        if n in T and im!=len(need): err.append((n,len(man),len(need)))
        if rapporto and n in T and len(man)!=len(need):
            print('##',n,len(man),'date,',len(need),'richieste');
            for i,e in enumerate(need): print(' ',i,e[:90])
        out[n]=res
    json.dump(out,open(dest,'w'),ensure_ascii=False,separators=(',',':'))
    return tot,manc,err
if __name__=='__main__':
    base=os.path.join(os.path.dirname(__file__),'..')
    for a in ('itw','aoh','sol'):
        tot,manc,err=costruisci(f'{base}/tools/libro/voci_{a}.json',f'{base}/tools/libro/it_{a}.json',f'{base}/data/libro_{a}.json','-r' in sys.argv)
        print(a,'paragrafi',tot,'ancora in inglese',manc,'voci con conteggio diverso',err[:20])
