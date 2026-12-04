extends SceneTree
const Save=preload('res://scripts/autoload/save_manager.gd')
const CP=preload('res://scripts/progression/run_checkpoint.gd')
const Files=preload('res://tests/beta_test_files.gd')
var g
var passed=0
var failed=0
func _initialize():call_deferred('run')
func check(ok:bool,label:String):
 if ok:passed+=1;print('PASS ',label)
 else:failed+=1;push_error('FAIL '+label)
func run():
 var path='user://beta_test_starter_hud';Files.clear(path);DirAccess.make_dir_recursive_absolute(path)
 g=load('res://scenes/boot/main.tscn').instantiate();g.test_mode=true;g.profile_root=path;root.add_child(g);g.set_physics_process(false)
 check(g.selected==1 and g.characters[g.selected].id=='sparky','Real boot selects Sparky')
 check(g.saved.meta.coins==0 and g.saved.games==0 and g.saved.collection.opened==0,'Starting hero change grants no progression or currency')
 check(g.saved.collection.heroes==['bruiser','sparky'] and g.saved.collection.levels=={'hammer':1,'blaster':1},'Both free starters and exact starter blueprints')
 check(not g.Collection.candidates(g.saved,'crew').any(func(e):return e.id=='sparky'),'Free Sparky excluded from paid draws')
 var legacy=Save.defaults();legacy.collection.heroes=['bruiser'];legacy.collection.levels={'hammer':4};legacy.selection.character='bruiser';legacy.meta.coins=175;legacy.games=5;legacy.kills=80
 legacy.collection.pending={'id':'sparky','case':'crew','hero':true,'duplicate':false,'parts':0,'serial':1}
 check(Save.save_local(legacy,path+'/legacy.json')==OK,'Actual legacy fixture written')
 var loaded=Save.load_local(path+'/legacy.json')
 check(loaded.collection.heroes.has('sparky') and loaded.collection.levels.blaster==1 and loaded.collection.levels.hammer==4,'Migration adds starter without downgrading old gear')
 check(loaded.meta.coins==175 and loaded.games==5 and loaded.kills==80 and loaded.selection.character=='bruiser','Migration preserves wallet, statistics and deliberate hero choice')
 check(loaded.collection.pending.id=='sparky' and g.Collection.acknowledge(loaded,1),'Old pending Sparky reward can still be claimed once')
 g.start_run(true);g.begin_wave();g.spawn_clock=999
 check(g.weapons[0].id=='blaster' and g.hp==90 and g.speed==200,'Actual first combat uses unchanged Sparky stats and blaster')
 g.spawn_enemy('grunt');g.enemies.back().pos=g.player.position+Vector2(150,0);g.enemies.back().hp=12;g.crit=0;g.update_weapons(.01);g.update_shots(.3)
 check(g.kills==1,'Sparky automatic ranged attack really defeats first enemy')
 g.coins=17;g.earned=35;g.refresh_hud();check(g.hud.text.contains('HP 90 / 90') and not g.hud.text.contains('\n'),'Player vitals are a compact single line')
 g.wave_number=6;g.begin_wave();g.refresh_hud()
 check(g.boss_hud.text=='BREAKER AXEL' and not g.boss_hud.text.contains('PHASE'),'Boss name no longer contains the long status paragraph')
 for dimensions in [Vector2i(1280,720),Vector2i(2400,1080),Vector2i(1440,1080)]:
  root.size=dimensions;await process_frame;g.update_safe_area()
  check(g.boss_hud.position.is_equal_approx(Vector2(580,145)+Vector2(0,g.safe_logical.position.y)) and g.hud.position.is_equal_approx(Vector2(83,30)+g.hud_top_left()),'HUD reflows without boss label overlap '+str(dimensions))
 var phase=g.breaker.stage;g.breaker.begin_attack('charge',g.enemies[0]);var clock=g.breaker.clock;g.refresh_hud();g.pause_game();g._physics_process(2)
 check(g.breaker.clock==clock,'New boss presentation preserves paused attack timing');g.resume()
 check(g.ui_root.get_node('HudChrome').mouse_filter==Control.MOUSE_FILTER_IGNORE and g.hud.mouse_filter==Control.MOUSE_FILTER_IGNORE,'Decorative HUD leaves touch input available')
 g.main_menu();g.tutorial.start();check(g.selected==1 and g.tutorial.training_weapon=='blaster','Real tutorial uses the same Sparky starter')
 g.tutorial.stop(false);check(g.selected==1 and g.saved.games==0,'Leaving training returns to Sparky without fake run results')
 g.free();await process_frame;Files.clear(path);print('STARTER HUD RESULT ',passed,' passed, ',failed,' failed');quit(1 if failed else 0)
