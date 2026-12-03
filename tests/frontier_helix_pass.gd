extends SceneTree

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	change_scene_to_file("res://battle_royale.tscn")
	await scene_changed
	await physics_frame
	await physics_frame
	var game = current_scene
	var space := game.get_world_3d().direct_space_state as PhysicsDirectSpaceState3D
	var pass_node: Node3D = game.frontier.get_node("Paso_Helix")
	var footpath := game.frontier.route(Vector3(-30,0,-73),Vector3(30,0,-73)) as PackedVector3Array
	assert(footpath.size()>1)
	for x in range(-18,19,2):
		var bed := ground(space,x,-73)
		assert(bed.position.y>=-0.001 and bed.position.y<0.09)
		assert(bed.normal.y>0.95)
		assert(ground(space,x,-44).position.y<0.04)
	for z in [-81,-65]:
		var bank := ground(space,0,z)
		assert(bank.position.y>1.7 and bank.normal.y>0.7,str(bank))
		assert(pass_node.is_ancestor_of(bank.collider))
	var sightline := PhysicsRayQueryParameters3D.create(Vector3(0,1.45,-85),Vector3(0,1.45,-61),1)
	assert(pass_node.is_ancestor_of(space.intersect_ray(sightline).collider))
	print("HELIX PASS | connected footpath, clear road, walkable bed and cover on both sides")
	game.deployment.finish()
	game.queue_free()
	await process_frame
	await process_frame
	quit()

func ground(space: PhysicsDirectSpaceState3D,x: float,z: float) -> Dictionary:
	var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(Vector3(x,4,z),Vector3(x,-0.2,z),1))
	assert(not hit.is_empty())
	return hit
