extends Node2D
const IDS=['scrapyard','reactor','docks','foundry','gardens','frost','storm','crystal','carnival','void']
const BOUNDS=Rect2(-300,-200,3000,2000)
const Machinery=preload('res://scripts/presentation/arena_machinery.gd')
const SHADER=preload('res://assets/environments/living_arena.gdshader')
var game_ref:WeakRef
var game:
 get:return game_ref.get_ref()
var surface:Texture2D
var current_id=''
var clock=0.0
var uploaded_time=-1.0
var animation_enabled=false
var detail=0
var fx:ShaderMaterial
var machinery
# Elliptical inner-blade masks measured from the actual source illustrations.
static func rotor_recipe(id:String) -> Array:
 if id=='reactor':return [Vector4(.057,.925,.038,.052),Vector4(.946,.925,.038,.052)]
 if id=='frost':return [Vector4(.065,.925,.043,.058),Vector4(.937,.925,.043,.058)]
 if id=='storm':return [Vector4(.060,.913,.048,.052),Vector4(.942,.913,.048,.052)]
 if id=='docks':return [Vector4(.946,.115,.047,.072),Vector4.ZERO]
 return [Vector4.ZERO,Vector4.ZERO]
static func speaker_recipe(id:String) -> Array:
 return [Vector4(.052,.161,.029,.041),Vector4(.945,.161,.029,.041)] if id=='carnival' else [Vector4.ZERO,Vector4.ZERO]
func _ready():
 name='LivingArena';z_index=-100
 fx=ShaderMaterial.new();fx.shader=SHADER;fx.resource_local_to_scene=true
 machinery=Machinery.new();add_child(machinery)
 refresh()
func refresh():
 var g=game
 if not is_instance_valid(g):return
 visible=g.united!=null and g.united.enabled and g.state in [g.State.COMBAT,g.State.PAUSED,g.State.LEVEL_UP,g.State.SHOP,g.State.WAVE_PREPARATION]
 if not visible:return
 var id=g.arena_id if g.arena_id in IDS else 'scrapyard'
 var next_detail=2 if g.saved.settings.quality=='HIGH' else (1 if g.saved.settings.quality=='MEDIUM' else 0)
 var moving=next_detail>0 and not g.saved.settings.get('reduced_motion',false)
 var time=float(g.run_time)
 machinery.configure(id,time,g.saved.settings.quality,bool(g.saved.settings.get('reduced_motion',false)))
 if id!=current_id:
  current_id=id;surface=g.Arenas.texture(id)
  fx.set_shader_parameter('arena_kind',IDS.find(id))
  var rotors=rotor_recipe(id);var speakers=speaker_recipe(id)
  fx.set_shader_parameter('rotor_a',rotors[0]);fx.set_shader_parameter('rotor_b',rotors[1]);fx.set_shader_parameter('speaker_a',speakers[0]);fx.set_shader_parameter('speaker_b',speakers[1])
  queue_redraw()
 if moving!=animation_enabled or next_detail!=detail:
  animation_enabled=moving;detail=next_detail;material=fx if moving else null
  fx.set_shader_parameter('detail',1.0 if detail==2 else .5);queue_redraw()
 if clock!=time:
  clock=time
  if moving:fx.set_shader_parameter('clock_seconds',clock);uploaded_time=clock
 # Re-enabling motion must update time even if a paused run did not advance.
 if moving and uploaded_time!=clock:fx.set_shader_parameter('clock_seconds',clock);uploaded_time=clock
func _draw():
 if surface:draw_texture_rect(surface,BOUNDS,false)
