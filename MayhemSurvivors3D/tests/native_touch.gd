extends SceneTree
var g
var passed=0
var failed=0
func _initialize():call_deferred('run')
func check(ok:bool,label:String):
	if ok:passed+=1;print('PASS ',label)
	else:failed+=1;push_error('FAIL '+label)
func frames(n:int=2):
	for i in range(n):await process_frame
func send(at:Vector2,index:int,pressed:bool,drag:bool=false):
	var event=InputEventScreenDrag.new() if drag else InputEventScreenTouch.new();event.index=index
	if not drag:event.pressed=pressed
	event.position=root.get_final_transform()*at;Input.parse_input_event(event);await frames()
func tap(button:Button,index:int=0):
	var at=button.get_global_rect().get_center();await send(at,index,true);await send(at,index,false)
func run():
	g=load('res://scenes/main.tscn').instantiate();g.test_mode=true;g.save_path='user://test3d-native-touch.json';DirAccess.remove_absolute(g.save_path);DirAccess.remove_absolute(g.save_path+'.bak');root.add_child(g)
	for dimensions in [Vector2i(1280,720),Vector2i(1600,720),Vector2i(2560,1440)]:
		root.size=dimensions;g.to_title();await frames(3)
		g.hud.show_heroes();await tap(g.hud.touch_buttons[1].button)
		check(g.selected_hero=='sparky','Native fighter tap-release selects only the tapped card '+str(dimensions))
		g.hud.show_worlds();await tap(g.hud.touch_buttons[0].button)
		check(g.selected_world==0,'Native arena tap-release never causes an extra swipe '+str(dimensions))
		await send(Vector2(400,400),2,true);await send(Vector2(230,400),2,false)
		check(g.selected_world==1,'Native swipe in the preview actually changes arenas '+str(dimensions))
		g.to_title();await frames(3)
		await tap(g.hud.touch_buttons[0].button)
		check(g.state==g.State.RUN,'Actual native ScreenTouch starts the game '+str(dimensions));g.spawn_clock=999
		var origin=Vector2(g.hud.view().x*.22,g.hud.view().y*.72)
		await send(origin,4,true);await send(origin+Vector2(45,-25),4,true,true)
		check(g.touch_id==4 and g.stick_vector.x>0 and g.stick_vector.y<0,'Native floating joystick drag '+str(dimensions))
		await tap(g.hud.skill_button,7)
		check(g.skill_cooldown>0 and g.touch_id==4,'Native second ability finger retains movement '+str(dimensions))
		await tap(g.hud.pause_button,8)
		check(g.state==g.State.PAUSED and g.touch_id==-1,'Native pause touch releases joystick '+str(dimensions))
		var shadows=g.shadows_enabled
		await tap(g.hud.touch_buttons[1].button)
		await tap(g.hud.touch_buttons[1].button)
		check(g.shadows_enabled!=shadows and g.arena.sun.shadow_enabled==g.shadows_enabled,'Native settings toggle shadows '+str(dimensions))
		await tap(g.hud.touch_buttons.back().button)
		await tap(g.hud.touch_buttons[0].button)
		check(g.state==g.State.RUN,'Native continue touch '+str(dimensions));g.spawn_clock=999
		g.clear_combat();g.wave_complete();await frames();var damage=g.damage
		await tap(g.hud.touch_buttons[0].button)
		check(g.wave==2 and g.damage>damage and g.state==g.State.RUN,'Native upgrade choice reaches the next wave '+str(dimensions));g.spawn_clock=999
	g.free();await frames();DirAccess.remove_absolute('user://test3d-native-touch.json');DirAccess.remove_absolute('user://test3d-native-touch.json.bak')
	print('3D NATIVE TOUCH RESULT ',passed,' passed, ',failed,' failed');quit(1 if failed else 0)
