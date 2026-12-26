"""Generate short, original court sounds. Mono PCM for Godot's spatial emitters."""
import math,wave,random,struct
from pathlib import Path
rng=random.Random(317)
rate=44100
base=Path(__file__).resolve().parent/'Godot/sfx'
for name,life in [('net',.49),('rim',.59),('bounce',.37)]:
    raw=[]
    last=smooth=0.
    for i in range(int(life*rate)):
        t=i/rate
        n=rng.uniform(-1,1)
        smooth=.69*smooth+.31*n
        h=smooth-last
        last=smooth
        if name=='net':
            v=(.42*smooth+.85*h)*math.exp(-((t-.128)/.108)**2)*(.7+.22*math.cos(t*152)+.08*math.sin(t*399))
        elif name=='rim':
            v=sum(w*math.sin(math.tau*t*f)*math.exp(-t*d) for f,w,d in [(186,.44,37),(563,.25,10),(934,.15,14),(1466,.07,13),(2475,.055,11)])+.41*n*math.exp(-140*t)
        else:
            v=.62*math.sin(math.tau*(113*t+.62*(1-math.exp(-63*t))))*math.exp(-23*t)+.23*math.sin(math.tau*222*t)*math.exp(-40*t)+.47*smooth*math.exp(-91*t)
        raw.append(v*min(t*1500,1,(life-t)*180))
    with wave.open(str(base/('court_'+name+'.wav')),'wb') as stream:
        stream.setparams((1,2,rate,0,'NONE','not compressed'))
        gain=26100/max(map(abs,raw))
        stream.writeframes(b''.join(struct.pack('<h',int(gain*v)) for v in raw))
