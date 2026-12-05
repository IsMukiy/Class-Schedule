extends VBoxContainer


func _ready() -> void:
	ClassScheduleManager.class_schedule_popup_menu.connect(_on_class_schedule_popup)


func _on_class_schedule_popup(tile_position:Vector2i) -> void:
	get_node("../../ClassPopupMenu-PC").init_and_show(tile_position)
	
