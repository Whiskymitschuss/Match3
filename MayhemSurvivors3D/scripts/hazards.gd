extends Node3D
var game:Node
var items:Array=[]
func _init(g:Node):game=g
func disc(at:Vector3,radius:float,damage:float,color:Color,life:float=.5):
	if items.size()>=16:return
	var node=game.fx.warning(radius,color);node.position=at+Vector3.UP*.11
	items.append({'type':'disc','node':node,'at':at,'radius':radius,'damage':damage,'age':0.0,'life':life,'hit':false})
func ring(at:Vector3,radius:float,damage:float,color:Color):
	if items.size()>=16:return
	var node=game.fx.warning(radius,color);node.position=at+Vector3.UP*.11
	node.material_override.set_shader_parameter('ring_only',true)
	items.append({'type':'ring','node':node,'at':at,'radius':radius,'damage':damage,'age':0.0,'life':1.2,'hit':false})
func lane(from:Vector3,to:Vector3,width:float,damage:float,color:Color):
	if items.size()>=16:return
	var node=game.fx.warning(width,color,from.distance_to(to));node.position=(from+to)*.5+Vector3.UP*.11;node.rotation.y=atan2(from.x-to.x,from.z-to.z)
	items.append({'type':'lane','node':node,'from':from,'to':to,'radius':width,'damage':damage,'age':0.0,'life':.45,'hit':false})
func update(dt:float):
	for i in range(items.size()-1,-1,-1):
		var h=items[i];h.age+=dt;var phase=clampf(h.age/h.life,0,1);h.node.material_override.set_shader_parameter('phase',phase);h.node.material_override.set_shader_parameter('opacity',1-phase*.7)
		var hit=false;var at:Vector3=game.hero.position;at.y=0
		if h.type=='disc':hit=at.distance_to(h.at)<h.radius+.3
		elif h.type=='ring':hit=absf(at.distance_to(h.at)-(.12+.83*phase)*h.radius)<.50
		else:hit=Geometry3D.get_closest_point_to_segment(at,h.from,h.to).distance_to(at)<h.radius+.3
		if hit and not h.hit:h.hit=true;game.hurt(h.damage)
		if h.age>=h.life:h.node.queue_free();items.remove_at(i)
func clear():
	for h in items:
		if is_instance_valid(h.node):h.node.queue_free()
	items.clear()
