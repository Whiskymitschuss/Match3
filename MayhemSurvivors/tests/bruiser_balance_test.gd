extends SceneTree
const Files=preload('res://tests/beta_test_files.gd')
const Save=preload('res://scripts/autoload/save_manager.gd')
var g
var passed=0
var failed=0
func _initialize():call_deferred('run')
func check(ok:bool,label:String):
 if ok:passed+=1;print('PASS ',label)
 else:failed+=1;push_error('FAIL '+label)
func fresh(hero:int=0):
 g.main_menu();g.selected=hero;g.run_mode='campaign';g.arena_id='scrapyard';g.start_run(true);g.begin_wave();g.spawn_clock=999;g.crit=0
func dummy(distance:float) -> Dictionary:
 g.spawn_enemy('grunt');var e=g.enemies.back();e.pos=g.player.position+Vector2(distance,0);e.hp=1000;e.max_hp=1000;e.speed=0;return e
func approach(old:bool) -> Dictionary:
 g.characters[0].armor=0 if old else 3;g.weapon_data.hammer.reach=100 if old else 190
 fresh();g.spawn_enemy('grunt');var e=g.enemies.back();e.pos=g.player.position+Vector2(150,0);e.core_clock=0
 var first=-1.0;var elapsed=0.0
 for frame in range(300):
  var hp=e.hp;g.hurt_clock=maxf(0,g.hurt_clock-1.0/60);g.update_enemies(1.0/60);g.update_weapons(1.0/60);elapsed+=1.0/60
  if e.hp<hp and first<0:first=elapsed
  if g.enemies.is_empty() or g.state!=g.State.COMBAT:break
 return {'received':g.max_hp-g.hp,'kills':g.kills,'first_hit':first,'elapsed':elapsed}
func run():
 var path='user://beta_test_bruiser_balance';Files.clear(path);DirAccess.make_dir_recursive_absolute(path)
 g=load('res://scenes/boot/main.tscn').instantiate();g.test_mode=true;g.profile_root=path;root.add_child(g);g.set_physics_process(false)
 fresh();check(g.hp==120 and g.speed==180 and g.armor==3,'Bruiser keeps HP/speed and really starts with three armor')
 var target=dummy(140);g.update_weapons(.01)
 check(is_equal_approx(target.hp,973.6) and g.weapons[0].clock==1.0,'New safe reach hits for unchanged damage and cooldown')
 fresh();target=dummy(225);g.update_weapons(.01);check(target.hp==1000 and g.weapons[0].clock<=0,'Out-of-range target does not trigger an invisible attack')
 for spec in ['quake','crusher']:
  fresh();g.weapons=[{'id':'hammer','level':5,'clock':0.0,'spec':spec}];target=dummy(175);g.update_weapons(.01)
  check(target.hp<1000 and g.weapons[0].clock>0,'Reach improvement also works for actual evolution '+spec)
 fresh();g.hurt(8);check(g.hp==115,'Real grunt-strength damage is reduced from eight to five')
 g.hurt_clock=0;g.hurt(1);check(g.hp==114,'Armor preserves minimum one damage instead of immunity')
 g.apply_upgrade('armor');check(g.armor==5,'Armor upgrade adds once to Bruiser base')
 var value=g.armor;g.remaining=.001;g._physics_process(.01);g.next_shop_wave();g.begin_wave();check(g.armor==value,'Wave change cannot stack the free armor again')
 g.saved.collection.levels.reactor_plate=1;g.Collection.equip(g.saved,'bruiser','reactor_plate');fresh()
 check(g.armor==4,'Owned body armor stacks correctly with the new class base')
 g.saved.collection.loadouts.bruiser.body=''
 fresh(1);check(g.hp==90 and g.speed==200 and g.armor==0 and is_equal_approx(g.attack_mult,1.15),'Sparky HP/speed/defence/attack rate unchanged')
 check(g.weapon_data.blaster.name=='BLASTER' and g.weapon_data.blaster.damage==12 and is_equal_approx(g.weapon_data.blaster.cooldown,.65) and g.weapon_data.blaster.reach==420,'Sparky starter weapon unchanged')
 var old=approach(true);var improved=approach(false)
 print('CONTROLLED APPROACH old=',old,' new=',improved,' (idle pilot, not Android performance or human balancing evidence)')
 check(old.kills==1 and improved.kills==1 and improved.first_hit<old.first_hit,'Same grunt dies, but Bruiser can strike before entering the bite zone')
 check(old.received>0 and improved.received<old.received,'Actual warned grunt approach deals less damage with improved melee spacing')
 fresh();g.run_session.test_enabled=true;g.hp=89;check(g.save_game(),'New Bruiser run really persists')
 g.saved=Save.load_local(g.active_save_path());check(g.run_session.resume_saved() and g.state==g.State.PAUSED and g.armor==3 and g.hp==89,'Resume keeps exact armor and health without reapplying base')
 g.characters[0].armor=0;fresh();g.hp=87;g.save_game();g.characters[0].armor=3
 g.saved=Save.load_local(g.active_save_path());check(g.run_session.resume_saved() and g.armor==0 and g.hp==87,'Old run snapshot stays intact instead of silently receiving class stats twice')
 fresh();check(g.armor==3,'Starting a new run after an old snapshot applies the new class base')
 g.free();await process_frame;Files.clear(path);print('BRUISER BALANCE RESULT ',passed,' passed, ',failed,' failed');quit(1 if failed else 0)
