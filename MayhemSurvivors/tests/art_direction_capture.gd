extends SceneTree
const Files=preload('res://tests/beta_test_files.gd')
var g
func _initialize():call_deferred('run')
func snapshot() -> Dictionary:
 return {'rng':g.rng.state,'hp':g.hp,'timer':g.remaining,'coins':g.coins,'kills':g.kills,'position':g.player.position,'enemies':g.enemies.duplicate(true),'loot':g.loot.duplicate(true),'weapons':g.weapons.duplicate(true)}
func capture(name:String):
 var before=snapshot()
 g.queue_redraw();await process_frame;await process_frame;await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png('res://tests/art_'+name+'.png')
 if snapshot()!=before:push_error('Rendering changed gameplay '+name);quit(1);return
 print('PASS native render preserves simulation ',name)
func arena(id:String):
 g.main_menu();g.selected=1;g.arena_id=id;g.run_mode='campaign';g.start_run(true);g.begin_wave();g.set_physics_process(false);g.spawn_clock=999;g.coins=35;g.earned=51;g.xp=12
 g.camera.reset_smoothing();g.camera.force_update_scroll()
 for i in range(9):
  g.spawn_enemy(['grunt','runner','tank'][i%3]);g.enemies.back().pos=g.player.position+Vector2.from_angle(i*TAU/9)*(180+i%3*65)
 g.enemies[1].core_stage='windup';g.enemies[1].core_origin=g.enemies[1].pos;g.enemies[1].core_target=g.player.position;g.enemies[1].core_clock=.5
 for i in range(4):g.loot.append({'pos':g.player.position+Vector2(-140+i*95,145),'xp':5,'coin':[1,4,8,25][i]})
 g.refresh_hud()
func run():
 var path='user://beta_test_art_capture';Files.clear(path);DirAccess.make_dir_recursive_absolute(path)
 g=load('res://scenes/boot/main.tscn').instantiate();g.test_mode=true;g.profile_root=path;root.add_child(g);g.set_physics_process(false);g.saved.settings.master=0
 preload('res://tests/legacy_collection.gd').unlock_all(g.saved);preload('res://tests/legacy_worlds.gd').unlock_all(g.saved)
 g.main_menu();await capture('menu');g.character_select(0);await capture('bruiser_select')
 for id in g.Arenas.IDS:
  arena(id);await capture(id)
 arena('scrapyard');g.crit=1;g.update_weapons(.01);g.update_shots(.22);g.vfx.update(.07);g.hit_feedback.update(.07);await capture('combat')
 g.arena_id='reactor';g.main_menu();g.world_map.show();await capture('world_route')
 arena('scrapyard');g.saved.settings.quality='LOW';await capture('low')
 g.saved.settings.quality='HIGH';g.saved.settings.reduced_motion=true;await capture('reduced_motion')
 g.saved.settings.reduced_motion=false
 for id in ['scrapyard','reactor','foundry']:
  arena(id);g.player.position=Vector2(360,240);g.move_input=Vector2(-1,-.35).normalized()
  for i in range(180):g.camera_director.tick(1.0/60)
  g.camera.reset_smoothing();g.camera.force_update_scroll();await capture('beast_'+id)
 arena('reactor');g.enemies.clear();g.spawn_enemy('boss');g.enemies.back().pos=g.player.position+Vector2(260,-80)
 for i in range(180):g.camera_director.tick(1.0/60)
 g.camera.reset_smoothing();g.camera.force_update_scroll();g.refresh_hud();await capture('beast_boss')
 g.free();await process_frame;Files.clear(path);quit()
