extends RefCounted
var game
var steps=0
func _init(g):game=g
func move() -> Vector2:
 var at:Vector2=game.player.position
 var angle=atan2((at.y-800)/470.0,(at.x-1200)/760.0)+.24
 var goal=Vector2(1200+cos(angle)*600,800+sin(angle)*340)
 var target=game.nearest(at,3000)
 if target!=null and at.distance_to(target.pos)>310:goal=at+(at.direction_to(target.pos)*.8+at.direction_to(goal)*.25).normalized()*250
 var best=-INF;var axis=Vector2.ZERO
 for i in range(24):
  var direction=Vector2.from_angle(i*TAU/24)
  var future=at+direction*game.speed*.6
  var score=-future.distance_to(goal)*.3
  if future.x<110 or future.x>2290 or future.y<110 or future.y>1490:score-=10000
  for e in game.enemies:
   var gap=future.distance_to(e.pos)-float(e.radius)-27
   if gap<120:score-=pow(maxf(0,120-gap),2)*.08
  for s in game.shots:
   if s.active and s.hostile:
    var gap=future.distance_to(s.pos+s.vel*.3)
    if gap<75:score-=(75-gap)*4
  for h in game.united.enemies.hazards:
   if game.united.enemies.contains(h,future):score-=1800
  for h in game.encounters.hazards:
   if game.encounters.contains(h,future):score-=1800
  for h in game.arena_hazards.items:
   if game.arena_hazards.contains(h,future):score-=1800
  if score>best:best=score;axis=direction
 return axis
func step():
 var actual=game.get_physics_process_delta_time() if Engine.is_in_physics_frame() else game.get_process_delta_time()
 assert(absf(actual-1.0/60)<.00001,"Pilot must use a real or fixed 60 Hz simulation clock")
 if steps%6==0:
  game.move_input=move();game.camera.reset_smoothing();game.camera.force_update_scroll()
  var danger=game.enemies.any(func(e):return e.pos.distance_to(game.player.position)<260)
  if danger and game.hero_ability.ready_to_use():game.hero_ability.activate()
 steps+=1;game._physics_process(1.0/60)
func score_upgrade(id:String) -> float:
 var scores={'multi':110,'armor':85 if game.armor<6 else 42,'rapid':80,'damage':76,'vital':60,'crit':55,'magnet':35,'speed':65 if game.speed<240 else 22,'projectile':15,'heal':0}
 if id=='heal':return 125 if game.hp<game.max_hp*.55 else 20
 if id=='vital' and game.hp<game.max_hp*.6:return 120
 return scores.get(id,20)
func menus():
 if game.state==game.State.LEVEL_UP:
  var choice=game.level_choices[0][0]
  for u in game.level_choices:
   if score_upgrade(u[0])>score_upgrade(choice):choice=u[0]
  game.apply_upgrade(choice);game.if_more_levels()
 elif game.state==game.State.WAVE_PREPARATION:game.begin_wave()
 elif game.state==game.State.SHOP:
  while not game.encounters.rewards.is_empty():game.encounters.claim(game.encounters.rewards[0].id,'vital' if game.hp<game.max_hp*.6 else 'damage')
  var pending=game.pending_specialization()
  if not pending.is_empty():
   game.choose_specialization(pending.id,{'blaster':'blast','splitgun':'barrage','arc':'storm'}.get(pending.id,game.Specs.choices(pending.id)[0]));return
  # Buy actual offered weapon levels first, then reserve coins for a useful reroll.
  for i in range(game.offers.size()):
   var o=game.offers[i]
   if o.type=='weapon' and not o.get('sold',false) and o.price<=game.coins:
    if game.buy_offer(i):return
  var reserve=int((18+game.wave_number*5)*(1+game.weapon_level('blaster')*.3))
  var reroll_cost=0 if game.rerolls==0 else 5+game.rerolls*3
  if game.weapon_level('blaster')<5 and game.rerolls<6 and game.coins>=reserve+reroll_cost:
   game.reroll_shop();return
  var pick=-1;var best=0.0
  for i in range(game.offers.size()):
   var o=game.offers[i]
   if o.get('sold',false) or o.price>game.coins:continue
   if game.weapon_level('blaster')<5 and game.coins-o.price<reserve and o.id!='heal':continue
   var score=score_upgrade(o.id) if o.type=='upgrade' else 45
   if score>best:best=score;pick=i
  if pick>=0 and game.buy_offer(pick):return
  if game.rerolls==0:game.reroll_shop();return
  game.next_shop_wave()
