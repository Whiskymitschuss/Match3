extends SceneTree
const Files=preload('res://tests/beta_test_files.gd')
var g
func _initialize():call_deferred('run')
func shot(name:String):
 g.refresh_hud();g.queue_redraw();await process_frame;await process_frame;await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png('res://tests/'+name+'.png')
func run():
 var path='user://beta_test_starter_capture';Files.clear(path);DirAccess.make_dir_recursive_absolute(path)
 g=load('res://scenes/boot/main.tscn').instantiate();g.test_mode=true;g.profile_root=path;root.add_child(g);g.set_physics_process(false);g.saved.settings.master=0
 g.start_run(true);g.begin_wave();g.coins=68;g.earned=104;g.hp=58;g.xp=14;g.camera.reset_smoothing();g.camera.force_update_scroll()
 for i in range(5):g.spawn_enemy('grunt');g.enemies.back().pos=g.player.position+Vector2.from_angle(i*TAU/5)*180
 await shot('starter_hud')
 g.wave_number=6;g.begin_wave();g.enemies[0].pos=g.player.position+Vector2(250,80);g.breaker.begin_attack('charge',g.enemies[0]);g.coins=68;g.earned=104
 await shot('starter_boss')
 root.size=Vector2i(2400,1080);await process_frame;g.update_safe_area();await shot('starter_wide')
 root.size=Vector2i(1440,1080);await process_frame;g.update_safe_area();await shot('starter_tablet')
 root.size=Vector2i(1280,720);await process_frame;g.update_safe_area();g.main_menu();g.tutorial.start();await shot('starter_tutorial')
 g.free();await process_frame;Files.clear(path);quit()
