extends SceneTree
func _initialize() -> void:
 call_deferred("run")
func run() -> void:
 var game=load("res://battle_royale.tscn").instantiate()
 root.add_child(game)
 await physics_frame
 var fleet=game.vehicles
 assert(fleet.vehicles.size()==2 and not fleet.toggle())
 game.deployment.finish()
 game.set_physics_process(false)
 game.player.set_physics_process(false)
 for t in game.targets: t.set_physics_process(false)
 var bike=fleet.vehicles[0]
 var rover=fleet.vehicles[1]
 assert(bike.max_speed>rover.max_speed and rover.hp>bike.hp)
 game.player.global_position=bike.global_position+Vector3(2,0,0)
 assert(fleet.toggle() and fleet.mounted==bike)
 assert(not game.player.is_physics_processing() and game.player.collision_mask==0)
 var start: Vector3=bike.global_position
 for i in range(90):
  fleet.step(1.0/60.0,Vector2(0,-1))
  await physics_frame
 assert(bike.global_position.distance_to(start)>5.0 and bike.speed>3.0)
 assert(not fleet.toggle())
 var rounds: int=game.ammo
 game.shoot()
 assert(game.ammo==rounds)
 assert(not game.ability.activate())
 # Place a real obstacle across the open road and verify collision.
 var barrier:=StaticBody3D.new()
 game.add_child(barrier)
 barrier.position=bike.global_position-Vector3(0,-1,4)
 var col:=CollisionShape3D.new()
 var shape:=BoxShape3D.new()
 shape.size=Vector3(5,3,0.5)
 col.shape=shape
 barrier.add_child(col)
 await physics_frame
 await physics_frame
 for i in range(120):
  fleet.step(1.0/60.0,Vector2(0,-1))
  await physics_frame
 assert(bike.global_position.z>barrier.position.z)
 for i in range(120):
  fleet.step(1.0/60.0,Vector2.ZERO)
  await physics_frame
 assert(absf(bike.speed)<0.1 and fleet.toggle())
 assert(fleet.mounted==null and game.player.is_physics_processing() and game.player.collision_mask==1)
 game.player.global_position=rover.global_position+Vector3(2,0,0)
 assert(fleet.toggle())
 rover.take_hit(999)
 fleet.step(0.016,Vector2.ZERO)
 assert(fleet.mounted==null and rover.hp==0)
 game.reset_round()
 assert(fleet.mounted==null and bike.hp==100 and rover.hp==180 and bike.global_position.distance_to(bike.spawn_point)<0.01)
 assert(game.deployment_active())

 # Empty/invalid imported scenes must never hide the procedural vehicle fallback.
 var empty_root := Node3D.new()
 var empty_scene := PackedScene.new()
 assert(empty_scene.pack(empty_root) == OK)
 empty_root.free()
 var vehicle_script = load("res://scripts/frontier_vehicle.gd")
 var invalid_vehicle = vehicle_script.new()
 invalid_vehicle.model_id = "VELOCITY"
 invalid_vehicle.velocity_glb = empty_scene
 root.add_child(invalid_vehicle)
 await physics_frame
 assert(invalid_vehicle.get_node_or_null("Visual/ImportedGLBVisual") == null)
 assert(invalid_vehicle.get_node("Visual/ProceduralFallback").visible)
 invalid_vehicle.queue_free()
 await process_frame

 # A MeshInstance without a mesh and a zero-bounds mesh are also invalid imports.
 for invalid_kind in ["missing_mesh","zero_bounds"]:
  var invalid_root := Node3D.new()
  var invalid_mesh := MeshInstance3D.new()
  if invalid_kind=="zero_bounds":
   var degenerate := BoxMesh.new()
   degenerate.size = Vector3.ZERO
   invalid_mesh.mesh = degenerate
  invalid_root.add_child(invalid_mesh)
  invalid_mesh.owner = invalid_root
  var invalid_packed := PackedScene.new()
  assert(invalid_packed.pack(invalid_root) == OK)
  invalid_root.free()
  var invalid_candidate = vehicle_script.new()
  invalid_candidate.model_id = "VELOCITY"
  invalid_candidate.velocity_glb = invalid_packed
  root.add_child(invalid_candidate)
  await physics_frame
  assert(invalid_candidate.get_node_or_null("Visual/ImportedGLBVisual") == null,invalid_kind)
  assert(invalid_candidate.get_node("Visual/ProceduralFallback").visible,invalid_kind)
  invalid_candidate.queue_free()
  await process_frame

 # Exercise the optional imported-GLB visual path without requiring a source asset.
 # The packed scene stands in for a valid imported GLB scene root.
 var imported_root := Node3D.new()
 imported_root.name = "GLBFixtureRoot"
 var imported_mesh := MeshInstance3D.new()
 imported_mesh.mesh = BoxMesh.new()
 imported_root.add_child(imported_mesh)
 imported_mesh.owner = imported_root
 var packed_visual := PackedScene.new()
 assert(packed_visual.pack(imported_root) == OK)
 imported_root.free()
 var glb_vehicle = vehicle_script.new()
 glb_vehicle.model_id = "VELOCITY"
 glb_vehicle.velocity_glb = packed_visual
 glb_vehicle.position = Vector3(0,0,0)
 root.add_child(glb_vehicle)
 await physics_frame
 assert(glb_vehicle.get_node_or_null("Visual/ImportedGLBVisual") != null)
 assert(not glb_vehicle.get_node("Visual/ProceduralFallback").visible)
 glb_vehicle.take_hit(999)
 assert(not glb_vehicle.get_node("Visual").visible)
 glb_vehicle.reset_vehicle()
 assert(glb_vehicle.get_node("Visual").visible)
 assert(glb_vehicle.get_node("Visual/ImportedGLBVisual").visible)
 assert(not glb_vehicle.get_node("Visual/ProceduralFallback").visible)
 glb_vehicle.queue_free()
 await process_frame

 # Verify the actual fleet configuration forwards the exported GLB scenes to both spawned vehicles.
 var director_script = load("res://scripts/vehicle_director.gd")
 var director = director_script.new()
 director.configure(game,packed_visual,packed_visual)
 root.add_child(director)
 await physics_frame
 assert(director.vehicles.size()==2)
 for configured_vehicle in director.vehicles:
  assert(configured_vehicle.get_node_or_null("Visual/ImportedGLBVisual") != null)
  assert(not configured_vehicle.get_node("Visual/ProceduralFallback").visible)
 director.queue_free()
 await process_frame

 print("R0794 VEHICLES PASS | mounts, acceleration, wall collision, brake, exit, destruction, reset")
 game.deployment.finish()
 game.queue_free()
 await process_frame
 await process_frame
 OS.delay_msec(180)
 quit()
