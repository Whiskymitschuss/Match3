extends SceneTree
const Files=preload('res://tests/beta_test_files.gd')
const Living=preload('res://scripts/presentation/living_arena.gd')
var g
var passed=0
var failed=0
func _initialize():call_deferred('run')
func check(ok:bool,label:String):
 if ok:passed+=1;print('PASS ',label)
 else:failed+=1;push_error('FAIL '+label)
func snapshot() -> Dictionary:
 return {'rng':g.rng.state,'hp':g.hp,'time':g.remaining,'position':g.player.position,'enemies':g.enemies.duplicate(true),'loot':g.loot.duplicate(true),'coins':g.coins,'kills':g.kills}
func run():
 var path='user://beta_test_living_arena';Files.clear(path);DirAccess.make_dir_recursive_absolute(path)
 g=load('res://scenes/boot/main.tscn').instantiate();g.test_mode=true;g.profile_root=path;root.add_child(g);g.set_physics_process(false)
 preload('res://tests/legacy_collection.gd').unlock_all(g.saved);preload('res://tests/legacy_worlds.gd').unlock_all(g.saved)
 var a=g.arena_backdrop;var material_id=a.fx.get_instance_id()
 check(a.get_parent()==g and a.z_index<0 and g.material==null and g.player.material==null,'Shader belongs only to background layer,below combat')
 for id in Living.IDS:
  g.main_menu();g.arena_id=id;g.start_run(true);g.begin_wave();g.spawn_clock=999;g.run_time=4.25
  var before=snapshot();g.saved.settings.reduced_motion=false;g.saved.settings.quality='HIGH';a.refresh()
  check(a.visible and a.current_id==id and is_same(a.surface,g.Arenas.texture(id)),'Shared original painted texture '+id)
  check(a.fx.get_shader_parameter('arena_kind')==Living.IDS.find(id) and is_equal_approx(a.clock,4.25),'Distinct arena recipe and deterministic run clock '+id)
  check(a.material==a.fx and a.fx.get_shader_parameter('detail')==1.0,'HIGH activates one bounded material '+id)
  g.saved.settings.quality='MEDIUM';a.refresh();check(a.animation_enabled and a.fx.get_shader_parameter('detail')==.5,'MEDIUM keeps localized animation with lower reflection intensity '+id)
  g.saved.settings.quality='LOW';a.refresh();check(a.material==a.fx and a.animation_enabled and a.fx.get_shader_parameter('detail')==.25,'LOW retains integrated floor lighting without extra geometry '+id)
  g.saved.settings.quality='HIGH';g.saved.settings.reduced_motion=true;a.refresh();check(a.material==null and not a.animation_enabled,'Reduced motion restores original static illustration '+id)
  g.saved.settings.reduced_motion=false;a.refresh();check(a.material==a.fx and a.fx.get_instance_id()==material_id,'Preference switch reuses material and correct time '+id)
  for i in range(50):a.refresh()
  check(snapshot()==before,'Animation refresh preserves RNG,HP,timer,position,actors and economy '+id)
  for state in [g.State.PAUSED,g.State.LEVEL_UP,g.State.SHOP]:
   g.state=state;var clock=a.clock;g._physics_process(1)
   check(a.clock==clock and a.fx.get_shader_parameter('clock_seconds')==clock,'Frozen environment clock in '+str(state)+' '+id)
  var rotors=Living.rotor_recipe(id)
  for rotor in rotors:
   check(rotor==Vector4.ZERO or (rotor.x-rotor.z>0 and rotor.x+rotor.z<1 and rotor.y-rotor.w>0 and rotor.y+rotor.w<1),'Rotor source footprint stays inside its artwork '+id)
 g.united.enabled=false;a.refresh();check(not a.visible,'Historical render path hides the modern animated layer')
 g.united.enabled=true;g.arena_id='reactor';g.main_menu();g.start_run(true);g.begin_wave();g.run_time=17.25;g.run_session.test_enabled=true;a.refresh()
 var persisted=g.save_game();g.saved=g.SaveManager.load_local(g.active_save_path());var resumed=g.run_session.resume_saved();a.refresh()
 check(persisted and resumed and g.state==g.State.PAUSED and a.current_id=='reactor' and a.clock==17.25,'File save/resume restores arena motion phase from existing run clock')
 g.run_session.test_enabled=false;g.arena_id='unknown';a.refresh();check(a.current_id=='scrapyard','Unknown id uses bounded fallback')
 g.main_menu();a.refresh();check(not a.visible,'Main menu avoids a hidden full-screen shader pass')
 g.free();await process_frame;Files.clear(path);print('LIVING ARENA RESULT ',passed,' passed, ',failed,' failed');quit(1 if failed else 0)
