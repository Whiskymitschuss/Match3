extends SceneTree
const Files=preload('res://tests/beta_test_files.gd')
var g
var failed=0
func _initialize():call_deferred('run')
func snapshot() -> Dictionary:
 return {'rng':g.rng.state,'hp':g.hp,'speed':g.speed,'time':g.remaining,'coins':g.coins,'kills':g.kills,'position':g.player.position,'enemies':g.enemies.duplicate(true),'weapons':g.weapons.duplicate(true)}
func snap(name:String):
 var before=snapshot();g.queue_redraw();g.refresh_hud()
 for i in range(3):await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_jpg('/tmp/style-'+name+'.jpg',.92)
 if before!=snapshot():failed+=1;push_error('FAIL art changed simulation '+name)
 print('PASS native style snapshot ',name)
func arena(hero:int):
 g.main_menu();g.selected=hero;g.arena_id='scrapyard';g.start_run(true);g.begin_wave();g.enemies.clear();g.spawn_clock=999
 g.coins=37;g.earned=51;g.xp=12
 for i in range(9):
  g.spawn_enemy(['grunt','runner','tank'][i%3]);var e=g.enemies.back();e.pos=g.player.position+Vector2.from_angle(i*TAU/9)*(180+i%3*65)
 g.enemies[1].core_stage='windup';g.enemies[1].core_origin=g.enemies[1].pos;g.enemies[1].core_target=g.player.position;g.enemies[1].core_clock=.5
 g.camera_director.reset();g.camera.reset_smoothing();g.camera.force_update_scroll()
func run():
 var path='user://beta_test_starter_style';Files.clear(path);DirAccess.make_dir_recursive_absolute(path)
 g=load('res://scenes/boot/main.tscn').instantiate();g.test_mode=true;g.profile_root=path;root.add_child(g);g.set_physics_process(false);g.saved.settings.onboarding_seen=true;g.saved.settings.master=0
 g.saved.settings.reduced_motion=true
 for hero in [1,0]:
  arena(hero);await snap('fight-'+g.characters[hero].id)
  g.character_select(hero);await snap('select-'+g.characters[hero].id)
 arena(1);g.player.position=Vector2(350,300);g.camera_director.reset();g.camera.reset_smoothing();g.camera.force_update_scroll();await snap('edge')
 arena(1);g.saved.settings.quality='LOW';await snap('low')
 g.saved.settings.reduced_motion=false;g.saved.settings.quality='HIGH';g.run_time=4;g.animation_clock=4;await snap('motion')
 root.size=Vector2i(1600,720);await process_frame;g.update_safe_area();g.make_hud();await snap('wide')
 root.size=Vector2i(1024,768);await process_frame;g.update_safe_area();g.make_hud();await snap('tablet')
 g.main_menu();g.free();await process_frame;Files.clear(path);print('STARTER STYLE NATIVE RESULT ',failed,' failed');quit(0 if failed==0 else 1)
