from pathlib import Path
import numpy as np
import trimesh as t
from trimesh.visual.material import PBRMaterial
from trimesh.visual import TextureVisuals
P=Path(__file__).resolve().parents[1]/'assets'; P.mkdir(exist_ok=True)
PALETTE={'ivory':(222,220,207,255),'navy':(39,56,77,255),'gold':(168,132,66,255),'skin':(211,170,141,255),'hair':(27,25,30,255),'wood':(100,64,44,255),'stone':(150,155,152,255),'roof':(42,66,78,255),'jade':(64,145,128,255),'pink':(217,150,169,255),'leaf':(64,105,73,255),'steel':(170,193,204,255),'red':(115,38,43,255)}
def color(m,c):
    m.visual=TextureVisuals(uv=np.zeros((len(m.vertices),2)),material=PBRMaterial(name=c,baseColorFactor=np.array(PALETTE[c])/255,metallicFactor=.65 if c in ('gold','steel') else 0,roughnessFactor=.4 if c in ('gold','steel','jade') else .85)); return m
def at(m,p): m.apply_translation(p); return m
def box(s,p,c): return color(at(t.creation.box(s),p),c)
def ell(s,p,c):
    m=t.creation.icosphere(subdivisions=2);m.apply_scale(s);return color(at(m,p),c)
def cyl(r,h,p,c,n=16):
    m=t.creation.cylinder(radius=r,height=h,sections=n);m.apply_transform(t.transformations.rotation_matrix(-np.pi/2,[1,0,0]));return color(at(m,p),c)
def ringmesh(levels,c,n=24):
    v=[]; f=[]
    for y,rx,rz in levels:
        v.extend((rx*np.cos(a),y,rz*np.sin(a)) for a in np.linspace(0,2*np.pi,n,endpoint=False))
    for j in range(len(levels)-1):
        for i in range(n):
            a=j*n+i;b=j*n+(i+1)%n;f.extend([(a,a+n,b),(b,a+n,b+n)])
    for i in range(1,n-1): f.extend([(0,i,i+1),((len(levels)-1)*n,(len(levels)-1)*n+i+1,(len(levels)-1)*n+i)])
    m=t.Trimesh(vertices=v,faces=f,process=False);m.fix_normals();return color(m,c)
def save(name,meshes):
    s=t.Scene();
    for i,m in enumerate(meshes): s.add_geometry(m,geom_name=f'{name}_{i}',node_name=f'{name}_{i}')
    (P/(name+'.glb')).write_bytes(s.export(file_type='glb'))
for name,robe in [('hero','ivory'),('disciple','navy'),('elder','ivory'),('rival','red')]:
    save(name,[ringmesh([(.43,.32,.23),(.85,.24,.17),(1.0,.19,.14),(1.39,.26,.15),(1.48,.19,.13)],robe),ringmesh([(.78,.26,.19),(.94,.20,.16),(1.38,.16,.14)],'navy'),ringmesh([(.91,.23,.17),(1.0,.23,.17)],'gold'),ell((.115,.18,.11),(0,1.65,0),'skin'),ell((.13,.13,.125),(0,1.73,.025),'hair'),ell((.1,.37,.075),(0,1.43,.14),'hair'),ell((.065,.07,.065),(0,1.89,.02),'hair'),box((.10,.035,.04),(0,1.89,-.035),'gold'),cyl(.072,.12,(0,1.49,0),'skin'),ell((.014,.009,.009),(-.045,1.66,-.104),'hair'),ell((.014,.009,.009),(.045,1.66,-.104),'hair')])
for name, robe in [('hero_female','ivory'),('female_blue','navy'),('female_red','red')]:
    meshes=[ringmesh([(.25,.38,.30),(.57,.30,.23),(.84,.23,.17),(1.06,.155,.125),(1.23,.20,.15),(1.43,.215,.13),(1.48,.15,.11)],robe),ringmesh([(.34,.21,.15),(.85,.17,.14),(1.09,.15,.12),(1.42,.14,.13)],'ivory'),ringmesh([(.99,.175,.145),(1.08,.175,.145)],'gold'),ell((.107,.164,.102),(0,1.64,-.013),'skin'),ell((.121,.118,.123),(0,1.72,.02),'hair'),ell((.115,.48,.06),(0,1.33,.12),'hair'),ell((.08,.07,.07),(0,1.82,.055),'hair'),cyl(.059,.12,(0,1.49,0),'skin'),ell((.013,.008,.009),(-.043,1.65,-.112),'hair'),ell((.013,.008,.009),(.043,1.65,-.112),'hair'),ell((.018,.006,.006),(0,1.58,-.108),'red'),ell((.018,.026,.019),(0,1.625,-.116),'skin')]
    for side in [-1,1]:
        meshes.append(ell((.047,.047,.026),(side*.12,1.77,.005),'gold'))
        meshes.append(ell((.033,.075,.027),(side*.14,1.68,.02),'jade'))
    save(name,meshes)
save('arm',[ringmesh([(-.52,.075,.075),(-.31,.115,.10),(-.08,.125,.105),(0,.115,.095)],'ivory'),ell((.055,.085,.055),(0,-.56,0),'skin'),ringmesh([(-.50,.079,.079),(-.43,.087,.087)],'navy')])
save('leg',[ringmesh([(-.63,.065,.065),(-.36,.086,.075),(0,.10,.09)],'navy'),ell((.078,.09,.13),(0,-.66,-.04),'hair')])
save('sword',[box((.045,.22,.045),(0,.0,0),'hair'),box((.19,.045,.065),(0,-.12,0),'gold'),ringmesh([(-1.13,.002,.002),(-.98,.052,.015),(-.15,.055,.014)],'steel',4),ell((.035,.035,.035),(0,.13,0),'jade')])
def roof(w,d,y):
    v=[]; f=[]; nx=18;nz=12
    for j in range(nz+1):
        z=(j/nz-.5)*d
        for i in range(nx+1):
            x=(i/nx-.5)*w; h=y+.75*(1-abs(z)/(d/2))+.28*(abs(x)/(w/2))**5+.15*(abs(z)/(d/2))**5;v.append((x,h,z))
    for j in range(nz):
        for i in range(nx):
            a=j*(nx+1)+i; f.extend([(a,a+nx+1,a+1),(a+1,a+nx+1,a+nx+2)])
    m=t.Trimesh(vertices=v,faces=f,process=False);m.fix_normals();return color(m,'roof')
def house(w,d,h):
    m=[box((w+.4,.25,d+.4),(0,.125,0),'stone'),box((w,h,d),(0,h/2+.25,0),'ivory'),roof(w+1.1,d+1.1,h+.3),box((w+.8,.10,.16),(0,h+1.13,0),'gold')]
    for x in [-w/2,w/2]:
        for z in [-d/2,d/2]:m.append(cyl(.13,h,(x,h/2+.25,z),'wood'))
    for x in np.linspace(-w/2+.5,w/2-.5,3):m.append(box((.38,.8,.035),(x,h*.55,-d/2-.025),'wood'))
    m.append(box((.8,1.6,.05),(0,1.05,-d/2-.04),'wood'));return m
save('house',house(4,3,2.4))
save('hall',house(8,5,3.5)+[at(m,(0,3.65,0)) for m in house(5,3,1.8)])
save('tree',[cyl(.18,3,(0,1.5,0),'wood')]+[ell((1.15,.7,1.0),(x,3+y,z),'pink') for x,y,z in [(-.7,0,0),(.7,0,0),(0,.4,.5),(0,.5,-.5),(0,1,0)]])
save('bamboo',[cyl(.065,4.1,(x,2.05,z),'leaf') for x,z in [(-.2,0),(.15,.17),(.2,-.2)]]+[ell((.55,.16,.32),(x,y,z),'leaf') for x,y,z in [(-.55,2.8,0),(.55,3.5,0),(0,4.1,.1)]])
save('wolf',[ell((.30,.36,.68),(0,.68,0),'roof'),ell((.25,.28,.30),(0,.84,-.65),'steel'),ell((.14,.11,.25),(0,.74,-.88),'roof')]+[ell((.09,.27,.10),(x,.3,z),'roof') for x in [-.2,.2] for z in [-.39,.39]]+[ell((.09,.21,.065),(x,1.10,-.65),'roof') for x in [-.14,.14]]+[ell((.11,.12,.4),(0,.80,.73),'steel')])
save('crystal',[ringmesh([(0,.17,.14),(.12,.2,.17),(.55,.15,.14),(.8,0.001,.001)],'jade',6)])
for f in sorted(P.glob('*.glb')):
    s=t.load(f,force='scene'); assert len(s.geometry)>0; print(f.name,sum(len(g.faces) for g in s.geometry.values()))
