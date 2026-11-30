# Estrae un PDF di Lands of Evershade in righe marcate: font -> stile, icone vettoriali -> {iN} / {iN:testo}
import pymupdf as fitz,collections,sys,json,re
def firma(r,inside):
    cols=tuple(sorted(set(tuple(round(c,1) for c in (x.get('fill') or ())) for x in inside)))
    n=sum(len(x['items']) for x in inside)
    return f"{round(r.width)}x{round(r.height)}_{n}_{len(cols)}"
def stile(font):
    f=font.lower()
    if 'trajan' in f: return 'T'
    if 'semiboldit' in f: return 'S'
    if 'boldit' in f: return 'K'
    if 'bold' in f or 'black' in f or 'semibold' in f: return 'B'
    if f.endswith('-it') or 'italic' in f: return 'I'
    return 'R'
def pagina(p):
    dr=p.get_drawings()
    try: cl=p.cluster_drawings(drawings=dr,x_tolerance=1.5,y_tolerance=1.5)
    except Exception: cl=[]
    icone=[]
    for r in cl:
        if r.width>75 or r.height>40 or r.width<3 or r.height<5: continue
        inside=[x for x in dr if r.contains(x['rect'])]
        icone.append({'r':r,'f':firma(r,inside),'t':[]})
    righe=[]
    W=p.rect.width
    for b in p.get_text('rawdict',flags=fitz.TEXT_PRESERVE_WHITESPACE)['blocks']:
        if b['type']: continue
        for l in b['lines']:
            pezzi=[]  # (x, stile, testo, size)
            for s in l['spans']:
                st=stile(s['font'])
                for c in s['chars']:
                    x0,y0,x1,y1=c['bbox']; cx=(x0+x1)/2; cy=(y0+y1)/2
                    dentro=None
                    if c['c'].strip():
                        for ic in icone:
                            if ic['r'].x0-0.5<=cx<=ic['r'].x1+0.5 and ic['r'].y0-1<=cy<=ic['r'].y1+1: dentro=ic;break
                    if dentro is not None: dentro['t'].append((x0,c['c']))
                    else: pezzi.append((max(x0,pezzi[-1][0]) if pezzi else x0,st,c['c'],s['size']))
            if pezzi or True:
                bb=l['bbox']; righe.append({'bb':bb,'p':pezzi})
    # icone -> riga piu vicina in verticale che le contiene in orizzontale
    for ic in icone:
        r=ic['r']; cy=(r.y0+r.y1)/2; cxi=(r.x0+r.x1)/2; best=None;bd=1e9
        for rg in righe:
            if not rg['p']: continue
            x0,y0,x1,y1=rg['bb']
            if (x0<W/2-8)!=(cxi<W/2): continue
            if y0-2<=cy<=y1+2:
                dx=0 if x0-30<=r.x0<=x1+30 else min(abs(r.x0-x1),abs(r.x1-x0))
                sc=dx+abs(cy-(y0+y1)/2)*3
                if sc<bd: bd=sc;best=rg
        tx=''.join(c for _,c in sorted(ic['t']))
        tok='{'+ic['f']+(':'+tx if tx else '')+'}'
        if best is None or bd>80:
            righe.append({'bb':tuple(r),'p':[(r.x0,'X',tok,9)]})
        else: best['p'].append((r.x0,'X',tok,9))
    out=[]
    for rg in righe:
        if not rg['p']: continue
        ps=sorted(rg['p'],key=lambda t:t[0]) if any(t[1]=='X' for t in rg['p']) else rg['p']
        s='';cur=None
        for x,st,ch,sz in ps:
            if st=='X':
                if cur: s+='⟧';cur=None
                s+=' '+ch+' ';continue
            if ch in ' \t\xa0':
                s+=' ';continue
            if st!=cur:
                if cur: s+='⟧'
                s+='⟦'+st; cur=st
            s+=ch
        if cur: s+='⟧'
        s=re.sub(r'⟧( *)⟦(\w)',lambda m:(m.group(1) if False else '⟧'+m.group(1)+'⟦'+m.group(2)),s)
        size=max(sz for *_,sz in ps)
        x0=min(x for x,*_ in ps)
        out.append({'x':round(x0,1),'x1':round(rg['bb'][2],1),'y':round(rg['bb'][1],1),'y1':round(rg['bb'][3],1),'sz':round(size,1),'s':re.sub(r' +',' ',s).strip()})
    # ordine di lettura a due colonne
    mid=W/2
    def col(o): return 0 if o['x']<mid-8 else 1
    out.sort(key=lambda o:(col(o),o['y'],o['x']))
    # unisci pezzi sulla stessa riga (stessa colonna, y vicine)
    fus=[]
    for o in out:
        yc=(o['y']+o['y1'])/2
        m=None
        for f in fus[-4:]:
            if col(f)==col(o) and abs((f['y']+f['y1'])/2-yc)<4.5 and not (f['x']<o['x']<f['x1']-5 and o['x1']<f['x1']-5 and not o['s'].startswith(' {') and not o['s'].startswith('{')): m=f
        if m is not None and (o['x']>=m['x1']-8 or o['x1']<=m['x']+8 or o['s'].lstrip().startswith('{') or m['s'].lstrip().startswith('{')):
            if o['x']>=m['x']: m['s']+=' '+o['s']
            else: m['s']=o['s']+' '+m['s']; m['x']=o['x']
            m['x1']=max(m['x1'],o['x1']); m['y']=min(m['y'],o['y']); continue
        fus.append(o)
    return fus
if __name__=='__main__':
    d=fitz.open(sys.argv[1]); res=[]
    for pi,p in enumerate(d):
        res.append(pagina(p))
    json.dump(res,open(sys.argv[2],'w'),ensure_ascii=False)
    print(len(res))
