extends SceneTree
const Files=preload('res://tests/beta_test_files.gd')
const Machinery=preload('res://scripts/presentation/arena_machinery.gd')
var g
var passed=0
var failed=0
func _initialize():call_deferred('run')
func check(ok:bool,label:String):
 if ok:passed+=1;print('PASS ',label)
 else:failed+=1;push_error('FAIL '+label)
func world_to_pixel(point:Vector2) -> Vector2:return root.get_final_transform()*(g.get_global_transform_with_canvas()*point)
func area() -> Rect2i:
 var start=world_to_pixel(Machinery.ANCHORS[0]-Vector2(70,40));var end=world_to_pixel(Machinery.ANCHORS[0]+Vector2(70,40))
 return Rect2i(Vector2i(start),Vector2i(end-start))
func grab(t:float):
 g.run_time=t;g.queue_redraw();await process_frame;await process_frame;await RenderingServer.frame_post_draw
 return root.get_texture().get_image()
func motion(first:Image,second:Image,rect:Rect2i) -> float:
 var pixels=rect.intersection(Rect2i(Vector2i.ZERO,first.get_size()));var changed=0;var total=0
 for y in range(pixels.position.y,pixels.end.y,2):
  for x in range(pixels.position.x,pixels.end.x,2):
   var a=first.get_pixel(x,y);var b=second.get_pixel(x,y);total+=1
   if maxf(absf(a.r-b.r),maxf(absf(a.g-b.g),absf(a.b-b.b)))>.08:changed+=1
 return float(changed)/maxi(1,total)
func start(id:String):
 g.main_menu();g.arena_id=id;g.start_run(true);g.begin_wave();g.enemies.clear();g.saved.settings.reduced_motion=false
 g.player.position=Vector2(1200,800);g.camera.reset_smoothing();g.camera.force_update_scroll()
func run():
 var path='user://beta_test_normal_view';Files.clear(path);DirAccess.make_dir_recursive_absolute(path)
 g=load('res://scenes/boot/main.tscn').instantiate();g.test_mode=true;g.profile_root=path;root.add_child(g);g.set_physics_process(false)
 preload('res://tests/legacy_worlds.gd').unlock_all(g.saved)
 for size in [Vector2i(1280,720),Vector2i(1600,720),Vector2i(1024,768)]:
  root.size=size;await process_frame;g.update_safe_area()
  for id in ['scrapyard','frost']:
   start(id);await process_frame;var rect=area()
   for quality in ['LOW','MEDIUM','HIGH']:
    g.saved.settings.quality=quality;g.arena_backdrop.machinery.hide()
    var old_a=await grab(0);var old_b=await grab(.35);var old_motion=motion(old_a,old_b,rect)
    g.arena_backdrop.machinery.show();var first=await grab(0);var second=await grab(.35);var visible=motion(first,second,rect)
    print('MEASURE ',id,' ',size,' ',quality,' old=',old_motion,' fixed=',visible,' pixels=',rect)
    check(old_motion<.01,'Reproduced weak old animation in actual camera view '+id+' '+quality+' '+str(size))
    check(visible>=.04,'Visible high-contrast mechanical motion in actual camera view '+id+' '+quality+' '+str(size))
   g.saved.settings.reduced_motion=true;var still=await grab(0);var later=await grab(1.35)
   check(motion(still,later,rect)==0,'Reduced motion remains still in normal view '+id+' '+str(size))
 for id in Machinery.MOTIFS:
  start(id);g.saved.settings.quality='HIGH';var first=await grab(0);var second=await grab(.35);var ratio=motion(first,second,area())
  print('MOTIF ',id,' motion=',ratio)
  check(ratio>=.04,'Recognizable floor motion for '+id)
  if id in ['scrapyard','frost']:second.save_png('res://tests/visible_'+id+'.png')
 g.main_menu();g.free();await process_frame;Files.clear(path);print('ARENA VISIBILITY RESULT ',passed,' passed, ',failed,' failed');quit(1 if failed else 0)
