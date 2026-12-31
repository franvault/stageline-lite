@tool
extends RefCounted

## Compatibility dock adapter for Godot 4.3-4.5 (bottom panel) and 4.6-4.8 (EditorDock via ClassDB).
## Never references EditorDock as a static type so Godot 4.3-4.5 parse cleanly.


static func attach_dock(plugin: EditorPlugin, control: Control, title: String) -> Object:
	if ClassDB.class_exists(&"EditorDock") and plugin.has_method(&"add_dock"):
		var dock_wrapper: Object = ClassDB.instantiate(&"EditorDock")
		if dock_wrapper != null:
			if dock_wrapper.has_method(&"set_title"):
				dock_wrapper.call(&"set_title", title)
			elif _has_property(dock_wrapper, &"title"):
				dock_wrapper.set(&"title", title)
			if dock_wrapper is Node:
				(dock_wrapper as Node).name = title.replace(" ", "")
				(dock_wrapper as Node).add_child(control)
			control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			control.size_flags_vertical = Control.SIZE_EXPAND_FILL
			plugin.call(&"add_dock", dock_wrapper)
			return dock_wrapper

	control.name = title
	plugin.add_control_to_bottom_panel(control, title)
	return control


static func detach_dock(plugin: EditorPlugin, handle: Object, control: Control) -> void:
	if handle != null and handle != control and plugin.has_method(&"remove_dock"):
		plugin.call(&"remove_dock", handle)
		if handle is Node:
			(handle as Node).queue_free()
		return

	if control != null:
		plugin.remove_control_from_bottom_panel(control)
		control.queue_free()


static func _has_property(obj: Object, prop_name: StringName) -> bool:
	for p in obj.get_property_list():
		if StringName(p.get("name", "")) == prop_name:
			return true
	return false
