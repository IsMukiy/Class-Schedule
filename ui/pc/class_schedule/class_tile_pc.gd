extends PanelContainer


@export var name_of_this_class:String = "Class": ## 课程名称
	set(value):
		name_of_this_class = value
		$CenterContainer/VBoxContainer/ClassName.text = value

@export var teacher_name:String = "Teacher": ## 教师名称
	set(value):
		teacher_name = value
		$CenterContainer/VBoxContainer/TeacherName.text = value

## 瓦片所属的位置，第一个代表天数，第二个代表节数
@export var tile_position:Vector2i = Vector2i(0,0):
	set(value):
		if (get_parent() == null) or !(get_parent() is GridContainer): # 如果没有父节点，或者父节点不是 GridContainer，就什么也不做，也不更新 
			return
		
		if value.x > 7:
			push_error("The range of days of the week must not exceed 7.")
		
		# 目前暂时定为一周6节，看情况后续再支持更多节
		if value.y > 6:
			push_error("The number of periods for courses in a single day must not exceed 6.")
		
		get_parent().move_child(self, value.x + value.y * 7)
		
		tile_position = value


func _gui_input(event: InputEvent) -> void:
	if (event is InputEventMouseButton) and (event.button_index == MOUSE_BUTTON_RIGHT) and event.pressed:
		accept_event()
		ClassScheduleManager.emit_signal("class_schedule_popup_menu",tile_position)
