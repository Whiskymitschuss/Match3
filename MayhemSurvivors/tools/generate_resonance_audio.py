"""Original RF Worlds resonance and supply cues. Standard library only."""
from pathlib import Path
import math, random, struct, wave
out=Path(__file__).resolve().parents[1]/'assets/audio'
for name,duration in [('resonance_fault',.45),('resonance_ion',.32),('supply_arrive',.65),('supply_claim',.48)]:
 rng=random.Random(380);frames=[];rate=22050
 for i in range(int(rate*duration)):
  t=i/rate;env=min(1,t/.008)*(1-t/duration)**2
  if name=='resonance_fault':v=.5*math.sin(2*math.pi*(110*t-65*t*t))+.18*rng.uniform(-1,1)*math.exp(-t*8)
  elif name=='resonance_ion':v=.3*math.sin(2*math.pi*(640*t+1400*t*t))+.12*math.sin(2*math.pi*1230*t)
  else:
   notes=[440,554.37,659.25,880] if name=='supply_arrive' else [659.25,880,1108.73,1318.51]
   freq=notes[min(3,int(t/(duration/4)))];v=.35*math.sin(2*math.pi*freq*t)+.09*math.sin(2*math.pi*freq*2*t)
  frames.append(struct.pack('<h',int(max(-.85,min(.85,v*env))*32767)))
 with wave.open(str(out/(name+'.wav')),'wb') as w:
  w.setparams((1,2,rate,0,'NONE','not compressed'));w.writeframes(b''.join(frames))
