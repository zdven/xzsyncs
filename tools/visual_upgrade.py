from pathlib import Path
import numpy as np
import trimesh as t
from trimesh.visual import TextureVisuals
from trimesh.visual.material import PBRMaterial

OUT=Path(__file__).resolve().parents[1]/'assets'
OUT.mkdir(exist_ok=True)
COLORS={'ivory':'ded9cb','navy':'263c56','red':'682d36','gold':'b99a55','skin':'d4a88f','hair':'29252a','hairlight':'42383c','silver':'d9d7d3','jade':'4b8e83','lip':'955f60','eye':'e9dfd2','iris':'49362e','wood':'634238','stone':'a1a8a4','roof':'354c60','rooflight':'566c7a','pink':'d99aac','leaf':'476b51','steel':'adc5cd'}

def material(name):
    h=COLORS[name]; rgba=[int(h[i:i+2],16)/255 for i in (0,2,4)]+[1]
    return PBRMaterial(name=name,baseColorFactor=rgba,doubleSided=True,metallicFactor=.72 if name in ('gold','steel') else 0,roughnessFactor=.34 if name in ('gold','steel','jade') else .76)

def paint(mesh,name):
    mesh.visual=TextureVisuals(uv=np.zeros((len(mesh.vertices),2)),material=material(name)); return mesh

def ell(size,pos,name,sub=2):
    m=t.creation.icosphere(subdivisions=sub); m.apply_scale(size); m.apply_translation(pos); return paint(m,name)

def box(size,pos,name):
    m=t.creation.box(size); m.apply_translation(pos); return paint(m,name)

def tube(points,radii,name,n=10):
    p=np.array(points,float); v=[]; f=[]
    for i,c in enumerate(p):
        a=p[min(i+1,len(p)-1)]-p[max(i-1,0)]; a/=np.linalg.norm(a)
        ref=np.array([0.,0.,1.]) if abs(a[2])<.9 else np.array([1.,0.,0.])
        u=np.cross(a,ref); u/=np.linalg.norm(u); w=np.cross(a,u)
        v.extend(c+radii[i]*(np.cos(q)*u+np.sin(q)*w) for q in np.arange(n)*2*np.pi/n)
    for j in range(len(p)-1):
        for i in range(n):
            a=j*n+i; b=j*n+(i+1)%n; f.extend([(a,b,a+n),(b,b+n,a+n)])
    for i in range(1,n-1): f.extend([(0,i+1,i),((len(p)-1)*n,(len(p)-1)*n+i,(len(p)-1)*n+i+1)])
    m=t.Trimesh(vertices=v,faces=f,process=False); m.fix_normals(); return paint(m,name)

def cloth(levels,name,fold=.0,n=64,arc=(-np.pi,np.pi)):
    v=[]; f=[]; full=abs(arc[1]-arc[0]-2*np.pi)<1e-5
    for k,(y,rx,rz) in enumerate(levels):
        for a in np.linspace(*arc,n,endpoint=not full):
            s=1+fold*np.cos(9*a+.35*k)
            v.append((rx*np.sin(a)*s,y, -rz*np.cos(a)*s))
    for j in range(len(levels)-1):
        for i in range(n if full else n-1):
            a=j*n+i; b=j*n+(i+1)%n; f.extend([(a,a+n,b),(b,a+n,b+n)])
    m=t.Trimesh(vertices=v,faces=f,process=False); m.fix_normals(); return paint(m,name)

def save(name,parts):
    grouped={}
    for m in parts: grouped.setdefault(m.visual.material.name,[]).append(m)
    scene=t.Scene()
    for c,ms in grouped.items():
        m=paint(t.util.concatenate(ms),c); scene.add_geometry(m,geom_name=c,node_name=c)
    (OUT/(name+'.glb')).write_bytes(scene.export(file_type='glb'))

def avatar(name,robe,female=False,elder=False):
    waist=.155 if female else .19; hem=.38 if female else .31; shoulder=.215 if female else .25
    m=[cloth([(.36,hem,.23),(.58,hem*.87,.20),(.84,.23,.17),(1.01,waist,.135),(1.22,.20,.15),(1.37,shoulder,.14),(1.48,.14,.11)],robe,.075),cloth([(.44,hem*.77,.25),(.70,.24,.20),(1.01,waist+.013,.148)],'navy' if robe!='navy' else 'ivory',.045,arc=(-.58,.58)),cloth([(.98,waist+.016,.151),(1.055,waist+.016,.151)],'navy'),cloth([(.99,waist+.019,.154),(1.002,waist+.019,.154)],'gold'),cloth([(1.045,waist+.019,.154),(1.057,waist+.019,.154)],'gold'),ell((.059,.072,.056),(0,1.49,0),'skin')]
    for side in [-1,1]:
        m.append(tube([(side*.12,1.46,-.10),(side*.15,1.37,-.13),(side*.08,1.22,-.166),(-side*.07,1.06,-.151)],[.011,.013,.013,.009],'gold'))
        m.append(tube([(side*.075,1.02,-.157),(side*.13,.86,-.19),(side*.16,.65,-.215),(side*.20,.39,-.24)],[.008,.008,.008,.008],'gold'))
        m.append(ell((.033,.052,.025),(side*.103,1.65,.003),'skin'))
    m.extend([ell((.036,.028,.015),(0,1.02,-.165),'gold'),ell((.022,.022,.012),(0,1.02,-.18),'jade'),tube([(0,.99,-.17),(.025,.86,-.19),(.018,.74,-.20)],[.01,.009,.004],'gold'),ell((.019,.035,.01),(.018,.72,-.20),'jade')])
    head=ell((.106 if female else .115,.161,.107),(0,1.655,-.006),'skin',3)
    v=head.vertices; low=np.clip((1.65-v[:,1])/.16,0,1); v[:,0]*=1-.28*low; head.fix_normals(); m.append(head)
    for s in [-1,1]:
        x=s*.043
        m.extend([ell((.024,.009,.012),(x,1.674,-.105),'eye'),ell((.010,.009,.009),(x,1.674,-.116),'iris'),ell((.004,.004,.004),(x-.003,1.677,-.123),'eye'),tube([(x-.025,1.676,-.108),(x,1.683,-.118),(x+.024,1.677,-.108)],[.003,.004,.002],'hair'),tube([(x-.026,1.703,-.105),(x,1.709,-.111),(x+.023,1.704,-.105)],[.003,.004,.002],'hair')])
    m.extend([ell((.016,.032,.022),(0,1.642,-.108),'skin'),ell((.018,.006,.009),(0,1.587,-.096),'lip'),ell((.115,.106,.112),(0,1.755,.018),'silver' if elder else 'hair',3)])
    hc='silver' if elder else 'hair'
    for i in range(13):
        a=(i-6)*.022
        m.append(tube([(a*.65,1.81,.045),(a*.95,1.71,.112),(a,1.48,.145),(a*.85,1.22,.19),(a*.45,.94 if female else 1.09,.24)],[.027,.033,.029,.022,.002],hc if i%3 else ('silver' if elder else 'hairlight')))
    for s in [-1,1]:
        for i in range(4):
            m.append(tube([(s*(.018+i*.013),1.81,-.035),(s*(.065+i*.012),1.76,-.09),(s*(.094+i*.006),1.67,-.075),(s*.11,1.50-i*.025,-.06)],[.023,.025,.018,.001],hc))
    m.extend([ell((.068,.07,.06),(0,1.85,.055),hc),tube([(-.065,1.85,.055),(0,1.92,.055),(.065,1.85,.055)],[.009,.014,.009],'gold')])
    if elder: m.append(tube([(0,1.58,-.08),(0,1.48,-.125),(0,1.30,-.16)],[.05,.04,.002],'silver'))
    if female:
        for s in [-1,1]:
            for i in range(5):
                a=i*2*np.pi/5; m.append(ell((.018,.018,.008),(s*.102+.019*np.cos(a),1.77+.019*np.sin(a),-.035),'ivory'))
            m.append(ell((.012,.012,.012),(s*.102,1.77,-.046),'gold'))
    save(name,m)

for name,robe,female,elder in [('hero','ivory',False,False),('disciple','navy',False,False),('rival','red',False,False),('elder','ivory',False,True),('hero_female','ivory',True,False),('female_blue','navy',True,False),('female_red','red',True,False)]: avatar(name,robe,female,elder)

def pavilion(w,d,h):
    m=[box((w+.6,.26,d+.6),(0,.13,0),'stone'),box((w,h,d),(0,h/2+.26,0),'ivory')]
    for x in np.linspace(-w/2,w/2,5):
        for z in [-d/2,d/2]:
            m.extend([tube([(x,.24,z),(x,h+.27,z)],[.11,.11],'wood',12),box((.29,.14,.29),(x,.32,z),'stone'),box((.30,.17,.30),(x,h+.13,z),'gold')])
    for z in [-d/2-.025,d/2+.025]:
        for x in [-w*.32,0,w*.32]:
            m.append(box((w*.20,h*.56,.045),(x,h*.54,z),'wood'))
            for i in range(1,5): m.append(box((.026,h*.49,.06),(x+(i-2.5)*w*.035,h*.54,z),'gold'))
            for i in range(1,4): m.append(box((w*.18,.035,.06),(x,h*(.32+i*.11),z),'gold'))
    for s in [-1,1]:
        for i in range(int(w*10)+1):
            x=(i/int(w*10)-.5)*(w+1.1); points=[]
            for j in range(9):
                q=j/8; z=s*q*(d+1.2)/2; y=h+1.04-.85*q+.32*q**5+.35*(abs(x)/((w+1.1)/2))**6; points.append((x,y,z))
            m.append(tube(points,[.063]*9,'rooflight' if i%5==0 else 'roof',6))
        m.append(tube([(-w*.5-.55,h+.87,s*(d+1.2)/2),(0,h+.53,s*(d+1.2)/2),(w*.5+.55,h+.87,s*(d+1.2)/2)],[.055,.065,.055],'gold'))
    m.append(tube([(-w*.5-.55,h+1.42,0),(0,h+1.12,0),(w*.5+.55,h+1.42,0)],[.07,.09,.07],'gold'))
    for i in range(3): m.append(box((w*.6,.10,.35),(0,.05+i*.10,-d/2-.76+i*.28),'stone'))
    return m
save('house',pavilion(4,3,2.4))
upper=pavilion(5,3,1.8)
for m in upper: m.apply_translation((0,4.3,0))
save('hall',pavilion(8,5,3.5)+upper)
