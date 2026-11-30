extends SceneTree
const Files=preload('res://tests/beta_test_files.gd')
const Director=preload('res://scripts/presentation/camera_director.gd')
var g
var passed=0
var failed=0
func _initialize():call_deferred('run')
func check(ok:bool,label:String):
 if ok:passed+=1;print('PASS ',label)
 else:failed+=1;push_error('FAIL '+label)
func run():
 var path='user://beta_test_camera';Files.clear(path);DirAccess.make_dir_recursive_absolute(path)
 g=load('res://scenes/boot/main.tscn').instantiate();g.test_mode=true;g.profile_root=path;root.add_child(g);g.set_physics_process(false)
 g.start_run(true);g.begin_wave();g.saved.settings.reduced_motion=false;g.enemies.clear()
 g.spawn_enemy('boss');var boss_fixture=g.enemies.back().duplicate(true);g.enemies.clear()
 var d=g.camera_director;var c=g.camera;var before={'rng':g.rng.state,'hp':g.hp,'timer':g.remaining,'coins':g.coins,'pos':g.player.position};var ui=g.ui_root.position
 g.move_input=Vector2.RIGHT
 for i in range(120):d.tick(1.0/60)
 check(c.position.x>70 and c.position.length()<=80.01,'Smooth bounded movement lookahead')
 check(c.zoom.x<d.base_zoom and c.zoom.x>=d.base_zoom*.969,'Moving camera only widens view')
 var moving_zoom=c.zoom.x
 g.enemies.append(boss_fixture.duplicate(true))
 for i in range(180):d.tick(1.0/60)
 check(c.zoom.x<moving_zoom and c.zoom.x>=d.base_zoom*.889,'Boss widens view without zooming into danger')
 g.enemies.clear();d.reset();d.impulse(g.player.position+Vector2(1000,0),.6)
 check(d.trauma==0,'Offscreen distant explosion cannot shake camera')
 d.impulse(g.player.position,.6);d.tick(.016);var first=d.trauma;var offset=c.offset
 d.impulse(g.player.position,.6)
 check(d.trauma==first and offset.length()<=7,'Burst impulses throttled and bounded')
 for i in range(60):d.tick(1.0/60)
 check(d.trauma==0 and c.offset==Vector2.ZERO,'Impulse fully settles')
 check(before=={'rng':g.rng.state,'hp':g.hp,'timer':g.remaining,'coins':g.coins,'pos':g.player.position} and ui==g.ui_root.position,'Camera preserves gameplay RNG, HP, timer, economy, world position and HUD')
 for state in [g.State.PAUSED,g.State.SHOP,g.State.LEVEL_UP]:
  g.state=g.State.COMBAT;d.impulse(g.player.position,.6);g.state=state;var pos=c.position;var zoom=c.zoom
  for i in range(30):d.tick(1.0/60)
  check(c.position==pos and c.zoom==zoom and c.offset==Vector2.ZERO and d.trauma==0,'Frozen camera and cleared shake in '+str(state))
 g.state=g.State.COMBAT;g.saved.settings.reduced_motion=true;d.tick(.016)
 check(c.position==Vector2.ZERO and c.offset==Vector2.ZERO and c.zoom==Vector2.ONE*d.base_zoom,'Reduced motion restores steady framing')
 g.saved.settings.reduced_motion=false
 # Actual rendered camera transform at corners and different Android aspect ratios.
 for size in [Vector2i(1280,720),Vector2i(1600,720),Vector2i(1024,768)]:
  root.size=size;await process_frame;g.update_safe_area()
  for corner in [Vector2(35,35),Vector2(2365,35),Vector2(2365,1565),Vector2(35,1565)]:
   g.player.position=corner;d.reset();g.move_input=Vector2(-1,-1).normalized();g.enemies=[boss_fixture.duplicate(true)]
   for i in range(180):d.tick(1.0/60)
   d.impulse(corner,.65);d.tick(.016);c.reset_smoothing();c.force_update_scroll();await process_frame
   var inverse=g.get_global_transform_with_canvas().affine_inverse();var viewport=g.get_viewport_rect()
   var covered=true
   for screen in [viewport.position,Vector2(viewport.end.x,0),viewport.end,Vector2(0,viewport.end.y)]:covered=covered and Director.ART_BOUNDS.grow(.5).has_point(inverse*screen)
   check(covered,'Painted scenery covers camera at '+str(size)+' '+str(corner))
 g.enemies.clear();g.player.position=Vector2(1200,800);d.reset()
 check(c.position==Vector2.ZERO and c.offset==Vector2.ZERO and d.trauma==0,'Run reset clears previous camera impulse and lookahead')
 g.united.enabled=false;d.reset();var old_zoom=c.zoom;d.tick(.2);d.impulse(g.player.position,.8)
 check(c.limit_left==0 and c.limit_right==2400 and c.zoom==old_zoom and c.position==Vector2.ZERO and d.trauma==0,'Legacy mode preserves historical camera')
 g.free();await process_frame;Files.clear(path);print('CAMERA DIRECTOR RESULT ',passed,' passed, ',failed,' failed');quit(1 if failed else 0)
