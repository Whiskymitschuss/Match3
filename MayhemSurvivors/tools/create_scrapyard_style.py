"""Editable vector construction kit for the starter crew and scrapyard.
No external samples, raster filters or third-party assets. Shared ink and flat colours.
"""
from pathlib import Path
R=Path(__file__).resolve().parents[1]
O=R/'assets/style';O.mkdir(exist_ok=True)
INK='#171c2b';METAL='#657588';LIGHT='#a9b5bf';DARK='#344052';GOLD='#e7ae54';TEAL='#56d8ca'
def svg(name,body,w=360,h=360):
 (O/(name+'.svg')).write_text(f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}"><g stroke="{INK}" stroke-width="7" stroke-linejoin="round" stroke-linecap="round">{body}</g></svg>\n')
def path(d,c,stroke=None,sw=None):return f'<path d="{d}" fill="{c}"'+(f' stroke="{stroke}"' if stroke else '')+(f' stroke-width="{sw}"' if sw else '')+'/>'
def rect(x,y,w,h,c,rx=0):return f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{rx}" fill="{c}"/>'
def circle(x,y,r,c):return f'<circle cx="{x}" cy="{y}" r="{r}" fill="{c}"/>'
def line(d,c=INK,w=5):return path(d,'none',c,w)
# The bodies intentionally contain no hands or forearms. Socket centres remain compatible.
boots=path('M130 285 169 286 172 319 187 329 185 345H119L116 332Z',DARK)+path('M218 287 254 286 260 316 283 329 283 345H211L207 333Z',DARK)+line('M121 333H182M216 333H277',LIGHT,5)
legs=path('M143 209H251L263 289 218 301 201 253 181 298 133 288Z','#4a4b60')+path('M210 216 242 219 250 280 222 287 201 253Z',DARK,INK,3)+rect(131,263,42,30,METAL,5)+rect(221,266,37,29,METAL,5)
body=path('M154 125 194 117 237 123 263 143 249 210 214 227 144 211 135 145Z',DARK)+path('M163 129 197 152 221 127 236 139 218 196 161 196Z','#4d596d',INK,4)+path('M154 140 169 128 228 188 214 203Z',GOLD,INK,4)+rect(142,203,108,22,'#604536',5)+rect(185,201,30,26,LIGHT,3)+rect(188,207,16,13,DARK,1)
shoulders=circle(152,143,24,METAL)+path('M132 131 149 120 174 126 176 146 154 161 133 153Z',METAL)+circle(258,139,27,METAL)+path('M240 118 264 114 280 132 273 150 250 153 240 139Z',METAL)+line('M248 124 263 121 272 132',LIGHT,4)
neck=path('M181 100H217L220 131 198 144 177 128Z','#b87950')
head=path('M157 47 172 26 207 21 235 40 242 78 230 104 207 121 176 110 157 85Z','#d49a6d')+path('M216 43 232 47 237 77 221 101 204 108 202 86Z','#b87950',INK,3)
face=path('M158 77 175 85 194 79 211 84 232 73 233 100 217 121 195 130 171 116 159 99Z','#704332')+path('M165 94 185 102 208 95 221 99 209 115 189 117Z','#9a6140',INK,3)+line('M169 59 186 63M204 63 223 56',INK,7)+line('M172 70h11m25-1h12',TEAL,5)+line('M191 72 188 86 198 88',INK,3)+path('M169 28 178 17 197 14 210 21 213 31 200 27 184 35Z','#704332')
svg('bruiser',boots+legs+body+shoulders+neck+head+face)
# Sparky: sweeping red hair, light frame, teal utility accents; same ink and shading rules.
boots=path('M135 290 168 292 172 322 183 332V345H123L122 330Z',DARK)+path('M218 292 249 287 254 322 273 331V345H210L208 332Z',DARK)+line('M127 334h49m41 0h49',LIGHT,5)
legs=path('M153 207 235 208 250 290 215 301 197 251 174 300 139 293Z','#4a4b60')+path('M204 218 228 216 241 282 218 288 197 251Z',DARK,INK,3)+rect(142,264,31,25,METAL,4)+rect(217,264,29,25,METAL,4)+line('M145 312h24m47 0h32',TEAL,6)
body=path('M161 128 189 120 218 125 242 143 228 199 233 216 155 216 159 194 147 147Z',DARK)+path('M165 134 184 146 187 194 167 196 157 150Z','#58677b',INK,4)+path('M208 133 222 137 228 190 210 194Z','#58677b',INK,4)+line('M197 143v46',TEAL,7)+rect(153,205,83,19,'#7d5741',4)+rect(189,202,25,25,LIGHT,3)+rect(194,208,12,12,DARK,1)+rect(143,216,26,34,TEAL,4)+line('M149 224h13',LIGHT,4)
shoulders=circle(155,145,20,METAL)+circle(241,143,20,METAL)+line('M145 136 156 131 167 138M232 133 242 130 252 137',LIGHT,4)
neck=path('M181 104h33l3 25-18 17-22-17Z','#d59b76')
hair=path('M172 61 Q151 35 129 43 Q106 60 84 46 Q105 41 98 27 Q121 31 139 14 Q166 1 190 26 L208 32 211 51Z','#b73350')+path('M164 39 139 29 114 43 137 44 156 61Z','#ed5163',INK,3)
head=path('M163 48 Q177 29 205 33 Q232 35 237 61 L237 79 Q231 104 207 119 Q186 116 175 103 Q160 94 163 72Z','#edb38c')+path('M220 51 232 59 232 81 219 105 206 110 211 87Z','#d59b76',INK,3)
face=path('M174 76 Q183 69 192 76 Q184 86 175 81Z','#f4e9d8',INK,3)+circle(185,77,3,TEAL)+path('M206 75 Q216 67 225 73 Q218 83 208 80Z','#f4e9d8',INK,3)+circle(217,74,3,TEAL)+line('M176 66 190 69M208 68 223 62',INK,6)+line('M200 79 197 88 204 90M195 101l14-2',INK,3)+path('M168 86 179 82 184 91 173 95Z','#f0dfc0',INK,3)
fringe=path('M156 68 Q147 40 172 23 Q198 10 223 31 Q235 41 237 57 L218 50 209 40 Q195 61 178 61 L164 83Z','#d53956')+path('M166 43 178 31 205 29 216 35 193 42 180 54Z','#f36b70',INK,3)
goggles=path('M170 24 201 18 222 30 217 43 190 35 172 39Z',DARK)+path('M178 26 190 24 197 30 190 36 178 35Z',TEAL,INK,4)+path('M202 25 214 28 219 34 211 39 202 35Z',TEAL,INK,4)
svg('sparky',boots+legs+body+shoulders+neck+hair+head+face+fringe+goggles)
svg('glove',path('M17 29 25 17 55 15 73 24 82 48 76 72 58 83 29 79 15 64Z',DARK)+path('M24 28 56 24 70 33 71 52 27 57Z',METAL)+line('M29 36v12m14-15v12m14-13v12',GOLD,4)+path('M25 58 69 57 65 73 31 70Z','#ac7958',INK,4),96,96)
# Matching weapons fill the existing normalized square regions and keep grip positions.
svg('blaster',path('M32 84 55 59 173 58 218 80 222 125 201 146 122 141 98 188 70 182 74 139 38 130Z',DARK)+path('M49 70 170 70 195 84 194 119 48 118Z',METAL)+rect(160,78,56,48,DARK,7)+circle(207,102,22,INK)+circle(208,102,12,TEAL)+path('M61 79h42v24H61Z',TEAL,INK,4)+line('M120 78v28m16-28v28',LIGHT,4)+path('M93 142h22l-24 34-11-3Z',GOLD,INK,4),256,256)
svg('hammer',path('M110 101h29l-5 126-13 13-16-13Z','#725444')+line('M118 123v88',GOLD,6)+path('M54 25 179 22 207 46 199 102 174 119 62 111 42 91 43 45Z',METAL)+path('M54 25 74 43 72 92 62 111 42 91 43 45Z',DARK)+path('M179 22 180 93 174 119 199 102 207 46Z',DARK)+path('M82 42h78v49H82Z',GOLD,INK,5)+line('M92 54h57', '#f7d388',5)+line('M111 164h23m-23 21h23',INK,5),256,256)
# Three enemy silhouettes. Bodies and death sprites use the same complete vector.
for kind in ['grunt','runner','tank']:
 c={'grunt':'#83ae79','runner':'#d68460','tank':'#9785b0'}[kind]
 if kind=='grunt':
  b=path('M65 177 87 171 92 223 62 229 48 216Z',DARK)+path('M157 171 184 177 206 216 194 230 163 224Z',DARK)
  b+=path('M46 66 80 32 176 32 211 67 200 163 176 188 79 188 51 163Z',c)+path('M54 72 128 50 199 74 197 112 56 112Z',DARK)+circle(128,87,27,INK)+circle(128,87,16,'#e7d28d')+circle(133,83,5,'#fff0c1')+path('M82 138h95l-8 29H91Z',INK)+line('M101 142v19m25-19v19m25-19v19',LIGHT,6)+rect(31,111,30,49,METAL,8)+rect(196,111,30,49,METAL,8)
 elif kind=='runner':
  b=path('M91 164 110 181 68 224 38 221 34 209 66 196Z',DARK)+path('M150 177 167 161 187 201 222 205 220 225 180 227Z',DARK)
  b+=path('M66 49 116 26 160 42 194 85 175 156 126 183 85 161 57 101Z',c)+path('M116 26 160 42 194 85 175 156 142 154 161 91Z','#985c50',INK,4)+path('M63 84 92 63 170 73 174 103 83 110Z',DARK)+path('M85 81 107 77 113 91 88 96Z','#ffe297',INK,4)+path('M129 77 152 80 157 94 132 92Z','#ffe297',INK,4)+path('M91 127 149 125 131 148 105 149Z',INK)+path('M83 47 65 23 99 35 115 12 128 43Z',METAL)
 else:
  b=rect(46,189,63,45,DARK,8)+rect(150,189,65,45,DARK,8)+path('M29 79 56 46 98 32 166 32 207 49 233 83 221 184 191 210 66 210 33 183Z',c)+path('M44 88 84 68 175 68 215 90 196 177 66 177Z',DARK)+rect(77,32,104,57,METAL,9)+path('M93 50h72v24H93Z',INK)+line('M103 61h15m24 0h14',GOLD,6)+path('M58 111 97 94 163 94 201 113 184 181 128 203 71 181Z',METAL)+path('M104 117h48v52h-48Z',GOLD,INK,5)+path('M119 126h18v34h-18Z',DARK,INK,3)+rect(18,96,39,69,c,7)+rect(200,96,39,69,c,7)
 svg(kind,b,256,256)
# Full arena: world bounds stay unchanged; machinery stays beyond the playable inner deck.
b=rect(0,0,1536,1024,INK)+rect(28,26,1480,972,DARK,28)+rect(146,98,1244,828,'#4d5865',7)
# Sparse broad concrete slabs, deterministic and no stochastic grunge.
for x,y,w,h,c in [(160,112,413,255,'#515d68'),(582,112,414,255,'#4c5763'),(1004,112,371,255,'#53606c'),(160,376,413,282,'#4d5966'),(582,376,414,282,'#515d68'),(1004,376,371,282,'#4a5663'),(160,667,413,245,'#53606a'),(582,667,414,245,'#4b5762'),(1004,667,371,245,'#515d68')]:
 b+=f'<rect x="{x}" y="{y}" width="{w}" height="{h}" fill="{c}" stroke="#414c59" stroke-width="2"/>'
 b+=line(f'M{x+6} {y+h-6}h{w-12}','#616d76',2)
# Low-contrast seams and wear, intentionally large enough to survive a phone viewport.
for x,y in [(296,298),(1051,591),(744,736),(1210,246),(362,812)]:
 b+=line(f'M{x-27} {y-5}l19 8 11-5 17 10 23-5','#3e4856',3)
for y in [187,838]:
 b+=line(f'M199 {y}h76m12 0h21M1245 {y}h76m12 0h21','#7c8180',5)
# Repeatable girders, bolts and cable trenches at the edge.
for x in [125,1400]:
 b+=rect(x-9,86,20,852,INK,3)
 for y in range(110,920,88):b+=rect(x-9,y,20,54,METAL,3)+circle(x+1,y+13,3,LIGHT)+circle(x+1,y+41,3,LIGHT)
for y in [80,937]:
 b+=rect(120,y,1300,18,INK,3)
 for x in range(154,1390,92):b+=path(f'M{x} {y+3}h31l-11 12h-31Z',GOLD,INK,2)
# Two perimeter crusher modules with the same plates/bolts as the heavy fighter.
for x in [19,1420]:
 b+=rect(x,224,97,389,INK,10)+rect(x+9,236,79,360,DARK,6)
 for y in [253,404,541]:
  b+=path(f'M{x+15} {y}h64v47l-12 12h-40l-12-12Z',METAL)+line(f'M{x+28} {y+13}h37',LIGHT,4)
 b+=rect(x+31,309,35,79,GOLD,4)+line(f'M{x+38} 326v44m15-44v44',INK,6)
# Bottom conveyor silhouettes and top cable assemblies; no fake interactive floor machines.
for x in range(220,1350,185):
 b+=rect(x,951,150,51,DARK,6)+circle(x+30,977,16,METAL)+circle(x+119,977,16,METAL)+line(f'M{x+30} 977h89',INK,6)
for x in [300,786,1200]:
 b+=path(f'M{x} 37h180v27h-180Z',METAL)+rect(x+40,48,70,19,TEAL,3)
svg('scrapyard',b,1536,1024)
print('Created 9 shared-style vector assets.')
