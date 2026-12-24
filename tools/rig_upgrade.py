from pathlib import Path
import io, json, math, struct
import numpy as np
import trimesh as tm
from PIL import Image

ROOT=Path(__file__).resolve().parents[1]
ASSETS=ROOT/'assets'
SOURCE=ROOT/'tools'/'rig_source'
AVATARS=['hero','hero_female','disciple','rival','elder','female_blue','female_red']
BONES=[('pelvis',-1,(0,.83,0)),('spine',0,(0,1.05,0)),('chest',1,(0,1.36,0)),('neck',2,(0,1.49,0)),('head',3,(0,1.65,0)),('upper_arm_l',2,(.245,1.37,0)),('forearm_l',5,(.30,1.08,0)),('hand_l',6,(.35,.82,0)),('upper_arm_r',2,(-.245,1.37,0)),('forearm_r',8,(-.30,1.08,0)),('hand_r',9,(-.35,.82,0)),('thigh_l',0,(.105,.82,0)),('shin_l',11,(.105,.43,0)),('foot_l',12,(.105,.11,0)),('thigh_r',0,(-.105,.82,0)),('shin_r',14,(-.105,.43,0)),('foot_r',15,(-.105,.11,0)),('hair_upper',4,(0,1.73,.095)),('hair_lower',17,(0,1.38,.15)),('robe_l',0,(.13,.96,0)),('robe_r',0,(-.13,.96,0)),('robe_back',0,(0,.96,.12))]
REST=np.array([b[2] for b in BONES],dtype=np.float32)
COLORS={'ivory':(220,217,204),'navy':(44,62,84),'red':(110,47,54),'gold':(186,153,85),'skin':(211,166,143),'hair':(38,34,38),'hairlight':(56,45,48),'silver':(205,204,199),'jade':(76,142,126),'eye':(232,223,211),'iris':(73,54,46),'lip':(149,95,96),'steel':(173,197,205)}
FABRIC={'ivory','navy','red'}

def load(p):
    return tm.load(p,force='scene',process=False)

def smooth(x):
    return np.clip(x,0,1)**2*(3-2*np.clip(x,0,1))

def weights(v,kind,material,side=1):
    x,y,z=v.T; j=np.zeros((len(v),4),dtype=np.uint16); w=np.zeros((len(v),4),dtype=np.float32); w[:,0]=1
    if kind=='sword': j[:,0]=7; return j,w
    if kind=='arm':
        a,b,c=(5,6,7) if side>0 else (8,9,10)
        q=smooth((1.15-y)/.15); r=smooth((.90-y)/.13)
        j[:,:3]=[a,b,c]; w[:,0]=1-q; w[:,1]=q*(1-r); w[:,2]=q*r; return j,w
    if kind=='leg':
        a,b,c=(11,12,13) if side>0 else (14,15,16)
        q=smooth((.53-y)/.19);r=smooth((.19-y)/.14)
        j[:,:3]=[a,b,c];w[:,0]=1-q;w[:,1]=q*(1-r);w[:,2]=q*r;return j,w
    j[:,0]=1;j[:,1]=2;j[:,2]=0
    upper=smooth((y-1.09)/.29);lower=1-smooth((y-.87)/.21)
    w[:,0]=(1-upper)*(1-lower);w[:,1]=upper*(1-lower);w[:,2]=lower
    if material in FABRIC or material in ('gold','jade'):
        hem=y<.96
        j[hem]=[0,19,20,21]
        q=smooth((.96-y[hem])/.53);lr=smooth((x[hem]+.12)/.24);back=smooth((z[hem]-.01)/.16);w[hem,0]=1-q;w[hem,1]=q*(1-back)*lr;w[hem,2]=q*(1-back)*(1-lr);w[hem,3]=q*back
    face=y>1.49
    j[face,0]=4;j[face,1:]=0;w[face]=[1,0,0,0]
    neck=(y>1.41)&(y<=1.49)&(material=='skin');j[neck,0]=3;j[neck,1:]=0;w[neck]=[1,0,0,0]
    if material in ('hair','hairlight','silver'):
        long=(z>.045)&(y<1.77)
        q=smooth((1.75-y[long])/.29);r=smooth((1.46-y[long])/.3)
        j[long,:3]=[4,17,18];w[long]=0;w[long,0]=1-q;w[long,1]=q*(1-r);w[long,2]=q*r
    return j,w

def texture(material):
    size=256; y,x=np.mgrid[:size,:size]/size; base=np.array(COLORS.get(material,(180,180,180)),float)
    if material in FABRIC:
        weave=1+.026*np.sin(x*math.tau*83)*np.sin(y*math.tau*91)+.022*np.cos(x*math.tau*7)
        im=base[None,None,:]*weave[:,:,None]
        pattern=np.abs(np.sin(2*math.pi*(x*4+.18*np.sin(y*math.tau*3)))+np.sin(y*math.tau*5))<.07
        im[pattern]=im[pattern]*.79+np.array([184,164,121])*.21
    elif material in ('hair','hairlight','silver'):
        im=base[None,None,:]*(1+.12*np.cos(x*math.tau*24)+.05*np.sin(x*math.tau*43+y*math.tau))[:,:,None]
    elif material=='skin':
        im=base[None,None,:]*(1+.018*np.sin(x*math.tau*31)*np.cos(y*math.tau*37))[:,:,None]
    else:
        im=base[None,None,:]*(1+.025*np.cos(x*math.tau*7+y*math.tau*4))[:,:,None]
    out=io.BytesIO();Image.fromarray(np.uint8(np.clip(im,0,255))).save(out,format='PNG');return out.getvalue()

def quat(axis,deg):
    v=np.asarray(axis,dtype=float);v/=np.linalg.norm(v);a=math.radians(deg)/2
    return [*(v*math.sin(a)),math.cos(a)]

def euler(a,b,c):
    q=tm.transformations.quaternion_from_euler(*np.radians([a,b,c]),axes='sxyz')
    return [q[1],q[2],q[3],q[0]]

def make(name):
    doc={'asset':{'version':'2.0','generator':'NAMXO procedural rig v0.5'},'scene':0,'scenes':[{'nodes':[0, len(BONES)]}],'nodes':[],'meshes':[],'skins':[],'materials':[],'textures':[],'images':[],'samplers':[{'magFilter':9729,'minFilter':9987,'wrapS':10497,'wrapT':10497}],'animations':[],'bufferViews':[],'accessors':[],'buffers':[{}]}
    buf=bytearray()
    def view(raw,target=None):
        while len(buf)%4:buf.append(0)
        pos=len(buf);buf.extend(raw);d={'buffer':0,'byteOffset':pos,'byteLength':len(raw)}
        if target:d['target']=target
        doc['bufferViews'].append(d);return len(doc['bufferViews'])-1
    def acc(a,typ,target=None,bounds=False):
        a=np.ascontiguousarray(a);comp={np.dtype('float32'):5126,np.dtype('uint16'):5123,np.dtype('uint32'):5125}[a.dtype]
        d={'bufferView':view(a.tobytes(),target),'componentType':comp,'count':len(a),'type':typ}
        if bounds:d.update(min=np.atleast_1d(a.min(axis=0)).tolist(),max=np.atleast_1d(a.max(axis=0)).tolist())
        doc['accessors'].append(d);return len(doc['accessors'])-1
    mats={}
    def mat(key):
        if key in mats:return mats[key]
        idx=len(doc['images']);doc['images'].append({'bufferView':view(texture(key)),'mimeType':'image/png','name':key});doc['textures'].append({'source':idx,'sampler':0})
        material={'name':key,'doubleSided':True,'pbrMetallicRoughness':{'baseColorTexture':{'index':idx},'metallicFactor':.7 if key in ('gold','steel') else 0,'roughnessFactor':.38 if key in ('gold','steel','jade') else .76}}
        mats[key]=len(doc['materials']);doc['materials'].append(material);return mats[key]
    for i,(label,parent,_) in enumerate(BONES):
        node={'name':label,'translation':(REST[i]-(REST[parent] if parent>=0 else 0)).tolist()}
        children=[k for k,b in enumerate(BONES) if b[1]==i]
        if children:node['children']=children
        doc['nodes'].append(node)
    doc['nodes'].append({'name':'CultivatorMesh','mesh':0,'skin':0})
    if name!='elder':
        doc['scenes'][0]['nodes'].append(len(BONES)+1)
        doc['nodes'].append({'name':'CultivatorWeapon','mesh':1,'skin':0})
    inv=np.repeat(np.eye(4,dtype=np.float32)[None,:,:],len(BONES),axis=0);inv[:,:3,3]=-REST
    doc['skins']=[{'name':'CultivatorRig','joints':list(range(len(BONES))),'skeleton':0,'inverseBindMatrices':acc(inv.transpose(0,2,1).reshape(-1,16),'MAT4')}]
    parts=[]
    def add(mesh,key,kind,side=1):
        parts.append((mesh,key,kind,side))
    for g in load(SOURCE/(name+'.glb')).geometry.values():add(g.copy(),g.visual.material.name,'body')
    robe='navy' if name in ('disciple','female_blue') else 'red' if name in ('rival','female_red') else 'ivory'
    for side in (-1,1):
        for g in load(ASSETS/'arm.glb').geometry.values():
            g=g.copy();g.vertices[:,0]+=side*(.245+(-g.vertices[:,1])*.17);g.vertices[:,1]+=1.37
            k=g.visual.material.name;add(g,robe if k=='ivory' else k,'arm',side)
        for g in load(ASSETS/'leg.glb').geometry.values():
            g=g.copy();g.vertices[:,1]*=1.08;g.apply_translation((side*.105,.82,0));add(g,g.visual.material.name,'leg',side)
    if name!='elder':
        for g in load(ASSETS/'sword.glb').geometry.values():
            g=g.copy();g.apply_transform(tm.transformations.rotation_matrix(-1.02,[1,0,0]));g.apply_translation((.35,.79,-.04));add(g,g.visual.material.name,'sword')
    def build_mesh(group,mesh_name):
        primitives=[]
        for key in dict.fromkeys(p[1] for p in group):
            vs=[];ns=[];uvs=[];js=[];ws=[];fs=[];offset=0
            for g,k,kind,side in group:
                if k!=key:continue
                v=np.asarray(g.vertices,dtype=np.float32);n=np.asarray(g.vertex_normals,dtype=np.float32);j,w=weights(v,kind,k,side)
                u=np.arctan2(v[:,0],-v[:,2])/(2*np.pi)+.5
                uv=np.column_stack((u,v[:,1]*2.3)).astype(np.float32)
                vs.append(v);ns.append(n);uvs.append(uv);js.append(j);ws.append(w);fs.append(np.asarray(g.faces,dtype=np.uint32)+offset);offset+=len(v)
            atr={}
            for label,arrays,typ in [('POSITION',vs,'VEC3'),('NORMAL',ns,'VEC3'),('TEXCOORD_0',uvs,'VEC2'),('JOINTS_0',js,'VEC4'),('WEIGHTS_0',ws,'VEC4')]:atr[label]=acc(np.concatenate(arrays),typ,34962,label=='POSITION')
            primitives.append({'attributes':atr,'indices':acc(np.concatenate(fs).reshape(-1),'SCALAR',34963),'material':mat(key),'mode':4})
        doc['meshes'].append({'name':mesh_name,'primitives':primitives})
    build_mesh([p for p in parts if p[2]!='sword'],name)
    if name!='elder':build_mesh([p for p in parts if p[2]=='sword'],'weapon')
    def animate(label,duration,frames,pose,root_offset=None):
        times=np.linspace(0,duration,frames,dtype=np.float32);ti=acc(times,'SCALAR',bounds=True);a={'name':label,'samplers':[],'channels':[]}
        for i in range(len(BONES)):
            arr=np.array([pose(i,float(t/duration)) for t in times],dtype=np.float32)
            si=len(a['samplers']);a['samplers'].append({'input':ti,'output':acc(arr,'VEC4'),'interpolation':'LINEAR'});a['channels'].append({'sampler':si,'target':{'node':i,'path':'rotation'}})
        if root_offset is not None:
            arr=np.array([REST[0]+np.asarray(root_offset(float(t/duration))) for t in times],dtype=np.float32)
            si=len(a['samplers']);a['samplers'].append({'input':ti,'output':acc(arr,'VEC3'),'interpolation':'LINEAR'});a['channels'].append({'sampler':si,'target':{'node':0,'path':'translation'}})
        else:
            arr=np.repeat(REST[0][None,:],frames,axis=0).astype(np.float32);si=len(a['samplers']);a['samplers'].append({'input':ti,'output':acc(arr,'VEC3'),'interpolation':'LINEAR'});a['channels'].append({'sampler':si,'target':{'node':0,'path':'translation'}})
        doc['animations'].append(a)
    def idle(i,p):
        q=math.sin(p*math.tau);return euler(1.5*q if i in (1,2) else 5*q if i in (17,18,19,20,21) else 0,2*q if i in (4,18) else 0,2*q if i in (17,18) else 0)
    def walk(i,p):
        s=math.sin(p*math.tau); c=math.cos(p*math.tau);v={1:(4,2*s,0),2:(2,-7*s,0),5:(-23*s,0,0),8:(23*s,0,0),6:(-10-9*max(0,s),0,0),9:(-10-9*max(0,-s),0,0),11:(31*s,0,0),14:(-31*s,0,0),12:(max(0,-s)*37,0,0),15:(max(0,s)*37,0,0),13:(-8*c,0,0),16:(8*c,0,0),17:(8+6*c,0,4*s),18:(10+9*c,0,7*s),19:(19*s,0,2),20:(-19*s,0,-2),21:(8+4*c,0,3*s)};return euler(*v.get(i,(0,0,0)))
    def attack(i,p,index):
        q=math.sin(math.pi*p);turn=math.sin(p*math.tau)*.5+q
        direction=1 if index!=2 else -1
        v={0:(-3*q,8*direction*turn,0),1:(-6*q,18*direction*turn,0),2:(-6*q,18*direction*turn,0),5:(-100*q,25*direction*q,(-45 if index==1 else -80 if index==2 else -15)*q),6:(-35*q,0,10*q),7:(-24*q,15*direction*q,0),8:(-25*q,0,18*q),9:(-25*q,0,0),11:(-12*q,0,0),14:(14*q,0,0),17:(10*q,12*direction*q,0),18:(15*q,10*direction*q,0),19:(-10*q,6*direction*q,0),20:(8*q,-7*direction*q,0),21:(11*q,4*direction*q,0)}
        return euler(*v.get(i,(0,0,0)))
    def meditate(i,p):
        q=math.sin(p*math.tau);v={1:(2+q,0,0),5:(-27,0,15),8:(-27,0,-15),6:(-62,0,-10),9:(-62,0,10),11:(88,0,40),14:(88,0,-40),12:(-105,0,-18),15:(-105,0,18),17:(4*q,0,2*q),18:(8*q,0,2*q),19:(36,0,21),20:(36,0,-21),21:(-38,0,0)};return euler(*v.get(i,(0,0,0)))
    def run(i,p):
        s=math.sin(p*math.tau);c=math.cos(p*math.tau);v={1:(12,0,0),2:(6,-8*s,0),5:(-52*s,0,0),8:(52*s,0,0),6:(-56,0,0),9:(-56,0,0),11:(48*s,0,0),14:(-48*s,0,0),12:(max(0,-s)*67,0,0),15:(max(0,s)*67,0,0),17:(20+8*c,0,5*s),18:(24+10*c,0,9*s),19:(25*s,0,6),20:(-25*s,0,-6),21:(25+8*c,0,5*s)};return euler(*v.get(i,(0,0,0)))
    def jump(i,p):
        q=math.sin(math.pi*p);v={1:(5,0,0),5:(-30*q,0,15),8:(-30*q,0,-15),6:(-30*q,0,0),9:(-30*q,0,0),11:(-26*q,0,0),14:(-40*q,0,0),12:(40*q,0,0),15:(58*q,0,0),17:(17*q,0,0),18:(30*q,0,0),21:(15*q,0,0)};return euler(*v.get(i,(0,0,0)))
    animate('idle',2.8,25,idle);animate('walk',.82,25,walk);animate('run',.60,25,run);animate('jump',.64,25,jump)
    for i in range(1,4):animate(f'attack_{i}',.42,22,lambda b,p,index=i:attack(b,p,index))
    animate('meditate',3,25,meditate,lambda p:(0,-.40,0))
    while len(buf)%4:buf.append(0)
    doc['buffers'][0]['byteLength']=len(buf)
    payload=json.dumps(doc,separators=(',',':')).encode();payload+=b' '*((-len(payload))%4)
    raw=struct.pack('<4sII',b'glTF',2,12+8+len(payload)+8+len(buf))+struct.pack('<II',len(payload),0x4e4f534a)+payload+struct.pack('<II',len(buf),0x004e4942)+buf
    (ASSETS/(name+'.glb')).write_bytes(raw)

if __name__=='__main__':
    for name in AVATARS:make(name);print(name)
