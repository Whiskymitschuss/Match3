extends SceneTree
const R=preload('res://scripts/core/roster.gd')
const Comic=preload('res://scripts/expansion/comic_art.gd')
var directory=ProjectSettings.globalize_path('res://').path_join('../website/assets/game').simplify_path()
func _initialize():call_deferred('run')
func output(node:Control,name:String):
	var viewport=SubViewport.new();viewport.size=Vector2i(512,512);viewport.transparent_bg=true;viewport.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(viewport);viewport.add_child(node)
	await process_frame;await RenderingServer.frame_post_draw
	var image=viewport.get_texture().get_image();assert(image.save_webp(directory+'/'+name+'.webp',true,.9)==OK)
	viewport.queue_free();await process_frame
func sprite(texture:Texture2D,region:Rect2) -> Control:
	var node=TextureRect.new();var atlas=AtlasTexture.new();atlas.atlas=texture;atlas.region=region;node.texture=atlas;node.position=Vector2(26,26);node.size=Vector2(460,460);node.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;node.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	return node
func run():
	DirAccess.make_dir_recursive_absolute(directory)
	for id in R.HEROES:
		var node=preload('res://scripts/ui/portrait.gd').new();node.kind=id;node.color=Color('#38D7CD');node.motion_enabled=false;node.position=Vector2(31,18);node.scale=Vector2.ONE*1.25
		await output(node,'hero-'+id)
	for i in range(Comic.ENEMY_IDS.size()):await output(sprite(Comic.ENEMIES,Comic.enemy_region(i)),'enemy-'+Comic.ENEMY_IDS[i])
	for i in range(14):await output(sprite(Comic.BOSSES,Comic.boss_region(i)),'boss-'+str(i))
	print('WEBSITE MEDIA PASS: 15 actual game portraits, 20 enemies, 14 bosses rendered with original game assets.')
	quit()
