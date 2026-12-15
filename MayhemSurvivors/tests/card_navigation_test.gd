extends SceneTree
const C=preload('res://scripts/progression/collection.gd')
const Save=preload('res://scripts/autoload/save_manager.gd')
var g
var original:Dictionary
var passed=0
var failed=0
const PATH='user://card_navigation_55.json'
var native_touch=false
func _initialize():call_deferred('run')
func check(ok:bool,label:String):
	if ok:passed+=1;print('PASS ',label)
	else:failed+=1;push_error('FAIL '+label)
func button(text:String) -> Button:
	for node in g.ui_root.get_children():
		if node is Button and node.text==text:return node
	return null
func heading(text:String) -> bool:
	return g.ui_root.get_children().any(func(node):return node is Label and node.text==text)
func settle():
	await process_frame;await process_frame
func tap(label:String):
	await settle()
	var b=button(label)
	check(b!=null and not b.disabled,'Usable GUI button '+label)
	if b==null:return
	var at:Vector2=b.get_global_transform_with_canvas()*(b.size*.5)
	if native_touch:
		at=root.get_final_transform()*at
		for down in [true,false]:
			var event=InputEventScreenTouch.new();event.index=0;event.position=at;event.pressed=down;Input.parse_input_event(event);await process_frame
	else:
		var motion=InputEventMouseMotion.new();motion.position=at;root.push_input(motion,true);await process_frame
		for down in [true,false]:
			var event=InputEventMouseButton.new();event.position=at;event.global_position=at;event.button_index=MOUSE_BUTTON_LEFT;event.pressed=down;root.push_input(event,true);await process_frame
	await settle()
func swipe(distance:float):
	await settle()
	var pack=g.garage.pack
	var start=pack.get_global_transform_with_canvas()*Vector2(20,50)
	var end=pack.get_global_transform_with_canvas()*Vector2(20+distance,50)
	var touch=InputEventScreenTouch.new();touch.position=start;touch.index=1;touch.pressed=true
	root.push_input(touch,true);await process_frame
	var drag=InputEventScreenDrag.new();drag.position=end;drag.index=1;drag.relative=end-start
	root.push_input(drag,true);await process_frame
	touch=InputEventScreenTouch.new();touch.position=end;touch.index=1;touch.pressed=false
	root.push_input(touch,true);await settle()
func run():
	native_touch=OS.get_cmdline_user_args().has('--native-touch')
	g=load('res://scenes/boot/main.tscn').instantiate();g.test_mode=true;root.add_child(g);g.set_physics_process(false);original=g.saved.duplicate(true)
	g.saved=Save.defaults();g.saved.meta.coins=600;g.saved.settings.master=0;g.saved.settings.reduced_motion=true;g.garage.save_path=PATH
	for dims in [Vector2i(1280,720),Vector2i(2400,1080),Vector2i(1440,1080)]:
		root.size=dims;await settle();g.update_safe_area();g.main_menu();g.garage.cards_from_home()
		var wallet=g.saved.meta.coins
		await swipe(50)
		check(g.saved.meta.coins==wallet,'Short motion cancels')
		await swipe(409)
		check(g.saved.meta.coins==wallet-100 and heading('NEU IN DEINER CREW'),'Touch tear commits once '+str(dims))
		var receipt=g.saved.collection.pending.duplicate()
		check(Save.load_local(PATH).collection.pending==receipt and not receipt.is_empty(),'Saved before reveal')
		await tap('ZUM ALBUM')
		check(g.saved.collection.pending.is_empty() and heading('KÄMPFERKARTEN'),'Receipt closes safely')
		await tap('ÖFFNEN   /   100 STUDIO-COINS')
		var next=g.saved.collection.pending.duplicate()
		check(g.saved.meta.coins==wallet-200 and next.get('id')!=receipt.get('id'),'Fallback button grants distinct fighter')
		await tap('KÄMPFER WÄHLEN')
		check(g.saved.collection.pending.is_empty() and g.characters[g.selected].id==next.get('id'),'Select revealed fighter')
	g.main_menu();g.saved.meta.coins=100;g.saved.settings.reduced_motion=false;g.garage.cards()
	check(g.garage.open_pack() and not g.garage.open_pack(),'Animated opening debounces')
	g.handle_back();await settle()
	check(heading('NEU IN DEINER CREW') and not g.garage.busy,'Back during foil animation skips to result')
	g.handle_back();await settle()
	check(g.saved.collection.pending.is_empty() and g.saved.meta.coins==0,'Back acknowledges once')
	g.saved=original;g.free();DirAccess.remove_absolute(PATH)
	print('CARD NAVIGATION RESULT ',passed,' passed, ',failed,' failed')
	quit(1 if failed else 0)
