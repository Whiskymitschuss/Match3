extends SceneTree
const Files=preload('res://tests/beta_test_files.gd')
const R=preload('res://scripts/core/roster.gd')
var g
var passed=0
var failed=0
func _initialize():call_deferred('run')
func check(ok:bool,label:String):
 if ok:passed+=1;print('PASS ',label)
 else:failed+=1;push_error('FAIL '+label)
func run():
 var path='user://beta_test_video_studio';Files.clear(path);DirAccess.make_dir_recursive_absolute(path)
 g=load('res://scenes/boot/main.tscn').instantiate();g.test_mode=true;g.profile_root=path;root.add_child(g);g.set_physics_process(false)
 var d=g.video_studio;var before=g.saved.duplicate(true)
 check(not d.enabled,'Ordinary build keeps video feature disabled')
 d.unlock();d.show();check(g.saved==before and not d.start_scene(),'No unlocks or director entry outside feature build')
 d.enabled=true;d.unlock();g.main_menu()
 check(g.ui_root.get_node_or_null('StudioMainButton')!=null,'Video studio is the primary menu entry without overlap')
 check(g.saved.collection.heroes==R.HEROES and g.saved.unlocked_arenas==R.ARENAS,'All 15 heroes and 10 arenas available')
 var all=true
 for id in g.Collection.catalog().items:all=all and g.saved.collection.levels.has(id)
 check(g.saved.unlocked_styles.size()==4 and all and g.saved.meta.coins>=1000000 and g.saved.collection.parts==1000000,'Every collection item,skin,spell and budget unlocked')
 for hero in R.HEROES:check(g.Mastery.unlocked(g.saved,hero,'champion'),'Mastery style '+hero)
 d.show();await process_frame
 check(g.ui_root.get_node_or_null('StudioSettings')!=null,'Scrollable director setup actually constructed')
 # Exercise loop-bound controls: each slot must change independently.
 var box=g.ui_root.get_node('StudioSettings').get_child(0);var weapon_picks=[];var outfit_picks=[]
 for row in box.get_children():
  if row.get_child(0).text.begins_with('WAFFENSLOT'):weapon_picks.append(row.get_child(1))
  if row.get_child(0).text.begins_with('AUSRÜSTUNG'):outfit_picks.append(row.get_child(1))
 weapon_picks[2].item_selected.emit(1)
 check(d.weapon_ids[2]=='blaster' and d.weapon_ids[1]=='','Independent weapon slot callback')
 outfit_picks[0].item_selected.emit(1)
 check(d.outfit.head!='' and d.outfit.body=='','Independent outfit callback')
 d.weapon_ids=['blaster','arc','',''];d.weapon_specs=[g.Specs.choices('blaster')[0],'','',''];d.wave=4;d.weapon_level=5;d.player_level=24;d.max_health=1234;d.power=3.5;d.rate=2;d.auto_spawns=false;d.freeze_timer=true;d.hold_level=true
 check(d.start_scene() and g.state==g.State.COMBAT and g.wave_number==4,'Start directly into selected boss wave')
 check(g.level==24 and g.max_hp==1234 and g.hp==1234 and g.damage_mult==3.5 and g.attack_mult==2 and g.weapons.size()==2,'Configured health,level,power,rate and slots applied')
 check(g.weapons[0].has('spec') and not g.Specs.definition(g.weapons[0]).is_empty(),'Weapon evolution installed without shop')
 d.boss_health_percent=34;d.continue_scene()
 check(g.rules.boss_wave() and not g.enemies.is_empty() and is_equal_approx(g.enemies[0].hp/g.enemies[0].max_hp,.34),'Real wave boss starts at chosen health/phase')
 check(not g.run_session.enabled(),'Video runs never create campaign resume snapshots')
 var hp=g.hp;g.hurt_clock=0;g.hurt(5000);check(g.hp==hp,'Invulnerability prevents real incoming damage')
 g.enemies.clear();var timer=g.remaining;g.xp=100000
 for i in range(12):g._physics_process(1.0/60)
 check(g.remaining==timer and g.enemies.is_empty() and g.state==g.State.COMBAT,'Frozen timer,no automatic spawns,no XP modal')
 d.enemy_kind='grunt';d.enemy_count=12;d.spawn_batch();check(g.enemies.size()==12,'Twelve real enemies spawned on demand')
 for i in range(20):d.spawn_batch()
 check(g.enemies.size()==100,'Manual spawn cap remains 100')
 d.drop_loot();check(g.loot.size()==16,'Four coin tiers and XP available for footage')
 d.timescale=.3;d.hide_hud=true;d.hide_controls=true;d.zoom=.65;d.tick()
 check(is_equal_approx(Engine.time_scale,.3) and not g.ui_root.visible and not d.director_button.visible,'Clean video view and slow motion active')
 var opened=false
 for i in range(3):
  var ev=InputEventScreenTouch.new();ev.index=i;ev.pressed=true;opened=d.input(ev) or opened
 check(opened and g.state==g.State.PAUSED and g.ui_root.visible and Engine.time_scale==1,'Three fingers restore paused director from clean view')
 d.continue_scene();check(g.state==g.State.COMBAT and not g.ui_root.visible,'Continue applies settings and restores clean recording')
 g.pause_game();check(g.state==g.State.PAUSED and g.ui_root.visible and Engine.time_scale==1,'Android pause path restores visible UI and ordinary clock')
 d.show();await process_frame;check(d.return_to_scene,'Regie remains reachable from pause')
 d.wave=25;d.start_scene();check(g.wave_number==25 and g.run_mode=='endless','Arbitrary later wave uses real endless rules')
 d.fighter=5;d.weapon_ids=['tools','','',''];d.wave=2;d.start_scene();check(g.selected==5 and g.weapons[0].id=='tools','Scene can restart with another hero and matching rig')
 g.main_menu();check(not d.active and g.ui_root.visible and Engine.time_scale==1,'Leaving studio resets clock,HUD and active cheats')
 if OS.get_cmdline_user_args().has('--native-touch'):
  d.fighter=1;d.wave=6;d.arena='reactor';d.weapon_ids=['blaster','arc','',''];d.hide_hud=false;d.hide_controls=false;d.timescale=1;d.start_scene()
  d.enemy_kind='grunt';d.enemy_count=12;d.spawn_batch();g.camera.reset_smoothing();g.camera.force_update_scroll()
  await capture('scene')
  d.hide_hud=true;d.hide_controls=true;d.tick();await capture('clean')
  var joy=g.touch_geometry().joy
  await touch(20,joy,true)
  var drag=InputEventScreenDrag.new();drag.index=20;drag.position=root.get_final_transform()*(g.ui_root.get_global_transform_with_canvas()*(joy+Vector2(65,0)));Input.parse_input_event(drag);await process_frame
  check(g.move_input.x>.1,'Actual hidden-HUD joystick still moves analog input')
  await touch(20,joy,false)
  for i in range(3):await touch(30+i,Vector2(900+i*70,650),true)
  check(g.state==g.State.PAUSED and g.ui_root.visible,'Actual native three-finger gesture opens director')
  for i in range(3):await touch(30+i,Vector2(900+i*70,650),false)
  await capture('settings')
  await tap(Vector2(1520,995))
  check(g.state==g.State.COMBAT,'Actual touch applies director settings and resumes')
  g.main_menu()
 g.free();await process_frame;Files.clear(path);print('VIDEO STUDIO RESULT ',passed,' passed, ',failed,' failed');quit(1 if failed else 0)

func touch(index:int,at:Vector2,down:bool):
 var e=InputEventScreenTouch.new();e.index=index;e.position=root.get_final_transform()*(g.ui_root.get_global_transform_with_canvas()*at);e.pressed=down;Input.parse_input_event(e);await process_frame
func tap(at:Vector2):
 await touch(12,at,true);await touch(12,at,false);await process_frame;await process_frame
func capture(id:String):
 g.queue_redraw();await process_frame;await process_frame;await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png('res://tests/video_'+id+'.png')
