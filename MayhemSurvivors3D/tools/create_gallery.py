"""Build labelled review sheets from real native Godot screenshots, not concept art."""
from pathlib import Path
import json
from PIL import Image,ImageDraw,ImageFont,ImageOps
R=Path(__file__).resolve().parents[1];D=Path('/tmp/mayhem-3d-content-gallery');O=R.parent/'Downloads';font=R/'assets/fonts/BarlowCondensed-Bold.ttf'
def sheet(items,hero):
 cols=5;cw=320;ch=382 if hero else 235;rows=(len(items)+cols-1)//cols
 image=Image.new('RGB',(cols*cw,rows*ch+100),'#121D28');draw=ImageDraw.Draw(image)
 draw.text((24,12),'MAYHEM SURVIVORS / '+('15 KÄMPFER' if hero else '10 WELTEN'),font=ImageFont.truetype(str(font),36),fill='#E9E9E1')
 draw.text((24,58),'Native Godot-Ansichten · 3D Content Beta 0.2 · Prozedurale Mesh-Modelle',font=ImageFont.truetype(str(font),21),fill='#97B9C1')
 for i,item in enumerate(items):
  path=D/('hero-'+item['id']+'.jpg' if hero else 'world-%02d.jpg'%i);frame=Image.open(path).convert('RGB')
  if hero:frame=frame.crop((100,100,620,690))
  tile=ImageOps.contain(frame,(cw-16,ch-48));x=(i%cols)*cw+(cw-tile.width)//2;y=100+(i//cols)*ch
  image.paste(tile,(x,y));draw.text(((i%cols)*cw+12,y+ch-40),item['name'],font=ImageFont.truetype(str(font),24),fill=item.get('color','#C7E4E6'))
 out=O/('MayhemSurvivors-3D-Beta-Kaempfer.jpg' if hero else 'MayhemSurvivors-3D-Beta-Arenen.jpg');image.save(out,quality=92);print(out.name,image.size)
 for_check=Image.open(out);for_check.verify()
sheet(json.loads((R/'data/heroes.json').read_text()),True);sheet(json.loads((R/'data/worlds.json').read_text()),False)
