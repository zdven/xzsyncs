from pathlib import Path
import math, wave
import numpy as np

ROOT=Path(__file__).resolve().parents[1]/'assets'/'audio'
ROOT.mkdir(exist_ok=True)
RATE=22050

def save(name,a):
    a=np.clip(a,-.98,.98)
    with wave.open(str(ROOT/(name+'.wav')),'wb') as w:
        w.setnchannels(1);w.setsampwidth(2);w.setframerate(RATE)
        w.writeframes((a*32767).astype('<i2').tobytes())

def pluck(freq,duration):
    t=np.arange(int(RATE*duration))/RATE
    envelope=(1-np.exp(-t*100))*np.exp(-t*2.9)*np.minimum(1,(duration-t)*12)
    y=sum((1/n**1.55)*np.sin(2*np.pi*freq*n*t+.12*n*np.sin(t*2)) for n in range(1,6))
    return .19*envelope*y

def flute(freq,duration):
    t=np.arange(int(RATE*duration))/RATE
    phase=2*np.pi*freq*t+.8*np.sin(2*np.pi*4.6*t)
    env=np.minimum(1,t*4)*np.minimum(1,(duration-t)*4)
    return .075*env*(np.sin(phase)+.17*np.sin(2*phase)+.07*np.sin(3*phase))

def track(name,root,melody,tempo):
    step=60/tempo
    duration=len(melody)*step+2.5
    a=np.zeros(int(RATE*duration))
    def add(sig,start):
        i=int(start*RATE); n=min(len(sig),len(a)-i)
        if n>0:a[i:i+n]+=sig[:n]
    for i,degree in enumerate(melody):
        if degree is None:continue
        f=root*2**(degree/12)
        add(pluck(f,2.1),i*step)
        if i%4==0:
            add(flute(f/2,step*3.5),i*step)
            add(pluck(root/2,2.6),i*step)
    for offset,amp in [(.21,.12),(.43,.06)]:
        n=int(offset*RATE);a[n:]+=a[:-n].copy()*amp
    fade=int(RATE*.7);a[:fade]*=np.linspace(0,1,fade);a[-fade:]*=np.linspace(1,0,fade)
    save(name,a)

track('village',261.63,[0,2,4,None,7,9,7,4,2,0,None,2,4,7,4,None]*2,78)
track('valley',293.66,[0,None,7,9,12,9,None,7,4,2,4,None,2,0,2,None]*2,68)
track('ruins',220.0,[0,None,3,7,10,7,3,None,0,3,7,None,10,7,3,0]*2,60)
rng=np.random.default_rng(249);t=np.arange(int(RATE*.38))/RATE
noise=rng.normal(0,1,len(t));f=np.sin(2*np.pi*(370*t+900*t*t))
slash=(.18*noise+.13*f)*np.sin(np.pi*t/t[-1])**2*np.exp(-t*5)
save('slash',slash)
