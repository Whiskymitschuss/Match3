"""Ten original synthesized boss signatures; no external samples or dependencies."""
from pathlib import Path
import math,random,struct,wave
root=Path(__file__).resolve().parents[1]/'assets/audio'
names=['scrapyard','reactor','docks','foundry','gardens','frost','storm','crystal','carnival','void']
for index,name in enumerate(names):
 rng=random.Random(3500+index);rate=22050;duration=.48+index%3*.06;frames=[]
 for i in range(round(rate*duration)):
  t=i/rate;p=t/duration;envelope=min(1,t/.008)*(1-p)**2.1
  base=[85,150,62,48,210,410,120,560,270,42][index]
  tone=math.sin(2*math.pi*(base*t*(1-.38*p)+.5*math.sin(2*math.pi*(7+index)*t)))
  overtone=math.sin(2*math.pi*base*(1.5+index*.17)*t)*.22
  noise=(rng.random()*2-1)*([.42,.12,.35,.55,.12,.06,.5,.04,.16,.22][index])
  pulse=1 if index not in [1,6,8] else .55+.45*max(0,math.sin(t*(25+index*8)))
  sample=max(-1,min(1,(tone*.52+overtone+noise)*envelope*pulse*.65))
  frames.append(struct.pack('<h',round(sample*32767)))
 with wave.open(str(root/('boss_'+name+'.wav')),'wb') as out:out.setnchannels(1);out.setsampwidth(2);out.setframerate(rate);out.writeframes(b''.join(frames))
print('Generated ten original bounded boss sound cues')
