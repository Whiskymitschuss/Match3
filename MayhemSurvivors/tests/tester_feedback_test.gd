extends SceneTree
const Files=preload('res://tests/beta_test_files.gd')
var g
var passed=0
var failed=0
var native=false
func _initialize():native=OS.get_cmdline_user_args().has('--native-touch');call_deferred('run')
func check(ok:bool,label:String):
 if ok:passed+=1;print('PASS ',label)
 else:failed+=1;push_error('FAIL '+label)
func send(pos:Vector2,index:int,pressed:bool,drag=false):
 var e=InputEventScreenDrag.new() if drag else InputEventScreenTouch.new();e.index=index
 if not drag:e.pressed=pressed
 e.position=g.ui_root.get_global_transform()*pos
 if native:e.position=root.get_final_transform()*e.position;Input.parse_input_event(e);await process_frame
 else:g._input(e)
func button(value:String):
 for n in g.ui_root.get_children():
  if n is Button and n.text==value:return n
 return null
func run():
 var path='user://beta_test_tester_feedback';Files.clear(path);DirAccess.make_dir_recursive_absolute(path)
 g=load('res://scenes/boot/main.tscn').instantiate();g.test_mode=true;g.profile_root=path;root.add_child(g);g.set_physics_process(false);g.saved.settings.onboarding_seen=true;g.saved.settings.reduced_motion=true
 for size in [Vector2i(1280,720),Vector2i(1600,720),Vector2i(1024,768)]:
  root.size=size;await process_frame;g.update_safe_area();g.start_run(true);g.begin_wave();g.enemies.clear()
  for mirror in [false,true]:
   g.saved.settings.touch_layout.left_handed=mirror;g.saved.settings.touch_layout.dynamic=true
   var safe=g.safe_logical;var zone=g.touch_geometry().zone
   for fraction in [Vector2(.28,.28),Vector2(.92,.56),Vector2(.03,.94)]:
    var at=zone.position+zone.size*fraction
    await send(at,8,true)
    check(g.stick_id==8 and g.stick_origin.distance_to(at)<.1 and g.move_input==Vector2.ZERO,'Floating origin without edge drift '+str(size)+' '+str(mirror)+' '+str(fraction))
    await send(at+Vector2(45,-25),8,true,true);check(g.move_input.x>0 and g.move_input.y<0,'Analog drag in whole movement half')
    var hold=g.stick_id;await send(g.ability_rect().get_center(),9,true);await send(g.ability_rect().get_center(),9,false)
    check(g.stick_id==hold,'Second ability finger never steals movement')
    await send(at,8,false);check(g.stick_id==-1 and g.move_input==Vector2.ZERO,'Release clears movement')
   g.saved.settings.touch_layout.dynamic=false
   await send(zone.position+Vector2(100,300),8,true);check(g.stick_id==-1,'Fixed joystick remains an explicit option');await send(zone.position,8,false)
  g.saved.settings.touch_layout.dynamic=true;g.saved.settings.touch_layout.left_handed=true
  var pause=g.pause_button.position+g.pause_button.size*.5
  check(g.touch_over_button(pause),'Pause button excluded from floating zone')
  await send(pause,17,true);await send(pause,17,false)
  await process_frame;await process_frame # Drain the deferred UI action, as in other native UI suites.
  check(g.stick_id==-1 and (not native or g.state==g.State.PAUSED),'Mirrored movement cannot steal pause touch')
  if g.state==g.State.COMBAT:g.pause_game()
  await send(g.joystick_rest(),8,true);check(g.stick_id==-1,'Paused game cannot capture movement');await send(g.joystick_rest(),8,false)
  g.main_menu()
 g.saved.settings.touch_layout=g.TouchLayout.defaults()
 g.main_menu();check(button('SPIELEN')!=null and button('SAMMLUNG')!=null and button('AUFTRÄGE')!=null and button('EXTRAS')!=null and button('CHARAKTERE')==null,'Home uses one play route and clear secondary destinations')
 g.garage.show_from_home(g.selected);g.garage.show(g.selected,'head');g.garage.leave();check(g.state==g.State.MAIN_MENU,'Collection tabs return to the home that opened them')
 g.play();check(g.state==g.State.CHARACTER_SELECT and button('WEITER ZUR ARENA')!=null,'Play opens fighter step with explicit next destination')
 button('WEITER ZUR ARENA').pressed.emit();check(g.state==g.State.ARENA_SELECT,'Fighter next enters arena step')
 g.main_menu();g.extras.show();check(button('STATISTIK')!=null,'Statistics remains reachable through Extras')
 g.main_menu();g.selected=0;g.start_run(true);g.begin_wave();g.enemies.clear();g.crit=0
 check(g.weapon_data.hammer.reach==190,'Hammer has 190 units base reach')
 g.spawn_enemy('grunt');var e=g.enemies.back();e.hp=1000;e.max_hp=1000;e.pos=g.player.position+Vector2(190+e.radius-1,0)
 g.update_weapons(.01);check(e.hp<1000 and g.weapons[0].clock>0,'Target acquisition uses the actual enemy body at the strike edge')
 var dealt=1000-e.hp;g.update_weapons(.01);check(1000-e.hp==dealt,'One swing cannot repeat damage before cooldown')
 e.pos=g.player.position+Vector2(190+e.radius+2,0);g.weapons[0].clock=0;var hp=e.hp;g.update_weapons(.01)
 check(e.hp==hp and g.weapons[0].clock<=0,'Outside real reach causes neither damage nor wasted cooldown')
 e.pos=g.player.position+Vector2(170,0);g.weapons[0].clock=0;g.update_weapons(.01)
 check(g.weapon_data.hammer.damage==24 and g.weapon_data.hammer.cooldown==1.0,'Melee spacing improves without changing damage or cadence')
 g.state=g.State.SHOP;g.weapons[0].level=3;g.shop_view.weapon_details('hammer')
 check(g.ui_root.get_children().any(func(n):return n is Label and n.text.contains('Schlagreichweite: 214')),'Shop displays actual upgraded hammer reach')
 g.main_menu();g.free();await process_frame;Files.clear(path);print('TESTER FEEDBACK RESULT ',passed,' passed, ',failed,' failed; native_touch=',native);quit(1 if failed else 0)
