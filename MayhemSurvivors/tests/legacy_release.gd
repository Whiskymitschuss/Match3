extends RefCounted
# Historical mechanic fixtures deliberately exercise the pre-0.21 boss schedule.
# Current production rules, content and art are covered by united_test/soak/capture.
static func apply(game:Node2D):
	# The classic core also retains centre-based target acquisition for frozen traces.
	game.united.enabled=false
	# Historical fixtures use a fresh session even when the user profile remembers a world.
	game.selected=0;game.arena_id='scrapyard';game.selected_difficulty='normal';game.run_mode='campaign'
	game.arena_definition=game.Arenas.definition('scrapyard')

	# Frozen v0.2-era Bruiser data, before the production v0.32.2 melee rebalance.
	game.characters[0].armor=0
	game.weapon_data.hammer.reach=100
