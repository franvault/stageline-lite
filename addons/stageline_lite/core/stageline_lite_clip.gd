@tool
class_name StageLineLiteClip
extends Resource

@export var clip_id: String = ""
@export var label: String = "Clip"
@export var start_time: float = 0.0
@export var duration: float = 1.0
@export var muted: bool = false
@export var params: Dictionary = {}


func _init(p_label: String = "Clip", p_start: float = 0.0, p_duration: float = 1.0, p_params: Dictionary = {}) -> void:
	label = p_label
	start_time = maxf(0.0, p_start)
	duration = maxf(0.05, p_duration)
	params = p_params.duplicate(true)
	if clip_id.is_empty():
		clip_id = "%s_%d" % [p_label.to_lower().replace(" ", "_"), int(round(start_time * 1000.0))]


func end_time() -> float:
	return start_time + maxf(0.05, duration)


func contains_time(t: float) -> bool:
	return not muted and t >= start_time and t < end_time()


func get_param(key: String, default_val: Variant = null) -> Variant:
	return params.get(key, default_val)
