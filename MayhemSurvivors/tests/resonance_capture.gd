extends SceneTree
const Files=preload('res://tests/beta_test_files.gd')
var g
var failed=0
func _initialize():call_deferred('run')
func snap(name:String):
 g.queue_redraw();g.refresh_hud()
 for i in range(3):await process_frame
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_jpg('/tmp/v038-'+name+'.jpg',.88)
func tap(button:Button):
 var pos=button.global_position+button.size/2
 for pressed in [true,false]:
  var e=InputEventScreenTouch.new();e.index=41;e.pressed=pressed;e.position=root.get_final_transform()*pos;Input.parse_input_event(e);await process_frame
 await process_frame;await process_frame
func run():
 var path='user://beta_test_resonance_capture';Files.clear(path);DirAccess.make_dir_recursive_absolute(path)
 g=load('res://scenes/boot/main.tscn').instantiate();g.test_mode=true;g.profile_root=path;root.add_child(g);g.set_physics_process(false);g.saved.settings.onboarding_seen=true;g.saved.settings.shop_help_seen=true
 g.saved.settings.reduced_motion=true;g.selected=1;g.start_run(true);g.wave_number=3;g.begin_wave();g.enemies.clear();g.player.position=Vector2(1200,800)
 g.supply_drop.stage='offered';g.supply_drop.position=Vector2(1300,700);g.supply_drop.age=3;g.hp=40;g.camera_director.reset();g.camera.position=Vector2.ZERO;g.camera.reset_smoothing();g.camera.force_update_scroll()
 g.refresh_hud();await snap('supply')
 g.change_state(g.State.SHOP);g.shop_view.show();await snap('shop')
 for size in [Vector2i(1280,720),Vector2i(1600,720),Vector2i(1024,768)]:
  root.size=size;await process_frame;g.update_safe_area();g.build_resonance.show(g.shop_view.show);await snap('recipes-'+str(size.x))
  for n in g.ui_root.get_children():
   if n is Label and n.position.x+n.size.x>1840:failed+=1;push_error('FAIL recipe overflow')
  var back:Button
  for n in g.ui_root.get_children():
   if n is Button and n.text=='ZURÜCK':back=n
  await tap(back)
  if not g.ui_root.get_children().any(func(n):return n is Button and n.text=='BUILD-REZEPTE'):failed+=1;push_error('FAIL native recipe return')
 root.size=Vector2i(1280,720);await process_frame;g.update_safe_area();g.main_menu();g.selected=0;g.start_run(true);g.begin_wave();g.enemies.clear();g.player.position=Vector2(1200,800)
 g.weapons=[{'id':'hammer','level':5,'clock':0.0,'spec':'quake'}];g.run_items.add('grip');g.spawn_enemy('grunt');var e=g.enemies.back();e.pos=g.player.position+Vector2(130,0);e.hp=1000;e.max_hp=1000
 for i in range(3):g.build_resonance.after_hit(e,'hammer',100)
 g.build_resonance.update(.4);g.camera.position=Vector2.ZERO;g.camera.reset_smoothing();g.camera.force_update_scroll();await snap('faultline')
 g.main_menu();g.free();await process_frame;Files.clear(path);print('NATIVE RESONANCE RESULT ',failed,' failed; three display formats, real touch return, supply and faultline rendered');quit(0 if failed==0 else 1)
