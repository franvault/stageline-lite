@tool
extends Control

## Minimal Control._draw() timeline for StageLine Lite (MIT, 3 basic tracks up to 20s).

signal time_scrubbed(new_time: float)

const HEADER_W: float = 128.0
const RULER_H: float = 24.0
const TRACK_H: float = 26.0

var sequence: StageLineLiteSequence = null
var current_time: float = 0.0
var px_per_sec: float = 72.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	clip_contents = true


func set_sequence(seq: StageLineLiteSequence) -> void:
	sequence = seq
	queue_redraw()


func _draw() -> void:
	var font: Font = get_theme_default_font()
	var w: float = size.x
	var h: float = size.y
	draw_rect(Rect2(0, 0, w, h), Color("#16181A"), true)
	draw_rect(Rect2(HEADER_W, 0, w - HEADER_W, RULER_H), Color("#1E2124"), true)
	draw_rect(Rect2(0, 0, HEADER_W, h), Color("#1B1E21"), true)
	if sequence == null:
		return
	var colors: Array[Color] = [Color("#C84B24"), Color("#146352"), Color("#4B5563")]
	for i: int in range(sequence.tracks.size()):
		var tr: StageLineLiteTrack = sequence.tracks[i]
		if tr == null:
			continue
		var y: float = RULER_H + float(i) * TRACK_H
		var col: Color = colors[mini(i, colors.size() - 1)]
		draw_rect(Rect2(0, y, 4.0, TRACK_H - 1.0), col, true)
		draw_string(font, Vector2(10.0, y + 17.0), tr.track_name, HORIZONTAL_ALIGNMENT_LEFT, 108.0, 11, Color("#F5F1E8"))
		draw_line(Vector2(0, y + TRACK_H), Vector2(w, y + TRACK_H), Color(1, 1, 1, 0.08), 1.0)
		for c: StageLineLiteClip in tr.clips:
			if c == null:
				continue
			var x1: float = HEADER_W + c.start_time * px_per_sec
			var cw: float = maxf(6.0, c.duration * px_per_sec)
			var r := Rect2(x1, y + 3.0, cw, TRACK_H - 6.0)
			draw_rect(r, col.darkened(0.25), true)
			draw_rect(Rect2(r.position.x, r.position.y, r.size.x, 3.0), col, true)
			draw_string(font, Vector2(r.position.x + 5.0, r.position.y + 15.0), c.label, HORIZONTAL_ALIGNMENT_LEFT, maxf(10.0, cw - 8.0), 10, Color("#F5F1E8"))
	var px: float = HEADER_W + current_time * px_per_sec
	draw_line(Vector2(px, 0), Vector2(px, h), Color("#D94A36"), 2.0)


func _gui_input(event: InputEvent) -> void:
	if sequence == null:
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed and mb.position.x >= HEADER_W:
			current_time = clampf((mb.position.x - HEADER_W) / maxf(1.0, px_per_sec), 0.0, sequence.duration)
			time_scrubbed.emit(current_time)
			queue_redraw()
