import argparse
import json
import shutil
import struct
from pathlib import Path

ROOT=Path(__file__).resolve().parents[1]
CHARACTERS={'hero','hero_female','disciple','rival','female_blue','female_red','elder'}
STATIC={'house','hall','sword','tree','tree_pine','tree_blossom','bamboo','crystal','karst_0','karst_1','karst_2','karst_far_0','karst_far_1','karst_far_2'}
ANIMATIONS={'idle','walk','run','jump','attack_1','attack_2','attack_3','meditate'}

def inspect(path,slot):
    b=path.read_bytes()
    if len(b)<20 or struct.unpack_from('<4sII',b)!=(b'glTF',2,len(b)):
        raise ValueError('Not a complete GLB 2.0 container')
    n,tag=struct.unpack_from('<II',b,12)
    if tag!=0x4E4F534A or 20+n>len(b): raise ValueError('Missing GLB JSON')
    d=json.loads(b[20:20+n])
    for item in d.get('buffers',[])+d.get('images',[]):
        if 'uri' in item and not item['uri'].startswith('data:'):
            raise ValueError('GLB contains an external resource')
    if not d.get('meshes'):raise ValueError('No mesh')
    tris=0; textured=0; skinned=0
    for mesh in d['meshes']:
        for prim in mesh['primitives']:
            a=prim['attributes']; mat=prim.get('material',-1)
            if 'POSITION' not in a or prim.get('mode',4)!=4:raise ValueError('Only triangle geometry supported')
            if 'NORMAL' not in a or 'TEXCOORD_0' not in a:raise ValueError('Normals and UVs required for all primitives')
            if 'JOINTS_0' in a and 'WEIGHTS_0' in a:skinned+=1
            if mat>=0 and 'baseColorTexture' in d['materials'][mat].get('pbrMetallicRoughness',{}):textured+=1
            count=d['accessors'][prim.get('indices',a['POSITION'])]['count'];tris+=count//3
    if not textured: raise ValueError('No base-color textures found')
    budget=90000 if slot in CHARACTERS else 160000
    if tris>budget:raise ValueError(f'{tris} triangles exceeds {budget}; retopologize first')
    if slot in CHARACTERS:
        if not d.get('skins') or not skinned:raise ValueError('No usable skinned geometry; rig and weight-paint first')
        names={a.get('name','') for a in d.get('animations',[])}
        if ANIMATIONS-names:raise ValueError(f'Missing animations: {sorted(ANIMATIONS-names)}')
    return {'slot':slot,'triangles':tris,'textured_primitives':textured,'skinned_primitives':skinned,'animations':[a.get('name','') for a in d.get('animations',[])], 'visual_review':'manual review still required'}

def main():
    p=argparse.ArgumentParser();p.add_argument('slot',choices=sorted(CHARACTERS|STATIC));p.add_argument('file',type=Path);p.add_argument('--apply',action='store_true');p.add_argument('--reviewed',action='store_true');args=p.parse_args()
    result=inspect(args.file,args.slot);print(json.dumps(result,indent=2))
    if args.apply:
        if not args.reviewed:raise SystemExit('Inspect front/side/back, scale, forward axis, material and animations in Blender or Godot first; then use --reviewed')
        destination=ROOT/'assets'/f'{args.slot}.glb';backup=ROOT/'asset_backups';backup.mkdir(exist_ok=True)
        old=backup/f'{args.slot}.glb'
        if destination.exists() and not old.exists():shutil.copy2(destination,old)
        tmp=destination.with_suffix('.glb.tmp');shutil.copy2(args.file,tmp);tmp.replace(destination)
        print('Imported; run Godot import, animation test and Android QA before release')
if __name__=='__main__':main()
