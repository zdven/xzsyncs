import hashlib,json,struct,wave,re,ast
from pathlib import Path
import numpy as np
from PIL import Image

ROOT=Path(__file__).resolve().parents[1]

for p in ROOT.rglob('*.py'):
    ast.parse(p.read_text(),filename=str(p))
for p in (ROOT/'assets').rglob('*.png'):
    with Image.open(p) as image:
        image.verify()
for name in ('village','valley','ruins','slash'):
    p=ROOT/'assets'/'audio'/f'{name}.wav'
    with wave.open(str(p),'rb') as f:
        assert f.getnchannels()==1 and f.getsampwidth()==2 and f.getframerate()==22050
        duration=f.getnframes()/f.getframerate()
        samples=np.frombuffer(f.readframes(f.getnframes()),dtype='<i2')
        assert samples.size>4000 and np.max(np.abs(samples.astype(np.int32)))>1000
        print(f'{name}: {duration:.2f}s, peak {np.max(np.abs(samples.astype(np.int32)))}')
for p in ROOT.rglob('*.gd'):
    text=p.read_text();names=re.findall(r'^(?:static )?func (\w+)\(',text,re.M)
    assert len(names)==len(set(names)),(p,'duplicate function')
    stack=[]
    for lineno,line in enumerate(text.splitlines(),1):
        line=re.sub(r'"(?:\\.|[^"\\])*"|\'(?:\\.|[^\'\\])*\'','',line.split('#',1)[0])
        for char in line:
            if char in '([{':stack.append((char,lineno))
            elif char in ')]}':
                assert stack and stack[-1][0]=={')':'(',']':'[','}':'{'}[char],(p,lineno,char)
                stack.pop()
    assert not stack,(p,stack)
    lines=text.splitlines()
    for i,line in enumerate(lines[:-1]):
        if line.strip().endswith(':') and not line.lstrip().startswith('#'):
            following=next((x for x in lines[i+1:] if x.strip() and not x.lstrip().startswith('#')),None)
            assert following is not None and len(following)-len(following.lstrip('\t'))>len(line)-len(line.lstrip('\t')),(p,i+1,'empty block')
print('RELEASE_STATIC_OK; GDScript syntax and runtime must still be tested with Godot')
