extends SceneTree
const Files=preload('res://tests/beta_test_files.gd')
var g
var passed=0
var failed=0
func _initialize():call_deferred('run')
func check(ok:bool,label:String):
 if ok:passed+=1;print('PASS ',label)
 else:failed+=1;push_error('FAIL '+label)
func area() -> Rect2i:
 var transform=root.get_final_transform()*g.get_global_transform_with_canvas()
 var first=transform*Vector2(900,600);var last=transform*Vector2(1500,1000)
 return Rect2i(Vector2i(first),Vector2i(last-first))
func grab(t:float):
 g.run_time=t;g.queue_redraw();await process_frame;await process_frame;await RenderingServer.frame_post_draw
 return root.get_texture().get_image()
func motion(first:Image,second:Image,rect:Rect2i) -> float:
 var pixels=rect.intersection(Rect2i(Vector2i.ZERO,first.get_size()));var changed=0;var total=0
 for y in range(pixels.position.y,pixels.end.y,2):
  for x in range(pixels.position.x,pixels.end.x,2):
   var a=first.get_pixel(x,y);var b=second.get_pixel(x,y);total+=1
   if maxf(absf(a.r-b.r),maxf(absf(a.g-b.g),absf(a.b-b.b)))>.02:changed+=1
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
  for id in ['scrapyard','reactor','frost']:
   start(id);await process_frame;var rect=area()
   for quality in ['LOW','MEDIUM','HIGH']:
    g.saved.settings.quality=quality
    var first=await grab(0);var second=await grab(1.35);var visible=motion(first,second,rect)
    print('MEASURE ',id,' ',size,' ',quality,' changed_pixels=',visible)
    check(visible>=.04,'Visible texture-integrated light movement '+id+' '+quality+' '+str(size))
   g.saved.settings.reduced_motion=true;var still=await grab(0);var later=await grab(1.35)
   check(motion(still,later,rect)==0,'Reduced motion remains still '+id+' '+str(size))
 root.size=Vector2i(1280,720);await process_frame;g.update_safe_area()
 for id in g.arena_backdrop.IDS:
  start(id);g.saved.settings.quality='HIGH';var first=await grab(0);var second=await grab(1.35);var ratio=motion(first,second,area())
  print('MOTIF ',id,' motion=',ratio)
  check(ratio>=.04,'Integrated environment moves in normal camera '+id)
  check(g.arena_backdrop.get_child_count()==0,'No added floor machinery or panels '+id)
  if id in ['scrapyard','reactor','frost']:second.save_png('res://tests/integrated_'+id+'.png')
 start('reactor');g.saved.settings.quality='HIGH';g.player.position=Vector2(2150,1400);g.camera.reset_smoothing();g.camera.force_update_scroll()
 var corner=await grab(1.35);corner.save_png('res://tests/integrated_reactor_corner.png')
 g.main_menu();g.free();await process_frame;Files.clear(path);print('ARENA VISIBILITY RESULT ',passed,' passed, ',failed,' failed');quit(1 if failed else 0)
