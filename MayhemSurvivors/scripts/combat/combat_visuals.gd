extends RefCounted
const Fx=preload('res://scripts/combat/attack_fx.gd')
# Cosmetic state only: no damage, collision, cooldown or gameplay RNG access.
const Specs=preload('res://scripts/weapons/specializations.gd')
const Art = preload('res://scripts/ui/combat_art.gd')
const HeroArt = preload('res://scripts/ui/character_art.gd')
const SPARKY_RECOVERY=.18
const SPARKY_FLASH=.05
var shot_offsets:Dictionary={}
var sparky_polish_enabled=true
var game: Node2D
var rigs: Dictionary = {}
var fx: Array = []
var aim_clock = 0.0
var target_direction = Vector2.RIGHT
var shell_counter = 0
var impact_sound_clock = 0.0
func _init(owner_game: Node2D): game=owner_game
func clear():
	rigs.clear()
	shot_offsets.clear()
	fx.clear()
	aim_clock=0
	target_direction=Vector2.RIGHT
	impact_sound_clock=0
func rig(id: String) -> Dictionary:
	if not rigs.has(id): rigs[id]={'angle':target_direction.angle(),'pulse':0.0,'swing':0.0}
	return rigs[id]
func sparky_blaster(id:String='blaster') -> bool:
	return sparky_polish_enabled and game.united.enabled and id=='blaster' and game.characters[game.selected].id=='sparky'
func kick(r:Dictionary) -> float:
	if r.pulse<=0:return 0.0
	var t=clampf(1-float(r.pulse)/SPARKY_RECOVERY,0,1)
	if t<.24:return lerpf(1,.65,t/.24)
	if t<.70:return lerpf(.65,-.08,(t-.24)/.46)
	return lerpf(-.08,0,(t-.70)/.30)
func muzzle_world() -> Vector2:
	var pose=held_pose()
	if pose.is_empty():return game.player.position
	return pose.center+Vector2(44,-6*pose.mirror).rotated(pose.angle)
func shot_slot(shot:Dictionary) -> int:
	for index in range(game.shots.size()):
		if is_same(game.shots[index],shot):return index
	return -1
func track_shot(shot:Dictionary):
	var index=shot_slot(shot)
	if index<0:return
	shot_offsets.erase(index)
	if not sparky_blaster(shot.get('weapon','')) or shot.hostile or primary_id()!='blaster':return
	shot_offsets[index]={'shot':shot,'offset':muzzle_world()-Vector2(shot.pos),'age':0.0}
func shot_position(shot:Dictionary,index:int=-1) -> Vector2:
	if index<0:index=shot_slot(shot)
	if not shot_offsets.has(index):return shot.pos
	var entry:Dictionary=shot_offsets[index]
	return shot.pos+Vector2(entry.offset)*pow(maxf(0,1-float(entry.age)/.06),2)
func update(dt: float):
	for index in shot_offsets.keys():
		var entry:Dictionary=shot_offsets[index];entry.age+=dt
		if not entry.shot.active or entry.age>=.06:shot_offsets.erase(index)
	impact_sound_clock=maxf(0,impact_sound_clock-dt)
	aim_clock-=dt
	if aim_clock<=0:
		aim_clock=.08
		var target=game.nearest(game.player.position,520)
		if target!=null: target_direction=(target.pos-game.player.position).normalized()
		elif game.move_input.length_squared()>.01: target_direction=game.move_input.normalized()
	for id in rigs:
		var r=rigs[id]
		r.pulse=maxf(0,r.pulse-dt)
		r.swing=maxf(0,r.swing-dt)
		if r.swing<=0: r.angle=lerp_angle(r.angle,target_direction.angle(),minf(1,dt*16))
	for i in range(fx.size()-1,-1,-1):
		fx[i].life-=dt
		if fx[i].life<=0: fx.remove_at(i)
func limit() -> int:
	return 24 if game.saved.settings.quality=='LOW' else (48 if game.saved.settings.quality=='MEDIUM' else 72)
func push(effect: Dictionary):
	if fx.size()<limit(): fx.append(effect)
func attack(id: String, direction: Vector2, _level: int):
	var r=rig(id)
	game.sound('sparky_blaster_fire' if sparky_blaster(id) else {'blaster':'blaster_fire','splitgun':'splitgun_fire','hammer':'hammer_slam','arc':'arc_zap','mop':'mop_swish','bomb':'bomb_throw','tools':'steel_swing','flamer':'united_flame','cryo':'united_cryo','tesla':'united_tesla','lance':'united_lance','chakram':'united_chakram'}.get(id,'shot'))
	r.angle=direction.angle()
	r.pulse=SPARKY_RECOVERY if sparky_blaster(id) else .115
	game.vfx.shot(id,direction)
	if id=='tools':r.swing=.32
	if id in ['hammer','mop','lance']:
		r.swing=.26
		push({'kind':'slam','pos':game.player.position+direction*70,'life':.28,'full':.28,'skin':game.selected})
	elif id in ['blaster','splitgun']:
		shell_counter+=1
		push({'kind':'shell','pos':game.player.position+Vector2(0,-8),'dir':direction.orthogonal()*(-1 if shell_counter%2 else 1),'life':.3,'full':.3,'skin':game.selected})
func impact(pos: Vector2, weapon: String, hostile: bool = false):
	game.vfx.impact(pos,weapon,hostile)
	if weapon=='orbit' and impact_sound_clock<=0:
		game.sound('blade_hit')
		impact_sound_clock=.12
	push({'kind':'impact','pos':pos,'life':.19,'full':.19,'skin':game.selected,'weapon':weapon,'hostile':hostile})
func beam(origin: Vector2, target: Vector2):
	game.vfx.beam(origin,target)
	push({'kind':'beam','pos':origin,'end':target,'life':.22,'full':.22,'skin':game.selected})
func primary_id() -> String:
	for w in game.weapons:
		if w.id!='orbit': return w.id
	return ''

func held_pose() -> Dictionary:
	var id=primary_id()
	if id=='': return {}
	var r=rig(id)
	var direction=Vector2.from_angle(r.angle)
	var mirror=-1.0 if direction.x<0 else 1.0
	var angle=r.angle
	var center=game.player.position+Vector2(0,-9)+direction*14-direction*(r.pulse/.115)*5
	if sparky_blaster(id):
		var recoil=kick(r);var reduced=game.saved.settings.get('reduced_motion',false)
		center=game.player.position+Vector2(0,-9)+direction*(14-recoil*(2.5 if reduced else 9.0))
		if not reduced:angle-=mirror*recoil*.065
	var rect=Rect2(-32,-29,82,70)
	var grips=[Vector2(-18,18),Vector2(12,4)]
	if id in ['hammer','mop','lance']:
		var progress=1.0-r.swing/.26
		# Upright resting tools, overhead hammer, broad mop sweep, forward lance thrust.
		if id=='hammer':angle=r.angle-mirror*(1.05-1.9*sin(progress*PI) if r.swing>0 else 1.05)
		elif id=='mop':angle=r.angle+mirror*(-1.15+2.3*progress if r.swing>0 else -.95)
		else:angle=r.angle-mirror*(.35 if r.swing>0 else .9)
		center=game.player.position+Vector2(0,-8)+direction*5
		rect=Rect2(-14,-43,110,84)
		grips=[Vector2(5,0),Vector2(27,0)]
	if id in ['bomb','chakram']:
		rect=Rect2(-25,-25,50,50);grips=[Vector2(-10,5),Vector2(10,5)]
	if id=='mop' and game.twinkle.tornado_left>0:
		angle=game.twinkle.tornado_age*TAU*2
		mirror=-1.0 if cos(angle)<0 else 1.0
		center=game.player.position+Vector2(0,-8)+Vector2.from_angle(angle)*10
	var hands: Array[Vector2]=[]
	if id=='tools':
		var face=game.character_facing();var strength=sin((1-r.swing/.32)*PI) if r.swing>0 else 0.0
		for i in range(2):
			var offset=direction*strength*27 if r.get('double_hit',false) or int(r.get('hand',0))==i else Vector2.ZERO
			hands.append(game.player.position+Vector2((-23 if i==0 else 23)*face,0)+offset)
		return {'id':id,'center':game.player.position,'angle':angle,'mirror':mirror,'rect':rect,'hands':hands,'pulse':r.pulse}
	for point in grips: hands.append(center+Vector2(point.x,point.y*mirror).rotated(angle))
	if id=='mop':hands[1]=game.player.position+Vector2(-19*game.character_facing(),1)
	return {'id':id,'center':center,'angle':angle,'mirror':mirror,'rect':rect,'hands':hands,'pulse':r.pulse}

func hand_positions() -> Array:
	var pose=held_pose()
	if not pose.is_empty(): return pose.hands
	# An orbit weapon never acquires fake hands; the hero keeps two neutral arms.
	var face=game.character_facing()
	return [game.player.position+Vector2(-19*face,5),game.player.position+Vector2(19*face,4)]

func shoulder_positions() -> Array:
	var face=game.character_facing();var result=[]
	var stride=sin(game.animation_clock*12) if game.state==game.State.COMBAT and game.move_input.length_squared()>.01 else 0.0
	for point in HeroArt.shoulders(game.characters[game.selected].id):
		var at:Vector2=Vector2(-48,-64-absf(stride)*3)+Vector2(point)*(96.0/360)
		at.x*=face;result.append(game.player.position+at.rotated(stride*.035))
	return result

func elbows(hands: Array) -> Array:
	var shoulders=shoulder_positions()
	var face=game.character_facing()
	var result: Array[Vector2]=[]
	for i in range(2):
		var offset: Vector2=hands[i]-shoulders[i]
		var middle: Vector2=(hands[i]+shoulders[i])*.5
		var height=sqrt(maxf(0,18*18-offset.length_squared()*.25))
		var normal=offset.normalized().orthogonal()
		var a=middle+normal*height
		var b=middle-normal*height
		var side=(-1 if i==0 else 1)*face
		if primary_id()=='': result.append(middle+Vector2(side*3,0))
		else: result.append(a if a.x*side>b.x*side else b)
	return result

func arm_segment(a: Vector2, b: Vector2, width: float, color: Color):
	var outline=Color('#10111C')
	game.draw_line(a,b,outline,width+3,true)
	for end in [a,b]: game.draw_circle(end,width*.5+1.5,outline)
	game.draw_line(a,b,color,width,true)
	for end in [a,b]: game.draw_circle(end,width*.5,color)
	var side=(b-a).normalized().orthogonal()*width*.18
	game.draw_line(a+side,b+side,color.lightened(.25),maxf(1,width*.22),true)

func draw_arms(hands: Array):
	var shoulders=shoulder_positions()
	var bends=elbows(hands)
	var skin=game.GearArt.skin(game.characters[game.selected].id)
	var width=8.0 if game.selected in [0,5] else 6.0
	for i in range(2):
		arm_segment(shoulders[i],bends[i],width,skin)
		arm_segment(bends[i],hands[i],width*.85,skin.darkened(.08))
		# Wrist guards connect naturally to the glove components.
		arm_segment(hands[i].lerp(bends[i],.22),hands[i],width,Color('#272332'))

func draw_hands(hands: Array):
	var bends=elbows(hands)
	for i in range(2):
		var angle=(hands[i]-bends[i]).angle()
		game.draw_set_transform(hands[i],angle,Vector2(1,1 if i==0 else -1))
		game.draw_texture_rect_region(HeroArt.hand_texture(),Rect2(-14,-14,28,28),HeroArt.hand_region(game.characters[game.selected].id),game.Mastery.tint(game.Mastery.selected(game.saved,game.characters[game.selected].id)))
		game.draw_set_transform(Vector2.ZERO)

func draw_weapons(behind: bool = false):
	var pose=held_pose()
	var pose_behind=false if pose.is_empty() else Vector2.from_angle(pose.angle).y<-.25
	if pose.get('id','')=='tools':pose_behind=false
	if behind==pose_behind:
		var hands=hand_positions()
		draw_arms(hands)
		if pose.get('id','')=='tools':
			var r=rig('tools');var strength=sin((1-r.swing/.32)*PI) if r.swing>0 else 0.0
			for i in range(2):
				var angle=(pose.angle+PI*.5)*strength if r.get('double_hit',false) or int(r.get('hand',0))==i else .15*(1 if i==0 else -1)
				game.draw_set_transform(hands[i],angle)
				var id='wrench' if i==0 else 'pliers'
				game.draw_texture_rect_region(Art.weapon_texture(id),Rect2(-24,-64,48,84),Art.weapon(id),game.GearArt.weapon_tint(game.run_loadout))
				preload('res://scripts/ui/weapon_skins.gd').livery(game,Rect2(-24,-64,48,84),game.run_loadout,game.animation_clock)
				game.draw_set_transform(Vector2.ZERO)
		elif not pose.is_empty():
			game.draw_set_transform(pose.center,pose.angle,Vector2(1,pose.mirror))
			game.draw_texture_rect_region(Art.weapon_texture(pose.id),pose.rect,Art.weapon(pose.id),game.GearArt.weapon_tint(game.run_loadout))
			preload('res://scripts/ui/weapon_skins.gd').livery(game,pose.rect,game.run_loadout,game.animation_clock)
			game.build_resonance.draw_weapon(pose.id)
			for w in game.weapons:
				if w.id!=pose.id:continue
				var spec=Specs.definition(w)
				if spec.is_empty():continue
				var at=Vector2(54,-33) if pose.id=='hammer' else Vector2(3,-25)
				game.draw_line(at+Vector2(3,14),at+Vector2(17,14),Color(Color(spec.color),.35),7,true)
				game.draw_line(at+Vector2(3,14),at+Vector2(17,14),Color(spec.color),2,true)
			if pose.id not in ['hammer','mop','bomb'] and pose.pulse>0 and not sparky_blaster(pose.id):
				var color=Art.color_for(game.selected)
				var kick=pose.pulse/.115
				var muzzle=Vector2(44,-6)
				var star=PackedVector2Array([muzzle+Vector2(-7,-4),muzzle+Vector2(7,-15),muzzle+Vector2(10,-5),muzzle+Vector2(27,0),muzzle+Vector2(10,6),muzzle+Vector2(6,14),muzzle+Vector2(-5,5)])
				game.draw_colored_polygon(star,Color(color,.8*kick))
				game.draw_line(muzzle,muzzle+Vector2(15,0),Color(1,1,1,kick),5,true)
			game.draw_set_transform(Vector2.ZERO)
		if pose.get('id','')=='mop':game.twinkle.draw_bottle(hands[1])
		draw_hands(hands)
	if behind: return
	# Orbit Blade is a free orbiting weapon, never another pair of holding arms.
	for w in game.weapons:
		if w.id!='orbit': continue
		var orbit_pose=game.specialized_combat.orbit_pose(w)
		var angle=orbit_pose.angle
		var radius=orbit_pose.radius
		var color=Art.color_for(game.selected)
		game.draw_arc(game.player.position,radius,angle-.65,angle,16,Color(color,.3),8,true)
		game.draw_arc(game.player.position,radius,angle-.35,angle,12,Color(color,.7),3,true)
		game.draw_set_transform(game.player.position+Vector2.from_angle(angle)*radius,angle+PI*.5)
		var blade_size:float=orbit_pose.size
		game.draw_texture_rect_region(Art.weapon_texture('orbit'),Rect2(Vector2.ONE*(-blade_size/2),Vector2.ONE*blade_size),Art.weapon('orbit'),game.GearArt.weapon_tint(game.run_loadout))
		preload('res://scripts/ui/weapon_skins.gd').livery(game,Rect2(Vector2.ONE*(-blade_size/2),Vector2.ONE*blade_size),game.run_loadout,game.animation_clock)
		if not Specs.definition(w).is_empty():game.draw_line(Vector2(-6,0),Vector2(6,0),Color(Specs.definition(w).color),3,true)
		game.draw_set_transform(Vector2.ZERO)

func draw_shots():
	for index in range(game.shots.size()):
		var s=game.shots[index]
		if not s.active: continue
		if s.hostile:
			preload('res://scripts/bosses/projectile_art.gd').draw(game,s);continue
		if game.united.draw_shot(s):continue
		var draw_pos=shot_position(s,index) if shot_offsets.size()>0 else Vector2(s.pos)
		var skin=int(s.get('skin',game.selected))
		var color=preload('res://scripts/ui/weapon_skins.gd').color(game.run_loadout,Art.color_for(skin))
		var direction: Vector2=s.vel.normalized()
		if Specs.all().has(s.get('spec','')):
			var accent=Color(Specs.all()[s.spec].color)
			Fx.wake(game,draw_pos-direction*56,draw_pos,11 if s.spec=='blast' else 6,Fx.hue(accent),.84,Fx.time(game))
		if skin>=11:
			if skin==12:
				for distance in [0,14,28]:
					Fx.crescent(game,draw_pos-direction*distance,11,5,direction.angle()-1.36,direction.angle()+1.36,Fx.SURF,.9,Fx.time(game))
			else:Fx.lance(game,draw_pos,direction.angle(),Fx.hue(color),.75)
			continue
		var split=s.get('weapon','blaster')=='splitgun'
		var length=32.0 if split else 44.0
		var thickness=16.0 if split else 23.0
		Fx.wake(game,draw_pos-direction*62,draw_pos-direction*7,thickness*.34,Fx.hue(color),.62,Fx.time(game))
		game.draw_set_transform(draw_pos,s.vel.angle())
		game.draw_texture_rect_region(Art.TEXTURE,Rect2(-length+9,-thickness*.5,length,thickness),Art.projectile(skin,s.hostile))
		game.draw_set_transform(Vector2.ZERO)
func draw_effects():
	for e in fx:
		var progress=1.0-e.life/e.full
		var alpha=1.0-progress
		var color=Color('#FF592E') if e.get('hostile',false) else Art.color_for(e.skin)
		match e.kind:
			'beam':
				Fx.wake(game,e.pos,e.end,14,Fx.VOLT,alpha,Fx.time(game))
				Fx.eruption(game,e.end,30,Fx.VOLT,progress)
			'slam':
				Fx.eruption(game,e.pos,98,Fx.hue(color),progress)
			'impact':
				if e.get('hostile',false):Fx.eruption(game,e.pos,40,Fx.MAGMA,progress)
				else:Fx.stamp(game,e.pos,25,Fx.hue(color),8+mini(7,int(progress*8)),alpha*.83)
			'shell':
				var pos: Vector2=e.pos+e.dir*progress*37+Vector2(0,-sin(progress*PI)*22)
				game.draw_set_transform(pos,progress*7)
				game.draw_rect(Rect2(-4,-2,8,4),Color('#F9CC6B')*Color(1,1,1,alpha))
				game.draw_set_transform(Vector2.ZERO)
