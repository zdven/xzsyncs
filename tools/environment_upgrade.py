from pathlib import Path
import math
import numpy as np
import trimesh as tm
from PIL import Image
from trimesh.visual import TextureVisuals
from trimesh.visual.material import PBRMaterial

ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'assets'
TEX=OUT/'textures'
TEX.mkdir(exist_ok=True)
rng=np.random.default_rng(51729)

def noise(size, grids, weights, seed):
    r=np.random.default_rng(seed)
    result=np.zeros((size,size),dtype=np.float32)
    for k,w in zip(grids,weights):
        small=r.random((k,k))*255
        im=Image.fromarray(small.astype('uint8')).resize((size,size),Image.Resampling.BICUBIC)
        result+=np.asarray(im,dtype=np.float32)/255*w
    return result/sum(weights)

def color_image(height, low, high):
    a=np.asarray(low,dtype=float); b=np.asarray(high,dtype=float)
    return Image.fromarray(np.clip(a+(b-a)*height[...,None],0,255).astype('uint8'),'RGB')

def texture_set(name,h,low,high,rough=210):
    rgb=color_image(h,low,high)
    rgb.save(TEX/(name+'_albedo.png'))
    dy,dx=np.gradient(h)
    normal=np.stack((-dx*6,-dy*6,np.ones_like(h)),axis=-1)
    normal/=np.linalg.norm(normal,axis=-1,keepdims=True)
    Image.fromarray(np.uint8(np.clip((normal*.5+.5)*255,0,255)),'RGB').save(TEX/(name+'_normal.png'))
    Image.fromarray(np.uint8(np.clip(rough+(h-.5)*32,0,255)),'L').save(TEX/(name+'_roughness.png'))
    return rgb

n=512
stone=noise(n,[4,14,54,180],[.30,.31,.25,.14],8)
y,x=np.indices((n,n)); drift=noise(n,[9,29],[.6,.4],13)
stone=np.clip(stone+.1*np.sin((y+drift*23)*.2),0,1)
rocktex=texture_set('limestone',stone,[50,65,64],[150,160,148])
grass=noise(n,[5,19,84,245],[.32,.23,.25,.2],10)
texture_set('meadow',grass,[41,65,39],[122,145,88],238)
noise2=noise(n,[6,24,110,240],[.35,.25,.25,.15],15)
rows=y//128; u=(x+(rows%2)*128)%256; v=y%128
edges=np.minimum(np.minimum(u,255-u),np.minimum(v,127-v)); seams=np.clip(edges/5,0,1)
slab=(.35+.60*noise2)*seams
texture_set('paving',slab,[43,51,51],[164,172,165],215)

rough=np.asarray(Image.open(TEX/'limestone_roughness.png'))
mr=Image.fromarray(np.stack([np.full_like(rough,255),rough,np.zeros_like(rough)],axis=-1),'RGB')
rockmat=PBRMaterial(name='Weathered limestone',baseColorTexture=rocktex,normalTexture=Image.open(TEX/'limestone_normal.png'),metallicRoughnessTexture=mr,roughnessFactor=1,metallicFactor=0)
def plain(name, color, rough=.85):
    return PBRMaterial(name=name,baseColorFactor=[*color,1],roughnessFactor=rough,metallicFactor=0)

def style(m,mat,uv=None):
    if uv is None:
        uv=np.column_stack((m.vertices[:,0],m.vertices[:,1]))*.25
    m.visual=TextureVisuals(uv=uv,material=mat)
    return m

def save(name, parts):
    scene=tm.Scene()
    for i,m in enumerate(parts):
        scene.add_geometry(m,geom_name=f'{name}_{i}',node_name=f'{name}_{i}')
    (OUT/(name+'.glb')).write_bytes(scene.export(file_type='glb',include_normals=True))

def mountain(seed,sides=72,levels=44):
    r=np.random.default_rng(seed)
    v=[]; f=[]; phase=r.uniform(0,2*np.pi,6)
    for j in range(levels):
        t=j/(levels-1); taper=(1-t)**.48
        for k in range(sides):
            a=k*2*np.pi/sides
            flutes=1+.18*np.sin(5*a+phase[0])+.1*np.sin(11*a+phase[1])+.07*np.sin(17*a+t*3+phase[2])
            shelves=1+.1*np.sin(34*t+3*a)+.065*np.sin(73*t+6*a)
            rad=(.055+.92*taper)*flutes*shelves
            rad*=.8+.22*np.cos(t*4+phase[3])
            h=t*(1+.06*np.sin(3*a+phase[4]))
            v.append((rad*np.cos(a)+.18*t*t,h,rad*np.sin(a)*(.70+.15*t)+.12*t*t))
    v.append((.18,1.03,.12)); top=len(v)-1
    for j in range(levels-1):
        for k in range(sides):
            a=j*sides+k;b=j*sides+(k+1)%sides;f.extend(((a,a+sides,b),(b,a+sides,b+sides)))
    for k in range(sides): f.append(((levels-1)*sides+k,top,(levels-1)*sides+(k+1)%sides))
    m=tm.Trimesh(vertices=v,faces=f,process=False);m.fix_normals()
    uv=np.column_stack((np.arctan2(m.vertices[:,2],m.vertices[:,0])/(2*np.pi)*3,m.vertices[:,1]*4))
    return style(m,rockmat,uv)

for i in range(3):
    save('karst_'+str(i),[mountain(37+i*183)])
    save('karst_far_'+str(i),[mountain(37+i*183,32,18)])

bark=plain('Weathered bark',[.18,.115,.075]); foliage=[plain('Pine '+str(i),c) for i,c in enumerate([[.09,.19,.14],[.14,.28,.17],[.20,.34,.20]])]
petals=[plain('Blossom '+str(i),c) for i,c in enumerate([[.49,.23,.29],[.76,.39,.46],[.94,.64,.64]])]

def branch(a,b,r0,r1,mat):
    a=np.asarray(a,dtype=float);b=np.asarray(b,dtype=float);d=b-a;length=np.linalg.norm(d)
    m=tm.creation.cylinder(radius=r0,height=length,sections=9)
    v=m.vertices; v[:,:2]*=(1+(r1/r0-1)*(v[:,2]/length+.5))[:,None]
    m.apply_transform(tm.geometry.align_vectors([0,0,1],d/length));m.apply_translation((a+b)/2)
    return style(m,mat)

def tree(seed, flowering):
    r=np.random.default_rng(seed); wood=[]; groups=[[],[],[]]
    trunk=[(0,0,0),(.10,1.0,0),(-.06,2.0,.08),(.18,2.9,.03),(.12,3.6,.15)]
    for i in range(4):wood.append(branch(trunk[i],trunk[i+1],.19-i*.035,.15-i*.03,bark))
    for i in range(12):
        a=i*2.39996; base=np.array(trunk[1+i%3]); radius=r.uniform(.8,1.65)*(1 if flowering else .85)
        end=base+np.array([np.cos(a)*radius,r.uniform(.45,1.2),np.sin(a)*radius]);mid=base*.45+end*.55;mid[1]+=.14
        wood.extend([branch(base,mid,.075,.04,bark),branch(mid,end,.04,.012,bark)])
        for j in range(5):
            c=end+r.normal(0,.22,3);c[1]+=.12
            m=tm.creation.icosphere(subdivisions=1)
            sc=np.array([r.uniform(.31,.57),r.uniform(.28,.44) if flowering else r.uniform(.16,.27),r.uniform(.31,.59)])
            m.apply_scale(sc);m.vertices+=r.normal(0,.032,m.vertices.shape);m.apply_translation(c);groups[(i+j)%3].append(m)
    result=[style(tm.util.concatenate(wood),bark)]
    for k,g in enumerate(groups):result.append(style(tm.util.concatenate(g),(petals if flowering else foliage)[k]))
    return result

save('tree_pine',tree(551,False));save('tree_blossom',tree(721,True))
print('ENVIRONMENT_ASSETS_OK')
