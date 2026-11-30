extends SceneTree
const Files=preload('res://tests/beta_test_files.gd')
const Living=preload('res://scripts/presentation/living_arena.gd')
var g
var view:SubViewport
var backdrop
var frame_number=0
func _initialize():call_deferred('run')
func run():
 var path='user://beta_test_living_capture';Files.clear(path);DirAccess.make_dir_recursive_absolute(path);DirAccess.make_dir_recursive_absolute('/tmp/living-arena-frames')
 g=load('res://scenes/boot/main.tscn').instantiate();g.test_mode=true;g.profile_root=path;root.add_child(g);g.set_physics_process(false);g.start_run(true);g.begin_wave();g.saved.settings.quality='HIGH';g.saved.settings.reduced_motion=false
 view=SubViewport.new();view.size=Vector2i(1200,800);view.world_2d=World2D.new();view.disable_3d=true;view.render_target_update_mode=SubViewport.UPDATE_ALWAYS;root.add_child(view)
 backdrop=Living.new();backdrop.game_ref=weakref(g);view.add_child(backdrop)
 var camera=Camera2D.new();camera.position=Vector2(1200,800);camera.zoom=Vector2.ONE*.4;view.add_child(camera);camera.make_current()
 for id in Living.IDS:
  g.arena_id=id
  for i in range(60):
   g.run_time=i/24.0;backdrop.refresh();await process_frame;await RenderingServer.frame_post_draw
   view.get_texture().get_image().save_jpg('/tmp/living-arena-frames/%05d.jpg'%frame_number,.73);frame_number+=1
  print('PASS living preview ',id)
 view.queue_free();g.main_menu();g.free();await process_frame;Files.clear(path);print('LIVING ARENA CAPTURE RESULT:ten arena overviews,600 controlled frames');quit()
