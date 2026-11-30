extends CharacterBody3D

var game
var health = 100
var speed = 5.4
var sprint = 8.2
var weapon_index = 0
var weapon_name = "ПМ"
var ammo_sizes = [12, 6, 30]
var ammo_reserves = [72, 36, 180]
var magazines = [12, 6, 30]
var damages = [34, 90, 23]
var cooldowns = [.24, .88, .095]
var reload_times = [1.25, 2.5, 1.65]
var reload_left = 0.0
var fire_timer = 0.0
var gravity = 18.0
var bob = 0.0
var camera: Camera3D
var flashlight: SpotLight3D
var collision_capsule: CollisionShape3D
var crouched=false
var weapon_root: Node3D
var weapon_mesh: Node3D
var flash: OmniLight3D
var look_sens = .0022
var dead = false
var medkits = 2
var recoil = 0.0
var weapon_sway = Vector2.ZERO
var stamina=100.0
var stamina_regen_delay=0.0
var reload_phase=0.0
var muzzle_flash_mesh:MeshInstance3D
var ammo_label:Label
var footstep_timer=0.0
var footstep_audio:AudioStreamPlayer3D
var hit_confirm_timer=0.0
var weapon_kick=0.0
var last_shot_time=0.0

func _ready():
 add_to_group("player")
 setup_inputs()
 var col=CollisionShape3D.new(); var shape=CapsuleShape3D.new(); shape.radius=.35; shape.height=1.75; col.shape=shape; add_child(col); collision_capsule=col
 camera=Camera3D.new(); camera.position=Vector3(0,1.48,0); camera.current=true; camera.fov=78; camera.far=85; add_child(camera)
 flashlight=SpotLight3D.new(); flashlight.position=Vector3(0,0,-.1); flashlight.rotation.x=-.08; flashlight.light_energy=2.5; flashlight.spot_range=24; flashlight.spot_angle=38; flashlight.shadow_enabled=true; camera.add_child(flashlight)
 weapon_root=Node3D.new(); weapon_root.position=Vector3(.34,-.3,-.6); camera.add_child(weapon_root); build_weapon()
 flash=OmniLight3D.new(); flash.position=Vector3(0,0,-1); flash.light_energy=0; flash.omni_range=4; camera.add_child(flash)
 footstep_audio=AudioStreamPlayer3D.new(); footstep_audio.stream=load("res://assets/audio/footstep.wav"); footstep_audio.volume_db=-9; footstep_audio.max_distance=16; add_child(footstep_audio)

func setup_inputs():
 for action in ["move_left","move_right","move_forward","move_back"]:
  if not InputMap.has_action(action): InputMap.add_action(action)
 var bindings={"move_left":KEY_A,"move_right":KEY_D,"move_forward":KEY_W,"move_back":KEY_S}
 for action in bindings:
  var ev=InputEventKey.new(); ev.keycode=bindings[action]; InputMap.action_add_event(action,ev)

func _input(event):
 if dead or get_tree().paused:return
 if event is InputEventMouseMotion and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:
  rotate_y(-event.relative.x*look_sens); camera.rotate_x(-event.relative.y*look_sens); camera.rotation.x=clamp(camera.rotation.x,-1.48,1.48)
 if event is InputEventMouseButton and event.pressed:
  if event.button_index==MOUSE_BUTTON_WHEEL_UP: equip((weapon_index+2)%3)
  if event.button_index==MOUSE_BUTTON_WHEEL_DOWN: equip((weapon_index+1)%3)
 if event is InputEventKey and event.pressed and not event.echo:
  if event.keycode==KEY_1: equip(0)
  if event.keycode==KEY_2: equip(1)
  if event.keycode==KEY_3: equip(2)
  if event.keycode==KEY_R: reload()
  if event.keycode==KEY_E: interact()
  if event.keycode==KEY_Q: use_medkit()
  if event.keycode==KEY_C: toggle_crouch()
  if event.keycode==KEY_F: toggle_flashlight()

func _physics_process(delta):
 if dead or get_tree().paused:return
 hit_confirm_timer=max(0.0,hit_confirm_timer-delta)
 weapon_kick=move_toward(weapon_kick,0,delta*2.6)
 fire_timer=max(0,fire_timer-delta)
 if reload_left>0:
  reload_left-=delta
  if reload_left<=0: finish_reload()
 var input=Input.get_vector("move_left","move_right","move_forward","move_back")
 if input==Vector2.ZERO:
  var v=Vector2.ZERO
  if Input.is_key_pressed(KEY_A):v.x-=1
  if Input.is_key_pressed(KEY_D):v.x+=1
  if Input.is_key_pressed(KEY_W):v.y-=1
  if Input.is_key_pressed(KEY_S):v.y+=1
  input=v.normalized()
 var wish=(transform.basis*Vector3(input.x,0,input.y)).normalized()
 var sprinting=Input.is_key_pressed(KEY_SHIFT) and input.length()>0.1 and stamina>1 and not crouched
 var target=(sprint if sprinting else speed) * (0.58 if crouched else 1.0)
 if sprinting: stamina=max(0,stamina-delta*23); stamina_regen_delay=.55
 else:
  stamina_regen_delay=max(0.0,stamina_regen_delay-delta)
  if stamina_regen_delay<=0: stamina=min(100,stamina+delta*18)
 velocity.x=wish.x*target; velocity.z=wish.z*target
 if not is_on_floor():velocity.y-=gravity*delta
 else:velocity.y=-.3
 move_and_slide()
 if input.length()>.1 and is_on_floor():
  footstep_timer-=delta
  if footstep_timer<=0 and footstep_audio and not footstep_audio.playing:
   footstep_audio.pitch_scale=randf_range(.88,1.12); footstep_audio.play(); footstep_timer=.42 if sprinting else .62
 else: footstep_timer=0.0
 bob+=delta*(12 if input.length()>0 else 2)
 var moving_factor=input.length()
 weapon_root.position.y=-.3+sin(bob)*.016*moving_factor
 weapon_root.position.x=.34+cos(bob*.5)*.012*moving_factor
 weapon_root.position.z=-.6+recoil+weapon_kick*.25
 weapon_root.rotation.x=move_toward(weapon_root.rotation.x,0,delta*3.2)
 recoil=move_toward(recoil,0,delta*1.4)
 if reload_left>0:
  reload_phase=1.0-reload_left/reload_times[weapon_index]
  weapon_root.rotation.x=sin(reload_phase*PI)*.72
  weapon_root.position.y=-.3-sin(reload_phase*PI)*.18
 else: reload_phase=0
 if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):shoot()
 if game:game.update_hud()

func build_weapon():
 if weapon_mesh:
  weapon_mesh.queue_free()
 weapon_mesh=Node3D.new()
 weapon_root.add_child(weapon_mesh)
 var metal=mat(Color("41464a")); var wood=mat(Color("574431")); var black=mat(Color("202426")); var steel=mat(Color("777c7d")); var worn=mat(Color("8b8171"))
 if weapon_index==0:
  meshbox(weapon_mesh,Vector3(.08,.08,-.22),Vector3(.16,.12,.42),metal)
  meshbox(weapon_mesh,Vector3(.08,-.01,-.02),Vector3(.12,.24,.16),wood)
  meshbox(weapon_mesh,Vector3(.08,.16,-.25),Vector3(.17,.025,.32),steel)
  meshbox(weapon_mesh,Vector3(.08,.06,-.42),Vector3(.12,.1,.12),black)
  meshbox(weapon_mesh,Vector3(.08,.145,-.07),Vector3(.1,.025,.08),worn)
  meshbox(weapon_mesh,Vector3(.08,-.1,-.04),Vector3(.11,.025,.12),black)
  meshbox(weapon_mesh,Vector3(.08,.04,-.25),Vector3(.06,.04,.06),black)
  meshbox(weapon_mesh,Vector3(.08,.205,-.25),Vector3(.05,.025,.04),black)
  meshbox(weapon_mesh,Vector3(.08,.19,-.08),Vector3(.05,.03,.04),black)
 elif weapon_index==1:
  meshbox(weapon_mesh,Vector3(.06,.07,-.4),Vector3(.18,.15,.8),steel)
  meshbox(weapon_mesh,Vector3(.06,-.03,-.06),Vector3(.15,.23,.28),wood)
  meshbox(weapon_mesh,Vector3(.06,.02,-.6),Vector3(.1,.08,.5),black)
  meshbox(weapon_mesh,Vector3(-.015,.11,-.65),Vector3(.045,.045,.56),worn)
  meshbox(weapon_mesh,Vector3(.06,.0,-.22),Vector3(.14,.11,.18),metal)
  meshbox(weapon_mesh,Vector3(.06,-.1,-.5),Vector3(.12,.05,.2),wood)
 else:
  meshbox(weapon_mesh,Vector3(.06,.08,-.38),Vector3(.14,.15,.65),metal)
  meshbox(weapon_mesh,Vector3(.06,-.04,-.08),Vector3(.13,.22,.22),wood)
  meshbox(weapon_mesh,Vector3(.06,-.14,-.34),Vector3(.12,.28,.18),black)
  meshbox(weapon_mesh,Vector3(.06,.08,-.72),Vector3(.09,.08,.3),black)
  meshbox(weapon_mesh,Vector3(.06,.2,-.4),Vector3(.04,.035,.55),steel)
  meshbox(weapon_mesh,Vector3(.06,.225,-.72),Vector3(.08,.045,.07),black)
  meshbox(weapon_mesh,Vector3(.06,.225,-.12),Vector3(.08,.045,.07),black)
  meshbox(weapon_mesh,Vector3(.06,-.01,-.37),Vector3(.12,.18,.16),wood)
 if weapon_index==2:
  meshbox(weapon_mesh,Vector3(.06,-.13,-.38),Vector3(.16,.03,.24),steel)
  meshbox(weapon_mesh,Vector3(.15,.08,-.38),Vector3(.025,.04,.28),black)
 if weapon_index==1:
  meshbox(weapon_mesh,Vector3(.06,.15,-.55),Vector3(.12,.03,.38),black)
 var sleeve=mat(Color("3f5144")); var glove=mat(Color("282b29")); var skin=mat(Color("9c8a77"))
 meshbox(weapon_mesh,Vector3(.29,-.31,-.22),Vector3(.23,.18,.34),sleeve)
 meshbox(weapon_mesh,Vector3(.23,-.25,-.35),Vector3(.18,.12,.2),glove)
 meshbox(weapon_mesh,Vector3(-.12,-.32,-.44),Vector3(.22,.16,.3),sleeve)
 meshbox(weapon_mesh,Vector3(-.1,-.26,-.52),Vector3(.17,.1,.2),glove)

func meshbox(parent,pos,size,material):
 var mi=MeshInstance3D.new(); var b=BoxMesh.new(); b.size=size; mi.mesh=b; mi.position=pos; mi.material_override=material; parent.add_child(mi)
func mat(c):var m=StandardMaterial3D.new(); m.albedo_color=c; m.metallic=.35; m.roughness=.65; return m
func equip(i):
 if i==weapon_index:return
 weapon_index=i; weapon_name=["ПМ","ТОЗ-34","АКС-74У"][i]; build_weapon(); game.update_hud()
func shoot():
 if fire_timer>0 or reload_left>0:return
 if magazines[weapon_index]<=0:reload();return
 magazines[weapon_index]-=1; fire_timer=cooldowns[weapon_index]
 if game:game.play_weapon_sound(weapon_index)
 recoil=.12 if weapon_index==1 else .07 if weapon_index==2 else .045
 weapon_kick+=recoil
 last_shot_time=Time.get_ticks_msec()
 var from=camera.global_position
 var spread=.006 if weapon_index==0 else .026 if weapon_index==1 else .015
 if Input.is_key_pressed(KEY_SHIFT): spread*=1.8
 if crouched: spread*=.68
 if input_moving(): spread*=1.35
 var to=from-camera.global_basis.z*90+camera.global_basis.x*randf_range(-spread,spread)*90+camera.global_basis.y*randf_range(-spread,spread)*90
 var q=PhysicsRayQueryParameters3D.create(from,to); q.exclude=[self]; var hit=get_world_3d().direct_space_state.intersect_ray(q)
 if hit and hit.collider.has_method("take_damage"):
  var dmg=damages[weapon_index]
  if hit.collider is CharacterBody3D and hit.collider.has_method("is_headshot") and hit.collider.is_headshot(hit.position): dmg=int(dmg*1.65)
  hit.collider.take_damage(dmg,hit.position)
 flash.light_energy=6; get_tree().create_timer(.065).timeout.connect(func():if is_instance_valid(flash):flash.light_energy=0)
 camera.rotation.x=clamp(camera.rotation.x-(.032 if weapon_index!=1 else .1),-1.48,1.48)
 if game:game.update_hud()
func input_moving():
 return Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_D)

func reload():
 if reload_left>0 or magazines[weapon_index]==ammo_sizes[weapon_index] or ammo_reserves[weapon_index]<=0:return
 reload_left=reload_times[weapon_index]; game.message("ПЕРЕЗАРЯДКА...")
func finish_reload():
 var need=ammo_sizes[weapon_index]-magazines[weapon_index]; var take=min(need,ammo_reserves[weapon_index]); magazines[weapon_index]+=take; ammo_reserves[weapon_index]-=take
 if game:game.update_hud()
func add_ammo():ammo_reserves[weapon_index]+=ammo_sizes[weapon_index]*2
func toggle_flashlight():
 if flashlight: flashlight.visible=not flashlight.visible
func toggle_crouch():
 crouched=not crouched
 if collision_capsule and collision_capsule.shape is CapsuleShape3D:
  collision_capsule.shape.height=1.25 if crouched else 1.75
 if camera: camera.position.y=1.05 if crouched else 1.48
func use_medkit():
 if health<100 and medkits>0:
  health=min(100,health+35); medkits-=1; game.message("АПТЕЧКА: +35  |  ОСТАЛОСЬ %d"%medkits)
 elif medkits<=0:game.message("АПТЕЧЕК НЕТ")
func interact():
 if global_position.distance_to(game.door_pos)<5:
  if game.objective_done:game.advance_level()
  else:game.message("ДВЕРЬ ЗАБЛОКИРОВАНА. НУЖНА КЛЮЧ-КАРТА")
func take_damage(d):
 health-=d
 hit_confirm_timer=.25; game.damage_feedback(); recoil=.08; weapon_root.position.y=-.34
 if health<=0:death()
 if game:game.update_hud()
func death():
 dead=true;Input.mouse_mode=Input.MOUSE_MODE_VISIBLE;game.show_death()
