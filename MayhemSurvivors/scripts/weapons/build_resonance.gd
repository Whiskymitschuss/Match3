extends RefCounted
# Secondary hits never enter the primary-hit hook. No combat RNG is consumed here.
var ref:WeakRef
var game:Node2D:
	get:return ref.get_ref()
var charges:Dictionary={}
var cooldowns:Dictionary={}
var fields:Array=[]
const RECIPES={
 'faultline':{'weapon':'hammer','spec':'quake','item':'grip','name':'BRUCHLINIE','color':'#FFAF43','hits':3,'description':'Jeder dritte Hammertreffer schickt drei versetzte Bodeneruptionen nach vorn. Je 45 % Trefferschaden; 1,2 s Auslösepause.'},
 'ion_jump':{'weapon':'blaster','spec':'piercer','item':'battery','name':'IONENSPRUNG','color':'#77F5FF','hits':4,'description':'Jeder vierte Blastertreffer lässt Strom auf bis zu zwei andere Gegner überspringen. Je 35 % Trefferschaden; 0,9 s Auslösepause.'}
}
func _init(g:Node2D):ref=weakref(g)
func clear():charges.clear();cooldowns.clear();fields.clear()
func live() -> bool:return game.state==game.State.COMBAT and game.united.enabled and game.run_mode!='tutorial'
func ready(id:String) -> bool:
	var d=RECIPES[id]
	if not game.united.enabled or game.run_mode=='tutorial' or not game.run_items.owned.has(d.item):return false
	for w in game.weapons:
		if w.id==d.weapon and w.level==5 and w.get('spec','')==d.spec:return true
	return false
func for_weapon(weapon:String) -> String:
	for id in RECIPES:
		if RECIPES[id].weapon==weapon and ready(id):return id
	return ''
func after_hit(e:Dictionary,weapon:String,power:float):
	if not live():return
	var id=for_weapon(weapon)
	if id=='' or float(cooldowns.get(id,0))>0:return
	var d=RECIPES[id]
	charges[id]=int(charges.get(id,0))+1
	if charges[id]<d.hits:return
	charges[id]=0;cooldowns[id]=1.2 if id=='faultline' else .9
	game.recap.proc()
	var at:Vector2=e.pos
	if id=='faultline':
		var direction:Vector2=game.player.position.direction_to(at)
		if direction.length_squared()<.01:direction=Vector2(game.facing,0)
		for i in range(3):
			fields.append({'pos':(at+direction*(55+i*92)).clamp(Vector2(50,50),Vector2(2350,1550)),'age':0.0,'warm':.18+i*.16,'resolved':false,'power':power*.45,'radius':66.0})
		game.sound('resonance_fault')
	else:
		var origin=at;var hit:Array=[e]
		game.sound('resonance_ion')
		for i in range(2):
			var choice:Dictionary={};var distance=260.0
			for other in game.enemies:
				if other.hp<=0 or hit.has(other):continue
				var gap:float=origin.distance_to(other.pos)
				if gap<distance:choice=other;distance=gap
			if choice.is_empty():break
			hit.append(choice);game.combat_visuals.beam(origin,choice.pos);origin=choice.pos
			game.damage_enemy(choice,power*.35,'resonance')
			if not live():return
func update(dt:float):
	if not live():return
	for id in cooldowns:cooldowns[id]=maxf(0,float(cooldowns[id])-dt)
	for f in fields.duplicate():
		if not fields.has(f):continue
		f.age+=dt
		if not f.resolved and f.age>=f.warm:
			f.resolved=true
			game.vfx.ground_impact(f.pos,f.radius,Color(RECIPES.faultline.color))
			for e in game.enemies.duplicate():
				if e.pos.distance_to(f.pos)<=f.radius+e.radius:game.damage_enemy(e,f.power,'resonance')
				if not live():return
		if f.age>=f.warm+.35:fields.erase(f)
func progress(id:String) -> String:
	var d=RECIPES[id];var w:Dictionary={}
	for value in game.weapons:
		if value.id==d.weapon:w=value
	var level=int(w.get('level',0));var chosen=w.get('spec','')
	return '%s %d/5 → %s %s
%s %s' % [game.weapon_data[d.weapon].name,level,game.Specs.all()[d.spec].name,'✓' if chosen==d.spec else ('(anderer Pfad)' if chosen!='' else ''),game.run_items.data[d.item].name,'✓' if game.run_items.owned.has(d.item) else '(fehlt)']
func show(back:Callable):
	if game.state not in [game.State.SHOP,game.State.PAUSED]:return
	game.backdrop('BUILD-RESONANZEN','Waffe entwickeln + passenden Gegenstand sammeln / Nur in diesem Run')
	var i=0
	for id in RECIPES:
		var d=RECIPES[id];var x=110+i*865;i+=1
		game.UISkin.panel(game,Rect2(x,250,810,620),Color(d.color))
		game.UISkin.image(game,game.Specs.icon(d.spec),Rect2(x+35,285,130,130))
		game.UISkin.image(game,game.run_items.icon(d.item),Rect2(x+190,300,95,95))
		label(d.name,Vector2(x+325,300),440,40,Color(d.color))
		label('AKTIV' if ready(id) else 'REZEPT',Vector2(x+325,365),440,24,game.TEAL if ready(id) else game.GOLD)
		label(progress(id),Vector2(x+35,465),740,29,Color.WHITE)
		label(d.description,Vector2(x+35,625),740,28,Color('#C9C6D9'))
	game.button('ZURÜCK',Vector2(110,930),Vector2(600,95),func():game.queue_ui_action(back))
	label('Kostenlos aktiv, sobald beide Teile zusammenpassen. Andere Entwicklungspfade bleiben spielbar.',Vector2(760,935),1030,25,game.TEAL)
func label(value:String,at:Vector2,width:float,size:int,color:Color):
	var node=game.label_at(value,at,size,color);node.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;node.set_deferred('size',Vector2(width,180))
func draw_weapon(weapon:String):
	var id=for_weapon(weapon)
	if id=='':return
	var color=Color(RECIPES[id].color)
	# This runs inside the existing held-weapon transform: no duplicate hands/weapons.
	if id=='faultline':
		game.draw_polyline(PackedVector2Array([Vector2(54,-29),Vector2(67,-22),Vector2(59,-12),Vector2(76,-5)]),Color('#352519'),7,true)
		game.draw_polyline(PackedVector2Array([Vector2(54,-29),Vector2(67,-22),Vector2(59,-12),Vector2(76,-5)]),color,3,true)
	else:
		for x in [9,20,31]:game.draw_line(Vector2(x,-20),Vector2(x,-9),Color('#163C56'),7,true);game.draw_line(Vector2(x,-20),Vector2(x,-9),color,3,true)
func draw():
	for f in fields:
		var color=Color(RECIPES.faultline.color);var at:Vector2=f.pos
		var t=clampf((float(f.age)-float(f.warm))/.35,0,1)
		if f.resolved:
			game.draw_arc(at,f.radius*(.45+t*.55),0,TAU,24,Color(color,1-t),4,true)
			for i in range(5):
				var angle=-PI+i*PI*.25;var tip=at+Vector2.from_angle(angle)*f.radius*(.3+t)
				game.draw_line(at,tip,Color(color,1-t),3,true)
		else:
			game.draw_polyline(PackedVector2Array([at+Vector2(-30,9),at+Vector2(-8,-6),at+Vector2(8,5),at+Vector2(30,-9)]),Color(color,.7),3,true)
