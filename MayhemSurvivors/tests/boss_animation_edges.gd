extends SceneTree
const Files=preload('res://tests/beta_test_files.gd')
var g
var frames=0
func _initialize():call_deferred('run')
func run():
 var path='user://beta_test_boss_edges';Files.clear(path);DirAccess.make_dir_recursive_absolute(path)
 g=load('res://scenes/boot/main.tscn').instantiate();g.test_mode=true;g.profile_root=path;root.add_child(g);g.set_physics_process(false)
 preload('res://tests/legacy_collection.gd').unlock_all(g.saved);preload('res://tests/legacy_worlds.gd').unlock_all(g.saved)
 for id in g.Arenas.IDS:
  for corner in [Vector2(45,45),Vector2(2355,45),Vector2(2355,1555),Vector2(45,1555)]:
   g.main_menu();g.arena_id=id;g.start_run(true);g.wave_number=10;g.begin_wave();g.player.position=corner;g.enemies[0].pos=(corner+Vector2(240,110)).clamp(Vector2(90,90),Vector2(2310,1510))
   g.camera.reset_smoothing();g.camera.force_update_scroll();await process_frame
   var b=g.united.bosses;b.pattern=2;b.clock=0;b.update(.001)
   assert(g.united.enemies.hazards.size()==1)
   for reduced in [false,true]:
    g.saved.settings.reduced_motion=reduced
    for hot in [false,true]:
     var h=g.united.enemies.hazards[0];h.age=h.warm+h.duration*.6 if hot else 1.0;b.stage='channel' if hot else 'windup';b.clock=.8;g.run_time=3.0
     var before=g.rng.state;g.queue_redraw();await process_frame;await RenderingServer.frame_post_draw;assert(g.rng.state==before);frames+=1
   print('PASS native corner ',id,' ',corner)
 g.main_menu();g.free();await process_frame;Files.clear(path);print('BOSS EDGE RENDER RESULT ',frames,' actual frames:all ten arenas,four corners,warning/active,reduced-motion on/off');quit()
