from pathlib import Path
from io import BytesIO
import numpy as np
from PIL import Image,ImageDraw,ImageFont
from verify_rigs import read_glb,accessor,matrices,deform,ROOT

def render(path,clip=None,phase=0,angle=0):
    d,b=read_glb(path);m=matrices(d,b,clip,phase);geometry=[]
    for p in [p for mesh in d['meshes'] if not (clip=='meditate' and mesh['name']=='weapon') for p in mesh['primitives']]:
        v=deform(d,b,p,m);tri=accessor(d,b,p['indices']).reshape(-1,3);uv=accessor(d,b,p['attributes']['TEXCOORD_0']);tex=d['materials'][p['material']]['pbrMetallicRoughness']['baseColorTexture']['index'];source=d['images'][d['textures'][tex]['source']];view=d['bufferViews'][source['bufferView']];off=view.get('byteOffset',0);img=np.asarray(Image.open(BytesIO(b[off:off+view['byteLength']])).convert('RGB'))
        u=uv[tri].mean(1)%1;colors=img[(u[:,1]*(img.shape[0]-1)).astype(int),(u[:,0]*(img.shape[1]-1)).astype(int)]
        geometry.append((v[tri],colors))
    tris=np.concatenate([g[0] for g in geometry]);colors=np.concatenate([g[1] for g in geometry]);a=np.radians(angle);R=np.array([[np.cos(a),0,np.sin(a)],[0,1,0],[-np.sin(a),0,np.cos(a)]]);tris=tris@R.T
    # orthographic front viewing along +z, z-buffer filled with per-face material samples.
    n=np.cross(tris[:,1]-tris[:,0],tris[:,2]-tris[:,0]);n/=np.maximum(np.linalg.norm(n,axis=1,keepdims=True),1e-8);light=np.array([-.5,.72,-.65]);light/=np.linalg.norm(light);shade=.56+.44*np.abs(n@light);colors=np.clip(colors*shade[:,None],0,255).astype(np.uint8)
    W,H=320,400;pixels=np.zeros((H,W,3),np.uint8);pixels[:]=[35,43,51];depth=np.full((H,W),np.inf,np.float32);xy=tris[:,:,:2].copy();xy[:,:,0]=xy[:,:,0]*151+W/2;xy[:,:,1]=H-39-xy[:,:,1]*151
    for i in np.argsort(tris[:,:,2].mean(1))[::-1]:
        p=xy[i];x0=max(0,int(np.floor(p[:,0].min())));x1=min(W-1,int(np.ceil(p[:,0].max())));y0=max(0,int(np.floor(p[:,1].min())));y1=min(H-1,int(np.ceil(p[:,1].max())))
        if x1<x0 or y1<y0:continue
        yy,xx=np.mgrid[y0:y1+1,x0:x1+1];A,B,C=p;den=(B[1]-C[1])*(A[0]-C[0])+(C[0]-B[0])*(A[1]-C[1])
        if abs(den)<1e-7:continue
        w0=((B[1]-C[1])*(xx-C[0])+(C[0]-B[0])*(yy-C[1]))/den;w1=((C[1]-A[1])*(xx-C[0])+(A[0]-C[0])*(yy-C[1]))/den;w2=1-w0-w1;z=w0*tris[i,0,2]+w1*tris[i,1,2]+w2*tris[i,2,2];sub=depth[y0:y1+1,x0:x1+1];mask=(w0>=0)&(w1>=0)&(w2>=0)&(z<sub);sub[mask]=z[mask];pixels[y0:y1+1,x0:x1+1][mask]=colors[i]
    return Image.fromarray(pixels)

if __name__=='__main__':
    panels=[('Hero / rest','hero',None,0,0),('Hero / side','hero',None,0,90),('Hero / attack','hero','attack_1',.5,-25),('Hero / walk','hero','walk',.25,-25),('Female / rest','hero_female',None,0,0),('Female / back','hero_female',None,0,180),('Elder / rest','elder',None,0,0),('Hero / meditation','hero','meditate',.25,0)]
    canvas=Image.new('RGB',(1280,920),(21,28,34));draw=ImageDraw.Draw(canvas);font=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',18);big=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',27);draw.text((20,16),'NAMXO | Milestone 05 — actual GLB geometry & CPU skinning',fill=(230,234,232),font=big);draw.text((20,49),'Procedural development assets • software mesh preview, not gameplay / not reference-quality',fill=(173,184,190),font=font)
    for i,(label,name,clip,phase,angle) in enumerate(panels):
        x=i%4*320;y=80+i//4*420;canvas.paste(render(ROOT/'assets'/f'{name}.glb',clip,phase,angle),(x,y));draw.text((x+12,y+8),label,fill=(232,235,235),font=font)
    out=ROOT/'docs'/'RIG_PREVIEW.jpg';canvas.save(out,quality=94);print(out)
