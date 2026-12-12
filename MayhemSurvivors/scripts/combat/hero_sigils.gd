extends RefCounted
const Ink=preload('res://scripts/combat/attack_art.gd')
# Activation accents follow each power's material and motion, never an enlarged icon.
static func draw(g:Node,e:Dictionary,t:float,alpha:float):
	var c=Color(e.color,alpha);var at:Vector2=e.pos;var r:float=e.radius
	var motion=Ink.phase(g,t)
	match e.hero:
		'bruiser':
			for i in range(7):
				var d=Vector2.from_angle(i*TAU/7+.13);var reach=r*(.25+.9*t)
				var points=PackedVector2Array([at+d*20,at+d*reach*.55+d.orthogonal()*11,at+d*reach,at+d*reach*1.2+d.orthogonal()*8])
				g.draw_polyline(points,Color(c,alpha*.25),7,true);g.draw_polyline(points,c,2,true)
		'sparky','volt':
			for i in range(3 if e.hero=='sparky' else 5):
				var a=i*TAU/(3 if e.hero=='sparky' else 5)+motion*2
				var points=PackedVector2Array()
				for j in range(9):points.append(at+Vector2.from_angle(a+j*.16)*(22+j*8+t*35))
				g.draw_polyline(points,Color(c,alpha*.2),8,true);g.draw_polyline(points,c,2,true)
		'kicksy','cinder':
			for i in range(6):
				var d=Vector2.from_angle(i*TAU/6+.4)
				var pos=at+d*r*(.2+.65*t)-Vector2(0,sin(t*PI)*32)
				g.draw_circle(pos,9*(1-t)+2,Color(c,alpha*.2))
				g.draw_line(pos-d*18*(1-t),pos,c,4,true)
		'shade','nyx':
			for i in range(3):
				var start=at+Vector2(-r*.7,-26+i*26)
				g.draw_line(start+Vector2(t*r*.8,0),start+Vector2(r*(.8+t),-20),Color(c,alpha*.4),5-i,true)
		'twinkle':
			for i in range(7):
				var pos=at+Vector2.from_angle(i*TAU/7+motion*3)*r*(.2+.65*t)-Vector2(0,t*35)
				var size=5+i%3*3
				g.draw_arc(pos,size,0,TAU,16,Color(c,alpha*.45),2,true)
				g.draw_arc(pos-Vector2(1,1),size*.65,PI,PI*1.5,8,Color(1,1,1,alpha*.7),2,true)
		'steelfist','rivet':
			for side in [-1,1]:
				for i in range(3):
					var pos=at+Vector2(side*(35+i*17),-12-t*85-i*10)
					g.draw_circle(pos,8+t*16,Color(c,alpha*.12))
					g.draw_arc(pos,8+t*16,PI,TAU,12,Color(c,alpha*.4),2,true)
		'frosty':
			for i in range(6):
				var d=Vector2.from_angle(i*TAU/6);var tip=at+d*r*(.2+.8*t)
				g.draw_colored_polygon(PackedVector2Array([tip+d*18,tip+d.orthogonal()*6,tip-d*20,tip-d.orthogonal()*6]),Color(c,alpha*.6))
		'rook':
			for i in range(6):
				var angle=i*TAU/6
				g.draw_arc(at,r*(.5+.2*t),angle+.06,angle+TAU/6-.06,8,Color(c,alpha*.65),4,true)
		'viper':
			for i in range(5):
				var pos=at+Vector2.from_angle(i*TAU/5+motion)*r*(.25+.55*t)
				g.draw_circle(pos,15+t*16,Color(c,alpha*.09));g.draw_arc(pos,10+t*12,PI*.8,PI*1.7,12,Color(c,alpha*.4),2,true)
		'echo':
			for i in range(3):g.draw_arc(at,r*(.25+.65*fmod(t+i*.22,1.0)),-.8,.8,24,Color(c,alpha*.65),4-i,true)
		'nova':
			for i in range(8):
				var d=Vector2.from_angle(i*TAU/8)
				g.draw_line(at+d*r*(.2+t*.4),at+d*r*(.4+t*.6),Color(c,alpha*.65),2,true)
