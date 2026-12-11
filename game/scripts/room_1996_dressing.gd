extends RefCounted

const APPOINTMENT = preload("res://assets/phase1c/appointment_1996.png")
const CALENDAR = preload("res://assets/phase1c/calendar_1996.png")
const CLOCK = preload("res://assets/phase1c/clock.png")
const CLEAR_WINDOW = preload("res://assets/phase1c/morning_window.gdshader")

static func apply(room: Node3D) -> void:
	var world := room.get_node("WorldEnvironment") as WorldEnvironment
	world.environment = world.environment.duplicate()
	world.environment.ambient_light_color = Color(0.90, 0.86, 0.77)
	world.environment.ambient_light_energy = 0.36
	var daylight := room.get_node("Lighting/WindowKey") as SpotLight3D
	daylight.light_color = Color(1.0, 0.91, 0.73)
	daylight.light_energy = 2.7
	daylight.shadow_blur = 2.25
	var atmosphere := room.get_node("Atmosphere")
	atmosphere.get_node("DeskPractical").hide()
	atmosphere.get_node("TelevisionLight").hide()
	var window := room.get_node("Window/RainyChandrapur") as MeshInstance3D
	window.hide()
	preload("res://scripts/morning_facade.gd").add_to(room)
	world.environment.background_color = Color(.69,.75,.77)
	var clean_plaster: ShaderMaterial
	for mesh in room.get_node("Shell").find_children("*", "MeshInstance3D"):
		var surface = mesh.mesh.surface_get_material(0)
		if surface is ShaderMaterial:
			if not clean_plaster:
				clean_plaster = surface.duplicate()
				clean_plaster.set_shader_parameter("weathering", 0.18)
				clean_plaster.set_shader_parameter("paint_tint", Color(1.08, 1.05, 0.98))
			mesh.material_override = clean_plaster
	var art := room.get_node("RoomArt")
	for name in ["Pinned archive task sheet", "Folded local newspaper", "Labelled case file", "Drainage survey, Ward 04", "Spun metal lamp shade", "Lamp inner reflector",
			"Desk lamp foot", "Desk lamp neck", "Desk lamp cable"]:
		var object := art.find_child(name, true, false) as Node3D
		if object:
			object.hide()
	for detail in room.get_node("Details").get_children():
		if String(detail.name).begins_with("Calendar") or String(detail.name).begins_with("WallCalendar"):
			detail.hide()
	_card(room, "AppointmentLetter", APPOINTMENT, Vector2(0.28, 0.36),
		Vector3(1.13, 0.820, -1.73), Vector3(-90, -13, 0))
	_card(room, "July1996Calendar", CALENDAR, Vector2(0.22, 0.30),
		Vector3(1.73, 1.88, 2.215), Vector3(0, 180, 0))
	_card(room, "AnalogClock", CLOCK, Vector2(0.25, 0.25),
		Vector3(1.40, 2.17, -2.236), Vector3.ZERO, true)

static func _card(room: Node3D, title: String, art: Texture2D, dimensions: Vector2,
		location: Vector3, angle: Vector3, cutout := false) -> void:
	var card := MeshInstance3D.new()
	var mesh := QuadMesh.new()
	mesh.size = dimensions
	var surface := StandardMaterial3D.new()
	surface.albedo_texture = art
	surface.roughness = 0.87
	if cutout:
		surface.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	mesh.material = surface
	card.name = title
	card.mesh = mesh
	card.position = location
	card.rotation_degrees = angle
	room.add_child(card)
