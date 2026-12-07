extends RefCounted
const STARTERS={'bruiser':preload('res://assets/style/bruiser.svg'),'sparky':preload('res://assets/style/sparky.svg')}
const GLOVE=preload('res://assets/style/glove.svg')
const Comic=preload('res://scripts/expansion/comic_art.gd')
# Shared bodies contain NO arms/hands; portraits and gameplay use the same rig.
# Exactly two arms and glove components are attached by CombatVisuals at runtime.
const TEXTURE = preload('res://assets/characters/heroes_atlas.png')
const GAMEPLAY_TEXTURE = preload('res://assets/characters/hero_rig.png')
const CELL_SIZE = Vector2(512,512)
const INDICES = {'bruiser':0,'sparky':1,'shade':2}
static func region(kind:String,_gameplay:bool=false) -> Rect2:return Rect2(0,0,360,360) if STARTERS.has(kind) else Comic.hero(kind)
static func body_region(kind:String) -> Rect2:return Rect2(0,0,360,360) if STARTERS.has(kind) else Comic.hero(kind)
static func hand_region(kind:String) -> Rect2:return Rect2(0,0,96,96) if STARTERS.has(kind) else Comic.glove()
const TWINKLE=preload('res://assets/characters/twinkle_atlas.png')
const KICKSY=preload('res://assets/characters/kicksy_atlas.png')
const STEELFIST=preload('res://assets/characters/steelfist_atlas.png')
static func hand_texture(kind:String='') -> Texture2D:return GLOVE if STARTERS.has(kind) else Comic.HEROES
static func texture(_kind:String,_gameplay:bool=false) -> Texture2D:return STARTERS.get(_kind,Comic.hero_texture(_kind))

static func shoulders(kind:String) -> Array:return Comic.shoulders(kind)
