import json,re,struct
from pathlib import Path
root=Path(__file__).resolve().parents[1]
errors=[]
for p in root.rglob('*'):
    if p.suffix in {'.gd','.tscn','.godot'}:
        for rel in re.findall(r'res://[^"\s]+',p.read_text()):
            if not (root/rel[6:]).is_file(): errors.append(f'{p.name}: {rel}')
for p in sorted((root/'assets').glob('*.glb')):
    b=p.read_bytes(); magic,version,length=struct.unpack_from('<4sII',b)
    assert (magic,version,length)==(b'glTF',2,len(b)),p
    chunk_length,chunk_type=struct.unpack_from('<II',b,12)
    assert chunk_type==0x4E4F534A,p
    d=json.loads(b[20:20+chunk_length]); assert d['meshes'] and d['accessors'],p
    for mesh in d['meshes']:
        for primitive in mesh['primitives']:
            assert 'POSITION' in primitive['attributes'],p
    print(f'{p.name}: {len(d["meshes"])} meshes, {len(b)} bytes')
required={'arm','bamboo','crystal','disciple','elder','female_blue','female_red','hall','hero','hero_female','house','leg','rival','sword','tree','wolf','karst_0','karst_1','karst_2','karst_far_0','karst_far_1','karst_far_2','tree_pine','tree_blossom'}
assert required <= {p.stem for p in (root/'assets').glob('*.glb')}
for name in ('limestone','meadow','paving'):
    for kind in ('albedo','normal','roughness'):
        p=root/'assets'/'textures'/f'{name}_{kind}.png'
        assert p.is_file() and p.read_bytes()[:8]==b'\x89PNG\r\n\x1a\n',p
assert not errors,errors
print('STATIC_VALIDATION_OK; engine execution not included')
