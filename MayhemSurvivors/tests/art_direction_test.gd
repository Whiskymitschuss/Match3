extends SceneTree
const Files=preload('res://tests/beta_test_files.gd')
const Style=preload('res://scripts/presentation/art_direction.gd')
const Comic=preload('res://scripts/expansion/comic_art.gd')
var g
var passed=0
var failed=0
func _initialize():call_deferred('run')
func check(ok:bool,label:String):
 if ok:passed+=1;print('PASS ',label)
 else:failed+=1;push_error('FAIL '+label)
func run():
 var path='user://beta_test_art_direction';Files.clear(path);DirAccess.make_dir_recursive_absolute(path)
 g=load('res://scenes/boot/main.tscn').instantiate();g.test_mode=true;g.profile_root=path;root.add_child(g);g.set_physics_process(false)
 var seen=[]
 for id in g.Arenas.IDS:
  var tex=g.Arenas.texture(id);var svg=FileAccess.get_file_as_string(Style.texture_path(id));var digest=svg.sha256_text()
  check(tex!=null and tex.get_size()==Vector2(1200,800),'Bounded real arena artwork '+id)
  check(not seen.has(digest) and svg.contains('viewBox="0 0 2400 1600"'),'Independent composition, preserved world dimensions '+id);seen.append(digest)
  check(is_same(tex,g.Arenas.texture(id)) and Style.colors(id).size()==4,'Arena selection and combat reuse one palette/texture '+id)
 for i in range(40):g.Arenas.texture('bad_'+str(i))
 check(Comic.floor_cache.size()==10 and is_same(g.Arenas.texture('bad'),g.Arenas.texture('scrapyard')),'Unknown ids cannot grow texture cache without bounds')
 g.start_run(true);g.begin_wave();var rng=g.rng.state;var hp=g.hp;var time=g.remaining
 g.spawn_enemy('runner');var e=g.enemies.back();e.core_stage='windup';var before=e.duplicate(true);rng=g.rng.state
 check(Style.enemy_pose(g,e)!=Vector3(1,1,0) and e==before,'Anticipation pose follows real attack state without mutating enemy')
 for quality in ['LOW','MEDIUM','HIGH']:
  g.saved.settings.quality=quality;g.saved.settings.reduced_motion=false
  check(Style.ambient_limit(g)=={'LOW':0,'MEDIUM':6,'HIGH':12}[quality],'Finite ambient budget '+quality)
  var tex=g.Arenas.texture('scrapyard');g.saved.settings.reduced_motion=true
  check(Style.ambient_limit(g)==0 and Style.enemy_pose(g,e)==Vector3(1,1,0) and is_same(tex,g.Arenas.texture('scrapyard')),'Reduced motion disables new motion, keeps gameplay surface '+quality)
 check(g.rng.state==rng and g.hp==hp and g.remaining==time and g.player.position==Vector2(1200,800),'Cosmetic queries preserve player values, timer and gameplay RNG')
 for quality in ['LOW','HIGH']:
  g.saved.settings.reduced_motion=false;g.saved.settings.quality=quality;g.main_menu();await process_frame
  var bg=g.ui_root.get_node_or_null('FullBleedBackdrop')
  check(bg!=null and bg.get_node('BackdropArt').texture.resource_path.ends_with('crew_workshop.svg') and bg.get_node('WorkshopFrame').texture.resource_path.ends_with('workshop_frame.svg'),'Menu uses the actual layered workshop '+quality)
  check(bg.mouse_filter==Control.MOUSE_FILTER_IGNORE and bg.foreground.mouse_filter==Control.MOUSE_FILTER_IGNORE and bg.picture.mouse_filter==Control.MOUSE_FILTER_IGNORE,'Both visual layers leave menu touch available '+quality)
  check(bg.motion==(quality=='HIGH'),'Parallax follows graphics quality '+quality)
 g.saved.settings.reduced_motion=true;g.main_menu();await process_frame;check(not g.ui_root.get_node('FullBleedBackdrop').motion,'Reduced motion stops both menu layers')
 g.free();await process_frame;Files.clear(path);print('ART DIRECTION RESULT ',passed,' passed, ',failed,' failed');quit(1 if failed else 0)
