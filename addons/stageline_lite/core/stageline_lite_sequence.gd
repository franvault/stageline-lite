@tool
class_name StageLineLiteSequence
extends Resource

const MAX_DURATION: float = 20.0

@export var sequence_name: String = "Lite Sequence"
@export var duration: float = 10.0:
	set(v):
		duration = clampf(v, 0.5, MAX_DURATION)
@export var fps: float = 30.0
@export var tracks: Array[StageLineLiteTrack] = []


func _init(p_name: String = "Lite Sequence", p_duration: float = 10.0) -> void:
	sequence_name = p_name
	duration = clampf(p_duration, 0.5, MAX_DURATION)


func add_track(tr: StageLineLiteTrack) -> StageLineLiteTrack:
	if tr != null and tracks.size() < 3:
		tracks.append(tr)
	return tr
