extends SceneTree
var g
var n=0
var bad=0
func _initialize():call_deferred('run')
func check(ok,what):
	n+=1
	if not ok:
		bad+=1;push_error('FAIL '+what)
func run():
	g=load('res://scenes/boot/main.tscn').instantiate()
	g.test_mode=true;root.add_child(g);g.set_physics_process(false)
	g.saved=g.default_save();g.saved.settings.shop_help_seen=true;g.main_menu()
	check(g.ui_root.get_children().any(func(b):return b is Button and b.text=='TUTORIAL'),'menu tutorial')
	g.tutorial.start()
	g.handle_back()
	check(g.tutorial.exiting and g.tutorial.active,'cancel confirmation')
	g.handle_back()
	check(g.tutorial.active and not g.tutorial.exiting,'return to lesson')
	g.tutorial.stop(false)
	g.selected=1;g.start_run();g.wave_number=4;g.begin_wave()
	var e=g.enemies[0]
	g.crit=0;g.damage_enemy(e,e.hp*.5)
	g.open_shop()
	check(g.state==g.State.COMBAT and e.hp>0 and g.enemies.has(e),'half-health boss blocks market')
	g.spawn_clock=99;g.weapons[0].clock=99;g._physics_process(.02)
	check(g.state==g.State.COMBAT and e.hp>0,'wave four continues')
	g.loot.append({'pos':Vector2(50,50),'xp':5,'coin':7})
	var reward=e.coin_reward
	g.damage_enemy(e,100000)
	while g.state==g.State.LEVEL_UP and g.level<30:g.apply_upgrade('damage');g.if_more_levels()
	check(g.state==g.State.SHOP and g.coins==reward+7,'all coin drops collected')
	check(g.encounters.rewards.size()==1,'one boss reward')
	var id=g.encounters.rewards[0].id
	g.next_shop_wave()
	check(g.wave_number==4 and g.encounters.claim(id,'coins') and not g.encounters.claim(id,'coins'),'one claim before advancing')
	g.hp=g.max_hp-9
	g.offers=[{'id':'heal','type':'upgrade','price':1,'name':'HEILUNG','rarity':'STANDARD','description':'25 HP'}]
	g.show_shop()
	check(g.ui_root.get_children().any(func(b):return b is Label and b.text=='Heilung jetzt: +9 HP'),'heal preview')
	check(g.buy_offer(0) and g.hp==g.max_hp,'healing matches preview')
	g.next_shop_wave();g.begin_wave()
	g.spawn_clock=999;g.arena_hazards.clear()
	for x in [-80,260,300,340]:
		g.spawn_enemy('grunt');g.enemies.back().pos=g.player.position+Vector2(x,0)
	var a=g.hero_ability
	check(a.activate() and a.grenade.target.x>g.player.position.x,'cluster beats nearest single')
	a.clear();a.aim_begin(2,Vector2.ZERO);a.aim_delta=Vector2(0,-195);a.aim_end(2,false)
	check(a.grenade.target.is_equal_approx(g.player.position+Vector2.UP*450),'manual aim clamped')
	a.clear();a.aim_begin(3,Vector2.ZERO);a.aim_end(3,true)
	check(a.grenade.is_empty() and a.cooldown==0,'cancel does not throw')
	g.check_position(5.1)
	check(g.arena_hazards.items.size()==1,'stationary warning')
	var hp=g.hp
	g.player.position+=Vector2.RIGHT*180;g.arena_hazards.update(1.7)
	check(g.hp==hp,'sidestep prevents damage')
	g.hurt_clock=0;g.armor=0;g.hurt(11)
	check(g.damage_notice>0 and g.last_damage==11,'HUD shows actual damage')
	g.free()
	print('FEEDBACK RESULT ',n,' checks, ',bad,' failed')
	quit(1 if bad else 0)
