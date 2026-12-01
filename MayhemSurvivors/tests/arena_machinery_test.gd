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
func run():
 var path='user://beta_test_machinery';Files.clear(path);DirAccess.make_dir_recursive_absolute(path)
 g=load('res://scenes/boot/main.tscn').instantiate();g.test_mode=true;g.profile_root=path;root.add_child(g);g.set_physics_process(false);g.start_run(true);g.begin_wave()
 var a=g.arena_backdrop;var m=a.machinery
 check(m is Node2D and not m is CollisionObject2D and not m.use_parent_material and m.get_parent()==a,'Scenery has no collider and no inherited distortion material')
 check(a.z_index+m.z_index<0,'Floor installations remain below enemies,player and warnings')
 var before=[g.rng.state,g.hp,g.remaining,g.coins,g.player.position,g.enemies.duplicate(true)]
 for id in Machinery.MOTIFS:
  g.arena_id=id
  for quality in ['LOW','MEDIUM','HIGH']:
   g.saved.settings.quality=quality;g.saved.settings.reduced_motion=false;g.run_time=1.35;a.refresh()
   check(m.arena==id and m.moving and m.clock==1.35 and m.quality==quality,'Obvious floor animation enabled '+id+' '+quality)
   check(m.get_child_count()==0 and Machinery.ANCHORS.size()==4,'Bounded four installations without actor nodes '+id+' '+quality)
  g.saved.settings.reduced_motion=true;g.run_time=17.25;a.refresh()
  check(not m.moving and m.clock==0,'Reduced motion stops machines '+id)
 for point in Machinery.ANCHORS:check(Rect2(0,0,2400,1600).encloses(Machinery.footprint(point)),'Installation remains on accessible flat arena floor')
 check(before==[g.rng.state,g.hp,g.remaining,g.coins,g.player.position,g.enemies.duplicate(true)],'Machinery changes no gameplay or RNG')
 g.arena_id='scrapyard';g.main_menu();g.free();await process_frame;Files.clear(path);print('ARENA MACHINERY RESULT ',passed,' passed, ',failed,' failed');quit(1 if failed else 0)
