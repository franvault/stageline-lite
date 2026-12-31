@tool
extends EditorPlugin

const DockAdapter = preload("res://addons/stageline_lite/editor/dock_adapter.gd")
const LiteTimeline = preload("res://addons/stageline_lite/ui/lite_timeline.gd")

var _dock: Control = null
var _handle: Object = null


func _enter_tree() -> void:
	_dock = VBoxContainer.new()
	_dock.custom_minimum_size = Vector2(0, 128)
	var lbl := Label.new()
	lbl.text = "StageLine Lite (MIT) - 3 basic tracks: Camera, Audio/SFX, Signal/Cue (up to 20s)."
	_dock.add_child(lbl)
	var tl := LiteTimeline.new()
	tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var seq := StageLineLiteSequence.new("Lite Sample", 10.0)
	var t_cam := seq.add_track(StageLineLiteTrack.new("Camera", StageLineLiteTrack.TrackType.CAMERA))
	t_cam.add_clip(StageLineLiteClip.new("Cam Wide", 0.0, 4.0))
	t_cam.add_clip(StageLineLiteClip.new("Cam Close", 4.0, 4.0))
	var t_aud := seq.add_track(StageLineLiteTrack.new("Audio/SFX", StageLineLiteTrack.TrackType.AUDIO))
	t_aud.add_clip(StageLineLiteClip.new("Intro Cue", 0.5, 2.0))
	var t_sig := seq.add_track(StageLineLiteTrack.new("Signal/Cue", StageLineLiteTrack.TrackType.SIGNAL_CALL))
	t_sig.add_clip(StageLineLiteClip.new("Trigger", 4.0, 1.0))
	tl.set_sequence(seq)
	_dock.add_child(tl)
	_handle = DockAdapter.attach_dock(self, _dock, "StageLine Lite")


func _exit_tree() -> void:
	if _dock != null:
		DockAdapter.detach_dock(self, _handle, _dock)
		_dock = null
		_handle = null
