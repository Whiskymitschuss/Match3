extends SceneTree
# Standalone collection, economy, ownership and opening receipt checks.
const C=preload('res://scripts/progression/collection.gd')
const R=preload('res://scripts/progression/daily_rewards.gd')
var passed=0
var failed=0
func _initialize():call_deferred('run')
func check(ok:bool,label:String):
	if ok:passed+=1;print('PASS ',label)
	else:failed+=1;push_error('FAIL '+label)
func fresh() -> Dictionary:return {'collection':C.defaults(),'meta':R.defaults(),'unlocked':['bruiser']}
func run():
	var s=fresh();s.collection.seed=17018
	check(s.collection.heroes==['bruiser','sparky'] and s.collection.levels=={'hammer':1,'blaster':1},'Starter heroes and blueprints only')
	check(C.catalog().heroes.size()==15 and C.catalog().items.size()==39,'Full roster and equipment')
	check(C.draw_card(s).is_empty() and not C.card_goal(s).ready,'Empty wallet cannot draw')
	s.meta.coins=1400
	var same=s.duplicate(true)
	var odds=C.odds(s)
	for tier in odds:check(is_equal_approx(odds[tier].chance,C.WEIGHTS[tier]/100.),'Exact odds '+tier)
	for i in 13:
		var old=s.collection.heroes.duplicate()
		var receipt=C.draw_card(s)
		check(C.draw_card(same)==receipt and not receipt.is_empty(),'Seeded draw '+str(i))
		check(not old.has(receipt.id) and s.collection.heroes.has(receipt.id) and s.collection.levels.has(C.STARTERS[receipt.id]),'New fighter and weapon')
		check(s.meta.coins==1400-(i+1)*100 and C.draw_card(s).is_empty(),'Only one charge while pending')
		check(not C.acknowledge(s,-1) and C.acknowledge(s,receipt.serial) and C.acknowledge(same,receipt.serial),'Acknowledge once')
	check(s.collection.heroes.size()==15 and s.collection.history.size()==13,'All fighters after 13 draws')
	check(C.draw_card(s).is_empty() and s.meta.coins==100 and not C.card_goal(s).ready,'No spend after completion')
	s=fresh();s.meta.coins=140
	check(not C.buy_item(s,'unknown') and not C.buy_item(s,'hammer'),'Reject forged and owned item')
	check(C.buy_item(s,'splitgun') and s.meta.coins==80 and not C.buy_item(s,'splitgun'),'Direct buy only once')
	check(C.salvage(s) and s.meta.coins==60 and s.collection.parts==20,'Permanent parts still obtainable')
	s.collection.heroes=C.HEROES.slice(0,14)
	check(C.odds(s).NORMAL.chance==1.0 and C.odds(s).EPISCH.chance==0.,'Last card odds')































	s=fresh();s.collection.parts=190
	for i in range(4):check(C.upgrade(s,'hammer'),'Actual weapon rank upgrade '+str(i+1))
	check(s.collection.levels.hammer==5 and s.collection.parts==0,'Four upgrades reach rank5 with exact cost')
	check(not C.upgrade(s,'hammer') and s.collection.parts==0,'Maximum rank cannot consume more parts')
	check(absf(C.snapshot(s,'bruiser').weapon_bonus.hammer-.08)<.000001,'Rank5 gives8 percent weapon damage')
	check(not C.upgrade(s,'neon_visor') and not C.upgrade(s,'forged'),'Unowned and unknown upgrades rejected')
	s=fresh();s.collection.levels.blaster=1
	check(not C.equip(s,'bruiser','blaster'),'Weapon class binding enforced')
	check(not C.equip(s,'shade','orbit'),'Locked fighter cannot equip')
	s.collection.heroes.append('sparky')
	check(C.equip(s,'sparky','blaster'),'Unlocked compatible fighter can equip')
	s.collection.levels.splitgun=1
	check(C.equip(s,'sparky','splitgun') and C.starter(s,'sparky')=='splitgun','Alternative starter selection')
	s.collection.levels.reactor_plate=3;s.collection.levels.neon_soles=2;s.collection.levels.heart_module=4;s.collection.levels.frost_nova=2
	for id in ['reactor_plate','neon_soles','heart_module','frost_nova']:check(C.equip(s,'sparky',id),'Equip slot '+id)
	var snap=C.snapshot(s,'sparky')
	check(snap.hp==20 and snap.armor==3 and absf(snap.speed-.02)<.000001 and snap.spell=='frost_nova' and snap.spell_rank==2,'Combat snapshot records actual gear modifiers')
	s.collection.levels.reactor_plate=5
	check(snap.armor==3,'Snapshot detached from later inventory changes')
	s.collection.levels.comet=1;s.meta.owned.append('comet')
	check(C.equip(s,'sparky','comet') and s.meta.equipped.ring=='comet','Decoration interoperates with existing cosmetic wallet')
	var dirty={'heroes':['forged','sparky','sparky'],'levels':{'hammer':999,'forged':5},'parts':-7,'pity':999,'seed':0,'tickets':{'crew':-1},'pending':{'id':'forged','case':'crew','hero':true}}
	var clean=C.clean(dirty)
	check(clean.heroes==['bruiser','sparky'] and clean.levels.hammer==5 and not clean.levels.has('forged'),'Corrupt and duplicate IDs sanitized')
	check(clean.parts==0 and clean.seed==1 and not clean.has('tickets') and clean.pending.is_empty(),'Legacy invalid counters sanitized')
	var before=s.meta.coins
	check(C.run_reward(s,'tutorial',10,1000,true)==0 and s.meta.coins==before,'Training cannot fund cases')
	check(C.run_reward(s,'campaign',10,600,true)==80 and s.meta.coins==before+80,'Completed run funds permanent wallet')
	check(C.run_reward(s,'campaign',0,0,false)==0,'Empty abandoned run gives no reward')
	check(C.run_reward(s,'endless',10000,100000,false)==500,'Run reward has defined cap')
	print('COLLECTION MODEL RESULT ',passed,' passed, ',failed,' failed');quit(1 if failed else 0)
