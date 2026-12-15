extends RefCounted
const Roster=preload('res://scripts/core/roster.gd')
# Persistent collection model. Card RNG is independent from combat RNG.
const HEROES=Roster.HEROES
const STARTERS=Roster.STARTERS
const ALLOWED=Roster.ALLOWED
const SLOTS=['head','body','feet','weapon','item','spell','skin']
static var cache:Dictionary={}
static func catalog() -> Dictionary:
	if cache.is_empty():cache=JSON.parse_string(FileAccess.get_file_as_string('res://data/collection/catalog.json'))
	return cache
static func number(value,fallback:int=0,maximum:int=1000000000) -> int:
	if not (value is int or value is float) or not is_finite(float(value)):return fallback
	return clampi(int(value),0,maximum)
static func empty_loadout(hero:String) -> Dictionary:return {'head':'','body':'','feet':'','weapon':STARTERS[hero],'item':'','spell':'','skin':''}
static func defaults() -> Dictionary:
	var loadouts={}
	for hero in HEROES:loadouts[hero]=empty_loadout(hero)
	return {'version':2,'heroes':['bruiser','sparky'],'levels':{'hammer':1,'blaster':1},'loadouts':loadouts,'parts':0,'opened':0,'seed':maxi(1,int(Time.get_unix_time_from_system()*1000+Time.get_ticks_usec())%2147483646),'history':[],'pending':{}}
static func clean(source) -> Dictionary:
	var result=defaults()
	if not source is Dictionary:return result
	for key in ['parts','opened']:result[key]=number(source.get(key))
	result.seed=maxi(1,number(source.get('seed'),result.seed,2147483646))
	if source.get('heroes') is Array:
		for id in HEROES:
			if source.heroes.has(id) and not result.heroes.has(id):result.heroes.append(id)
	if source.get('levels') is Dictionary:
		for id in catalog().items:
			var rank=number(source.levels.get(id),0,5)
			if rank>0:result.levels[id]=rank if catalog().items[id].ranked else 1
	for hero in result.heroes:result.levels[STARTERS[hero]]=maxi(1,int(result.levels.get(STARTERS[hero],1)))
	if source.get('loadouts') is Dictionary:
		for hero in HEROES:
			var loadout=source.loadouts.get(hero)
			if not loadout is Dictionary:continue
			for slot in SLOTS:
				var id=loadout.get(slot)
				if id=='' and slot!='weapon':result.loadouts[hero][slot]='';continue
				if id is String and result.levels.has(id) and catalog().items[id].slot==slot and (slot!='weapon' or ALLOWED[hero].has(id)):result.loadouts[hero][slot]=id
	var entries=source.get('history',[])
	if entries is Array:
		for entry in entries:
			var receipt=clean_receipt(entry)
			if not receipt.is_empty():result.history.append(receipt)
			if result.history.size()>=20:break
	result.pending=clean_receipt(source.get('pending'))
	return result
# Existing v1 draws were committed before presentation. Keep fighter receipts
# and owned items. Convert unused tickets once when reading the old schema.
static func legacy_credit(source) -> int:
	if not source is Dictionary or number(source.get('version'))>=2 or not source.get('tickets') is Dictionary:return 0
	var prices={'crew':100,'arsenal':60,'style':40}
	var total=0
	for k in prices:total+=number(source.tickets.get(k))*prices[k]
	return mini(total,1000000000)
static func clean_receipt(data) -> Dictionary:
	if not data is Dictionary or not HEROES.has(data.get('id')):return {}
	if data.get('hero',true)!=true or data.get('duplicate',false)==true:return {}
	return {'id':data.id,'serial':number(data.get('serial'))}
const PRICE=100
const WEIGHTS={'NORMAL':50,'SELTEN':30,'EPISCH':15,'LEGENDÄR':5}
const TINT={'NORMAL':Color('#C2E8EB'),'SELTEN':Color('#35CFFF'),'EPISCH':Color('#F182FF'),'LEGENDÄR':Color('#FFD31B')}
static func rarity(id:String) -> String:return catalog().heroes[id].rarity
static func odds(saved:Dictionary) -> Dictionary:
	# Empty tiers drop out. Each missing fighter in a tier is equally likely.
	var tiers={}
	var total=0
	for key in WEIGHTS:
		var ids=[]
		for id in HEROES:
			if not saved.collection.heroes.has(id) and rarity(id)==key:ids.append(id)
		var weight=0 if ids.is_empty() else WEIGHTS[key]
		tiers[key]={'ids':ids,'weight':weight,'chance':0.0}
		total+=weight
	if total>0:
		for tier in tiers.values():tier.chance=float(tier.weight)/total
	return tiers
static func card_goal(saved:Dictionary) -> Dictionary:
	var missing=HEROES.size()-saved.collection.heroes.size()
	var need=maxi(0,PRICE-int(saved.meta.coins))
	var pending=not saved.collection.pending.is_empty()
	var label='NOCH %d STUDIO-COINS BIS ZUR NÄCHSTEN KARTE' % need if need>0 else 'KARTENPÄCKCHEN BEREIT'
	if missing<=0:label='DEINE CREW IST VOLLSTÄNDIG'
	if pending:label='DEINE NEUE KARTE WARTET'
	return {'ready':not pending and missing>0 and need==0,'missing':missing,'needed':need,'label':label}
static func draw_card(saved:Dictionary) -> Dictionary:
	if not card_goal(saved).ready:return {}
	var state=saved.collection
	var tiers=odds(saved)
	var total=0
	for tier in tiers.values():total+=tier.weight
	if total==0:return {}
	var rng=RandomNumberGenerator.new();rng.seed=state.seed
	var roll=rng.randi_range(1,total)
	for tier in tiers.values():
		roll-=tier.weight
		if roll>0:continue
		var id=tier.ids[rng.randi_range(0,tier.ids.size()-1)]
		saved.meta.coins-=PRICE
		state.heroes.append(id)
		state.levels[STARTERS[id]]=maxi(1,int(state.levels.get(STARTERS[id],1)))
		state.seed=rng.randi_range(1,2147483646)
		state.opened+=1
		state.pending={'id':id,'serial':state.opened}
		state.history.push_front(state.pending.duplicate())
		if state.history.size()>20:state.history.resize(20)
		saved.unlocked=state.heroes.duplicate()
		return state.pending.duplicate()
	return {}
static func acknowledge(saved:Dictionary,serial:int) -> bool:
	if saved.collection.pending.is_empty() or int(saved.collection.pending.serial)!=serial:return false
	saved.collection.pending.clear();return true
static func buy_item(saved:Dictionary,id:String) -> bool:
	if not catalog().items.has(id) or saved.collection.levels.has(id) or saved.meta.owned.has(id):return false
	var d=catalog().items[id]
	if d.slot=='deco' or saved.meta.coins<int(d.price):return false
	saved.meta.coins-=int(d.price)
	saved.collection.levels[id]=1
	return true
static func salvage(saved:Dictionary) -> bool:
	if saved.meta.coins<20 or saved.collection.parts>999999980:return false
	saved.meta.coins-=20;saved.collection.parts+=20
	return true
static func upgrade(saved:Dictionary,id:String) -> bool:
	if not catalog().items.has(id) or not saved.collection.levels.has(id) or not catalog().items[id].ranked:return false
	var rank=int(saved.collection.levels[id])
	if rank>=5:return false
	var cost=int(catalog().upgrade_costs[rank-1])
	if saved.collection.parts<cost:return false
	saved.collection.parts-=cost;saved.collection.levels[id]=rank+1;return true
static func equip(saved:Dictionary,hero:String,id:String) -> bool:
	if not HEROES.has(hero) or not saved.collection.heroes.has(hero) or not saved.collection.levels.has(id) or not catalog().items.has(id):return false
	var slot:String=catalog().items[id].slot
	if slot=='deco':
		if not saved.meta.owned.has(id):return false
		saved.meta.equipped[catalog().items[id].group]=id;return true
	if slot=='weapon' and not ALLOWED[hero].has(id):return false
	saved.collection.loadouts[hero][slot]=id;return true
static func starter(saved:Dictionary,hero:String) -> String:
	var id:String=saved.collection.loadouts[hero].weapon
	return id if saved.collection.levels.has(id) and ALLOWED[hero].has(id) else STARTERS[hero]
static func snapshot(saved:Dictionary,hero:String) -> Dictionary:
	var result={'hp':0.0,'armor':0.0,'speed':0.0,'magnet':0.0,'weapon_bonus':{},'spell':'','spell_rank':0,'skin':''}
	var loadout=saved.collection.loadouts[hero]
	for slot in ['head','body','feet','item']:
		var id:String=loadout[slot]
		if not saved.collection.levels.has(id):continue
		var definition=catalog().items[id]
		for key in definition.get('mods',{}):result[key]+=float(definition.mods[key])*int(saved.collection.levels[id])
	for id in ALLOWED[hero]:result.weapon_bonus[id]=.02*maxi(0,int(saved.collection.levels.get(id,1))-1)
	result.spell=loadout.spell;result.spell_rank=int(saved.collection.levels.get(loadout.spell,0));result.skin=loadout.skin
	return result
static func run_reward(saved:Dictionary,mode:String,waves:int,kills:int,won:bool) -> int:
	if mode=='tutorial':return 0
	var coins=int(reward_breakdown(mode,waves,kills,won).total)
	saved.meta.coins=mini(1000000000,saved.meta.coins+coins);saved.meta.earned=mini(1000000000,saved.meta.earned+coins);return coins
static func reward_breakdown(mode:String,waves:int,kills:int,won:bool) -> Dictionary:
	var result={'waves':0,'kills':0,'victory':0,'total':0}
	if mode=='tutorial':return result
	result.waves=clampi(waves*5,0,500)
	result.kills=mini(500-result.waves,mini(10,maxi(0,kills)/50))
	result.victory=mini(500-result.waves-result.kills,20 if won and mode=='campaign' else 0)
	result.total=result.waves+result.kills+result.victory
	return result
