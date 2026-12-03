extends SceneTree
const Layout = preload("res://scripts/frontier_layout.gd")
func _initialize() -> void:
 call_deferred("run")
func run() -> void:
 var game = load("res://battle_royale.tscn").instantiate()
 root.add_child(game)
 await physics_frame
 assert(game.frontier.expanded and game.frontier.half_extent==128.0)
 assert(game.frontier.grid.region.size==Vector2i(128,128))
 # Exact world-edge and sector-index regression checks for the 256 m map.
 assert(Layout.grid_sector(Vector3(-128,0,-128))==Vector2i(0,0))
 assert(Layout.grid_sector(Vector3(127.999,0,127.999))==Vector2i(3,3))
 assert(Layout.grid_sector(Vector3(0,0,0))==Vector2i(2,2))
 assert(game.frontier.cell_at(Vector3(-128,0,-128))==Vector2i(0,0))
 assert(game.frontier.cell_at(Vector3(127.999,0,127.999))==Vector2i(127,127))
 for center: Vector3 in game.frontier.building_centers:
  assert(absf(center.x)<128.0 and absf(center.z)<128.0)
 assert(game.frontier.buildings.size()==12 and game.pickups.size()==31)
 verify_building_interiors(game)
 verify_landmarks(game)
 verify_terrain_crossings(game)
 verify_corner_yards(game)
 verify_annexes(game)
 assert(game.zone.radius==121.0 and game.zone.seconds_remaining()==32)
 assert(game.deployment.flight.edge==122.0 and game.deployment.flight.plane_position.x == -112.0)
 var path: PackedVector3Array = game.frontier.route(Vector3(-118,0,-118),Vector3(118,0,118))
 assert(path.size()>64 and path[path.size()-1].distance_to(Vector3(118,0,118))<3.0)
 verify_tactical_grid(game)
 verify_sector_batches(game)
 for seed in range(7300,7428):
  game.round_seed=seed
  var sites: Array[Vector3] = game.map_pickup_sites()
  assert(sites.size()==31 and sites==game.map_pickup_sites())
  for site_index in range(sites.size()):
   var p: Vector3 = sites[site_index]
   assert(p.is_finite(), "non-finite loot seed=%d index=%d point=%s" % [seed,site_index,str(p)])
   assert(sites.count(p)==1, "duplicate loot seed=%d index=%d point=%s" % [seed,site_index,str(p)])
   assert(not game.frontier.grid.is_point_solid(game.frontier.cell_at(p)),
    "blocked loot seed=%d index=%d point=%s cell=%s" % [seed,site_index,str(p),str(game.frontier.cell_at(p))])
   assert(is_equal_approx(p.y,game.frontier.terrain_height_at(p)),
    "height mismatch seed=%d index=%d point=%s" % [seed,site_index,str(p)])
   assert(not game.zone.outside(p), "outside zone seed=%d index=%d point=%s" % [seed,site_index,str(p)])
  var outer_sectors := {}
  for i in range(19,31):
   var cell := Layout.grid_sector(sites[i])
   assert(cell.x in [0,3] or cell.y in [0,3])
   outer_sectors[cell] = true
  assert(outer_sectors.size()==12)
  for i in range(4):
   var reward_pos: Vector3 = sites[20+i*3]
   assert(absf(reward_pos.x)==80.0 and absf(reward_pos.z)==80.0,
    "corner reward must be centered in safe through-lane: "+str(reward_pos))
   assert(game.pickups[20+i*3].kind==["MED","CASH","AMMO","SHIELD"][i])
 game.zone.advance(137.0)
 assert(is_equal_approx(game.zone.radius,63.5),
  "256 m map midpoint must shrink from 121 m to 6 m: "+str(game.zone.radius))
 game.reset_round()
 assert(game.zone.radius==121.0 and game.pickups.size()==31)
 game.deployment.finish()
 game.queue_free()
 await process_frame
 await process_frame
 OS.delay_msec(180)
 var legacy = load("res://survival.tscn").instantiate()
 root.add_child(legacy)
 await physics_frame
 assert(not legacy.frontier.expanded and legacy.frontier.half_extent==64.0 and legacy.zone.radius==54.0 and legacy.pickups.size()==9)
 print("R0793 EXPANDED PASS | 256 m square, 4x4 sectors, 128 loot seeds, storm and reset")
 legacy.queue_free()
 await process_frame
 await process_frame
 OS.delay_msec(180)
 quit()

func verify_corner_yards(game) -> void:
 var container: Node3D = game.frontier.get_node("FrontierCornerYards")
 assert(container.get_child_count()==4 and game.frontier.corner_yards.size()==4)
 var labels: Array[String] = ["A1","D1","A4","D4"]
 var min_heights := [3.6,3.6,6.6,4.5]
 var space: PhysicsDirectSpaceState3D = game.get_world_3d().direct_space_state
 var capsule := CapsuleShape3D.new()
 capsule.radius = 0.44
 capsule.height = 1.80
 var traversal := PhysicsShapeQueryParameters3D.new()
 traversal.shape = capsule
 traversal.collision_mask = 1
 for i in range(4):
  var yard: Node3D = container.get_child(i)
  var c: Vector3 = yard.position
  assert(Layout.sector_label(c)==labels[i])
  assert(game.frontier.nearby_location_name(c)==game.frontier.corner_yards[i].label)
  assert(game.frontier.nearby_location_name(c+Vector3(0,0,7))==game.frontier.sector_name(c))
  var model: MeshInstance3D = yard.get_node("Architecture")
  assert(model.mesh.get_surface_count()==1 and model.mesh.get_aabb().end.y>=min_heights[i])
  var start := c-Vector3(8.9,0,0)
  var end := c+Vector3(8.9,0,0)
  traversal.transform = Transform3D(Basis.IDENTITY,start+Vector3.UP)
  traversal.motion = end-start
  assert(is_equal_approx(space.cast_motion(traversal)[0],1.0),str(yard.name))
  var avenue := Vector3(signf(c.x)*64.0,0,c.z)
  for gate in [start,end]:
   var approach: PackedVector3Array = game.frontier.route(avenue,gate)
   assert(not approach.is_empty() and approach[-1].distance_to(gate)<2.0,str(yard.name))
  var lane: PackedVector3Array = game.frontier.route(start,end)
  assert(lane.size()>=8 and lane.size()<=12,str(yard.name))
  for point in lane:
   assert(absf(point.z-c.z)<1.1,str(yard.name))
  var wall := c+Vector3(0,0,5.75)
  var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(wall+Vector3.UP*2,wall,1))
  assert(not hit.is_empty() and yard.is_ancestor_of(hit.collider),str(yard.name))
 print("FRONTIER CORNER YARDS PASS | A1,D1,A4,D4; 8 gates; 4 avenue routes; capsule and wall collisions")

func verify_annexes(game) -> void:
 var space: PhysicsDirectSpaceState3D = game.get_world_3d().direct_space_state
 assert(game.frontier.secondary_entrances.size()==8)
 var capsule := CapsuleShape3D.new()
 capsule.radius = 0.40
 capsule.height = 1.8
 var traversal := PhysicsShapeQueryParameters3D.new()
 traversal.shape = capsule
 traversal.collision_mask = 1
 var names := {}
 for entry: Dictionary in game.frontier.secondary_entrances:
  var gate: Vector3 = entry.gate
  var road: Vector3 = entry.approach
  var center: Vector3 = entry.center
  var side: float = entry.side
  names[entry.name] = true
  assert(entry.node.get_node("InteriorKit").mesh.get_surface_count()==1,entry.name)
  var inner := Vector3(center.x,0,gate.z)
  var outer := gate+Vector3(side,0,0)*1.4
  traversal.transform = Transform3D(Basis.IDENTITY,outer+Vector3.UP)
  traversal.motion = inner-outer
  assert(is_equal_approx(space.cast_motion(traversal)[0],1.0),entry.name)
  var path: PackedVector3Array = game.frontier.route(road,inner)
  assert(path.size()>4 and path[path.size()-1].distance_to(inner)<2.0,entry.name)
  var through_direct := false
  for point in path:
   if absf(point.x-gate.x)<1.1 and absf(point.z-gate.z)<0.61: through_direct = true
  if not through_direct:
   var gate_cell: Vector2i = game.frontier.cell_at(gate)
   var outside_cell: Vector2i = game.frontier.cell_at(outer)
   print("ANNEX ROUTE DEBUG | ",entry.name," gate=",gate," gate_cell=",gate_cell,
    " solid=",game.frontier.grid.is_point_solid(gate_cell)," outside_cell=",outside_cell,
    " outside_solid=",game.frontier.grid.is_point_solid(outside_cell)," path=",path)
  assert(through_direct,entry.name)
  var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(road+Vector3.UP*1.75,road+Vector3.DOWN,1))
  assert(not hit.is_empty() and absf(hit.position.y)<0.02,entry.name)
 assert(names.size()==8)
 print("FRONTIER ANNEXES PASS | eight side doors, eight street approaches, unobstructed avenues")

func verify_tactical_grid(game) -> void:
 var labels := {}
 for row in range(4):
  for column in range(4):
   var point := Vector3(-96+64*column,0,-96+64*row)
   labels[Layout.sector_label(point)] = true
   var route: PackedVector3Array = game.frontier.route(point,Vector3.ZERO)
   assert(not route.is_empty() and route[-1].length()<2.0)
 assert(labels.size()==16 and labels.has("A1") and labels.has("D4"))
 var active_sectors := {}
 for point: Vector3 in game.frontier.building_centers:
  active_sectors[Layout.sector_label(point)] = true
 assert(active_sectors.size()==12)
 for vehicle: CharacterBody3D in game.vehicles.vehicles:
  assert(is_equal_approx(absf(vehicle.position.x),Layout.AVENUE),
   "vehicle must remain on its avenue: "+str(vehicle.position))

func verify_terrain_crossings(game) -> void:
 var space: PhysicsDirectSpaceState3D = game.get_world_3d().direct_space_state
 assert(game.frontier.terrain_crossings.size()==4)
 for crossing: Node3D in game.frontier.terrain_crossings:
  var center := crossing.position
  var trail_heights: PackedFloat32Array = []
  for x in range(-13,14):
   var point := center+Vector3(x,0,crossing.trail_center(x))
   var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(point+Vector3.UP*5,point-Vector3.UP,1))
   assert(not hit.is_empty() and hit.normal.y>0.86,str(crossing.name))
   assert(absf(hit.position.y-crossing.height_at(point))<0.005,str(crossing.name))
   trail_heights.append(hit.position.y)
  assert(trail_heights[0]<0.02 and trail_heights[-1]<0.02 and trail_heights[13]>0.29)
  assert(crossing.height_at(center+Vector3(0,0,3.8))>1.1)
  for road: Vector3 in [Vector3(signf(center.x)*44,0,center.z-signf(center.z)*4),Vector3(center.x,0,signf(center.z)*44)]:
   assert(is_zero_approx(game.frontier.terrain_height_at(road)))
   var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(road+Vector3.UP*3,road-Vector3.UP,1))
   assert(not hit.is_empty() and absf(hit.position.y)<0.04)
  var path: PackedVector3Array = game.frontier.route(center-Vector3(14,0,0),center+Vector3(14,0,0))
  assert(path.size()>10 and path[path.size()/2].y>0.22)
 print("FRONTIER TERRAIN PASS | 4 continuous valleys, collision sampling, height-aware paths and clear roads")

func verify_landmarks(game) -> void:
 var landmarks: Node3D = game.frontier.get_node("FrontierLandmarks")
 assert(landmarks.get_child_count()==4)
 var roofs := {"HELIX": Vector3(0,6.88,-0.7), "NEXUS": Vector3(0,10.47,0.45),
  "FORGE": Vector3(0,8.51,0), "HARBOR": Vector3(3.9,7.72,0)}
 var space: PhysicsDirectSpaceState3D = game.get_world_3d().direct_space_state
 for landmark: Node3D in landmarks.get_children():
  var model: MeshInstance3D = landmark.get_node("Architecture")
  assert(model.mesh.get_surface_count()==1 and model.mesh.get_aabb().end.y>7.0)
  var roof: Vector3 = landmark.position+roofs[str(landmark.name)]
  var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(roof+Vector3.UP,roof-Vector3.UP,1))
  assert(not hit.is_empty() and landmark.is_ancestor_of(hit.collider),str(landmark.name))
  assert(absf(hit.position.y-roof.y)<0.32,str(landmark.name))
  var direction := signf(landmark.position.z)
  var street := Vector3(landmark.position.x,0,64.0*direction)
  var path: PackedVector3Array = game.frontier.route(street,landmark.position)
  assert(path.size()>=8 and path[path.size()-1].distance_to(landmark.position)<1.5,str(landmark.name))
  for point in path:
   assert(absf(point.x-landmark.position.x)<1.1,str(landmark.name))
 print("FRONTIER LANDMARKS PASS | distinct roof geometry, four approach routes and rooftop collisions")

func verify_building_interiors(game) -> void:
 var space: PhysicsDirectSpaceState3D = game.get_world_3d().direct_space_state
 var capsule := CapsuleShape3D.new()
 capsule.radius = 0.4
 capsule.height = 1.8
 var traversal := PhysicsShapeQueryParameters3D.new()
 traversal.shape = capsule
 traversal.collision_mask = 1
 var cover_by_district := {
  "HELIX": Vector3(-3.35,1.05,-1.65),
  "NEXUS": Vector3(-3.5,1.85,0),
  "FORGE": Vector3(-3.35,1.55,-2.3),
  "HARBOR": Vector3(3.35,1.2,-1.7),
 }
 for center: Vector3 in game.frontier.building_centers:
  var district: String = game.frontier.sector_name(center)
  var cover: Vector3 = cover_by_district[district]
  var top := center+cover
  var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(top+Vector3.UP,top-Vector3.UP,1))
  assert(not hit.is_empty() and is_equal_approx(hit.position.y,cover.y),district)
  assert(game.frontier.grid.is_point_solid(game.frontier.cell_at(top)),district)
  var entrance := center+Vector3(0,0,-6.3)
  var exit := center+Vector3(0,0,6.3)
  traversal.transform = Transform3D(Basis.IDENTITY,entrance+Vector3.UP*0.98)
  traversal.motion = exit-entrance
  assert(is_equal_approx(space.cast_motion(traversal)[0],1.0),district)
  var path: PackedVector3Array = game.frontier.route(entrance,exit)
  assert(path.size()>2 and path.size()<10,district)
  for point in path:
   assert(absf(point.x-center.x)<2.0,district)

func verify_sector_batches(game) -> void:
 var sectors := {}
 var groups := 0
 for child in game.frontier.get_children():
  if child.has_meta("frontier_sector"):
   var sector := str(child.get_meta("frontier_sector"))
   assert(sector in ["A1","A2","A3","A4","B1","B2","B3","B4",
    "C1","C2","C3","C4","D1","D2","D3","D4"],"invalid batch sector "+sector)
   var bounds: AABB
   if child is MultiMeshInstance3D:
    assert(child.multimesh!=null and child.multimesh.instance_count>0,child.name)
    bounds = child.multimesh.get_aabb()
   else:
    assert(child is MeshInstance3D and child.mesh!=null,child.name)
    bounds = child.mesh.get_aabb()
   assert(bounds.size.x<=70.0 and bounds.size.z<=70.0,
    "batch spans beyond a tactical sector: "+child.name+" "+str(bounds.size))
   sectors[sector] = true
   groups += 1
 var expected := ["A2","A3","B1","B2","B3","B4","C1","C2","C3","C4","D2","D3"]
 assert(sectors.size()==expected.size(),"expanded visual batches must cover the 12 building sectors: "+str(sectors.keys()))
 for sector in expected:
  assert(sectors.has(sector),"missing sector batch "+sector)
 assert(groups==game.frontier.batch_draw_groups and groups>0)
 print("FRONTIER SECTOR BATCHES PASS | ",groups," visual groups bounded to 12 building sectors")
