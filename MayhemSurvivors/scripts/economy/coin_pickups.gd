extends RefCounted
# A packet's rarity expresses its real value. No additional reward RNG or inflation.
const NAMES=['STANDARD','UNGEWÖHNLICH','SELTEN','EPISCH']
const COLORS=[Color('#FFD166'),Color('#67ED94'),Color('#53CEFF'),Color('#E875FF')]
static func tier(value:int) -> int:return 3 if value>=25 else (2 if value>=8 else (1 if value>=4 else 0))
static func collect(game:Node,entry:Dictionary):
	var value=int(entry.get('coin',0))
	if value<=0:return
	entry.coin=0;game.coins+=value;game.earned+=value
	game.vfx.coin(entry.pos,value)
	game.sound('coin_epic' if tier(value)==3 else 'coin')
static func bank(game:Node):
	for entry in game.loot:collect(game,entry)
static func draw(game:Node,entry:Dictionary):
	var value=int(entry.get('coin',0))
	if value<=0:return
	var rank=tier(value);var color:Color=COLORS[rank];var at:Vector2=entry.pos+Vector2(13,2) if entry.xp>0 else entry.pos
	var r=11.0+rank*2
	var motion=not game.saved.settings.get('reduced_motion',false)
	var spin=.42+.58*absf(cos(game.animation_clock*4+at.x*.03)) if motion else 1.
	if rank>=2 and motion:
		var axis=Vector2.from_angle(game.animation_clock*3.)
		preload('res://scripts/combat/attack_fx.gd').shard(game,at+axis*(r+3),Vector2.UP*6,Vector2.RIGHT*3,1 if rank==3 else 3,1.)
	game.draw_texture_rect(preload('res://scripts/combat/comic_hit.gd').CREDIT,Rect2(at-Vector2(r*spin,r),Vector2(2*r*spin,2*r)),false,color)
