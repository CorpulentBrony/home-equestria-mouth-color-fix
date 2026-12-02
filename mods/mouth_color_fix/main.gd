extends Node
## Mouth Color Fix: updates pony tongue (#EF6F2F) and inner mouth (#BB1C76) colors
## while keeping each pony's automatic cel-shading ratio and live On/Off toggle support.

const HYBRID_MARE := "res://world/characters/hybrid_mare/hybrid_mare.gd"
const TONGUE_COLOR := Color("ef6f2f")
const INNER_MOUTH_COLOR := Color("bb1c76")

const TARGET_COLORS := {
	"Tongue": TONGUE_COLOR,
	"InnerMouth": INNER_MOUTH_COLOR,
}

## pony instance id -> {pony, head, orig_tongue, orig_mouth, surfaces: [...]}
var _applied: Dictionary = {}


func _ready() -> void:
	var mods_node: Node = get_node_or_null("/root/Mods")
	if mods_node != null and mods_node.has_method("on_node"):
		mods_node.call("on_node", HYBRID_MARE, _on_pony)


func _on_pony(pony: Node) -> void:
	if not is_instance_valid(pony):
		return
	_prune_stale()
	# Skip Zecora (uses a separate SFM zebra model rather than the OpenPony head).
	if str(pony.get_meta("species", "")) == "zebra" or pony.get("native_model") != null:
		return
	var pony_id: int = pony.get_instance_id()
	if _applied.has(pony_id):
		return

	var head_var: Variant = pony.get("head")
	var head: Node = head_var as Node if head_var is Node else null
	if head == null or not is_instance_valid(head):
		return
	var head_model_var: Variant = pony.get("_head_model")
	var head_model: Node = head_model_var as Node if head_model_var is Node else null
	if head_model == null:
		var fallback_var: Variant = head.get("model")
		head_model = fallback_var as Node if fallback_var is Node else null
	if head_model == null or not is_instance_valid(head_model):
		return

	var orig_tongue_var: Variant = head.get("tongue_color")
	var orig_mouth_var: Variant = head.get("mouth_color")
	var orig_tongue: Color = orig_tongue_var as Color if orig_tongue_var is Color else Color("d9668a")
	var orig_mouth: Color = orig_mouth_var as Color if orig_mouth_var is Color else Color("7a2f4a")

	head.set("tongue_color", TONGUE_COLOR)
	head.set("mouth_color", INNER_MOUTH_COLOR)

	var surface_records: Array = []
	for child: Node in head_model.find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = child as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		var mesh_name: String = String(mi.name)
		if not TARGET_COLORS.has(mesh_name):
			continue
		var target_color: Color = TARGET_COLORS[mesh_name]
		for si: int in mi.mesh.get_surface_count():
			var record: Dictionary = _recolor_surface(pony, mi, si, target_color)
			if not record.is_empty():
				surface_records.append(record)

	if surface_records.is_empty():
		head.set("tongue_color", orig_tongue)
		head.set("mouth_color", orig_mouth)
		return

	_applied[pony_id] = {
		"pony": pony,
		"head": head,
		"orig_tongue": orig_tongue,
		"orig_mouth": orig_mouth,
		"surfaces": surface_records,
	}
	_refresh_near_mesh(pony)


func _recolor_surface(pony: Node, mi: MeshInstance3D, si: int, new_color: Color) -> Dictionary:
	var memo: String = "source_material_%d" % si
	var source: BaseMaterial3D = null
	var orig_albedo: Color = new_color
	var has_orig_albedo: bool = false
	if mi.has_meta(memo):
		var meta_var: Variant = mi.get_meta(memo)
		if meta_var is BaseMaterial3D:
			source = meta_var as BaseMaterial3D
			orig_albedo = source.albedo_color
			has_orig_albedo = true

	var active: Material = mi.get_active_material(si)
	var orig_color: Color = orig_albedo
	var touched: bool = false

	if source != null:
		source.albedo_color = new_color
		touched = true

	if active is ShaderMaterial:
		var sm: ShaderMaterial = active as ShaderMaterial
		var cur_var: Variant = sm.get_shader_parameter("color")
		if cur_var is Color:
			orig_color = cur_var as Color
		_apply_shader_color(pony, sm, new_color)
		touched = true
	elif active is BaseMaterial3D:
		var bm: BaseMaterial3D = active as BaseMaterial3D
		if bm != source:
			orig_color = bm.albedo_color
			bm.albedo_color = new_color
		touched = true

	if not touched:
		return {}
	return {
		"mesh": mi,
		"surface": si,
		"source": source,
		"orig_albedo": orig_albedo if has_orig_albedo else orig_color,
		"orig_color": orig_color,
	}


func _apply_shader_color(pony: Node, sm: ShaderMaterial, color: Color) -> void:
	sm.set_shader_parameter("color", color)
	var shadow_var: Variant = sm.get_shader_parameter("shadow_color")
	if shadow_var is Color and (shadow_var as Color).a > 0.0 and pony.has_method("_shade_of"):
		var shaded_var: Variant = pony.call("_shade_of", color)
		if shaded_var is Color:
			sm.set_shader_parameter("shadow_color", shaded_var as Color)


func _refresh_near_mesh(pony: Node) -> void:
	var near_var: Variant = pony.get("_near")
	if near_var is Dictionary and not (near_var as Dictionary).is_empty():
		if pony.has_method("_near_detach"):
			pony.call("_near_detach")
		pony.set("_near_waiting", true)


func _prune_stale() -> void:
	for pony_id: Variant in _applied.keys():
		var entry: Dictionary = _applied[pony_id]
		if not is_instance_valid(entry.get("pony")):
			_applied.erase(pony_id)


## Switched off in Settings -> Mods: restore original tongue and inner mouth colors.
func _exit_tree() -> void:
	for pony_id: Variant in _applied.keys():
		var entry: Dictionary = _applied[pony_id]
		var pony_var: Variant = entry.get("pony")
		if not pony_var is Node or not is_instance_valid(pony_var):
			continue
		var pony: Node = pony_var as Node
		var head_var: Variant = entry.get("head")
		if head_var is Node and is_instance_valid(head_var):
			var head: Node = head_var as Node
			head.set("tongue_color", entry.get("orig_tongue", Color("d9668a")))
			head.set("mouth_color", entry.get("orig_mouth", Color("7a2f4a")))
		var surfaces: Array = entry.get("surfaces", [])
		for rec_var: Variant in surfaces:
			if not rec_var is Dictionary:
				continue
			var rec: Dictionary = rec_var as Dictionary
			var source_var: Variant = rec.get("source")
			if source_var is BaseMaterial3D and is_instance_valid(source_var):
				(source_var as BaseMaterial3D).albedo_color = rec.get("orig_albedo", Color("d9668a"))
			var mi_var: Variant = rec.get("mesh")
			if not mi_var is MeshInstance3D or not is_instance_valid(mi_var):
				continue
			var mi: MeshInstance3D = mi_var as MeshInstance3D
			var si: int = int(rec.get("surface", 0))
			var orig_color: Color = rec.get("orig_color", Color("d9668a"))
			var active: Material = mi.get_active_material(si)
			if active is ShaderMaterial:
				_apply_shader_color(pony, active as ShaderMaterial, orig_color)
			elif active is BaseMaterial3D:
				(active as BaseMaterial3D).albedo_color = orig_color
		_refresh_near_mesh(pony)
	_applied.clear()
