extends "res://scripts/frontier_landmark.gd"

const TITLES := {
	"HELIX": ["Muestras", "Descontaminación"],
	"NEXUS": ["Enlace", "Control de red"],
	"FORGE": ["Inspección", "Repuestos"],
	"HARBOR": ["Despacho", "Aduana"],
}

func build_annex(district: String, variant: int, side: float, gate_z: float, color: Color) -> void:
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var gate_x := side*5.16
	for sign_z in [-1.0,1.0]:
		box(Vector3(gate_x,1.35,gate_z+sign_z*1.39),Vector3(0.085,2.70,0.09),color)
	box(Vector3(gate_x,2.86,gate_z),Vector3(0.10,0.14,2.82),color)
	# Inlaid route paint; no scripts or colliders per detail.
	for j in range(4):
		box(Vector3(side*(4.2-float(j)*0.94),0.023,gate_z),Vector3(0.60,0.008,0.10),color.darkened(0.12))
	for z in [-3.65,3.65]:
		box(Vector3(-side*4.68,2.82,z),Vector3(0.21,0.18,1.80),DARK)
		box(Vector3(-side*4.57,2.82,z),Vector3(0.08,0.07,1.55),color)
	var wall_x := -side*4.76
	# District-specific modules sit above existing cover, without narrowing clearance.
	match district:
		"HELIX":
			for z in [-1.25,0.0,1.25]:
				tower(Vector3(wall_x,2.52,z),0.24,0.27,0.83,10,GLASS if variant==0 else METAL)
				tower(Vector3(wall_x,2.70,z),0.28,0.28,0.11,10,color)
		"NEXUS":
			for z in [-1.4,0.0,1.4]:
				box(Vector3(wall_x,2.58,z),Vector3(0.24,0.67,1.16),GLASS)
				for j in range(3):
					box(Vector3(wall_x+side*.135,2.43+float(j)*0.13,z),Vector3(0.032,0.04,0.83 if variant==0 else 0.64),color.darkened(j*0.13))
		"FORGE":
			for z in [-1.55,1.55]:
				box(Vector3(wall_x,2.37,z),Vector3(0.25,0.78,1.60),DARK)
				for j in range(4):
					var height := 0.34 if variant==0 else 0.50
					box(Vector3(wall_x+side*.14,2.35,z+(j-1.5)*.34),Vector3(0.055,height,0.12),color.darkened(j*.10))
		"HARBOR":
			for z in [-1.45,0.0,1.45]:
				box(Vector3(wall_x,2.49,z),Vector3(0.23,0.60,1.20),CONCRETE)
				box(Vector3(wall_x+side*.13,2.49,z),Vector3(0.05,0.11,0.93),color if variant==0 else GLASS)
	var mesh := MeshInstance3D.new()
	mesh.name = "InteriorKit"
	mesh.mesh = surface.commit()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 0.90
	if OS.has_feature("android") or OS.get_environment("LASTIMPACT_SAFE_RENDER")=="1":
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mesh.material_override = mat
	add_child(mesh)
	var signboard := Label3D.new()
	signboard.text = TITLES[district][variant].to_upper()
	signboard.font_size = 34
	signboard.pixel_size = 0.012
	signboard.outline_size = 6
	signboard.modulate = color.lightened(0.2)
	signboard.position = Vector3(side*5.31,3.15,gate_z)
	signboard.rotation.y = side*PI/2.0
	add_child(signboard)
