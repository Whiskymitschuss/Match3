"""RF Worlds authored vector compositions. Deterministic geometry, no downloaded imagery.
Run with Python's standard library. Floors share scale, line weights and value hierarchy.
"""
from pathlib import Path
import math, random, json
ROOT=Path(__file__).resolve().parents[1]
OUT=ROOT/'assets/environments/comic';OUT.mkdir(exist_ok=True)
PALETTES={
 'scrapyard':['#52615F','#60716B','#344643','#DCA861'],
 'reactor':['#405866','#506C78','#293F4C','#7CCBC6'],
 'docks':['#426473','#557684','#2A4856','#D5B57D'],
 'foundry':['#68564F','#7B685F','#493F3C','#D5A178'],
 'gardens':['#506A58','#637E67','#354E42','#B9CA91'],
 'frost':['#617D8E','#7893A0','#435C70','#B9DBDE'],
 'storm':['#4D6175','#60768A','#35485E','#9ABBCB'],
 'crystal':['#665D7D','#7A7190','#49435F','#C3ACD3'],
 'carnival':['#655D72','#7C7081','#474256','#D6A6BB'],
 'void':['#4D536C','#616B83','#343C58','#ACA8D3']}
class SVG:
 def __init__(self,w=2400,h=1600):
  self.parts=[f'<svg xmlns="http://www.w3.org/2000/svg" width="1200" height="800" viewBox="0 0 {w} {h}">']
 def rect(self,x,y,w,h,fill,stroke=None,sw=3,rx=0,opacity=1):
  self.parts.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{rx}" fill="{fill}" opacity="{opacity}"'+(f' stroke="{stroke}" stroke-width="{sw}"' if stroke else '')+'/>')
 def path(self,d,fill='none',stroke=None,sw=3,opacity=1):
  self.parts.append(f'<path d="{d}" fill="{fill}" opacity="{opacity}" stroke-linejoin="round" stroke-linecap="round"'+(f' stroke="{stroke}" stroke-width="{sw}"' if stroke else '')+'/>')
 def circle(self,x,y,r,fill,stroke=None,sw=3,opacity=1):
  self.parts.append(f'<circle cx="{x}" cy="{y}" r="{r}" fill="{fill}" opacity="{opacity}"'+(f' stroke="{stroke}" stroke-width="{sw}"' if stroke else '')+'/>')
 def save(self,path):path.write_text('\n'.join(self.parts+['</svg>'])+'\n')
def polygon(cx,cy,r,n=6,rotation=0):
 pts=[(cx+math.cos(i*math.tau/n+rotation)*r,cy+math.sin(i*math.tau/n+rotation)*r) for i in range(n)]
 return 'M '+' L '.join(f'{x:.1f} {y:.1f}' for x,y in pts)+' Z'
def bolt(s,x,y,c):
 s.circle(x,y,5,c);s.path(f'M{x-2} {y}h4',stroke='#233843',sw=2)
def hatch(s,x,y,w,h,base,ink,accent):
 s.rect(x,y,w,h,base,ink,4,12)
 for i in range(3):s.path(f'M{x+14} {y+16+i*12}h{w-28}',stroke=ink,sw=5)
 for a,b in [(x+8,y+8),(x+w-8,y+8),(x+8,y+h-8),(x+w-8,y+h-8)]:bolt(s,a,b,accent)
def emblem(s,id,cx,cy,r,c,opacity=.13):
 if id=='scrapyard':
  s.path(polygon(cx,cy,r,6,math.pi/6),stroke=c,sw=10,opacity=opacity)
  s.path(f'M{cx-r*.5} {cy+r*.35}v{-r*.7}l{r*.3} {r*.25} {r*.2} {-r*.4} {r*.2} {r*.4} {r*.3} {-r*.25}v{r*.7}Z',stroke=c,sw=12,opacity=opacity)
 elif id=='reactor':
  for i in range(3):
   a=i*math.tau/3;px=cx+math.cos(a)*r*.55;py=cy+math.sin(a)*r*.55
   s.circle(round(px,1),round(py,1),r*.28,'none',c,12,opacity)
  s.circle(cx,cy,r*.2,'none',c,10,opacity)
 elif id=='docks':
  s.circle(cx,cy-r*.6,r*.2,'none',c,10,opacity)
  s.path(f'M{cx} {cy-r*.4}v{r*1.1} M{cx-r*.6} {cy+r*.1}Q{cx} {cy+r*1.25} {cx+r*.6} {cy+r*.1} M{cx-r*.45} {cy-r*.05}h{r*.9}',stroke=c,sw=14,opacity=opacity)
 elif id=='foundry':
  s.path(f'M{cx} {cy-r}Q{cx+r*.15} {cy-r*.2} {cx+r*.5} {cy-r*.6}Q{cx+r*1.1} {cy+r*.6} {cx} {cy+r*.8}Q{cx-r} {cy+r*.5} {cx-r*.5} {cy-r*.4}Q{cx-r*.1} {cy} {cx} {cy-r}Z',stroke=c,sw=12,opacity=opacity)
 elif id=='gardens':
  for i in range(5):
   a=i*math.tau/5;s.circle(cx+math.cos(a)*r*.45,cy+math.sin(a)*r*.45,r*.33,'none',c,9,opacity)
  s.circle(cx,cy,r*.2,'none',c,9,opacity)
 elif id=='frost':
  for i in range(6):
   a=i*math.tau/6;x=cx+math.cos(a)*r;y=cy+math.sin(a)*r
   s.path(f'M{cx} {cy}L{x} {y}',stroke=c,sw=10,opacity=opacity)
 elif id=='storm':s.path(f'M{cx+r*.2} {cy-r}l{-r*.8} {r*1.1}h{r*.5}l{-r*.1} {r*.85} {r*.85} {-r*1.1}h{-r*.5}Z',stroke=c,sw=10,opacity=opacity)
 elif id=='crystal':s.path(f'M{cx} {cy-r}l{r*.7} {r*.7} {-r*.7} {r*1.3} {-r*.7} {-r*1.3}Z M{cx-r*.7} {cy-r*.3}h{r*1.4} M{cx} {cy-r}v{r*2}',stroke=c,sw=10,opacity=opacity)
 elif id=='carnival':
  points=[]
  for i in range(10):
   a=i*math.tau/10-math.pi/2;rr=r if i%2==0 else r*.45;points.append((cx+math.cos(a)*rr,cy+math.sin(a)*rr))
  s.path('M '+' L '.join(f'{x} {y}' for x,y in points)+' Z',stroke=c,sw=10,opacity=opacity)
 else:
  s.circle(cx,cy,r,'none',c,10,opacity);s.circle(cx+r*.18,cy-r*.08,r*.53,'none',c,10,opacity)

def surface(s,id,base,plate,ink,accent,rng):
 # Different material construction, not a single recoloured tile sheet.
 if id in ['scrapyard','gardens','frost','crystal']:
  step=165 if id=='gardens' else (260 if id in ['frost','crystal'] else 235)
  for row in range(-1,11):
   for col in range(-1,16):
    x=col*step+(row%2)*step*.45;y=row*step*.72
    if x>2350 or y>1550:continue
    j=lambda:rng.randint(-12,12)
    a=(x+8+j(),y+8+j());b=(x+step-9+j(),y+12+j());c=(x+step-2+j(),y+step*.72-12+j());d=(x+12+j(),y+step*.72-5+j())
    if id=='crystal':b=(b[0]-30,b[1]-20);d=(d[0]+20,d[1]+5)
    path=f'M{a[0]} {a[1]}L{b[0]} {b[1]} {c[0]} {c[1]} {d[0]} {d[1]}Z'
    s.parts.append('<g transform="translate(3 4)">');s.path(path,ink,opacity=.27);s.parts.append('</g>')
    s.path(path,plate,ink,3,.38 if (col+row)%3 else .58)
    s.path(f'M{d[0]+3} {d[1]-4}L{a[0]+3} {a[1]+3} {b[0]-6} {b[1]+3}',stroke=accent,sw=3,opacity=.16)
    if id=='gardens' and (row+col)%4==0:s.path(f'M{d[0]} {d[1]}q40 -14 70 -2',stroke=accent,sw=7,opacity=.26)
 elif id=='docks':
  for row in range(16):
   y=38+row*100
   for col in range(-1,6):
    x=50+col*490+(row%2)*245
    s.path(f'M{x} {y+5}h478v91h-478Z',ink,opacity=.35)
    s.path(f'M{x} {y}h478v91h-478Z',plate,ink,4,.55 if (row+col)%3 else .73)
    s.path(f'M{x+6} {y+5}h465 M{x+15} {y+30}q120 -7 240 1t190 3 M{x+45} {y+65}q130 9 260 0',stroke=accent,sw=2,opacity=.18)
    for bx in [x+14,x+463]:s.circle(bx,y+18,3,ink,opacity=.7);s.circle(bx,y+75,3,ink,opacity=.7)
 elif id=='foundry':
  for row in range(18):
   y=38+row*88
   for col in range(-1,15):
    x=38+col*175+(row%2)*87
    s.path(f'M{x+7} {y+9}h157l7 7v62h-164Z',ink,opacity=.35)
    s.path(f'M{x+5} {y+5}h157l7 7v62h-164Z',plate,ink,4,.58 if (col+row)%4 else .78)
    s.path(f'M{x+9} {y+10}h146',stroke=accent,sw=3,opacity=.2)
 elif id=='carnival':
  for row in range(-1,12):
   for col in range(-1,17):
    x=col*160+(row%2)*80;y=row*150
    s.path(f'M{x} {y}l80 -75 80 75 -80 75Z',plate if (row+col)%2 else base,ink,2,.5)
 elif id=='void':
  for row in range(-1,12):
   for col in range(-1,16):
    x=col*174+(row%2)*87;y=row*150
    s.path(polygon(x,y,95,6,math.pi/6),plate,ink,4,.42)
    s.path(f'M{x-80} {y-44}l80 -46 80 46',stroke=accent,sw=3,opacity=.12)
 else:
  for row in range(8):
   for col in range(11):
    x=42+col*215;y=43+row*194
    s.path(f'M{x+16} {y}h180l15 15v160l-15 15h-180l-15 -15V{y+15}Z',plate,ink,4,.45)
    s.path(f'M{x+17} {y+5}h172l12 12 M{x+5} {y+20}v146',stroke=accent,sw=3,opacity=.18)
    s.path(f'M{x+16} {y+185}h174l15 -15',stroke=ink,sw=6,opacity=.3)
    if (col+row)%3==0:
     for bx,by in [(x+20,y+20),(x+181,y+170)]:bolt(s,bx,by,ink)
 # Broad cel-shaded wear patches. Sparse lines, never photographic noise.
 for x,y in [(420,400),(1770,300),(510,1120),(1830,1200)]:
  s.path(f'M{x-110} {y-45}l125 -34 150 54 -50 70 -170 4Z',ink,opacity=.055)
 s.parts.append('<defs><radialGradient id="floor_light" cx=".5" cy=".48" r=".7"><stop offset=".25" stop-color="#0F2232" stop-opacity="0"/><stop offset="1" stop-color="#0F2232" stop-opacity=".24"/></radialGradient></defs>')
 s.rect(32,32,2336,1536,'url(#floor_light)',rx=36)

def arena(id,index):
 base,plate,ink,accent=PALETTES[id];s=SVG();rng=random.Random(3300+index)
 s.rect(0,0,2400,1600,ink);s.rect(32,32,2336,1536,base,ink,8,36)
 surface(s,id,base,plate,ink,accent,rng)
 # A broad walking spine connects four entrances. It is paint, not a mechanic or wall.
 s.path('M1080 36H1320V1564H1080Z',base,opacity=.16 if id not in ['reactor','storm'] else .35)
 s.path('M1080 60V1540 M1320 60V1540',stroke=accent,sw=3,opacity=.10)
 for x in [128,2272]:
  for y in [240,800,1360]:
   s.rect(x-10,y-68,20,136,ink,ink,2,7);s.rect(x-4,y-50,8,100,accent,rx=3,opacity=.8)
 # Deliberately placed infrastructure, all flat floor drawings.
 for x,y in [(230,220),(1930,220),(230,1270),(1930,1270)]:hatch(s,x,y,230,90,base,ink,accent)
 for x,y in [(700,420),(1590,1110)]:
  s.path(f'M{x} {y}h110v70H{x}Z M{x+8} {y+8}h94v54h-94Z',stroke=ink,sw=3,opacity=.5)
  for k in range(4):s.path(f'M{x+20+k*22} {y+20}v30',stroke=ink,sw=4,opacity=.4)
 # Each location has its own low-contrast painted motif and infrastructure language.
 emblem(s,id,1200,800,160,accent,.11)
 if id=='scrapyard':
  for x,y,a in [(520,360,.2),(1710,280,-.2),(370,1120,-.15),(1770,1210,.3)]:
   s.parts.append(f'<g transform="translate({x} {y}) rotate({a*50})">');s.path('M0 0h180v16H0Z M0 36h180v16H0Z',ink,opacity=.34);s.parts.append('</g>')
  for x,y in [(540,1220),(1790,410)]:s.path(f'M{x} {y}l34 -14 19 15 46 -5 M{x+34} {y-14}l-7 -26',stroke=ink,sw=3,opacity=.4)
 elif id=='reactor':
  for y in [300,1280]:s.path(f'M440 {y}h310v80h210 M1960 {y}h-310v80h-210',stroke=accent,sw=7,opacity=.25)
  for x in [460,1940]:
   for y in [450,1150]:s.circle(x,y,42,base,ink,5);s.circle(x,y,25,'none',accent,4,.55)
 elif id=='docks':
  s.rect(0,0,30,1600,'#284A59');s.rect(2370,0,30,1600,'#284A59')
  for x in [490,1650]:
   s.path(f'M{x} 120v360h130 M{x+80} 1480v-360h130',stroke=ink,sw=14,opacity=.45)
  for x in [560,1840]:s.circle(x,800,62,'none',ink,5,.4);s.circle(x,800,42,'none',accent,3,.22)
 elif id=='foundry':
  for x in [460,1870]:
   for y in [460,1070]:
    s.rect(x,y,70,100,ink,rx=10)
    for k in range(4):s.rect(x+12,y+12+k*20,46,8,accent,rx=3,opacity=.38)
  for y in [560,1030]:s.path(f'M210 {y}h400 M1790 {y}h400',stroke=ink,sw=18,opacity=.5)
 elif id=='gardens':
  for x,y in [(170,450),(2070,1040),(490,1310),(1770,150)]:
   for k in range(4):s.path(f'M{x+k*24} {y+50}q-24 -34 0 -60q26 30 0 60Z',accent,opacity=.24)
  s.path('M170 150Q390 50 530 180 M2110 1420Q1900 1550 1770 1400',stroke=ink,sw=7,opacity=.4)
 elif id=='frost':
  for x,y in [(520,410),(1810,360),(430,1160),(1830,1190)]:
   s.path(f'M{x} {y}l80 -30 65 45 110 -20 M{x+80} {y-30}l10 -50 M{x+145} {y+15}l-10 40',stroke=accent,sw=3,opacity=.36)
 elif id=='storm':
  for x,y in [(520,360),(1790,1180)]:
   for k in range(3):s.path(f'M{x+k*55} {y}l38 25 -38 25',stroke=accent,sw=7,opacity=.24)
 elif id=='crystal':
  for x,y in [(530,400),(1830,1170),(470,1210),(1840,390)]:emblem(s,id,x,y,48,accent,.35)
 elif id=='carnival':
  for x,y in [(470,340),(1890,1230),(440,1240),(1880,340)]:emblem(s,id,x,y,44,accent,.28)
  for y in [180,1420]:
   for x in range(650,1780,120):s.path(f'M{x} {y}h50l16 20 -16 20h-50l16 -20Z',accent,opacity=.2)
 else:
  for x,y in [(470,390),(1880,1200)]:
   s.path(polygon(x,y,88,6,math.pi/6),stroke=accent,sw=4,opacity=.3)
   s.circle(x,y,50,'none',accent,3,.25)
 # Edge wear is sparse and confined to the perimeter, away from pickups and action.
 for i in range(24):
  x=rng.randrange(110,2290);y=rng.choice([rng.randrange(90,165),rng.randrange(1430,1510)])
  s.path(f'M{x} {y}l{rng.randrange(8,24)} -3',stroke=accent,sw=3,opacity=.22)
 # Strong boundary and entrance notches. No fake obstacle in the playable centre.
 s.rect(20,20,2360,1560,'none',ink,10,28)
 for x,y,w,h in [(1080,16,240,18),(1080,1566,240,18),(16,710,18,180),(2366,710,18,180)]:s.rect(x,y,w,h,accent,rx=4,opacity=.7)
 s.save(OUT/(id+'.svg'))
for index,id in enumerate(PALETTES):arena(id,index)
# A new menu location: the crew's workshop. Deliberate perspective, no busy battle collage.
s=SVG(1920,1080);s.parts[0]='<svg xmlns="http://www.w3.org/2000/svg" width="1920" height="1080" viewBox="0 0 1920 1080">'
s.parts.append('<defs><linearGradient id="wall" x2="0.8" y2="1"><stop stop-color="#182733"/><stop offset="1" stop-color="#304957"/></linearGradient><linearGradient id="lamp" x2="1" y2="0"><stop stop-color="#72D6CF" stop-opacity=".16"/><stop offset="1" stop-color="#72D6CF" stop-opacity="0"/></linearGradient></defs>')
s.rect(0,0,1920,1080,'url(#wall)')
for x in [-140,500,1140,1780]:
 s.path(f'M{x} 0h110l-240 790h-110Z','#11222E','#0C1924',5)
 s.path(f'M{x+90} 0l-230 775',stroke='#456370',sw=5)
s.path('M0 760L950 615l970 145v320H0Z','#243A45','#0F202B',6)
for x in [-700,-200,300,800,1300,1800,2300,2800]:s.path(f'M950 615L{x} 1080',stroke='#49606A',sw=3,opacity=.5)
for y in [720,850,1030]:s.path(f'M0 {y}h1920',stroke='#4E626A',sw=3,opacity=.45)
s.rect(1075,145,720,655,'#1A303E','#0C1C28',14,14)
s.rect(1100,171,670,600,'#263F4C','#536B76',3,9)
for y in range(220,750,75):s.path(f'M1115 {y}h640',stroke='#172C39',sw=11)
s.path('M1170 200h-45v540h45 M1700 200h45v540h-45',stroke='#78C9C9',sw=6,opacity=.7)
s.path('M1405 350l35 50 35 -50 35 50 35 -50v110h-140Z','#4C6773',opacity=.6)
s.path('M1395 485h160',stroke='#4C6773',sw=9,opacity=.6)
s.rect(390,90,430,18,'#EDAC67',rx=5)
s.path('M390 108H820L970 800H130Z','url(#lamp)',opacity=.55)
for x,y in [(280,850),(1470,830)]:
 s.path(f'M{x} {y}h180v140h-180Z','#294550','#102631',7)
 s.path(f'M{x+15} {y+15}h150v110h-150Z',stroke='#63838A',sw=3)
 s.path(f'M{x+30} {y+40}l120 60 M{x+30} {y+100}l120 -60',stroke='#102631',sw=8)
for x in [80,1820]:
 for y in [280,460,640]:s.rect(x,y,12,100,'#7AB5B9',rx=4,opacity=.48)
s.path('M0 1010l620 -80 M1920 1010l-620 -80',stroke='#D39A5F',sw=16,opacity=.6)
s.save(ROOT/'assets/branding/crew_workshop.svg')
s=SVG(1920,1080);s.parts[0]='<svg xmlns="http://www.w3.org/2000/svg" width="1920" height="1080" viewBox="0 0 1920 1080">'
for sign,x in [(1,0),(-1,1920)]:
 s.path(f'M{x} 0h{sign*180}l{-sign*110} 100v980h{-sign*70}Z','#0B1B27')
 s.path(f'M{x+sign*30} 0q{sign*190} 170 {sign*30} 360',stroke='#0A1520',sw=24)
 s.path(f'M{x+sign*34} 0q{sign*184} 170 {sign*28} 360',stroke='#304E5D',sw=5)
s.save(ROOT/'assets/branding/workshop_frame.svg')
(ROOT/'data/presentation/art_direction.json').write_text(json.dumps(PALETTES,indent=2)+'\n')
print('10 original arena SVGs and layered crew workshop generated')
