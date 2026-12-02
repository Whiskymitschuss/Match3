extends SceneTree
const Files=preload('res://tests/beta_test_files.gd')
var g
func _initialize():call_deferred('run')
func capture(name:String):
 g.queue_redraw();await process_frame;await process_frame;await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png('res://tests/feedback_'+name+'.png')
func run():
 var path='user://beta_test_feedback_capture';Files.clear(path);DirAccess.make_dir_recursive_absolute(path)
 root.size=Vector2i(1280,720)
 g=load('res://scenes/boot/main.tscn').instantiate();g.test_mode=true;g.profile_root=path;root.add_child(g);g.set_physics_process(false);g.saved.settings.onboarding_seen=true;g.saved.settings.reduced_motion=true;g.update_safe_area();g.main_menu()
 await capture('home')
 g.character_select(0);await capture('fighter')
 g.selected=0;g.arena_select(0);await capture('arena')
 g.start_run(true);g.begin_wave();g.enemies.clear();g.crit=0
 for offset in [Vector2(190,0),Vector2(170,75),Vector2(175,-55)]:
  g.spawn_enemy('grunt');g.enemies.back().pos=g.player.position+offset;g.enemies.back().hp=1000
 g.update_weapons(.01)
 var touch=InputEventScreenTouch.new();touch.index=8;touch.pressed=true;touch.position=g.ui_root.get_global_transform()*Vector2(440,410);g._input(touch)
 var drag=InputEventScreenDrag.new();drag.index=8;drag.position=g.ui_root.get_global_transform()*Vector2(495,435);g._input(drag)
 await capture('floating_hammer')
 g.main_menu();g.free();await process_frame;Files.clear(path);print('FEEDBACK CAPTURE PASS');quit()
