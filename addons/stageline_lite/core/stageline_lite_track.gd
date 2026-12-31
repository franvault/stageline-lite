@tool
class_name StageLineLiteTrack
extends Resource

enum TrackType {
	CAMERA = 0,
	AUDIO = 1,
	SIGNAL_CALL = 2,
}

@export var track_name: String = "Track"
@export var track_type: TrackType = TrackType.SIGNAL_CALL
@export var muted: bool = false
@export var clips: Array[StageLineLiteClip] = []


func _init(p_name: String = "Track", p_type: TrackType = TrackType.SIGNAL_CALL) -> void:
	track_name = p_name
	track_type = p_type


func add_clip(clip: StageLineLiteClip) -> void:
	if clip != null:
		clips.append(clip)


func get_active_clips(t: float) -> Array[StageLineLiteClip]:
	var out: Array[StageLineLiteClip] = []
	if muted:
		return out
	for c: StageLineLiteClip in clips:
		if c != null and c.contains_time(t):
			out.append(c)
	return out
