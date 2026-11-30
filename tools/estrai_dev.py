# Sul Mac: estrae dal .ttsmod le immagini elencate nel manifest, le ritaglia e le riduce (webp)
import json,zipfile,io,os,sys,collections
from PIL import Image
Image.MAX_IMAGE_PIXELS=None
base=os.path.dirname(os.path.abspath(__file__))
z=zipfile.ZipFile([os.path.join(base,'..',f) for f in os.listdir(os.path.join(base,'..')) if f.endswith('.ttsmod')][0])
nomi={}
for n in z.namelist():
    if n.startswith('Mods/Images/'): nomi[os.path.splitext(os.path.basename(n))[0]]=n
M=json.load(open(os.path.join(base,'manifest.json')))
out=os.path.join(base,'out'); log=open(os.path.join(base,'estrai.log'),'a')
def apri(u):
    return Image.open(io.BytesIO(z.read(nomi[u])))
def salva(im,path,mx):
    os.makedirs(os.path.dirname(path),exist_ok=True)
    if max(im.size)>mx: im.thumbnail((mx,mx),Image.LANCZOS)
    if im.mode not in('RGB','RGBA'): im=im.convert('RGBA' if 'A' in im.mode or im.mode=='P' else 'RGB')
    im.save(path,'WEBP',quality=84,method=4)
per=collections.defaultdict(list)
for e in M: per[e['url']].append(e)
fatti=0
for u,es in per.items():
    da=[e for e in es if not os.path.exists(os.path.join(out,e['out']+'.webp'))]
    if not da:
        fatti+=len(es); continue
    try:
        if u not in nomi: log.write('MANCA '+u+' '+es[0]['out']+'\n'); continue
        im=apri(u); im.load()
        retro={}
        for e in da:
            p=os.path.join(out,e['out']+'.webp')
            if e['k']=='card':
                mx=2048 if e['sc']>4 else (900 if e['sc']>1.3 else 640)
                cw=im.width/e['nw']; ch=im.height/e['nh']; i=e['idx']; cx=i%e['nw']; cy=i//e['nw']
                salva(im.crop((round(cx*cw),round(cy*ch),round((cx+1)*cw),round((cy+1)*ch))),p,mx)
                b=e['back']
                if b in nomi:
                    if e['uniq']:
                        if b not in retro: retro[b]=apri(b); retro[b].load()
                        bi=retro[b]; cw=bi.width/e['nw']; ch=bi.height/e['nh']
                        salva(bi.crop((round(cx*cw),round(cy*ch),round((cx+1)*cw),round((cy+1)*ch))),os.path.join(out,e['out']+'_r.webp'),mx)
                    else:
                        pb=os.path.join(out,'carte/_dorsi/'+b[-12:]+'.webp')
                        if not os.path.exists(pb): salva(apri(b),pb,mx)
            else:
                salva(im.copy(),p,e.get('max',640))
            fatti+=1
        log.write(f'ok {u[-12:]} {len(da)} tot {fatti}\n'); log.flush()
    except Exception as ex:
        log.write(f'ERR {u[-12:]} {ex}\n'); log.flush()
log.write('FINE\n'); log.close()
