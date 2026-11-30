import json,re,collections
d=json.load(open('mod.json'))
def nm(u): return re.sub(r'[^A-Za-z0-9]','',u) if u else ''
def slug(s): return re.sub(r'[^A-Za-z0-9]+','_',s).strip('_')
M=[];visti=set();conta=collections.Counter()
SET={'Into The Whitewell':'ItW','Ashes of Heavens':'AoH','Song of Luada':'SoL'}
def add(e):
    key=(e['k'],e.get('url'),e.get('idx'),e['out'])
    if key in visti: return
    visti.add(key); M.append(e); conta[e['out'].split('/')[0]+'/'+e['out'].split('/')[1] if e['out'].count('/')>1 else e['out'].split('/')[0]]+=1
usati=collections.Counter()
def unico(p):
    usati[p]+=1
    return p if usati[p]==1 else f"{p}__{usati[p]}"
def walk(o,ctx,gruppo,pcd=None):
    n=o.get('Name'); nick=(o.get('Nickname') or '').strip()
    if n in SET or nick in SET: ctx=SET[nick]
    g=gruppo
    if n in('Custom_Model_Bag','Bag','Custom_Model_Infinite_Bag') and nick and nick not in SET: g=slug(nick)
    if n in('Card','CardCustom'):
        cid=o['CardID']; dk=str(cid//100); idx=cid%100; cd=(o.get('CustomDeck') or pcd or {}).get(dk) or (pcd or {})[dk]
        nome=slug(nick) if nick else f"d{dk}_{idx:02d}"
        add({'k':'card','url':nm(cd['FaceURL']),'back':nm(cd['BackURL']),'nw':cd['NumWidth'],'nh':cd['NumHeight'],'idx':idx,'uniq':bool(cd.get('UniqueBack')),
             'out':unico(f"carte/{ctx}/{nome}"),'sc':round(o['Transform']['scaleX'],2),'dk':dk})
    elif n=='Figurine_Custom':
        ci=o['CustomImage']; nome=slug(nick or o.get('Description') or 'x')
        add({'k':'img','url':nm(ci['ImageURL']),'out':unico(f"standee/{nome}"),'max':640})
        if ci.get('ImageSecondaryURL') and ci['ImageSecondaryURL']!=ci['ImageURL']: add({'k':'img','url':nm(ci['ImageSecondaryURL']),'out':f"standee/{nome}_r",'max':640})
    elif n in('Custom_Token','Custom_Tile','Custom_Tile_Stack'):
        ci=o['CustomImage']; nome=slug(nick) or 't'
        add({'k':'img','url':nm(ci['ImageURL']),'out':f"segnalini/{nome}_{nm(ci['ImageURL'])[-6:]}",'max':512})
        if ci.get('ImageSecondaryURL') and ci['ImageSecondaryURL']!=ci['ImageURL']: add({'k':'img','url':nm(ci['ImageSecondaryURL']),'out':f"segnalini/{nome}_{nm(ci['ImageSecondaryURL'])[-6:]}",'max':512})
    elif n in('Custom_Model','Custom_Model_Bag','Custom_Model_Infinite_Bag','Custom_Dice'):
        cm=o.get('CustomMesh') or {}; ci=o.get('CustomImage') or {}
        u=cm.get('DiffuseURL') or ci.get('ImageURL')
        if u:
            nome=slug(nick) or 'm'
            cart='oggetti' if gruppo and re.match(r'(Basic|Common|Uncommon|Rare|Quest)_',gruppo) or (ctx!='core' and n=='Custom_Model') else ('dadi' if n=='Custom_Dice' else 'modelli')
            add({'k':'img','url':nm(u),'out':f"{cart}/{(gruppo+'/') if cart=='oggetti' and gruppo and ctx=='core' else (ctx+'/' if cart=='oggetti' else '')}{nome}_{nm(u)[-6:]}",'max':768,'mesh':nm(cm.get('MeshURL',''))[-12:]})
    for k in (o.get('ContainedObjects') or []): walk(k,ctx,g,o.get('CustomDeck') or pcd)
    for k in (o.get('States') or {}).values(): walk(k,ctx,g)
for o in d['ObjectStates']: walk(o,'core',None)
json.dump(M,open('manifest.json','w'))
print(len(M)); print(sorted(conta.items()))
print(collections.Counter(e['out'].rsplit('/',1)[0] for e in M if e['k']=='card'))
print([e['out'] for e in M if e['k']=='card' and '/d' in e['out']][:12], sum(1 for e in M if e['k']=='card' and re.search(r'/d\d+_',e['out'])))
print(sorted(set(e['mesh'] for e in M if e.get('mesh'))))
