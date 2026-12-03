extends Node3D

const HALF_WIDTH := 13.0
const HALF_DEPTH := 8.0
const STEP := 1.0
const PALETTES := {
	"HELIX": [Color("506c61"),Color("929880"),Color("889085")],
	"NEXUS": [Color("535b71"),Color("9299a8"),Color("8c92a1")],
	"FORGE": [Color("715844"),Color("b28b66"),Color("a28d79")],
	"HARBOR": [Color("48645f"),Color("8ca494"),Color("849c91")],
}

var district: String
static var soil_texture: ImageTexture

func build(kind: String) -> void:
	district = kind
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for z in range(-int(HALF_DEPTH),int(HALF_DEPTH)):
		for x in range(-int(HALF_WIDTH),int(HALF_WIDTH)):
			var a := sample(float(x),float(z))
			var b := sample(float(x)+STEP,float(z))
			var c := sample(float(x),float(z)+STEP)
			var d := sample(float(x)+STEP,float(z)+STEP)
			for point: Vector3 in [a,b,c,b,d,c]:
				surface.set_color(terrain_color(point))
				surface.set_uv(Vector2(point.x,point.z)*0.24)
				surface.add_vertex(point)
	surface.index()
	surface.generate_normals()
	var terrain := MeshInstance3D.new()
	terrain.name = "Ground"
	terrain.mesh = surface.commit()
	terrain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.albedo_texture = get_soil_texture()
	material.roughness = 0.96
	if OS.has_feature("android") or OS.get_environment("LASTIMPACT_SAFE_RENDER")=="1":
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	terrain.material_override = material
	add_child(terrain)
	terrain.create_trimesh_collision()

static func get_soil_texture() -> ImageTexture:
	if is_instance_valid(soil_texture):
		return soil_texture
	var noise := FastNoiseLite.new()
	noise.seed = 1274
	noise.frequency = 0.055
	noise.fractal_octaves = 4
	var strata := noise.get_seamless_image(256,256)
	var gravel := Image.create_empty(256,256,false,Image.FORMAT_RGB8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 6007
	for y in range(256):
		for x in range(256):
			var value := 0.50+0.46*strata.get_pixel(x,y).r+rng.randf_range(-0.09,0.09)
			gravel.set_pixel(x,y,Color(value,value,value))
	gravel.generate_mipmaps()
	soil_texture = ImageTexture.create_from_image(gravel)
	return soil_texture

func height_at(world_point: Vector3) -> float:
	var x := world_point.x-position.x
	var z := world_point.z-position.z
	if absf(x)>=HALF_WIDTH or absf(z)>=HALF_DEPTH:
		return 0.0
	var x0 := floorf(x/STEP)*STEP
	var z0 := floorf(z/STEP)*STEP
	var u := (x-x0)/STEP
	var v := (z-z0)/STEP
	var b := sample(x0+STEP,z0).y
	var c := sample(x0,z0+STEP).y
	# Interpolate across the same diagonal used by the collision triangles.
	var height: float
	if u+v<=1.0:
		height = sample(x0,z0).y*(1.0-u-v)+b*u+c*v
	else:
		height = sample(x0+STEP,z0+STEP).y*(u+v-1.0)+b*(1.0-v)+c*(1.0-u)
	return maxf(height,0.0)

func sample(x: float,z: float) -> Vector3:
	var edge := smoothstep(0.0,4.5,HALF_WIDTH-absf(x))*smoothstep(0.0,4.0,HALF_DEPTH-absf(z))
	var trail := trail_center(x)
	var off_trail := smoothstep(1.05,3.5,absf(z-trail))
	var relief := 0.0
	match district:
		"HELIX": relief = 1.75+0.66*cos(x*0.25)
		"NEXUS": relief = 0.88+1.04*pow(sin(x*0.28),2.0)
		"FORGE": relief = 2.33-0.48*smoothstep(-5.0,6.0,x)
		"HARBOR": relief = 1.40+0.58*smoothstep(-5.0,5.0,x)
	var rise := 0.40+off_trail*relief+0.22*cos(x*0.21+z*0.37)
	return Vector3(x,rise*edge-0.042,z)

func trail_center(x: float) -> float:
	return 1.2*sin(x*0.21)

func terrain_color(point: Vector3) -> Color:
	var palette: Array = PALETTES[district]
	var base: Color = palette[0]
	var crest: Color = palette[1]
	var trail: Color = palette[2]
	var path_weight := 1.0-smoothstep(0.9,2.2,absf(point.z-trail_center(point.x)))
	var shade := sin(point.x*1.2+point.z*1.6)*cos(point.x*0.8-point.z)*0.07
	var color := base.lerp(crest,smoothstep(0.2,2.8,point.y))
	return color.lerp(trail,path_weight*0.77).lightened(maxf(0.0,shade))
