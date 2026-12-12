"""Deterministic, feathered combat flipbooks. No source artwork or AI images.
16 frames per sheet; 256px radial masks and 256x64 directional masks.
"""
from pathlib import Path
import numpy as np
from PIL import Image
R=Path(__file__).resolve().parents[1]/'assets/vfx/waves';R.mkdir(parents=True,exist_ok=True)
def sheet(name,kind):
 size=256;h=64 if kind=='flow' else size
 yy,xx=np.mgrid[:h,:size];x=(xx+.5)/size*2-1;y=(yy+.5)/h*2-1
 radius=np.sqrt(x*x+y*y);angle=np.arctan2(y,x)
 atlas=Image.new('RGBA',(size*4,h*4))
 for frame in range(16):
  t=frame/15
  if kind=='flow':
   # Continuous rolling fronts along X; soft edges across the full real corridor.
   crest=(np.cos((x*.5+.5-t)*np.pi*4)+1)*.5
   cross=np.maximum(0,1-y*y)**1.6
   turbulence=.92+.08*np.sin(x*17+y*11-t*6.28)
   a=cross*(.16+.74*crest**2)*turbulence*np.sin(np.pi*(x*.5+.5))**.30
  else:
   p=.12+.83*t
   warped=radius+.012*np.sin(angle*7-t*9)+.008*np.sin(angle*13+t*6)
   crest=np.exp(-((warped-p)/(.085 if kind=='burst' else .13))**2)
   wake=np.exp(-((radius-p*.76)/.16)**2)*.22
   edge=np.clip((1-radius)/.065,0,1)
   a=(crest*.68+wake+.045)*edge
   if kind=='charge':a=(.055+.12*t+crest*.28+np.exp(-((radius-.95)/.055)**2)*.20)*edge
   if kind=='sector':
    spread=np.arccos(.45)
    taper=np.clip((spread-np.abs(angle))/.13,0,1)
    a*=taper
  rgba=np.zeros((h,size,4),dtype=np.uint8)
  rgba[:,:,:3]=255
  rgba[:,:,3]=(np.clip(a,0,.92)*255).astype(np.uint8)
  atlas.paste(Image.fromarray(rgba),(frame%4*size,frame//4*h))
 atlas.save(R/(name+'.png'),optimize=True)
for name,kind in [('charge','charge'),('shock','burst'),('cleave','sector'),('flow','flow')]:sheet(name,kind)
print('Wave texture budget: 13 MiB RGBA before compression, no mipmaps required.')
