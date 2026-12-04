extends SceneTree
const Files=preload('res://tests/beta_test_files.gd')
const Living=preload('res://scripts/presentation/living_arena.gd')
var g
var view:SubViewport
var backdrop
var passed=0
var failed=0
func _initialize():call_deferred('run')
func check(ok:bool,label:String):
 if ok:passed+=1;print('PASS ',label)
 else:failed+=1;push_error('FAIL '+label)
func grab():
 backdrop.refresh();await process_frame;await process_frame;await RenderingServer.frame_post_draw
 return view.get_texture().get_image()
func snapshot():return [g.rng.state,g.hp,g.remaining,g.coins,g.player.position,g.enemies.duplicate(true),g.loot.duplicate(true)]
func run():
 var path='user://beta_test_living_render';Files.clear(path);DirAccess.make_dir_recursive_absolute(path)
 g=load('res://scenes/boot/main.tscn').instantiate();g.test_mode=true;g.profile_root=path;root.add_child(g);g.set_physics_process(false);g.start_run(true);g.begin_wave();g.enemies.clear()
 view=SubViewport.new();view.size=Vector2i(1200,800);view.disable_3d=true;view.world_2d=World2D.new();view.render_target_update_mode=SubViewport.UPDATE_ALWAYS;root.add_child(view)
 backdrop=Living.new();backdrop.game_ref=weakref(g);view.add_child(backdrop)
 var camera=Camera2D.new();camera.position=Vector2(1200,800);camera.zoom=Vector2.ONE*.4;view.add_child(camera);camera.make_current()
 check(backdrop.fx!=g.arena_backdrop.fx and is_same(backdrop.fx.shader,g.arena_backdrop.fx.shader),'Separate material uniforms share one shader resource')
 for id in Living.IDS:
  g.arena_id=id;g.run_time=0;g.saved.settings.quality='LOW';g.saved.settings.reduced_motion=false
  var before=snapshot();var original=await grab()
  g.saved.settings.quality='HIGH';var first=await grab();g.run_time=1.35;var moving=await grab()
  check(first.get_data()!=moving.get_data(),'Actual shader animates '+id)
  check(moving.get_data()!=original.get_data(),'Animated surface differs from static painting '+id)
  g.state=g.State.PAUSED;g._physics_process(3);var stopped=await grab()
  check(stopped.get_data()==moving.get_data(),'Pause is pixel-stable '+id)
  g.saved.settings.reduced_motion=true;g.run_time=9;var reduced=await grab();g.run_time=11;var reduced_later=await grab()
  check(reduced.get_data()==reduced_later.get_data() and backdrop.material==null and not backdrop.machinery.moving,'Reduced motion holds the complete scenery still '+id)
  g.saved.settings.reduced_motion=false;g.saved.settings.quality='LOW';var low=await grab()
  check(low.get_data()!=original.get_data() and backdrop.material==null and backdrop.machinery.moving,'LOW keeps mechanical movement without the shader '+id)
  g.saved.settings.quality='MEDIUM';g.run_time=.4;var medium_a=await grab();g.run_time=1.9;var medium_b=await grab()
  check(medium_a.get_data()!=medium_b.get_data(),'MEDIUM retains real arena motion '+id)
  check(snapshot()==before,'GPU rendering preserves gameplay '+id)
  if id in ['reactor','docks','gardens']:moving.save_png('res://tests/living_'+id+'.png')
 view.queue_free();g.free();await process_frame;Files.clear(path);print('LIVING ARENA RENDER RESULT ',passed,' passed, ',failed,' failed');quit(1 if failed else 0)
