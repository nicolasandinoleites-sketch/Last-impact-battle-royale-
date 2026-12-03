extends "res://scripts/frontier_landmark.gd"

const ENTRIES := [Vector3(-8.9,0,0),Vector3(8.9,0,0)]
const WIDTH := 16.0
const DEPTH := 12.0
const LABELS := ["RECARGA", "SUMINISTROS", "VIGÍA", "MANTENIMIENTO"]
const COLORS := ["6edeef", "d5a8f5", "efb268", "7ad7a0"]
var bounds: Array[Rect2] = []

func build_yard(index: int) -> void:
	var color := Color(COLORS[index])
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	solid = StaticBody3D.new()
	solid.name = "StructureCollision"
	add_child(solid)
	box(Vector3(0,0.038,0),Vector3(WIDTH,0.02,DEPTH),Color("43545c"))
	# Distinct painted lanes and a clear passage from end to end.
	for x in [-6.65,6.65]:
		for stripe in range(-3,4):
			box(Vector3(x+stripe*0.17,0.058,0),Vector3(0.09,0.013,2.40),color.darkened(0.28))
	for z in [-1.46,1.46]:
		for x in [-6.9,-3.45,0.0,3.45,6.9]:
			box(Vector3(x,0.057,z),Vector3(1.72,0.012,0.09),color)
	for z in [-5.75,5.75]:
		solid_box(Vector3(0,0.64,z),Vector3(16.0,1.28,0.48),DARK)
		box(Vector3(0,1.28,z),Vector3(15.6,0.10,0.52),color.darkened(0.30))
		for x in [-6.8,-4.5,-2.25,0.0,2.25,4.5,6.8]:
			box(Vector3(x,0.63,z),Vector3(0.16,0.94,0.58),METAL.darkened(0.30))
			box(Vector3(x,0.88,z-signf(z)*0.307),Vector3(0.29,0.07,0.04),color.darkened(0.18))
	for x in [-7.7,7.7]:
		for z in [-2.52,2.52]:
			solid_box(Vector3(x,1.72,z),Vector3(0.50,3.44,0.53),METAL)
		box(Vector3(x,3.29,0),Vector3(0.62,0.38,5.30),DARK,true)
		box(Vector3(x,3.23,0),Vector3(0.66,0.09,3.90),color)
		for z in [-2.52,2.52]:
			box(Vector3(x,0.22,z),Vector3(0.72,0.41,0.75),DARK)
			box(Vector3(x,2.21,z),Vector3(0.54,0.07,0.57),color)
	var stencil := ""
	match index:
		0:
			stencil = "A1"
			for x in [-3.7,0.0,3.7]:
				solid_box(Vector3(x,0.63,-3.75),Vector3(1.70,1.26,2.00),GLASS)
				tower(Vector3(x,2.53,-3.75),0.53,0.75,2.54,10,color.darkened(0.20),true)
				tower(Vector3(x,3.61,-3.75),0.57,0.60,0.20,10,METAL)
				for y in [1.44,2.26,3.27]:
					tower(Vector3(x,y,-3.75),0.75,0.75,0.09,10,GLASS)
				box(Vector3(x,0.85,-2.73),Vector3(0.80,0.36,0.07),DARK)
				box(Vector3(x,0.86,-2.68),Vector3(0.29,0.12,0.03),color)
			solid_box(Vector3(0,0.47,3.80),Vector3(4.3,0.94,1.55),DARK)
		1:
			stencil = "D1"
			for x in [-4.9,4.9]:
				solid_box(Vector3(x,0.91,-3.73),Vector3(2.80,1.82,2.10),color.darkened(0.40))
				box(Vector3(x,1.88,-3.73),Vector3(2.90,0.15,2.20),METAL,true)
				for panel in [-0.85,0.0,0.85]:
					box(Vector3(x+panel,0.91,-2.64),Vector3(0.12,1.65,0.06),DARK)
				box(Vector3(x,1.48,-2.58),Vector3(2.18,0.08,0.08),color)
				box(Vector3(x,0.44,-2.59),Vector3(2.18,0.08,0.08),METAL)
			# Elevated warehouse rack. Keep the central lane beneath its overhang clear.
			for x in [-4.9,4.9]:
				box(Vector3(x,2.20,-3.72),Vector3(0.20,0.60,2.25),METAL,true)
			box(Vector3(0,2.90,-3.72),Vector3(5.5,0.16,2.32),METAL,true)
			box(Vector3(0,3.36,-3.72),Vector3(4.95,0.76,1.92),color.darkened(0.40),true)
			for x in [-2.5,2.5]:
				solid_box(Vector3(x,0.52,3.64),Vector3(2.10,1.04,1.35),CONCRETE)
		2:
			stencil = "A4"
			solid_box(Vector3(0,1.93,-3.78),Vector3(2.65,3.86,2.20),DARK)
			box(Vector3(0,4.53,-3.74),Vector3(3.14,1.44,2.45),GLASS,true)
			box(Vector3(0,4.53,-2.48),Vector3(2.79,0.54,0.10),color.darkened(0.20))
			for x in [-1.02,-0.34,0.34,1.02]:
				box(Vector3(x,4.53,-2.41),Vector3(0.07,0.62,0.07),METAL.darkened(0.30))
			for y in [0.65,1.18,1.71,2.24,2.77,3.30]:
				box(Vector3(1.34,y,-3.60),Vector3(0.08,0.12,1.62),METAL.darkened(0.20))
			tower(Vector3(0,5.65,-3.74),0.68,1.06,0.93,8,METAL,true)
			tower(Vector3(0,6.67,-3.74),0.07,0.18,1.11,8,color,true)
			for x in [-4.0,4.0]:
				solid_box(Vector3(x,0.57,3.56),Vector3(2.55,1.14,1.33),CONCRETE)
		3:
			stencil = "D4"
			for x in [-5.3,5.3]:
				solid_box(Vector3(x,1.96,-3.90),Vector3(0.92,3.92,1.20),METAL)
			box(Vector3(0,4.26,-3.90),Vector3(11.65,0.64,1.45),color.darkened(0.32),true)
			for x in [-4.1,-2.05,0.0,2.05,4.1]:
				box(Vector3(x,4.31,-3.14),Vector3(0.92,0.16,0.08),color)
			box(Vector3(1.0,3.29,-3.81),Vector3(1.20,1.40,0.82),DARK,true)
			solid_box(Vector3(1.0,0.63,3.65),Vector3(5.40,1.26,1.68),GLASS)
			box(Vector3(1.0,1.28,3.65),Vector3(5.46,0.085,1.75),METAL.darkened(0.38))
			for x in [-1.0,0.0,1.0,2.0,3.0]:
				box(Vector3(x,0.71,2.79),Vector3(0.54,0.16,0.05),color.darkened(0.23))
	var visual := MeshInstance3D.new()
	visual.name = "Architecture"
	visual.mesh = surface.commit()
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.roughness = 0.86
	if OS.has_feature("android") or OS.get_environment("LASTIMPACT_SAFE_RENDER") == "1":
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	visual.material_override = material
	add_child(visual)
	for side: float in [-1.0,1.0]:
		var signboard := Label3D.new()
		signboard.text = "%s · %s" % [stencil,LABELS[index]]
		signboard.font_size = 39
		signboard.pixel_size = 0.014
		signboard.outline_size = 6
		signboard.modulate = color.lightened(0.2)
		signboard.position = Vector3(side*8.04,3.64,0)
		signboard.rotation.y = side*PI/2.0
		add_child(signboard)

func solid_box(center: Vector3, size: Vector3, color: Color) -> void:
	box(center,size,color,true)
	var world_center := position+center
	bounds.append(Rect2(Vector2(world_center.x-size.x*0.5,world_center.z-size.z*0.5),Vector2(size.x,size.z)))
