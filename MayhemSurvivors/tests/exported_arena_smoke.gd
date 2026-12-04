extends SceneTree
var g
func _initialize():call_deferred('run')
func run():
 assert(OS.has_feature('video_studio'))
 g=load('res://scenes/boot/main.tscn').instantiate();g.test_mode=true;root.add_child(g);g.set_physics_process(false)
 assert(g.video_studio.enabled)
 assert(g.saved.collection.heroes.size()==15 and g.saved.unlocked_arenas.size()==10)
 assert(g.ui_root.get_node_or_null('StudioMainButton')!=null)
 g.video_studio.show();await process_frame
 assert(g.ui_root.get_node_or_null('StudioSettings')!=null)
 g.video_studio.wave=10;g.video_studio.start_scene()
 assert(g.state==g.State.COMBAT and g.wave_number==10 and g.video_studio.invincible)
 assert(g.weapons[0].level==5)
 for arena in g.Arenas.IDS:
  g.video_studio.arena=arena;g.video_studio.wave=10;g.video_studio.start_scene()
  var b=g.united.bosses;var actor=g.enemies[0];actor.pos=g.player.position+Vector2(-260,0)
  b.clock=0;b.pattern=2;b.update(.001)
  assert(b.stage=='windup' and b.attack==b.signatures.Cinematic.IDS[arena])
  assert(g.united.enemies.hazards.size()==1)
  b.update(2.01);assert(b.stage=='channel')
  var pinned=actor.pos;g.spawn_enemy('grunt');g.enemies.back().pos=actor.pos+Vector2(1,0)
  g.update_enemies(.01);assert(actor.pos==pinned);g.enemies.pop_back()
  assert(g.audio_director.stream('boss_'+arena).get_length()>.3)
 var viewport=SubViewport.new();viewport.size=Vector2i(300,200);viewport.world_2d=World2D.new();viewport.disable_3d=true;viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS;root.add_child(viewport)
 var surface=load('res://scripts/presentation/living_arena.gd').new();surface.game_ref=weakref(g);viewport.add_child(surface)
 var camera=Camera2D.new();camera.position=Vector2(1200,800);camera.zoom=Vector2.ONE*.1;viewport.add_child(camera);camera.make_current()
 for arena in g.Arenas.IDS:
  g.arena_id=arena;g.state=g.State.COMBAT;g.run_time=0;g.saved.settings.quality='HIGH';g.saved.settings.reduced_motion=false;surface.refresh()
  await process_frame;await process_frame;await RenderingServer.frame_post_draw
  var before=viewport.get_texture().get_image().get_data()
  g.run_time=1.35;surface.refresh();await process_frame;await process_frame;await RenderingServer.frame_post_draw
  var moving=viewport.get_texture().get_image().get_data();assert(before!=moving)
  g.state=g.State.PAUSED;g._physics_process(3);surface.refresh();await process_frame;await process_frame;await RenderingServer.frame_post_draw
  assert(moving==viewport.get_texture().get_image().get_data())
  g.saved.settings.reduced_motion=true;surface.refresh();assert(surface.material==null)
 viewport.queue_free();await process_frame
 root.size=Vector2i(1280,720);await process_frame
 for id in ['scrapyard','reactor','frost']:
  g.video_studio.arena=id;g.video_studio.wave=1;g.video_studio.start_scene();g.enemies.clear()
  g.player.position=Vector2(1200,800);g.camera.reset_smoothing();g.camera.force_update_scroll()
  await process_frame
  var transform=root.get_final_transform()*g.get_global_transform_with_canvas()
  var first_pixel=transform*Vector2(900,600);var last_pixel=transform*Vector2(1500,1000)
  var rect=Rect2i(Vector2i(first_pixel),Vector2i(last_pixel-first_pixel))
  for quality in ['LOW','MEDIUM','HIGH']:
   g.saved.settings.quality=quality;g.saved.settings.reduced_motion=false
   g.run_time=0;g.queue_redraw();await process_frame;await process_frame;await RenderingServer.frame_post_draw
   var first=root.get_texture().get_image()
   g.run_time=1.35;g.queue_redraw();await process_frame;await process_frame;await RenderingServer.frame_post_draw
   var later=root.get_texture().get_image();var ratio=motion(first,later,rect)
   print('APK NORMAL CAMERA ',id,' ',quality,' changed_pixels=',ratio);assert(ratio>=.04)
   assert(g.arena_backdrop.get_child_count()==0 and g.arena_backdrop.material!=null)
  g.saved.settings.reduced_motion=true;g.queue_redraw();await process_frame;await process_frame;await RenderingServer.frame_post_draw
  var stopped=root.get_texture().get_image()
  g.run_time=4;g.queue_redraw();await process_frame;await process_frame;await RenderingServer.frame_post_draw
  assert(motion(stopped,root.get_texture().get_image(),rect)==0)
 g.main_menu();g.free();await process_frame
 print('EXPORTED VIDEO APK SMOKE PASS: all ten animated backgrounds actually rendered from APK resources;paused pixels stable;debug feature and boss regression retained')
 quit()
func motion(first:Image,second:Image,rect:Rect2i) -> float:
 var changed=0;var total=0
 for y in range(rect.position.y,rect.end.y,2):
  for x in range(rect.position.x,rect.end.x,2):
   var a=first.get_pixel(x,y);var b=second.get_pixel(x,y);total+=1
   if maxf(absf(a.r-b.r),maxf(absf(a.g-b.g),absf(a.b-b.b)))>.02:changed+=1
 return float(changed)/maxi(1,total)
