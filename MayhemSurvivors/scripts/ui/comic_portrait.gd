extends Control
# The website's reading order is different from the in-game unlock order.
const FACES=['bruiser','cinder','echo','frosty','kicksy','nova','nyx','rivet','rook','shade','sparky','steelfist','twinkle','viper','volt']
const SHEETS=[preload('res://assets/issue/heroes.webp'),preload('res://assets/issue/enemies.webp'),preload('res://assets/issue/bosses.webp')]
const INK=Color('#090914')
const GOLD=Color('#FFDC16')
var group=0
var cell=0
var accent=GOLD
var animate=false
var elapsed=0.0
static func source(sheet:int,tile:int) -> Rect2:
	var extent=Vector2(SHEETS[sheet].get_size())/Vector2(5,4 if sheet==1 else 3)
	return Rect2(Vector2(tile%5,tile/5)*extent,extent).grow(-3)
static func cut(r:Rect2,edge:float) -> PackedVector2Array:
	var p=r.position;var q=r.end
	return PackedVector2Array([p+Vector2(edge,0),Vector2(q.x,p.y),q-Vector2(0,edge),q-Vector2(edge,0),Vector2(p.x,q.y),p+Vector2(0,edge)])
static func paint(node:CanvasItem,sheet:int,tile:int,rect:Rect2,border:Color,zoom:float=1.0):
	var stroke=clampf(rect.size.x*.019,2.,7.)
	var edge=rect.size.x*.135
	var texture=SHEETS[sheet]
	var src=source(sheet,tile)
	var points=cut(rect,edge)
	var uv=PackedVector2Array()
	var factor=minf(src.size.x/rect.size.x,src.size.y/rect.size.y)/zoom
	for pt in points:uv.append((src.get_center()+(pt-rect.get_center())*factor)/texture.get_size())
	node.draw_colored_polygon(cut(rect.grow(stroke+2),edge),INK)
	node.draw_colored_polygon(points,Color.WHITE,uv,texture)
	points.append(points[0])
	node.draw_polyline(points,border,stroke,true)
static func mount(g:Node,parent:Node,rect:Rect2,sheet:int,tile:int,edge:Color=GOLD):
	var face=load('res://scripts/ui/comic_portrait.gd').new()
	face.name='ComicPortrait'
	face.mouse_filter=Control.MOUSE_FILTER_IGNORE
	face.group=sheet;face.cell=tile;face.accent=edge
	face.position=rect.position;face.size=rect.size
	face.animate=not g.saved.settings.get('reduced_motion',false) and g.saved.settings.quality!='LOW'
	parent.add_child(face)
	return face
func _ready():
	set_process(animate)
func _process(dt):
	elapsed+=dt
	queue_redraw()
	if elapsed>.45:set_process(false)
func _draw():
	var push=pow(maxf(0.,1.-elapsed/.45),3) if animate else 0.
	paint(self,group,cell,Rect2(Vector2.ZERO,size),accent,1.+push*.19)
