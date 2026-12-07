extends SceneTree
const Hero=preload('res://scripts/ui/character_art.gd')
const Weapon=preload('res://scripts/ui/combat_art.gd')
const Style=preload('res://scripts/presentation/starter_style.gd')
const Direction=preload('res://scripts/presentation/art_direction.gd')
var g
var passed=0
var failed=0
func _initialize():call_deferred('run')
func check(ok:bool,message:String):
 if ok:passed+=1;print('PASS ',message)
 else:failed+=1;push_error('FAIL '+message)
func run():
 g=load('res://scenes/boot/main.tscn').instantiate();g.test_mode=true;root.add_child(g);g.set_physics_process(false)
 for id in ['bruiser','sparky']:
  check(Hero.texture(id).get_size()==Vector2(360,360) and is_same(Hero.texture(id),Hero.texture(id,true)),'Shared portrait and gameplay vector '+id)
  check(Hero.body_region(id)==Rect2(0,0,360,360) and Hero.shoulders(id).size()==2,'Complete body and two existing arm sockets '+id)
  check(Hero.hand_texture(id).get_size()==Vector2(96,96) and Hero.hand_region(id)==Rect2(0,0,96,96),'Matching glove resource '+id)
 for id in ['hammer','blaster']:
  check(Weapon.weapon_texture(id).get_size()==Vector2(256,256) and Weapon.weapon(id)==Rect2(0,0,256,256),'Held weapon and shop share source '+id)
 for hero in g.characters:check(Hero.texture(hero.id)!=null and Hero.hand_texture(hero.id)!=null,'Remaining hero art retained '+hero.id)
 var ids=['bruiser','sparky','glove','hammer','blaster','grunt','runner','tank','scrapyard']
 for id in ids:
  var path='res://assets/style/'+id+'.svg'
  if not FileAccess.file_exists(path):
   check(ResourceLoader.exists(path) and load(path) is Texture2D,'Imported vector is available in exported resources '+id)
   continue
  var source=FileAccess.get_file_as_string(path)
  check(source.contains('#171c2b') and not source.contains('<image') and not source.contains('Gradient') and not source.contains('<filter'),'Shared ink, editable paths, no embedded raster '+id)
 check(Direction.texture_path('scrapyard').ends_with('style/scrapyard.svg') and g.Arenas.texture('scrapyard').get_size()==Vector2(1536,1024),'Actual arena renderer loads the new floor at existing dimensions')
 g.selected=1;g.start_run(true);g.begin_wave();g.spawn_clock=999
 var rng=g.rng.state;var hp=g.hp;var speed=g.speed;var reach=g.weapon_data.blaster.reach
 var geometry=g.touch_geometry();var size=g.ability_rect();var state=g.state
 Style.controls(g)
 check(g.touch_geometry()==geometry and g.ability_rect()==size and g.state==state,'Control restyling preserves all input geometry and state')
 check(g.ability_button.get_theme_stylebox('normal').bg_color==Color('#263244'),'Existing ability button receives the flat style')
 for i in range(50):
  Hero.texture('sparky');Hero.hand_texture('bruiser');Weapon.weapon_texture('hammer');g.Arenas.texture('scrapyard')
 check(g.rng.state==rng and g.hp==hp and g.speed==speed and g.weapon_data.blaster.reach==reach,'Visual lookup preserves combat values and RNG')
 g.main_menu();g.free();await process_frame;print('STARTER STYLE RESULT ',passed,' passed, ',failed,' failed');quit(0 if failed==0 else 1)
