extends RefCounted

## Reusable PBR material library for Old Market (1996 Chandrapur).
## Upgrades base CC0 GLB materials with Poly Haven CC0 PBR maps and triplanar mapping.

const ASPHALT_DIFF := preload("res://assets/old_market/textures/asphalt_diff.jpg")
const ASPHALT_NOR := preload("res://assets/old_market/textures/asphalt_nor.jpg")
const ASPHALT_ROUGH := preload("res://assets/old_market/textures/asphalt_rough.jpg")

const PLASTER_WARM_DIFF := preload("res://assets/old_market/textures/plaster_warm_diff.jpg")
const PLASTER_WARM_NOR := preload("res://assets/old_market/textures/plaster_warm_nor.jpg")
const PLASTER_WARM_ROUGH := preload("res://assets/old_market/textures/plaster_warm_rough.jpg")

const PLASTER_WEATH_DIFF := preload("res://assets/old_market/textures/plaster_weathered_diff.jpg")
const PLASTER_WEATH_NOR := preload("res://assets/old_market/textures/plaster_weathered_nor.jpg")
const PLASTER_WEATH_ROUGH := preload("res://assets/old_market/textures/plaster_weathered_rough.jpg")

const CONCRETE_DIFF := preload("res://assets/old_market/textures/concrete_diff.jpg")
const CONCRETE_NOR := preload("res://assets/old_market/textures/concrete_nor.jpg")
const CONCRETE_ROUGH := preload("res://assets/old_market/textures/concrete_rough.jpg")

const BRICK_DIFF := preload("res://assets/old_market/textures/brick_diff.jpg")
const BRICK_NOR := preload("res://assets/old_market/textures/brick_nor.jpg")
const BRICK_ROUGH := preload("res://assets/old_market/textures/brick_rough.jpg")

var asphalt_mat: StandardMaterial3D
var concrete_mat: StandardMaterial3D
var plaster_warm_mat: StandardMaterial3D
var plaster_ochre_mat: StandardMaterial3D
var plaster_teal_mat: StandardMaterial3D
var plaster_terracotta_mat: StandardMaterial3D
var brick_mat: StandardMaterial3D
var drain_water_mat: StandardMaterial3D
var wood_mat: StandardMaterial3D
var metal_dark_mat: StandardMaterial3D

var _plaster_variants: Dictionary = {}
var _paint_variants: Dictionary = {}

func _init() -> void:
	asphalt_mat = _make_pbr(ASPHALT_DIFF, ASPHALT_NOR, ASPHALT_ROUGH, Color(0.75, 0.75, 0.76), 0.45, 0.98, 0.15)
	concrete_mat = _make_pbr(CONCRETE_DIFF, CONCRETE_NOR, CONCRETE_ROUGH, Color(0.88, 0.85, 0.80), 0.56, 0.99, 0.15)
	plaster_warm_mat = _make_pbr(PLASTER_WARM_DIFF, PLASTER_WARM_NOR, PLASTER_WARM_ROUGH, Color(0.95, 0.90, 0.80), 0.4, 0.92, 0.25)
	plaster_ochre_mat = _make_pbr(PLASTER_WARM_DIFF, PLASTER_WARM_NOR, PLASTER_WARM_ROUGH, Color(0.94, 0.78, 0.52), 0.4, 0.92, 0.25)
	plaster_teal_mat = _make_pbr(PLASTER_WEATH_DIFF, PLASTER_WEATH_NOR, PLASTER_WEATH_ROUGH, Color(0.76, 0.86, 0.84), 0.4, 0.90, 0.28)
	plaster_terracotta_mat = _make_pbr(PLASTER_WARM_DIFF, PLASTER_WARM_NOR, PLASTER_WARM_ROUGH, Color(0.82, 0.54, 0.44), 0.4, 0.92, 0.25)
	brick_mat = _make_pbr(BRICK_DIFF, BRICK_NOR, BRICK_ROUGH, Color(0.92, 0.86, 0.82), 0.45, 0.90, 0.35)

	drain_water_mat = StandardMaterial3D.new()
	drain_water_mat.albedo_color = Color(0.14, 0.16, 0.13, 0.95)
	drain_water_mat.roughness = 0.18
	drain_water_mat.metallic = 0.05

	wood_mat = StandardMaterial3D.new()
	wood_mat.albedo_color = Color(0.36, 0.24, 0.14)
	wood_mat.roughness = 0.82

	metal_dark_mat = StandardMaterial3D.new()
	metal_dark_mat.albedo_color = Color(0.22, 0.23, 0.24)
	metal_dark_mat.metallic = 0.65
	metal_dark_mat.roughness = 0.45

func _make_pbr(diff: Texture2D, nor: Texture2D, rough: Texture2D, tint: Color, uv_scale: float, rough_scale: float, nor_scale: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = diff
	m.albedo_color = tint
	m.normal_enabled = true
	m.normal_texture = nor
	m.normal_scale = nor_scale
	m.roughness_texture = rough
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	m.roughness = rough_scale
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3.ONE * uv_scale
	return m

func get_plaster_for_tint(tint: Color) -> StandardMaterial3D:
	var key := tint.to_html(false)
	if not _plaster_variants.has(key):
		_plaster_variants[key] = _make_pbr(PLASTER_WARM_DIFF, PLASTER_WARM_NOR, PLASTER_WARM_ROUGH, tint, 0.4, 0.92, 0.25)
	return _plaster_variants[key]

func upgrade_module(root: Node, plaster_tint: Color = Color(0.95, 0.90, 0.80), kind: String = "building") -> void:
	var plaster := get_plaster_for_tint(plaster_tint)
	for child in root.find_children("*", "MeshInstance3D", true, false):
		var mi := child as MeshInstance3D
		if not mi or not mi.mesh:
			continue
		for s in range(mi.mesh.get_surface_count()):
			var mat := mi.mesh.surface_get_material(s)
			if not mat:
				continue
			var mname := mat.resource_name.to_lower()
			if kind == "road" and mname == "charcoal":
				mi.set_surface_override_material(s, asphalt_mat)
			elif kind == "road" and (mname == "stone" or mname == "plaster"):
				mi.set_surface_override_material(s, concrete_mat)
			elif kind == "pavement" and mname == "stone":
				mi.set_surface_override_material(s, concrete_mat)
			elif mname == "plaster":
				mi.set_surface_override_material(s, plaster)
			elif mname == "stone":
				mi.set_surface_override_material(s, concrete_mat)
			elif mname == "steel":
				var std := mat as StandardMaterial3D
				if std:
					var dup := std.duplicate() as StandardMaterial3D
					dup.metallic = 0.6
					dup.roughness = 0.42
					mi.set_surface_override_material(s, dup)
			elif mname in ["teal", "saffron", "crimson"] and mat is StandardMaterial3D:
				var key: String = mat.albedo_color.to_html(false)
				if not _paint_variants.has(key):
					var paint := mat.duplicate() as StandardMaterial3D
					var c: Color = paint.albedo_color
					var value := c.get_luminance()
					paint.albedo_color = c.lerp(Color(value,value,value),.34).darkened(.09)
					paint.roughness = .88
					_paint_variants[key] = paint
				mi.set_surface_override_material(s, _paint_variants[key])
