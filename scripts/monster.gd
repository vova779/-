extends CharacterBody3D

var game
var hp=70
var attack_cd=0.0
var speed=2.4
var player
var body_mesh:Node3D
var variant=0
var variant_override=-1
var boss=false
var anim_time=0.0
var hit_flash=0.0
var alerted=false
var attack_windup=0.0
var attack_damage_pending=0
var stagger_timer=0.0
var last_hit_point=Vector3.ZERO
var lunge_timer=0.0
var idle_phase=0.0
var sight_lost_timer=0.0

func _ready():
 variant=variant_override if variant_override>=0 else randi()%3; boss=game and game.level_index==4; hp=500 if boss else [65,105,180][variant]; speed=[3.15,2.15,1.65][variant]
 var shape=CapsuleShape3D.new(); shape.radius=.38 if variant!=2 else .62; shape.height=1.8 if variant!=2 else 2.45
 var col=CollisionShape3D.new(); col.shape=shape; add_child(col)
 body_mesh=Node3D.new(); add_child(body_mesh)
 var flesh=material([Color("75604e"),Color("4a5449"),Color("332f32")][variant]); var bone=material(Color("b0a18b")); var dark=material(Color("211d1b")); var wound=material(Color("7b2924")); var glow=material(Color("d8a34d"))
 createbox(Vector3(0,.7,0),Vector3(.56,.65,.38),dark)
 createbox(Vector3(0,1.12,0),Vector3(.7,1.0,.42),flesh)
 createbox(Vector3(0,1.65,-.03),Vector3(.48,.43,.43),flesh)
 createsphere(Vector3(0,1.88,-.2),Vector3(.28,.24,.22),flesh)
 createsphere(Vector3(0,1.52,-.28),Vector3(.24,.12,.12),dark)
 createbox(Vector3(0,1.43,-.25),Vector3(.36,.26,.08),wound)
 createbox(Vector3(0,1.76,-.27),Vector3(.3,.07,.1),dark)
 createbox(Vector3(0,1.92,-.2),Vector3(.2,.12,.08),bone)
 for side in [-1,1]:
  createbox(Vector3(side*.14,1.78,-.29),Vector3(.07,.06,.04),glow)
  createbox(Vector3(side*.48,1.05,0),Vector3(.22,.85,.2),flesh)
  createbox(Vector3(side*.53,.5,-.15),Vector3(.12,.25,.16),dark)
  createbox(Vector3(side*.18,1.22,-.23),Vector3(.08,.42,.05),bone)
  createbox(Vector3(side*.2,.35,0),Vector3(.22,.7,.23),dark)
  createbox(Vector3(side*.2,.05,-.1),Vector3(.25,.12,.35),flesh)
 createbox(Vector3(-.31,1.5,.12),Vector3(.08,.5,.08),bone)
 createbox(Vector3(.31,1.5,.12),Vector3(.08,.42,.08),wound)
 createbox(Vector3(0,.82,-.21),Vector3(.42,.06,.04),dark)
 if variant==0:
  createbox(Vector3(-.12,1.95,-.25),Vector3(.24,.12,.12),bone)
  createbox(Vector3(.42,1.4,.08),Vector3(.25,.28,.22),wound)
  createsphere(Vector3(.5,1.46,-.08),Vector3(.13,.16,.13),wound)
 elif variant==1:
  for side in [-1,1]:
   createbox(Vector3(side*.62,1.2,-.04),Vector3(.12,.65,.1),bone)
   createbox(Vector3(side*.65,.55,-.18),Vector3(.12,.22,.12),wound)
  createbox(Vector3(0,2.0,.08),Vector3(.3,.16,.22),dark)
  for side in [-1,1]: createsphere(Vector3(side*.14,1.92,-.28),Vector3(.06,.06,.05),glow)
 else:
  createbox(Vector3(0,2.0,.08),Vector3(.8,.25,.3),flesh)
  createbox(Vector3(0,1.2,-.25),Vector3(.55,.65,.08),wound)
  for n in range(5): createbox(Vector3(-.34+n*.17,1.1,-.29),Vector3(.05,.38,.05),bone)
  for side in [-1,1]:
   createbox(Vector3(side*.68,1.45,0),Vector3(.35,.6,.32),flesh)
   createsphere(Vector3(side*.72,1.2,-.25),Vector3(.2,.15,.16),bone)
 if boss:
  body_mesh.scale=Vector3(1.5,1.5,1.5)
  var tag=Label3D.new(); tag.text="ЭКСПЕРИМЕНТ №17"; tag.position=Vector3(0,3.3,0); tag.font_size=32; tag.modulate=Color("c73b2d"); add_child(tag)
  var boss_light=OmniLight3D.new(); boss_light.light_color=Color("a51d17"); boss_light.light_energy=1.3; boss_light.omni_range=5; boss_light.position=Vector3(0,1.7,-.35); body_mesh.add_child(boss_light)
 player=get_tree().get_first_node_in_group("player")

func createsphere(pos,scale_size,material):
 var mi=MeshInstance3D.new(); var mesh=SphereMesh.new(); mesh.radius=.5; mesh.height=1; mi.mesh=mesh; mi.position=pos; mi.scale=scale_size; mi.material_override=material; body_mesh.add_child(mi)
func createbox(pos,size,material):
 var mi=MeshInstance3D.new(); var mesh=BoxMesh.new(); mesh.size=size; mi.mesh=mesh; mi.position=pos; mi.material_override=material; body_mesh.add_child(mi)
func material(c):var m=StandardMaterial3D.new();m.albedo_color=c;m.roughness=.9;return m
func is_headshot(point):
 var local=to_local(point)
 return local.y>1.68
func _physics_process(delta):
 if not player or player.dead or get_tree().paused:return
 attack_cd=max(0,attack_cd-delta); anim_time+=delta
 idle_phase+=delta
 lunge_timer=max(0.0,lunge_timer-delta)
 stagger_timer=max(0,stagger_timer-delta)
 if attack_windup>0:
  attack_windup-=delta
  if attack_windup<=0 and attack_damage_pending>0 and player and not player.dead:
   if global_position.distance_to(player.global_position)<2.05: player.take_damage(attack_damage_pending)
   attack_damage_pending=0
 body_mesh.position.y=sin(anim_time*5)*.045
 body_mesh.rotation.z=sin(anim_time*3.4)*.025
 var to_player=player.global_position-global_position; to_player.y=0; var dist=to_player.length()
 var visible_to_player=has_line_of_sight()
 if dist<30 and (visible_to_player or sight_lost_timer>0):
  alerted=true
  if visible_to_player: sight_lost_timer=2.8
  else: sight_lost_timer=max(0.0,sight_lost_timer-delta)
  if dist>1.55:
   look_at(Vector3(player.global_position.x,global_position.y,player.global_position.z),Vector3.UP)
   if stagger_timer<=0:
    var acceleration=7.5 if variant==1 else 5.2
    var target_speed=speed*1.45 if variant==1 and dist>7 else speed
    if lunge_timer>0: target_speed*=1.8
    velocity.x=move_toward(velocity.x,to_player.normalized().x*target_speed,acceleration*delta)
    velocity.z=move_toward(velocity.z,to_player.normalized().z*target_speed,acceleration*delta)
   else:
    velocity.x=move_toward(velocity.x,0,10*delta); velocity.z=move_toward(velocity.z,0,10*delta)
   velocity.y=-.25; move_and_slide()
  elif attack_cd<=0 and attack_windup<=0:
   attack_windup=.42 if variant==2 or boss else .28
   lunge_timer=.18
   attack_damage_pending=38 if boss else [9,16,27][variant]
   attack_cd=[1.15,.95,1.35][variant] if not boss else 2.3
   body_mesh.scale=Vector3(.92,1.12,.92)
   if game:game.play_monster_sound()
 else:
  sight_lost_timer=max(0.0,sight_lost_timer-delta)
  if sight_lost_timer<=0:
   velocity.x=move_toward(velocity.x,0,5*delta);velocity.z=move_toward(velocity.z,0,5*delta)
 if hit_flash>0:hit_flash-=delta
 if attack_windup<=0 and body_mesh.scale!=Vector3.ONE and stagger_timer<=0: body_mesh.scale=Vector3.ONE

func has_line_of_sight():
 if not player: return false
 var origin=global_position+Vector3(0,1.35,0)
 var target=player.global_position+Vector3(0,1.35,0)
 var query=PhysicsRayQueryParameters3D.create(origin,target)
 query.exclude=[self]
 var hit=get_world_3d().direct_space_state.intersect_ray(query)
 return hit.is_empty() or hit.collider==player

func take_damage(d,point=Vector3.ZERO):
 hp-=d
 last_hit_point=point
 stagger_timer=.18 if not boss else .08
 hit_flash=.16
 body_mesh.scale=Vector3(1.14,.9,1.14) if not boss else Vector3(1.04,.96,1.04)
 get_tree().create_timer(.11).timeout.connect(func():if is_instance_valid(body_mesh) and attack_windup<=0:body_mesh.scale=Vector3.ONE)
 if hp<=0:
  if game:game.enemy_killed(global_position)
  queue_free()
