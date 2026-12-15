"""Generate the printable five-page roster after running tests/rig_gallery.gd."""
from pathlib import Path
import json,re
from reportlab.pdfgen.canvas import Canvas
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from reportlab.lib.colors import HexColor

root=Path(__file__).resolve().parents[1]
pdfmetrics.registerFont(TTFont('Barlow',str(root/'assets/fonts/BarlowCondensed-Bold.ttf')))
heroes={h['id']:h for h in json.loads((root/'data/heroes.json').read_text())}
groups=[['sparky','bruiser','twinkle'],['steelfist','kicksy','shade'],['rook','cinder','volt'],['nyx','viper','echo'],['nova','frosty','rivet']]
names=dict(re.findall("'([a-z]+)':'([^']+)'",(root/'scripts/catalog.gd').read_text()))
out=root.parent/'Downloads/Mayhem-3D-Motion-Kader.pdf'
out.parent.mkdir(exist_ok=True)
c=Canvas(str(out),pagesize=(960,640))
c.setTitle('Mayhem Survivors 3D  /  Kämpfer 0.4')
c.setAuthor('RF Worlds')
def line(x,y,size,value,color='#FFFFFF'):
    c.setFont('Barlow',size)
    c.setFillColor(HexColor(color))
    c.drawString(x,y,value)
for i,ids in enumerate(groups):
    c.setFillColor(HexColor('#111C2B'))
    c.rect(0,0,960,640,fill=1,stroke=0)
    c.drawImage('/tmp/roster%d.jpg'%i,0,151,960,960*640/1440)
    line(38,600,22,'RF   /   MAYHEM SURVIVORS')
    line(375,602,14,'3D MOTION    /    0.4', '#91E2EB')
    line(871,602,16,'0%d   /   05'%(i+1),'#91E2EB')
    for j,key in enumerate(ids):
        h=heroes[key]
        x=38+j*306
        c.setFillColor(HexColor(h['color']))
        c.rect(x,129,46,4,fill=1,stroke=0)
        line(x,91,36,h['name'])
        line(x+210,97,16,'%d HP'%(20+h['hp']),'#B8CEDC')
        line(x,59,19,names[h['weapon']],h['color'])
        line(x,32,14,'SPEZIAL   /   '+h['skill'],'#C9D8E6')
    c.showPage()
c.save()
