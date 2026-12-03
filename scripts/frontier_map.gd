extends Node3D
const HelixPass = preload("res://scripts/frontier_helix_pass.gd")
const Landmark = preload("res://scripts/frontier_landmark.gd")
const AnnexInterior = preload("res://scripts/frontier_annex_interior.gd")
const CornerYard = preload("res://scripts/frontier_corner_yard.gd")
const TerrainCrossing = preload("res://scripts/frontier_terrain.gd")
const Layout = preload("res://scripts/frontier_layout.gd")
const Art = preload("res://scripts/arena_art.gd")
const HALF := 64.0
const CELL := 2.0
const CELLS := 64
const DISTRICT_FINISHES := {
	"HELIX": ["50636c","263c48","65adc0"],
	"NEXUS": ["494b69","2d374e","b18ee6"],
	"FORGE": ["654c40","353436","ef9e57"],
	"HARBOR": ["415c58","283e40","6fcbb1"],
}
# Local center (x, z) and dimensions. Each layout leaves the north–south aisle open.
const DISTRICT_INTERIORS := {
	"HELIX": [
		[Vector2(-3.35,-1.65),Vector3(2.2,1.05,1.1)],
		[Vector2(-3.35,1.85),Vector3(2.2,1.05,1.1)],
	],
	"NEXUS": [
		[Vector2(-3.5,0),Vector3(1.7,1.85,2.8)],
		[Vector2(3.5,0),Vector3(1.7,1.85,2.8)],
	],
	"FORGE": [
		[Vector2(-3.35,-2.3),Vector3(2.1,1.55,2.5)],
		[Vector2(3.35,2.3),Vector3(2.1,1.55,2.5)],
	],
	"HARBOR": [
		[Vector2(3.35,-1.7),Vector3(2.2,1.2,1.1)],
		[Vector2(3.35,1.7),Vector3(2.2,1.6,1.65)],
	],
}
var half_extent := HALF
var cells := CELLS
var expanded := false
var secondary_entrances: Array[Dictionary] = []
var corner_yards: Array[Dictionary] = []
var outer_sites: Array[Vector3] = []
var terrain_crossings: Array[TerrainCrossing] = []
var game
var grid := AStarGrid2D.new()
var obstacles: Array[Rect2] = []
var buildings: Array[Rect2] = []
var sectors: Array[Dictionary] = []
var decor
var routes_ready := false
var block_batches: Dictionary = {}
var batched_blocks := 0
var batch_draw_groups := 0
var batch_enabled := true
var batch_region := "perimeter"
static var surface_cache: Dictionary = {}
var loot_sites: Array[Vector3] = [
	Vector3(-3,0,10),Vector3(3,0,10),Vector3(0,0,7),
	Vector3(-38,0,-34),Vector3(38,0,-34),Vector3(-38,0,33),Vector3(38,0,33),
	Vector3(-28,0,-25),Vector3(28,0,-25),Vector3(-28,0,25),Vector3(28,0,25),
	Vector3(-12,0,-20),Vector3(12,0,-20),Vector3(-18,0,8),Vector3(18,0,8),
	Vector3(-48,0,0),Vector3(48,0,0),Vector3(0,0,-45),Vector3(0,0,45)]
var building_centers: Array[Vector3] = [Vector3(-38,0,-34),Vector3(38,0,-34),Vector3(-38,0,33),Vector3(38,0,33)]

func build(owner_game) -> void:
	game = owner_game
	expanded = game.experimental_deployment
	if expanded:
		half_extent = Layout.HALF_EXTENT
		cells = roundi(half_extent*2.0/CELL)
		building_centers.assign([Vector3(-32,0,-28),Vector3(32,0,-28),Vector3(-32,0,28),Vector3(32,0,28)])
		for index in range(4):
			loot_sites[index+3] = building_centers[index]
		for x in [-1.0,1.0]:
			for z in [-1.0,1.0]:
				building_centers.append_array([Vector3(x*100,0,z*26),Vector3(x*26,0,z*100)])
	batch_enabled = OS.get_environment("LASTIMPACT_LEGACY_BLOCKS")!="1"
	var floor_mat: StandardMaterial3D = game.mat("67767a")
	floor_mat.albedo_texture = Art.floor_texture()
	floor_mat.uv1_scale = Vector3(half_extent*0.5,half_extent*0.5,half_extent*0.5)
	game.block(Vector3(0,-0.3,0),Vector3(half_extent*2,0.6,half_extent*2),floor_mat)
	var wall_mat: StandardMaterial3D = game.mat("455763")
	wall_mat.albedo_texture = Art.panel_texture()
	wall_mat.uv1_scale = Vector3(4,2,1)
	var roof_mat: StandardMaterial3D = game.mat("2f4554")
	var accent: StandardMaterial3D = game.mat("a86a42")
	accent.albedo_texture = Art.panel_texture()
	for x in [-half_extent,half_extent]:
		if expanded:
			for segment in range(Layout.GRID_SIZE):
				var z_center := -half_extent+(float(segment)+0.5)*Layout.TILE_SIZE
				wall(Vector3(x,1.5,z_center),Vector3(0.6,3.0,Layout.TILE_SIZE),wall_mat)
		else:
			wall(Vector3(x,1.5,0),Vector3(0.6,3.0,half_extent*2),wall_mat)
	for z in [-half_extent,half_extent]:
		if expanded:
			for segment in range(Layout.GRID_SIZE):
				var x_center := -half_extent+(float(segment)+0.5)*Layout.TILE_SIZE
				wall(Vector3(x_center,1.5,z),Vector3(Layout.TILE_SIZE,3.0,0.6),wall_mat)
		else:
			wall(Vector3(0,1.5,z),Vector3(half_extent*2,3.0,0.6),wall_mat)
	sectors = [
		{"name":"HELIX","rect":Rect2(-62,-62,62,62),"color":Color("455e65")},
		{"name":"NEXUS","rect":Rect2(0,-62,62,62),"color":Color("4f5d72")},
		{"name":"FORGE","rect":Rect2(-62,0,62,62),"color":Color("71645a")},
		{"name":"HARBOR","rect":Rect2(0,0,62,62),"color":Color("526b66")}]
	if expanded:
		var span := half_extent-2.0
		sectors[0].rect = Rect2(-span,-span,span,span)
		sectors[1].rect = Rect2(0,-span,span,span)
		sectors[2].rect = Rect2(-span,0,span,span)
		sectors[3].rect = Rect2(0,0,span,span)
		for x in [-1.0,1.0]:
			for z in [-1.0,1.0]:
				# Corner rewards belong in each yard's unobstructed central through-lane.
				outer_sites.append_array([Vector3(x*112,0,z*28),Vector3(x*80,0,z*80),Vector3(x*28,0,z*112)])
	for sector in sectors:
		var area: Rect2 = sector["rect"]
		var center := area.get_center()
		var tile: StandardMaterial3D = game.mat("ffffff")
		tile.albedo_color = sector["color"]
		tile.albedo_texture = sector_texture(str(sector["name"]))
		tile.uv1_scale = Vector3.ONE*(area.size.x/4.0)
		slab(Vector3(center.x,0.006,center.y),Vector3(area.size.x,0.012,area.size.y),tile)
	var finishes := district_finishes(wall_mat,roof_mat,accent) if expanded else {}
	for index in range(building_centers.size()):
		var center := building_centers[index]
		if expanded:
			# Three nearby buildings share meshes and materials within each quadrant.
			var district := sector_name(center)
			var finish: Array = finishes[district]
			batch_region = "building_"+district
			if index<4:
				building(center,finish[0],finish[1],finish[2])
			else:
				var side := -signf(center.x) if absf(center.x)>Layout.AVENUE else signf(center.x)
				var gate_z := -side*3.45 if district=="FORGE" else signf(center.z)*3.45
				building(center,finish[0],finish[1],finish[2],side,gate_z)
				var trim := finish[2] as StandardMaterial3D
				stage_annex(center,district,(index-4)%2,side,gate_z,trim.albedo_color)
			furnish_building(center,DISTRICT_INTERIORS[district],finish[0],finish[2])
		else:
			batch_region = "building_%s" % str(center)
			building(center,wall_mat,roof_mat,accent)
	batch_region = "cover"
	for p in [Vector3(-6,0.75,1),Vector3(7,0.75,3),Vector3(4,0.75,-10),Vector3(-11,0.75,-14),Vector3(15,0.75,-4),Vector3(-25,0.75,0),Vector3(25,0.75,0),Vector3(-12,0.75,34),Vector3(12,0.75,-34)]:
		wall(p,Vector3(2.5,1.5,1.3),accent)
	if expanded:
		batch_region = "outer_cover"
		for x in [-1.0,1.0]:
			for z in [-1.0,1.0]:
				wall(Vector3(x*53,0.75,z*10),Vector3(3.0,1.5,1.8),accent)
				wall(Vector3(x*10,0.75,z*53),Vector3(1.8,1.5,3.0),accent)
		# Main avenues follow the outer columns and rows of the tactical grid.
		var road: StandardMaterial3D = game.mat("39494e")
		var road_length := half_extent*2.0-8.0
		for offset in [-Layout.AVENUE,Layout.AVENUE]:
			slab(Vector3(offset,0.018,0),Vector3(Layout.AVENUE_WIDTH,0.014,road_length),road)
			slab(Vector3(0,0.020,offset),Vector3(road_length,0.014,Layout.AVENUE_WIDTH),road)
		build_corner_yards(road)
		build_landmark_streets(finishes,road)
		build_terrain_crossings(finishes)
		var pass_terrain := HelixPass.new()
		pass_terrain.name = "Paso_Helix"
		add_child(pass_terrain)
		pass_terrain.build()
	flush_block_batches()
	decor = Art.new()
	add_child(decor)
	var strips: Array[Transform3D] = []
	var lights: Array[Transform3D] = []
	var details: Array[Transform3D] = []
	for i in range(-int(half_extent)+8,int(half_extent)-7,4):
		for side in [-1.0,1.0]:
			strips.append(decor.piece(Vector3(i,0.026,side*3.0),Vector3(2.0,0.018,0.12)))
			strips.append(decor.piece(Vector3(side*3.0,0.026,i),Vector3(0.12,0.018,2.0)))
	for center in building_centers:
		for side in [-1.0,1.0]:
			lights.append(decor.piece(center+Vector3(side*2.15,2.55,-5.06),Vector3(0.15,1.0,0.06)))
			lights.append(decor.piece(center+Vector3(side*2.15,2.55,5.06),Vector3(0.15,1.0,0.06)))
			details.append(decor.piece(center+Vector3(side*5.1,3.92,0),Vector3(0.18,0.12,10.4)))
		var overhead := Vector3(3.2,0.38,2.4)
		if expanded:
			match sector_name(center):
				"NEXUS": overhead = Vector3(2.5,.28,4.2)
				"FORGE": overhead = Vector3(4.5,.56,1.5)
				"HARBOR": overhead = Vector3(2.0,.30,3.7)
		details.append(decor.piece(center+Vector3(0,3.96+overhead.y*.5 if expanded else 4.1,0),overhead))
	# Thin decorative facade and ceiling features; keep all doorways unobstructed.
	for center in building_centers:
		for side in [-1.0,1.0]:
			for z in [-3.0,0.0,3.0]:
				var in_door := false
				for entry in secondary_entrances:
					if entry.center==center and is_equal_approx(entry.side,side) and absf(entry.gate_z-z)<1.4:
						in_door = true
				if in_door: continue
				strips.append(decor.piece(center+Vector3(side*5.19,2.0,z),Vector3(0.05,1.9,0.16)))
			strips.append(decor.piece(center+Vector3(side*5.19,3.15,0),Vector3(0.05,0.18,9.8)))
			lights.append(decor.piece(center+Vector3(side*2.6,3.53,0),Vector3(0.15,0.04,7.4)))
			for x in [-3.65,3.65]:
				strips.append(decor.piece(center+Vector3(x,0.24,side*5.20),Vector3(2.4,0.12,0.06)))
				details.append(decor.piece(center+Vector3(x,2.75,side*5.20),Vector3(1.6,0.25,0.06)))
	for p in [Vector3(-6,0.75,1),Vector3(7,0.75,3),Vector3(4,0.75,-10),Vector3(-11,0.75,-14),Vector3(15,0.75,-4),Vector3(-25,0.75,0),Vector3(25,0.75,0),Vector3(-12,0.75,34),Vector3(12,0.75,-34)]:
		for x in [-1.13,1.13]:
			for z in [-0.66,0.66]:
				strips.append(decor.piece(p+Vector3(x,0,z),Vector3(0.09,1.48,0.025)))
		for z in [-0.66,0.66]:
			details.append(decor.piece(p+Vector3(0,0.58,z),Vector3(2.4,0.09,0.025)))
	decor.batch("8dadae",strips)
	decor.batch("6fd2e5",lights)
	decor.batch("b67c47",details)
	build_grid()

# Keep the avenue open. Its shoulder connects to the inner gate, while
# a second paved apron gives access around the perimeter-facing gate.
func build_corner_yards(road: Material) -> void:
	var container := Node3D.new()
	container.name = "FrontierCornerYards"
	add_child(container)
	# Keep the four labeled corner-sector yards inside the initial safe radius.
	# Their reward lanes stay reachable before the first storm shrink.
	var centers := [Vector3(-80,0,-80),Vector3(80,0,-80),Vector3(-80,0,80),Vector3(80,0,80)]
	var stripe := game.mat("aeb9b9") as StandardMaterial3D
	for index in range(centers.size()):
		var center: Vector3 = centers[index]
		var yard := CornerYard.new()
		yard.name = Layout.sector_label(center)+"_Yard"
		yard.position = center
		container.add_child(yard)
		yard.build_yard(index)
		obstacles.append_array(yard.bounds)
		corner_yards.append({"center":center,"label":CornerYard.LABELS[index],"color":Color(CornerYard.COLORS[index])})
		var side := signf(center.x)
		var z_side := signf(center.z)
		slab(center+Vector3(side*11.3,0.024,0),Vector3(7.0,0.014,4.0),road)
		slab(center+Vector3(side*13.8,0.025,-z_side*5.5),Vector3(3.9,0.014,11.0),road)
		slab(center+Vector3(side*6.9,0.026,-z_side*9.2),Vector3(17.5,0.014,2.2),road)
		for x in [-1.0,1.0]:
			for z in [-1.0,1.0]:
				slab(center+Vector3(x*8.59,0.038,z*1.32),Vector3(0.88,0.008,0.09),stripe)

func build_landmark_streets(finishes: Dictionary, pavement: Material) -> void:
	var paint := game.mat("c8b88d") as StandardMaterial3D
	var landmarks := Node3D.new()
	landmarks.name = "FrontierLandmarks"
	add_child(landmarks)
	for index in range(4):
		var center := building_centers[index]
		var district := sector_name(center)
		var finish: Array = finishes[district]
		var trim: StandardMaterial3D = finish[2]
		var landmark := Landmark.new()
		landmark.name = district
		landmark.position = center
		landmarks.add_child(landmark)
		landmark.build(district,trim.albedo_color)
		batch_region = "approach_"+district
		var direction := signf(center.z)
		var arterial := (Layout.AVENUE-Layout.AVENUE_WIDTH*0.5)*direction
		var door := center.z+5.3*direction
		var length := absf(arterial-door)
		var middle := (arterial+door)*0.5
		slab(Vector3(center.x,0.023,middle),Vector3(6.0,0.010,length),pavement)
		for side in [-1.0,1.0]:
			var edge: float = center.x+side*2.83
			static_block(Vector3(edge,0.033,middle),Vector3(0.12,0.006,length),paint,false)
			var pocket := Vector3(center.x+side*4.4,0.50,center.z+direction*(8.5+side*1.5))
			wall(pocket,Vector3(1.38,1.0,1.90),finish[0])
			static_block(pocket+Vector3(0,0.49,0),Vector3(1.38,0.08,1.90),trim,false)
		for stripe in range(-2,3):
			static_block(Vector3(center.x+stripe,0.033,arterial-direction*1.7),Vector3(0.55,0.006,1.6),paint,false)

func build_terrain_crossings(finishes: Dictionary) -> void:
	var crossing_centers := [Vector3(-27,0,-11),Vector3(27,0,-11),Vector3(-27,0,11),Vector3(27,0,11)]
	for center: Vector3 in crossing_centers:
		var district := sector_name(center)
		var crossing := TerrainCrossing.new()
		crossing.name = district+"_Crossing"
		crossing.position = center
		add_child(crossing)
		crossing.build(district)
		terrain_crossings.append(crossing)
		var finish: Array = finishes[district]
		batch_region = "terrain_"+district
		for side in [-1.0,1.0]:
			var spot := center+Vector3(side*7.0,0,side*3.7)
			var width := 2.5 if district in ["HELIX","FORGE"] else 1.6
			var depth := 1.15 if district in ["HELIX","FORGE"] else 1.85
			var base := crossing.height_at(spot)
			var top := base+1.19
			for x in [-0.5,0.5]:
				for z in [-0.5,0.5]:
					base = minf(base,crossing.height_at(spot+Vector3(width*x,0,depth*z)))
			base -= 0.12
			var height := top-base
			wall(spot+Vector3.UP*(base+height*0.5),Vector3(width,height,depth),finish[0])
			static_block(spot+Vector3.UP*top,Vector3(width,0.08,depth),finish[2],false)

func terrain_height_at(point: Vector3) -> float:
	for crossing in terrain_crossings:
		var height := crossing.height_at(point)
		if height>0.0:
			return height
	return 0.0

func district_finishes(wall: StandardMaterial3D,roof: StandardMaterial3D,trim: StandardMaterial3D) -> Dictionary:
	var result := {}
	for district in DISTRICT_FINISHES:
		var materials: Array[StandardMaterial3D] = []
		var palette: Array = DISTRICT_FINISHES[district]
		for base: StandardMaterial3D in [wall,roof,trim]:
			var material := base.duplicate() as StandardMaterial3D
			material.albedo_color = Color(palette[materials.size()])
			materials.append(material)
		result[district] = materials
	return result

func slab(pos: Vector3, dimensions: Vector3, material: Material) -> void:
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position = pos
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instance)

func wall(pos: Vector3, dimensions: Vector3, material: Material) -> void:
	static_block(pos,dimensions,material)
	obstacles.append(Rect2(Vector2(pos.x-dimensions.x*0.5,pos.z-dimensions.z*0.5),Vector2(dimensions.x,dimensions.z)))

func building(center: Vector3, material: Material, roof: Material, accent: Material, gate_side := 0.0, gate_z := 0.0) -> void:
	buildings.append(Rect2(Vector2(center.x-5.0,center.z-5.0),Vector2(10,10)))
	# Both north and south entrances remain open; roof clearance is 3.55 m.
	for side in [-1.0,1.0]:
		if is_equal_approx(side,gate_side):
			for limits in [Vector2(-5.175,gate_z-1.35),Vector2(gate_z+1.35,5.175)]:
				wall(center+Vector3(side*5.0,1.8,(limits.x+limits.y)*0.5),Vector3(0.35,3.6,limits.y-limits.x),material)
			static_block(center+Vector3(side*5.0,3.17,gate_z),Vector3(0.35,0.86,2.70),material)
		else:
			wall(center+Vector3(side*5.0,1.8,0),Vector3(0.35,3.6,10.35),material)
		for x in [-3.65,3.65]:
			wall(center+Vector3(x,1.8,side*5.0),Vector3(2.7,3.6,0.35),material)
		static_block(center+Vector3(0,3.35,side*5.0),Vector3(4.6,0.5,0.35),accent)
	static_block(center+Vector3(0,3.75,0),Vector3(10.6,0.4,10.6),roof)

func stage_annex(center: Vector3, district: String, variant: int, side: float, gate_z: float, color: Color) -> void:
	var interior := AnnexInterior.new()
	interior.name = district+"_Annex_"+str(variant+1)
	interior.position = center
	add_child(interior)
	interior.build_annex(district,variant,side,gate_z,color)
	var avenue := signf(center.x)*Layout.AVENUE
	var gate := center+Vector3(side*5.0,0,gate_z)
	var edge := avenue-signf(avenue-gate.x)*Layout.AVENUE_WIDTH*0.5
	var apron_length := absf(edge-gate.x)
	var pavement := game.mat("465560") as StandardMaterial3D
	slab(Vector3((edge+gate.x+side*0.08)*0.5,0.025,gate.z),Vector3(apron_length-0.08,0.01,2.55),pavement)
	secondary_entrances.append({"center":center,"district":district,"name":AnnexInterior.TITLES[district][variant],
		"side":side,"gate_z":gate_z,"gate":gate,"approach":Vector3(avenue,0,gate.z),"node":interior})

func furnish_building(center: Vector3, furniture: Array, material: Material, accent: Material) -> void:
	for piece: Array in furniture:
		var offset: Vector2 = piece[0]
		var size: Vector3 = piece[1]
		var position := center+Vector3(offset.x,size.y*0.5,offset.y)
		wall(position,size,material)
		# A thin colored edge makes the cover legible under Android's unshaded materials.
		var cap_height := 0.10
		static_block(position+Vector3(0,size.y*0.5,0),Vector3(size.x,cap_height,size.z),accent,false)

# Group only identical BoxMesh dimensions/materials in the same area.
# Physics bodies retain their original dimensions, positions and layer/mask.
func static_block(pos: Vector3, dimensions: Vector3, material: Material, collides: bool = true) -> void:
	if not batch_enabled:
		if collides:
			game.block(pos,dimensions,material)
		else:
			slab(pos,dimensions,material)
		return
	if collides:
		var body := StaticBody3D.new()
		body.position = pos
		game.add_child(body)
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = dimensions
		collision.shape = shape
		body.add_child(collision)
	# Keep expanded-map MultiMesh bounds inside one 128 m render chunk.
	# This allows Godot to cull distant sector batches instead of keeping one
	# district-wide AABB visible from every camera position.
	var sector := Layout.batch_chunk_label(pos) if expanded else "LEGACY"
	var scope := batch_region+"_"+sector
	var key := "%s|%s|%s" % [scope,str(dimensions),str(material.get_instance_id())]
	if not block_batches.has(key):
		block_batches[key] = {"size":dimensions,"material":material,"positions":[],"scope":scope,"sector":sector}
	block_batches[key]["positions"].append(pos)
	batched_blocks += 1

func flush_block_batches() -> void:
	for key in block_batches:
		var data: Dictionary = block_batches[key]
		var positions: Array = data["positions"]
		var mesh := BoxMesh.new()
		mesh.size = data["size"]
		mesh.material = data["material"]
		if positions.size()==1:
			var single := MeshInstance3D.new()
			single.name = "FrontierBatch_"+str(data["scope"])
			single.mesh = mesh
			single.position = positions[0]
			single.set_meta("frontier_sector",str(data["sector"]))
			add_child(single)
		else:
			var instances := MultiMesh.new()
			instances.transform_format = MultiMesh.TRANSFORM_3D
			instances.mesh = mesh
			instances.instance_count = positions.size()
			for i in range(positions.size()):
				instances.set_instance_transform(i,Transform3D(Basis.IDENTITY,positions[i]))
			var group := MultiMeshInstance3D.new()
			group.name = "FrontierBatch_"+str(data["scope"])
			group.multimesh = instances
			group.set_meta("frontier_sector",str(data["sector"]))
			add_child(group)
		batch_draw_groups += 1
	block_batches.clear()
	print("FRONTIER STATIC BATCHES | blocks=",batched_blocks," groups=",batch_draw_groups," enabled=",batch_enabled)

func cell_at(p: Vector3) -> Vector2i:
	return Vector2i(clampi(floori((p.x+half_extent)/CELL),0,cells-1),clampi(floori((p.z+half_extent)/CELL),0,cells-1))

func cell_center(id: Vector2i) -> Vector3:
	return Vector3(float(id.x)*CELL-half_extent+CELL*0.5,0,float(id.y)*CELL-half_extent+CELL*0.5)

func build_grid() -> void:
	grid.region = Rect2i(0,0,cells,cells)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	# Check cells within each obstacle's bounds instead of scanning the whole map.
	for rect in obstacles:
		var expanded_bounds := rect.grow(0.75)
		var first := cell_at(Vector3(expanded_bounds.position.x,0,expanded_bounds.position.y))
		var last := cell_at(Vector3(expanded_bounds.end.x,0,expanded_bounds.end.y))
		for x in range(first.x,last.x+1):
			for z in range(first.y,last.y+1):
				var id := Vector2i(x,z)
				var center := cell_center(id)
				if expanded_bounds.has_point(Vector2(center.x,center.z)):
					grid.set_point_solid(id,true)
	# The capsule-traversal fixture verifies these exact door corridors are physically clear.
	# Reconcile the 2 m navigation raster with the narrower 2.7 m annex door openings.
	for entry: Dictionary in secondary_entrances:
		var gate_cell := cell_at(entry.gate)
		var side_step := Vector2i(roundi(entry.side),0)
		for id in [gate_cell,gate_cell+side_step,gate_cell-side_step]:
			if grid.is_in_boundsv(id):
				grid.set_point_solid(id,false)
	routes_ready = true

func nearest_open(id: Vector2i) -> Vector2i:
	if not grid.is_point_solid(id):
		return id
	for r in range(1,5):
		for x in range(-r,r+1):
			for z in range(-r,r+1):
				var candidate := id+Vector2i(x,z)
				if grid.is_in_boundsv(candidate) and not grid.is_point_solid(candidate):
					return candidate
	return id

func route(start_pos: Vector3, end_pos: Vector3) -> PackedVector3Array:
	var result := PackedVector3Array()
	if not routes_ready:
		return result
	var start := nearest_open(cell_at(start_pos))
	var goal := nearest_open(cell_at(end_pos))
	if grid.is_point_solid(start) or grid.is_point_solid(goal):
		return result
	var route_ids: Array[Vector2i] = []
	# If a route ends inside a staged annex, honor that annex's designated side door.
	# A direct A* route can otherwise prefer the building's north/south entrances.
	for entry: Dictionary in secondary_entrances:
		var inner := Vector3(entry.center.x,0,entry.gate.z)
		if end_pos.distance_to(inner)>1.5:
			continue
		var outside_point: Vector3 = entry.gate+Vector3(entry.side*1.4,0,0)
		var outside := cell_at(outside_point)
		var gate := cell_at(entry.gate)
		if grid.is_point_solid(outside) or grid.is_point_solid(gate):
			break
		var approach_ids := grid.get_id_path(start,outside)
		var interior_ids := grid.get_id_path(gate,goal)
		if not approach_ids.is_empty() and not interior_ids.is_empty():
			route_ids.append_array(approach_ids)
			if route_ids.back()!=gate:
				route_ids.append(gate)
			for index in range(1,interior_ids.size()):
				route_ids.append(interior_ids[index])
		break
	if route_ids.is_empty():
		route_ids = grid.get_id_path(start,goal)
	for id in route_ids:
		var point := cell_center(id)
		point.y = terrain_height_at(point)
		result.append(point)
	return result

func sector_name(pos: Vector3) -> String:
	for sector in sectors:
		var rect: Rect2 = sector["rect"]
		if rect.has_point(Vector2(pos.x,pos.z)):
			return sector["name"]
	return "PERIMETRO"

func nearby_location_name(point: Vector3) -> String:
	for yard in corner_yards:
		var center: Vector3 = yard.center
		if absf(point.x-center.x)<=CornerYard.WIDTH*0.5 and absf(point.z-center.z)<=CornerYard.DEPTH*0.5:
			return str(yard.label)
	return sector_name(point)

func loot_positions(seed_value: int) -> Array[Vector3]:
	# Three guaranteed starter supplies; remaining six use unique seeded sites.
	var available: Array[Vector3] = []
	for i in range(3,loot_sites.size()):
		available.append(loot_sites[i])
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var result: Array[Vector3] = [loot_sites[0],loot_sites[1],loot_sites[2]]
	for i in range(6):
		var index := rng.randi_range(0,available.size()-1)
		result.append(available.pop_at(index))
	return result

func battle_loot_positions(seed_value: int) -> Array[Vector3]:
	# Preserve the three starter supplies, distribute the next four across sectors.
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var result: Array[Vector3] = [loot_sites[0],loot_sites[1],loot_sites[2]]
	var remaining: Array[Vector3] = []
	for i in range(3,loot_sites.size()):
		var p: Vector3 = loot_sites[i]
		if not grid.is_point_solid(cell_at(p)): remaining.append(p)
	for sector in sectors:
		var rect: Rect2 = sector["rect"]
		var choices: Array[Vector3] = []
		for p in remaining:
			if rect.has_point(Vector2(p.x,p.z)): choices.append(p)
		if not choices.is_empty():
			var chosen: Vector3 = choices[rng.randi_range(0,choices.size()-1)]
			result.append(chosen)
			remaining.erase(chosen)
	while result.size()<9 and not remaining.is_empty():
		result.append(remaining.pop_at(rng.randi_range(0,remaining.size()-1)))
	return result

func arsenal_sites(seed_value: int, reserved: Array[Vector3]) -> Array[Vector3]:
	# Choose sectors in a seeded order and stop once three valid pairs are found.
	# If a selected sector is blocked, continue to the next available sector.
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value+8900
	var result: Array[Vector3] = []
	var order: Array[int] = [0,1,2,3]
	# Deterministic Fisher-Yates shuffle; do not use global random state.
	for i in range(order.size()-1,0,-1):
		var swap_index := rng.randi_range(0,i)
		var temp := order[i]
		order[i] = order[swap_index]
		order[swap_index] = temp
	for sector_index in order:
		if result.size()>=6:
			break
		var bounds: Rect2 = sectors[sector_index].rect
		var candidates: Array[Vector3] = []
		for x in range(0,cells,4 if expanded else 2):
			for z in range(0,cells,4 if expanded else 2):
				var cell := Vector2i(x,z)
				var point := cell_center(cell)
				if not bounds.grow(-6.0).has_point(Vector2(point.x,point.z)) or grid.is_point_solid(cell): continue
				if expanded and Vector2(point.x,point.z).length()>Layout.START_RADIUS-5.0: continue
				var blocked := false
				for building in buildings:
					if building.grow(2.0).has_point(Vector2(point.x,point.z)): blocked = true
				for prior in reserved:
					if point.distance_to(prior)<4.0: blocked = true
				if not blocked: candidates.append(point)
		if candidates.size()<2:
			continue
		var first: Vector3 = candidates[rng.randi_range(0,candidates.size()-1)]
		var second := Vector3.ZERO
		var second_found := false
		var distance := INF
		for point in candidates:
			var gap := point.distance_to(first)
			if gap>=3.0 and gap<distance:
				distance = gap
				second = point
				second_found = true
		if second_found:
			result.append(first)
			result.append(second)
	return result

func utility_sites(seed_value: int, reserved: Array[Vector3]) -> Array[Vector3]:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value+7900
	var result: Array[Vector3] = []
	for sector in sectors:
		var bounds: Rect2 = sector.rect
		var options: Array[Vector3] = []
		for x in range(4,cells-4,6 if expanded else 3):
			for z in range(4,cells-4,6 if expanded else 3):
				var cell := Vector2i(x,z)
				var point := cell_center(cell)
				if not bounds.grow(-4.0).has_point(Vector2(point.x,point.z)) or grid.is_point_solid(cell): continue
				if Vector2(point.x,point.z).length()>(Layout.START_RADIUS-9.0 if expanded else 48.0): continue
				var blocked := false
				for area in buildings:
					if area.grow(2.0).has_point(Vector2(point.x,point.z)): blocked = true
				for prior in reserved:
					if prior.distance_to(point)<4.0: blocked = true
				if not blocked: options.append(point)
		# Keep generation deterministic while tolerating a sector with no free utility cell.
		if not options.is_empty():
			result.append(options[rng.randi_range(0,options.size()-1)])
	return result

func expansion_loot(seed_value: int, reserved: Array[Vector3]) -> Array[Vector3]:
	var result: Array[Vector3] = []
	if not expanded: return result
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value+7930
	for index in range(outer_sites.size()):
		var original: Vector3 = outer_sites[index]
		if index%3==1:
			# One visible, reachable reward in each named yard, on its through-lane.
			result.append(original)
			continue
		var chosen: Vector3 = original
		# Try several small deterministic variations, keeping all items reachable.
		for attempt in range(20):
			var candidate := original+Vector3(rng.randi_range(-2,2)*2,0,rng.randi_range(-2,2)*2)
			if grid.is_point_solid(cell_at(candidate)) or Vector2(candidate.x,candidate.z).length()>Layout.START_RADIUS-2.0: continue
			var valid := true
			for p in reserved+result:
				if p.distance_to(candidate)<4.0: valid = false
			for area in buildings:
				if area.grow(2.0).has_point(Vector2(candidate.x,candidate.z)): valid = false
			if valid:
				chosen = candidate
				break
		result.append(chosen)
	return result

static func sector_texture(kind: String) -> ImageTexture:
	if surface_cache.has(kind):
		return surface_cache[kind]
	var img := Image.create(128,128,false,Image.FORMAT_RGB8)
	var rng := RandomNumberGenerator.new()
	rng.seed = kind.hash()
	for y in range(128):
		for x in range(128):
			var shade := 0.83+rng.randf_range(-0.045,0.045)
			match kind:
				"HELIX":
					if x%32<2 or y%32<2:
						shade *= 0.76
				"NEXUS":
					if posmod(x+y,24)<3:
						shade *= 1.08
				"FORGE":
					shade += rng.randf_range(-0.12,0.07)
				"HARBOR":
					if y%16<2:
						shade *= 0.77
			img.set_pixel(x,y,Color(shade,shade,shade))
	img.generate_mipmaps()
	var result := ImageTexture.create_from_image(img)
	surface_cache[kind] = result
	return result
