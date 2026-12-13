extends RefCounted
static var heroes:Array=[]
static var worlds:Array=[]
static var enemies:Array=[]
static func init():
	if not heroes.is_empty():return
	heroes=JSON.parse_string(FileAccess.get_file_as_string('res://data/heroes.json'))
	worlds=JSON.parse_string(FileAccess.get_file_as_string('res://data/worlds.json'))
	enemies=JSON.parse_string(FileAccess.get_file_as_string('res://data/enemies.json'))
static func hero(id:String) -> Dictionary:
	init()
	for h in heroes:
		if h.id==id:return h
	return heroes[1]
static func enemy(id:String) -> Dictionary:
	init()
	for e in enemies:
		if e.id==id:return e
	return enemies[0]
static func is_hero(id:String) -> bool:
	init()
	return heroes.any(func(h):return h.id==id)
static func is_boss(id:String) -> bool:return id.begins_with('boss')
static func boss_name(id:String) -> String:
	init()
	return 'BREAKER AXEL' if id=='boss' else worlds[clampi(int(id.trim_prefix('boss_')),0,9)].boss_name
static func color(id:String) -> String:
	if is_hero(id):return hero(id).color
	if is_boss(id):return '#FFB556' if id=='boss' else worlds[clampi(int(id.trim_prefix('boss_')),0,9)].palette[1]
	return enemy(id).color
static func role(id:String) -> String:
	if is_hero(id):return hero(id).weapon
	if is_boss(id):return 'boss'
	return enemy(id).role

static func weapon_name(id:String) -> String:
	var names={'hammer':'HAMMER','blaster':'BLASTER','orbit':'SCHATTENKLINGEN','mop':'WISCHMOPP','bomb':'MAYHEM-BOMBE','tools':'WERKZEUGE','flamer':'FLAMMENWERFER','cryo':'KRYOWERFER','tesla':'TESLASPULE','lance':'STAHL-LANZE','chakram':'CHAKRAM','venom':'GIFTBLASTER','splitgun':'SCHALLKANONE','arc':'LICHTWERFER','rivetgun':'NIETENWERFER'}
	return names.get(role(id),role(id).to_upper())
