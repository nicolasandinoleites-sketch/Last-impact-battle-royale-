extends Node3D

# A walkable service cut between Helix and Nexus, behind their northern buildings.
# These rises meet the flat arena floor at the edge; the northern avenue stays clear.
const CENTER := Vector3(0,0,-73)
const SIZE := Vector2(36,24)
const SPACING := 2.0

func build() -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cols := roundi(SIZE.x/SPACING)
	var rows := roundi(SIZE.y/SPACING)
	for z in range(rows):
		for x in range(cols):
			var a := sample(x,z)
			var b := sample(x+1,z)
			var c := sample(x,z+1)
			var d := sample(x+1,z+1)
			# Godot uses clockwise winding. The visual and physics use the same triangles.
			for point: Vector3 in [a,b,c,b,d,c]:
				surface.set_color(soil_color(point))
				surface.add_vertex(point)
	surface.index()
	surface.generate_normals()
	var mesh := surface.commit()
	var ground := MeshInstance3D.new()
	ground.mesh = mesh
	ground.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.roughness = 0.96
	if OS.has_feature("android") or OS.get_environment("LASTIMPACT_SAFE_RENDER")=="1":
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ground.material_override = material
	add_child(ground)
	ground.create_trimesh_collision()

func sample(x: int,z: int) -> Vector3:
	var offset := Vector2(x,z)*SPACING-SIZE*0.5
	var longitudinal := smoothstep(0.0,8.0,SIZE.x*0.5-absf(offset.x))
	var bank := sin(PI*clampf((absf(offset.y)-3.0)/9.0,0.0,1.0))
	var crest := 2.0+0.20*cos(offset.x*0.24+signf(offset.y))
	# Lift the dry bed slightly to prevent z-fighting with the original ground tile.
	var bed := 0.055*longitudinal*smoothstep(0.0,2.0,SIZE.y*0.5-absf(offset.y))
	return CENTER+Vector3(offset.x,crest*bank*bank*longitudinal+bed,offset.y)

func soil_color(point: Vector3) -> Color:
	var shade := 0.05*sin(point.x*0.71+point.z*0.42)*sin(point.z*0.59)
	return Color("6d665a").lerp(Color("968165"),smoothstep(0.0,2.2,point.y)).lightened(maxf(0.0,shade))
