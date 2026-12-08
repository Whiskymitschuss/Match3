"""Original short electromechanical blaster accent, no samples or third-party audio."""
from pathlib import Path
import math,random,struct,wave
rng=random.Random(8264);rate=44100;duration=.19;frames=[];smooth=0.0
for i in range(int(rate*duration)):
 t=i/rate;attack=min(1,t/.0015)
 raw=rng.uniform(-1,1);smooth=.85*smooth+.15*raw;high=raw-smooth
 snap=.24*high*math.exp(-t*100)
 body=.38*math.sin(2*math.pi*(145*t-110*t*t))*math.exp(-t*28)
 electric=.22*math.sin(2*math.pi*(720*t+950*.012*(1-math.exp(-t/.012))))*math.exp(-t*45)
 tail=min(1,max(0,(duration-t)/.018))
 value=(snap+body+electric)*attack*tail
 frames.append(struct.pack('<h',int(max(-.85,min(.85,value))*32767)))
path=Path(__file__).resolve().parents[1]/'assets/audio/sparky_blaster_fire.wav'
with wave.open(str(path),'wb') as f:f.setparams((1,2,rate,0,'NONE','not compressed'));f.writeframes(b''.join(frames))
