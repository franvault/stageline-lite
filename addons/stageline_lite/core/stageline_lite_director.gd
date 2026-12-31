@tool
class_name StageLineLiteDirector
extends Node

## Lightweight MIT runtime director for StageLine Lite (Camera, Audio/SFX, Signal/Cue up to 20s).

signal time_changed(current_time: float, duration: float)
signal camera_cut(camera_node: Node, clip: StageLineLiteClip)
signal cue_triggered(cue_name: String, payload: Dictionary)
signal sequence_finished()

@export var sequence: StageLineLiteSequence = null
@export var root_node_path: NodePath = NodePath("..")
@export var enable_audio: bool = true

var _current_time: float = 0.0
var _playing: bool = false
var _active_cam_id: String = ""
var _triggered: Dictionary = {}


func _process(delta: float) -> void:
	if not _playing or sequence == null:
		return
	_current_time += delta
	if _current_time >= sequence.duration:
		_current_time = sequence.duration
		_evaluate(_current_time, false)
		_playing = false
		sequence_finished.emit()
		return
	_evaluate(_current_time, true)


func play() -> void:
	if sequence == null:
		return
	if _current_time >= sequence.duration:
		_current_time = 0.0
		_triggered.clear()
	_playing = true
	_evaluate(_current_time, true)


func stop() -> void:
	_playing = false
	_current_time = 0.0
	_triggered.clear()
	_active_cam_id = ""
	if sequence != null:
		time_changed.emit(0.0, sequence.duration)


func seek(t: float) -> void:
	if sequence == null:
		return
	if t < _current_time:
		_triggered.clear()
	_current_time = clampf(t, 0.0, sequence.duration)
	_evaluate(_current_time, false)


func _get_root() -> Node:
	if not root_node_path.is_empty():
		var n: Node = get_node_or_null(root_node_path)
		if n != null:
			return n
	return get_parent()


func _resolve(path_str: String) -> Node:
	if path_str.is_empty():
		return null
	var r: Node = _get_root()
	if r == null:
		return null
	var n: Node = r.get_node_or_null(NodePath(path_str))
	return n if n != null else r.find_child(path_str, true, false)


func _evaluate(t: float, fire_events: bool) -> void:
	if sequence == null:
		return
	for tr: StageLineLiteTrack in sequence.tracks:
		if tr == null or tr.muted:
			continue
		for c: StageLineLiteClip in tr.get_active_clips(t):
			if tr.track_type == StageLineLiteTrack.TrackType.CAMERA:
				if c.clip_id != _active_cam_id:
					var cam: Node = _resolve(String(c.get_param("camera_path", "")))
					if cam != null:
						_active_cam_id = c.clip_id
						if cam is Camera3D:
							(cam as Camera3D).current = true
						elif cam is Camera2D:
							(cam as Camera2D).enabled = true
							if cam.is_inside_tree():
								(cam as Camera2D).make_current()
						camera_cut.emit(cam, c)
			elif tr.track_type == StageLineLiteTrack.TrackType.AUDIO and fire_events and enable_audio:
				if not _triggered.has(c.clip_id):
					_triggered[c.clip_id] = true
					var ap: Node = _resolve(String(c.get_param("player_path", "")))
					if ap is AudioStreamPlayer and (ap as AudioStreamPlayer).stream != null:
						(ap as AudioStreamPlayer).play()
			elif tr.track_type == StageLineLiteTrack.TrackType.SIGNAL_CALL and fire_events:
				if not _triggered.has(c.clip_id):
					_triggered[c.clip_id] = true
					var payload_raw: Variant = c.get_param("payload", {})
					var payload: Dictionary = payload_raw if payload_raw is Dictionary else {}
					cue_triggered.emit(String(c.get_param("cue_name", c.label)), payload)
	time_changed.emit(_current_time, sequence.duration)
