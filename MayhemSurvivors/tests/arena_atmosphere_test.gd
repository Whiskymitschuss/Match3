extends SceneTree
const Files=preload('res://tests/beta_test_files.gd')
var g
var passed=0
var failed=0
func _initialize():call_deferred('run')
func check(ok:bool,label:String):
 if ok:passed+=1;print('PASS ',label)
 else:failed+=1;push_error('FAIL '+label)
func snapshot():return [g.rng.state,g.hp,g.remaining,g.coins,g.player.position,g.enemies.duplicate(true),g.loot.duplicate(true)]
func run():
 var path='user://beta_test_atmosphere';Files.clear(path);DirAccess.make_dir_recursive_absolute(path)
 g=load('res://scenes/boot/main.tscn').instantiate();g.test_mode=true;g.profile_root=path;root.add_child(g);g.set_physics_process(false);g.start_run(true);g.begin_wave()
 var a=g.arena_backdrop
 var before=snapshot()
 for id in a.IDS:
  g.arena_id=id
  for quality in ['LOW','MEDIUM','HIGH']:
   g.saved.settings.quality=quality;g.saved.settings.reduced_motion=false;g.run_time=1.35;a.refresh()
   check(a.get_child_count()==0 and a.material==a.fx and a.clock==1.35,'Only the original painted floor is animated: '+id+' '+quality)
  g.saved.settings.reduced_motion=true;g.run_time=17.25;a.refresh()
  check(a.material==null,'Reduced motion restores unmodified original artwork: '+id)
 check(before==snapshot(),'Environment alters no actors,RNG,HP,timer,movement or economy')
 check(a.z_index<0 and g.material==null and g.player.material==null,'No overlay above combat or distortion of actors')
 g.main_menu();a.refresh();check(not a.visible,'No background rendering in main menu')
 g.free();await process_frame;Files.clear(path);print('ARENA ATMOSPHERE RESULT ',passed,' passed, ',failed,' failed');quit(1 if failed else 0)
