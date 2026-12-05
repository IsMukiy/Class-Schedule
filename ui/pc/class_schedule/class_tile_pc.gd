extends PanelContainer



var on_class_name_editing_completed_callable:Callable = Callable(_on_class_name_editing_completed)
var on_teacher_name_editing_completed_callable:Callable = Callable(_on_teacher_name_editing_completed)
var is_in_ready:bool = false ## 控制变量，防止在 _ready() 里第一次修改 tile_position（用于初始化）时触发 setter 的重排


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
		
		if !is_in_ready: # 必须不在 _ready() 中调用，否则会错误
			if value.x > 7:
				push_error("The range of days of the week must not exceed 7.")
			
			# 目前暂时定为一周6节，看情况后续再支持更多节
			if value.y > 6:
				push_error("The number of periods for courses in a single day must not exceed 6.")
			
			get_parent().move_child(self, value.x + value.y * 7)
		
		tile_position = value


func _ready() -> void:
	is_in_ready = true
	tile_position = Vector2i(get_index() % 7, get_index() / 7)
	is_in_ready = false


func _gui_input(event: InputEvent) -> void:
	if (event is InputEventMouseButton) and (event.button_index == MOUSE_BUTTON_RIGHT) and event.pressed:
		if !StatusManager.is_editing:
			accept_event()
			ClassScheduleManager.emit_signal("class_schedule_popup_menu",tile_position)


func edit_class_name() -> void: ## 使这个 Tile 进入编辑课程名称
	StatusManager.is_editing = true
	
	$CenterContainer/VBoxContainer/ClassName.hide()
	$CenterContainer/VBoxContainer.add_child(load("res://ui/pc/text_edit/text_edit.tscn").instantiate())
	var text_edit_node = get_node("CenterContainer/VBoxContainer/TextEdit")
	$CenterContainer/VBoxContainer.move_child(text_edit_node,0)
	text_edit_node.editing_completed.connect(on_class_name_editing_completed_callable)
	text_edit_node.font_size = 30
	text_edit_node.placeholder_text = "Class"
	text_edit_node.text = $CenterContainer/VBoxContainer/ClassName.text 
	text_edit_node.grab_focus()


func _on_class_name_editing_completed(text:String) -> void:
	if text != "":
		$CenterContainer/VBoxContainer/ClassName.text = text
	else:
		$CenterContainer/VBoxContainer/ClassName.text = "Class" # 保底
	
	get_node("CenterContainer/VBoxContainer/TextEdit").editing_completed.disconnect(on_class_name_editing_completed_callable)
	$CenterContainer/VBoxContainer.remove_child(get_node("CenterContainer/VBoxContainer/TextEdit"))
	$CenterContainer/VBoxContainer/ClassName.show()
	StatusManager.is_editing = false


func edit_teacher_name() -> void: ## 使这个 Tile 进入编辑课程名称
	StatusManager.is_editing = true
	
	$CenterContainer/VBoxContainer/TeacherName.hide()
	$CenterContainer/VBoxContainer.add_child(load("res://ui/pc/text_edit/text_edit.tscn").instantiate())
	
	var text_edit_node = get_node("CenterContainer/VBoxContainer/TextEdit")
	$CenterContainer/VBoxContainer.move_child(text_edit_node,2)
	text_edit_node.editing_completed.connect(on_teacher_name_editing_completed_callable)
	text_edit_node.font_size = 20
	text_edit_node.placeholder_text = "Teacher"
	text_edit_node.text = $CenterContainer/VBoxContainer/TeacherName.text 
	text_edit_node.grab_focus()


func _on_teacher_name_editing_completed(text:String) -> void:
	if text != "":
		$CenterContainer/VBoxContainer/TeacherName.text = text
	else:
		$CenterContainer/VBoxContainer/TeacherName.text = "Teacher" # 保底
	
	get_node("CenterContainer/VBoxContainer/TextEdit").editing_completed.disconnect(on_teacher_name_editing_completed_callable)
	$CenterContainer/VBoxContainer.remove_child(get_node("CenterContainer/VBoxContainer/TextEdit"))
	$CenterContainer/VBoxContainer/TeacherName.show()
	StatusManager.is_editing = false
