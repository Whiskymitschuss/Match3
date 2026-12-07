extends SceneTree
# Review-only experiment: transient floor material; never installed in the game.
const Files=preload('res://tests/beta_test_files.gd')
var g
var failed=0
func _initialize():call_deferred('run')
func snapshot() -> Dictionary:
 return {'rng':g.rng.state,'hp':g.hp,'time':g.remaining,'position':g.player.position,'weapons':g.weapons.duplicate(true),'enemies':g.enemies.duplicate(true),'coins':g.coins,'kills':g.kills}
func snap(name:String):
 var before=snapshot();g.queue_redraw();g.refresh_hud()
 for i in range(3):await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_jpg('/tmp/mayhem-review-'+name+'.jpg',.94)
 if before!=snapshot():failed+=1;push_error('FAIL review changed simulation '+name)
 print('PASS review frame ',name)
func setup(hero:int):
 g.main_menu();g.selected=hero;g.arena_id='scrapyard';g.start_run(true);g.begin_wave();g.enemies.clear();g.spawn_clock=999
 g.coins=37;g.earned=51;g.xp=12
 for i in range(9):
  g.spawn_enemy(['grunt','runner','tank'][i%3]);g.enemies.back().pos=g.player.position+Vector2.from_angle(i*TAU/9)*(180+i%3*65)
 g.camera_director.reset();g.camera.reset_smoothing();g.camera.force_update_scroll()
func run():
 var path='user://beta_test_art_review';Files.clear(path);DirAccess.make_dir_recursive_absolute(path)
 g=load('res://scenes/boot/main.tscn').instantiate();g.test_mode=true;g.profile_root=path;root.add_child(g);g.set_physics_process(false);g.saved.settings.master=0;g.saved.settings.onboarding_seen=true;g.saved.settings.reduced_motion=true
 var shader=Shader.new();shader.code='''shader_type canvas_item;
 render_mode unshaded;
 void fragment() {
  vec4 c=texture(TEXTURE,UV);
  float luminance=dot(c.rgb,vec3(0.2126,0.7152,0.0722));
  vec3 colour=mix(vec3(luminance),c.rgb,0.93);
  colour=(colour-vec3(0.5))*0.94+vec3(0.5);
  colour*=vec3(0.93,0.97,1.0);
  COLOR=vec4(colour,c.a);
 }'''
 var material=ShaderMaterial.new();material.shader=shader
 for hero in [1,0]:
  setup(hero);g.arena_backdrop.refresh();g.arena_backdrop.material=null
  await snap(g.characters[hero].id+'-original')
  g.arena_backdrop.material=material;g.arena_backdrop.queue_redraw()
  await snap(g.characters[hero].id+'-subtle')
  g.arena_backdrop.material=null
 g.main_menu();g.free();await process_frame;Files.clear(path);print('ART REVIEW RESULT ',failed,' failed; original assets, paired frozen scenes, no product changes');quit(0 if failed==0 else 1)
