from pathlib import Path
import json, struct
import numpy as np

ROOT=Path(__file__).resolve().parents[1]
NAMES=('hero','hero_female','disciple','rival','elder','female_blue','female_red')
CLIPS={'idle','walk','run','jump','attack_1','attack_2','attack_3','meditate'}

def read_glb(path):
    raw=path.read_bytes(); magic,version,length=struct.unpack_from('<4sII',raw);assert (magic,version,length)==(b'glTF',2,len(raw))
    n,tag=struct.unpack_from('<II',raw,12);assert tag==0x4e4f534a;d=json.loads(raw[20:20+n]);size,tag=struct.unpack_from('<II',raw,20+n);assert tag==0x004e4942
    blob=raw[28+n:28+n+size];assert len(blob)==size
    return d,blob

def accessor(d,b,i):
    a=d['accessors'][i];v=d['bufferViews'][a['bufferView']];dtype={5123:'<u2',5125:'<u4',5126:'<f4'}[a['componentType']];components={'SCALAR':1,'VEC2':2,'VEC3':3,'VEC4':4,'MAT4':16}[a['type']];size=np.dtype(dtype).itemsize*components;offset=v.get('byteOffset',0)+a.get('byteOffset',0);assert offset%4==0 and offset+size*a['count']<=v.get('byteOffset',0)+v['byteLength']<=len(b)
    return np.frombuffer(b,dtype=dtype,count=a['count']*components,offset=offset).reshape(-1,components)

def rotation(q):
    x,y,z,w=q
    return np.array([[1-2*y*y-2*z*z,2*x*y-2*z*w,2*x*z+2*y*w],[2*x*y+2*z*w,1-2*x*x-2*z*z,2*y*z-2*x*w],[2*x*z-2*y*w,2*y*z+2*x*w,1-2*x*x-2*y*y]])

def matrices(d,b,clip=None,phase=0):
    nodes=d['nodes'];skin=d['skins'][0];joints=skin['joints'];local={i:np.eye(4) for i in joints};parents={child:i for i in joints for child in nodes[i].get('children',[])}
    for i in joints:local[i][:3,3]=nodes[i].get('translation',[0,0,0])
    if clip:
        a=next(a for a in d['animations'] if a['name']==clip)
        for channel in a['channels']:
            sampler=a['samplers'][channel['sampler']];values=accessor(d,b,sampler['output']);v=values[round(phase*(len(values)-1))];i=channel['target']['node']
            if channel['target']['path']=='rotation':local[i][:3,:3]=rotation(v)
            else:local[i][:3,3]=v
    glob={}
    def resolve(i):
        if i not in glob:glob[i]=resolve(parents[i])@local[i] if i in parents else local[i]
        return glob[i]
    inv=accessor(d,b,skin['inverseBindMatrices']).reshape(-1,4,4).transpose(0,2,1)
    return np.stack([resolve(i)@inv[k] for k,i in enumerate(joints)])

def deform(d,b,primitive,transforms):
    at=primitive['attributes'];p=accessor(d,b,at['POSITION']);j=accessor(d,b,at['JOINTS_0']);w=accessor(d,b,at['WEIGHTS_0']);v=np.column_stack((p,np.ones(len(p))))
    transformed=np.einsum('nkij,nj->nki',transforms[j],v);return (transformed*w[:,:,None]).sum(axis=1)[:,:3]

def verify(path):
    d,b=read_glb(path);skin=d['skins'][0];assert len(skin['joints'])==22;assert {a['name'] for a in d['animations']}==CLIPS
    assert np.max(np.abs(matrices(d,b)-np.eye(4)))<1e-5
    primitives=[p for mesh in d['meshes'] for p in mesh['primitives']];triangles=0
    for p in primitives:
        a=p['attributes'];v=accessor(d,b,a['POSITION']);n=accessor(d,b,a['NORMAL']);uv=accessor(d,b,a['TEXCOORD_0']);j=accessor(d,b,a['JOINTS_0']);w=accessor(d,b,a['WEIGHTS_0']);f=accessor(d,b,p['indices']);assert len(v)==len(n)==len(uv)==len(j)==len(w);assert np.isfinite(v).all() and np.isfinite(n).all() and np.isfinite(uv).all();assert j.max()<22 and np.all(w>=0) and np.allclose(w.sum(axis=1),1,atol=1e-5);assert f.max()<len(v) and len(f)%3==0;triangles+=len(f)//3
        assert 'baseColorTexture' in d['materials'][p['material']]['pbrMetallicRoughness']
    for clip in d['animations']:
        for s in clip['samplers']:
            times=accessor(d,b,s['input']).ravel();v=accessor(d,b,s['output']);assert len(times)==len(v) and np.all(np.diff(times)>0) and np.isfinite(v).all()
            if v.shape[1]==4:assert np.allclose(np.linalg.norm(v,axis=1),1,atol=1e-5)
        for phase in (0,.25,.5,.75,1):
            m=matrices(d,b,clip['name'],phase);posed=np.concatenate([deform(d,b,p,m) for p in primitives]);assert np.isfinite(posed).all() and np.max(np.abs(posed))<3.5
    return {'name':path.stem,'joints':22,'triangles':triangles,'clips':len(d['animations']),'pose_samples':40,'texture_count':len(d['images'])}

if __name__=='__main__':
    results=[verify(ROOT/'assets'/f'{name}.glb') for name in NAMES]
    for result in results:print(json.dumps(result))
    print('RIG_VALIDATION_OK; CPU skinning checks, not Godot runtime or visual approval')
