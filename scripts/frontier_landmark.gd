extends Node3D

const DARK := Color("263039")
const METAL := Color("829198")
const CONCRETE := Color("a49986")
const GLASS := Color("365464")

var surface := SurfaceTool.new()
var solid: StaticBody3D
var vertex_count := 0

func build(district: String, color: Color) -> void:
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	solid = StaticBody3D.new()
	solid.name = "RoofCollision"
	add_child(solid)
	match district:
		"HELIX": build_helix(color)
		"NEXUS": build_nexus(color)
		"FORGE": build_forge(color)
		"HARBOR": build_harbor(color)
	for direction in [-1.0,1.0]:
		var z: float = direction*5.22
		box(Vector3(0,3.49,z),Vector3(5.10,0.28,0.32),DARK)
		box(Vector3(0,3.49,z+direction*0.18),Vector3(4.65,0.06,0.06),color)
		for x in [-2.54,2.54]:
			box(Vector3(x,1.64,z),Vector3(0.42,3.28,0.30),METAL)
		for x in [-3.80,3.80]:
			box(Vector3(x,2.28,z),Vector3(1.74,0.76,0.20),DARK)
			box(Vector3(x,2.29,z+direction*0.12),Vector3(1.54,0.54,0.08),GLASS)
			box(Vector3(x,2.29,z+direction*0.18),Vector3(0.08,0.54,0.08),METAL)
	var mesh := MeshInstance3D.new()
	mesh.name = "Architecture"
	mesh.mesh = surface.commit()
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.roughness = 0.85
	if OS.has_feature("android") or OS.get_environment("LASTIMPACT_SAFE_RENDER")=="1":
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mesh.material_override = material
	add_child(mesh)
	var facing := signf(position.z)
	var signboard := Label3D.new()
	signboard.text = district
	signboard.font_size = 42
	signboard.pixel_size = 0.022
	signboard.outline_size = 7
	signboard.modulate = color.lightened(0.35)
	signboard.position = Vector3(0,4.40,facing*5.38)
	signboard.rotation.y = PI if facing < 0.0 else 0.0
	add_child(signboard)

func build_helix(color: Color) -> void:
	box(Vector3(0,4.13,0),Vector3(8.8,0.55,7.0),DARK,true)
	for x in [-2.65,0.0,2.65]:
		tower(Vector3(x,5.55,-0.7),1.05,0.83,2.7,12,METAL,true)
		tower(Vector3(x,5.70,-0.7),1.10,1.10,0.55,12,color)
		tower(Vector3(x,7.0,-0.7),0.58,0.85,0.30,12,DARK,true)
		box(Vector3(x,4.67,1.8),Vector3(0.77,0.58,3.0),GLASS,true)
		box(Vector3(x,4.97,1.8),Vector3(0.23,0.11,2.75),color)

func build_nexus(color: Color) -> void:
	tower(Vector3(0,4.72,0.45),2.45,3.45,1.55,8,DARK,true)
	tower(Vector3(0,5.66,0.45),1.72,2.58,0.43,8,color)
	tower(Vector3(0,7.14,0.45),0.82,1.36,2.65,8,METAL,true)
	tower(Vector3(0,8.60,0.45),1.25,1.50,0.64,8,DARK,true)
	tower(Vector3(0,9.65,0.45),0.10,0.19,1.64,8,METAL,true)
	for x in [-1.36,1.36]:
		box(Vector3(x,8.60,0.45),Vector3(0.22,0.34,0.48),color)
	for z in [-2.75,3.80]:
		box(Vector3(0,4.22,z),Vector3(4.95,0.45,0.58),GLASS,true)

func build_forge(color: Color) -> void:
	for x in [-2.2,2.2]:
		box(Vector3(x,4.50,0),Vector3(3.82,1.1,7.6),CONCRETE,true)
		var roof := PrismMesh.new()
		roof.size = Vector3(3.82,1.28,7.6)
		piece(roof,Transform3D(Basis.IDENTITY,Vector3(x,5.69,0)),DARK,true)
		box(Vector3(x,6.35,0),Vector3(0.32,0.11,7.62),color)
	for z in [-2.45,0.0,2.45]:
		tower(Vector3(0,6.15,z),0.57,0.64,4.40,10,METAL,true)
		tower(Vector3(0,7.36,z),0.64,0.64,0.28,10,color)
		tower(Vector3(0,8.40,z),0.69,0.69,0.22,10,DARK,true)

func build_harbor(color: Color) -> void:
	for x in [-3.9,3.9]:
		for z in [-3.5,3.5]:
			box(Vector3(x,5.65,z),Vector3(0.76,3.40,0.76),METAL,true)
		box(Vector3(x,7.37,0),Vector3(0.80,0.70,8.75),DARK,true)
		box(Vector3(x,7.70,0),Vector3(0.23,0.14,8.7),color)
	for z in [-3.5,0.0,3.5]:
		box(Vector3(0,7.23,z),Vector3(8.5,0.38,0.66),METAL,true)
	box(Vector3(1.6,6.56,0),Vector3(2.8,1.0,1.2),DARK,true)
	box(Vector3(1.6,6.15,0),Vector3(2.75,0.19,1.25),color)
	for x in [-2.8,2.8]:
		box(Vector3(x,4.53,0),Vector3(1.68,1.20,5.6),GLASS,true)

func box(center: Vector3, dimensions: Vector3, color: Color, collision := false) -> void:
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	piece(mesh,Transform3D(Basis.IDENTITY,center),color,collision)

func tower(center: Vector3, top: float, base: float, height: float, sides: int, color: Color, collision := false) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top
	mesh.bottom_radius = base
	mesh.height = height
	mesh.radial_segments = sides
	mesh.rings = 0
	piece(mesh,Transform3D(Basis.IDENTITY,center),color,collision)

func piece(mesh: PrimitiveMesh, pose: Transform3D, color: Color, collision: bool) -> void:
	var arrays := mesh.get_mesh_arrays()
	var positions: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var sun := Vector3(-0.45,0.83,0.33).normalized()
	for i in range(positions.size()):
		var normal := pose.basis*normals[i]
		var shade := 0.68+0.32*maxf(normal.dot(sun),0.0)
		surface.set_color(Color(color.r*shade,color.g*shade,color.b*shade))
		surface.set_normal(normal)
		surface.add_vertex(pose*positions[i])
	for i: int in arrays[Mesh.ARRAY_INDEX]:
		surface.add_index(vertex_count+i)
	vertex_count += positions.size()
	if collision:
		var shape := CollisionShape3D.new()
		shape.shape = mesh.create_convex_shape(true)
		shape.transform = pose
		solid.add_child(shape)
