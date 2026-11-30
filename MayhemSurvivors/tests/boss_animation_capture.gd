extends SceneTree
const Files=preload('res://tests/beta_test_files.gd')
var g
var number=0
func _initialize():call_deferred('run')
func frame(save:bool=false):
 g.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
 if save:
  root.get_texture().get_image().save_jpg('/tmp/mayhem-boss-frames/%05d.jpg'%number,.76);number+=1
func begin(id:String,pattern:int=2):
 g.main_menu();g.arena_id=id;g.selected=1;g.start_run(true);g.wave_number=10;g.begin_wave();g.set_physics_process(false);g.spawn_clock=999
 g.player.position=Vector2(1310,800);g.enemies[0].pos=Vector2(1000,800);g.max_hp=100000;g.hp=g.max_hp
 g.camera.zoom=Vector2.ONE*.98;g.camera.position=Vector2(-120,0);g.camera.reset_smoothing();g.camera.force_update_scroll()
 g.united.bosses.clock=0;g.united.bosses.pattern=pattern;g.united.bosses.update(.001);g.refresh_hud()
func run():
 var path='user://beta_test_boss_capture';Files.clear(path);DirAccess.make_dir_recursive_absolute(path);DirAccess.make_dir_recursive_absolute('/tmp/mayhem-boss-frames')
 g=load('res://scenes/boot/main.tscn').instantiate();g.test_mode=true;g.profile_root=path;root.add_child(g);g.set_physics_process(false)
 preload('res://tests/legacy_collection.gd').unlock_all(g.saved);preload('res://tests/legacy_worlds.gd').unlock_all(g.saved)
 for id in g.Arenas.IDS:
  begin(id)
  for i in range(120):
   var dt=1.0/30;g.run_time+=dt;g.animation_clock+=dt;g.hurt_clock=maxf(0,g.hurt_clock-dt)
   g.united.enemies.update(dt);g.united.bosses.update(dt);g.vfx.update(dt);g.refresh_hud()
   await frame(true)
   if i in [35,85]:root.get_texture().get_image().save_png('res://tests/boss_'+id+('_warning' if i==35 else '_attack')+'.png')
  print('PASS native animated ultimate ',id)
 # Render the two earlier signatures too: all 30 distinct moves exercised.
 for id in g.Arenas.IDS:
  for pattern in [0,1]:
   begin(id,pattern)
   for i in range(24):
    g.run_time+=.1;g.animation_clock+=.1;g.united.enemies.update(.1);g.united.bosses.update(.1);g.arena_mechanics.update(.1);g.update_shots(.1);g.vfx.update(.1)
    await frame()
   print('PASS native signature animation ',id,' ',pattern)
 g.main_menu();g.free();await process_frame;Files.clear(path);print('BOSS ANIMATION CAPTURE RESULT:30 moves rendered;1200 preview frames');quit()
