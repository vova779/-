extends RigidBody3D

var throw_direction=Vector3.FORWARD
var fuse=2.35
var exploded=false

func _ready():
 mass=0.45
 gravity_scale=1.0
 linear_damp=0.12
 angular_damp=0.35
 var shape=SphereShape3D.new(); shape.radius=0.13
 var collision=CollisionShape3D.new(); collision.shape=shape; add_child(collision)
 var mesh_instance=MeshInstance3D.new(); var mesh=SphereMesh.new(); mesh.radius=0.13; mesh.height=0.26; mesh_instance.mesh=mesh
 var material=StandardMaterial3D.new(); material.albedo_color=Color("4d5140"); material.roughness=0.85; mesh_instance.material_override=material; add_child(mesh_instance)
 var band=MeshInstance3D.new(); var band_mesh=CylinderMesh.new(); band_mesh.top_radius=0.14; band_mesh.bottom_radius=0.14; band_mesh.height=0.035; band.mesh=band_mesh; band.rotation.x=PI/2; band.material_override=material; add_child(band)
 linear_velocity=throw_direction*11.5+Vector3.UP*3.2
 angular_velocity=Vector3(randf_range(-8,8),randf_range(-8,8),randf_range(-8,8))

func _physics_process(delta):
 if exploded:return
 fuse-=delta
 if fuse<=0: explode()

func explode():
 if exploded:return
 exploded=true
 var world=get_world_3d().direct_space_state
 var sphere=SphereShape3D.new(); sphere.radius=4.8
 var query=PhysicsShapeQueryParameters3D.new(); query.shape=sphere; query.transform=Transform3D(Basis(),global_position); query.collide_with_bodies=true; query.collide_with_areas=true
 var hits=world.intersect_shape(query,32)
 var seen=[]
 for hit in hits:
  var target=hit.collider
  if target and target.has_method("take_damage") and not target in seen:
   seen.append(target)
   var distance=target.global_position.distance_to(global_position)
   var damage=int(115*clamp(1.0-distance/4.8,0.12,1.0))
   target.take_damage(damage,global_position)
 var fx=OmniLight3D.new(); fx.light_color=Color("ff7a36"); fx.light_energy=7; fx.omni_range=7; fx.position=global_position; get_tree().current_scene.add_child(fx)
 var timer=get_tree().create_timer(0.12); timer.timeout.connect(func():if is_instance_valid(fx):fx.queue_free())
 queue_free()
