extends SceneTree
const Files=preload('res://tests/beta_test_files.gd')
const Pilot=preload('res://tests/campaign_pilot.gd')
const Checkpoint=preload('res://scripts/progression/run_checkpoint.gd')
var g
func _initialize():call_deferred('run')
func run():
 var path='user://beta_test_trailer_run';Files.clear(path);DirAccess.make_dir_recursive_absolute(path)
 g=load('res://scenes/boot/main.tscn').instantiate();g.test_mode=true;g.profile_root=path;root.add_child(g);g.set_physics_process(false)
 var results=[]
 for attempt in range(5):
  var initial=370013+attempt;seed(initial)
  g.main_menu();g.saved=g.default_save();g.selected=1;g.selected_difficulty='normal';g.arena_id='scrapyard';g.run_mode='campaign';g.start_run(true);g.rng.seed=initial
  var pilot=Pilot.new(g);var rows=[];var seen={};var snapshots={};var budget=0
  while g.state not in [g.State.VICTORY,g.State.GAME_OVER] and budget<60000:
   if g.state==g.State.COMBAT:
    if not seen.has(g.wave_number):
     seen[g.wave_number]=g.run_time
     var row={'wave':g.wave_number,'start':g.run_time,'hp':g.hp,'max_hp':g.max_hp,'level':g.level,'coins':g.coins,'kills':g.kills,'weapons':g.weapons.duplicate(true)};rows.append(row);print('RUN ',attempt,' WAVE ',g.wave_number,' hp=',g.hp,' level=',g.level,' loadout=',g.weapon_summary())
    if g.run_time-float(seen[g.wave_number])>=2.0 and not snapshots.has(g.wave_number):
     snapshots[g.wave_number]=Checkpoint.capture(g,'trailer-review','trailer-review-'+str(initial))
    if g.wave_number%2==1 and g.run_time-float(seen[g.wave_number])>12:
     var key='peak_'+str(g.wave_number);var score=g.enemies.size()*3+g.shots.filter(func(shot):return shot.active).size()
     if score>int(seen.get(key,-1)):
      seen[key]=score;snapshots[key]=Checkpoint.capture(g,'trailer-review','trailer-review-'+str(initial))
    pilot.step()
   else:pilot.menus()
   budget+=1
   if budget%240==0:await process_frame
  var result={'seed':initial,'victory':g.state==g.State.VICTORY,'wave':g.wave_number,'time':g.run_time,'hp':g.hp,'level':g.level,'kills':g.kills,'damage':g.dealt,'earned':g.earned,'loadout':g.weapon_summary(),'waves':rows,'simulation_steps':pilot.steps,'timing_status':'fixed --fixed-fps 60; acceptance run','rules':'normal campaign, fresh Sparky profile, real upgrades/offers, no inflated HP, no invulnerability or forced kills'}
  results.append(result);print('PLAYTHROUGH RESULT ',JSON.stringify(result))
  if result.victory:
   DirAccess.make_dir_recursive_absolute('res://tests/trailer_run')
   for wave in snapshots:
    var filename=('wave_%02d' % wave) if wave is int else str(wave)
    var f=FileAccess.open('res://tests/trailer_run/'+filename+'.json',FileAccess.WRITE);f.store_string(JSON.stringify(snapshots[wave]))
   break
 var f=FileAccess.open('res://tests/trailer_run_report.json',FileAccess.WRITE);f.store_string(JSON.stringify(results,'  '))
 g.main_menu();g.free();await process_frame;Files.clear(path);quit(0 if results.back().victory else 1)
