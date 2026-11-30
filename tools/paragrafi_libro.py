# Da righe marcate a voci con paragrafi (marcatura compatta) per Lands of Evershade
import json,re,collections,sys
ICONE={'11x10_10_1':'D','22x11_28_1':'KO','22x11_21_1':'OK','22x11_30_1':'OK','22x11_65_1':'OKC','24x11_68_1':'OKC2',
 '21x11_93_2':'M+','21x11_63_1':'M-','9x11_26_1':'C','9x11_22_1':'C2','11x10_33_1':'dan','11x11_47_1':'ter','11x11_57_2':'fato',
 '11x11_10_1':'suc','9x11_16_1':'arm'}
def tok(m):
    sig=m.group(1); tx=(m.group(2) or '')[1:]
    k=ICONE.get(sig)
    if k is None:
        return '{@'+sig+'}' if sig.endswith('_1') else ''   # icone tipo Oggetto (2 colori): tolte
    return '{'+k+tx+'}'
def marca(s):
    s=re.sub(r'\{([^}:]+)(:[^}]*)?\}',tok,s)
    s=re.sub(r'⟦K([^⟧]*)⟧',lambda m:'«'+m.group(1).strip()+'»'+(' ' if m.group(1).endswith(' ') else ''),s)
    s=re.sub(r'⟦B([^⟧]*)⟧',lambda m:'*'+m.group(1).strip()+'*'+(' ' if m.group(1).endswith(' ') else ''),s)
    s=re.sub(r'⟦I([^⟧]*)⟧',lambda m:'_'+m.group(1).strip()+'_'+(' ' if m.group(1).endswith(' ') else ''),s)
    s=re.sub(r'⟦[SRT]([^⟧]*)⟧',r'\1',s)
    s=s.replace('» «',' ').replace('* *',' ').replace('_ _',' ')
    return re.sub(r' +',' ',s).strip()
def voci(righe_json):
    d=json.load(open(righe_json)); V=collections.OrderedDict(); cur=None; intro=[]
    for pi,pg in enumerate(d):
        W=624; 
        for o in pg:
            m=re.fullmatch(r'⟦T(\d+)⟧',o['s'])
            if m and o['sz']>=10.5: cur=int(m.group(1)); V[cur]=[]; continue
            if o['sz']<8.5 and re.fullmatch(r'⟦.[\dA-Z ]+⟧',o['s']): continue  # intestazioni e numeri di pagina
            if re.fullmatch(r'⟦T[A-Z ]+⟧',o['s']): continue
            (V[cur] if cur is not None else intro).append(o)
    return V,intro
def paragrafi(rs):
    P=[];buf=[];narr=None;prevshort=True
    def chiudi():
        nonlocal buf,narr
        if buf:
            t=' '.join(buf); pass
            t=marca(t); t=re.sub(r'([a-z])- ([a-z])',r'\1\2',t)
            P.append(('n ' if narr else '')+t)
        buf=[]
    for o in rs:
        s=o['s']; col=0 if o['x']<300 else 1
        destra=(300 if col==0 else 560)
        is_n=s.startswith('⟦S')
        nuovo=False
        if not buf: nuovo=True
        elif is_n!=narr and (s.startswith('⟦S') or s.startswith('⟦R') or s.startswith('⟦B')) and prevshort: nuovo=True
        elif re.match(r'(⟦.)?\s*(\{|◆|–|•|►|[a-h]\) )',s) or re.match(r' ?\{(22x11|24x11)',s): nuovo=True
        elif prevshort and re.search(r'[.!?:”"…)]\s*(⟧)?\s*$',buf[-1]): nuovo=True
        elif is_n and not narr: nuovo=True
        elif narr and s.startswith('⟦B'): nuovo=True
        if nuovo: chiudi(); narr=is_n
        buf.append(s); prevshort=o['x1']<destra-22
    chiudi(); return P
if __name__=='__main__':
    V,intro=voci(sys.argv[1])
    out={str(k):paragrafi(v) for k,v in V.items()}
    json.dump(out,open(sys.argv[2],'w'),ensure_ascii=False,indent=0)
    print(len(out),sum(len(p) for p in out.values()))
