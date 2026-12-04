"""Original RF Worlds trailer score. Procedural composition + studio-owned game cues."""
from pathlib import Path
import numpy as np,wave,json
root=Path(__file__).resolve().parents[2];out=Path(__file__).resolve().parent
rate=44100;length=28;n=int(rate*length);mix=np.zeros((n,2));rng=np.random.default_rng(370014)
def add(at,signal,gain=1,pan=0):
 start=int(at*rate);count=min(len(signal),n-start)
 if start<0 or count<=0:return
 signal=np.asarray(signal)[:count]*gain
 if signal.ndim==1:signal=np.column_stack([signal*(1-pan*.4),signal*(1+pan*.4)])
 mix[start:start+count]+=signal

def cue(at,name,gain):
 p=root/'assets/audio'/ (name+'.wav')
 if not p.exists():return
 with wave.open(str(p),'rb') as w:
  a=np.frombuffer(w.readframes(w.getnframes()),dtype='<i2').astype(float)/32768;a=a.reshape(-1,w.getnchannels()).mean(axis=1)
  t=np.arange(round(len(a)*rate/w.getframerate()))*w.getframerate()/rate;a=np.interp(t,np.arange(len(a)),a)
 add(at,a,gain)
# Short sub pressure and metallic riser for the RF Worlds sting.
t=np.arange(int(1.6*rate))/rate
add(0,np.sin(2*np.pi*(44*t+5*t*t))*np.exp(-t*1.6),.32)
noise=rng.normal(0,1,len(t));add(.05,np.diff(noise,prepend=0)*np.linspace(0,.13,len(t))**2,.3)
beat=60/144
notes=[73.416,73.416,87.307,73.416,73.416,77.782,65.406,73.416]
for i in range(53):
 at=1.6+i*beat
 if at>=23.5:break
 t=np.arange(int(.33*rate))/rate
 # Saturated original bass riff, with a quiet sub octave.
 f=notes[(i//2)%len(notes)];phase=f*t
 bass=np.sin(2*np.pi*phase)+.35*np.sin(2*np.pi*phase*2)+.18*np.sin(2*np.pi*phase*3)
 env=np.minimum(1,t/.005)*np.exp(-t*6)
 add(at,np.tanh(bass*2)*env,.115,-.15);add(at,np.sin(2*np.pi*f*.5*t)*env,.13)
 # Kick pitch drops logarithmically; snare on the backbeat.
 k=np.arange(int(.19*rate))/rate;freq=43+115*np.exp(-k*42);kick=np.sin(2*np.pi*np.cumsum(freq)/rate)*np.exp(-k*24)
 add(at,np.tanh(kick*1.7),.38)
 if i%2:
  t=np.arange(int(.16*rate))/rate;noise=rng.normal(0,1,len(t));snare=(noise*.45+np.sin(2*np.pi*185*t)*.4)*np.exp(-t*24)
  add(at,snare,.27,.12);add(at+.075,snare,.05,-.2)
 for sub in range(2 if at<17 else 4):
  off=sub*beat/(2 if at<17 else 4);t=np.arange(int(.033*rate))/rate
  hat=rng.normal(0,1,len(t));hat=np.diff(hat,prepend=0)*np.exp(-t*125)
  add(at+off,hat,.035,(-.5 if sub%2 else .5))
# Hard editorial accents follow actual scene changes, not repeated strobe flashes.
for at,name,gain in [(1.6,'blaster_fire',.32),(5,'signature_blast',.48),(9,'hammer_slam',.58),(13,'axel_warning',.42),(13.06,'hammer_slam',.48),(17,'boss_scrapyard',.5),(21,'crit_punch',.52),(23.5,'signature_blast',.65),(23.5,'hammer_slam',.5)]:cue(at,name,gain)
# Final logo: a decaying chord and sub hit, leaving breathing room for the title.
t=np.arange(int(4.5*rate))/rate
chord=sum(np.sin(2*np.pi*f*t) for f in [36.708,73.416,110.0,146.832]);add(23.5,np.tanh(chord*.8)*np.exp(-t*1.1),.2)
# Replayed game events retain their recorded edit times; keep music in front of XP ticks.
p=out/'capture_events.json'
if p.exists():
 last={}
 for e in json.loads(p.read_text()):
  at=e['time'];name=e['cue']
  if at-last.get(name,-9)<(.16 if name=='blaster_fire' else .23):continue
  last[name]=at;cue(at,name,.20 if name=='blaster_fire' else .13)
# Gentle bus saturation, short start/end fades, preserved stereo headroom.
mix=np.tanh(mix*1.2);mix*=min(1,.84/np.max(np.abs(mix)))
fade=int(.02*rate);mix[:fade]*=np.linspace(0,1,fade)[:,None]
fade=int(.55*rate);mix[-fade:]*=np.linspace(1,0,fade)[:,None]
with wave.open(str(out/'score.wav'),'wb') as w:w.setparams((2,2,rate,n,'NONE','not compressed'));w.writeframes((mix*32767).astype('<i2').tobytes())
print('Original score: 28 s, 144 BPM, stereo 44.1 kHz; own synthesis and RF Worlds game cues')
