## 课程 Tile 节点


extends PanelContainer


signal text_edit_removed ## 已完全移除用于编辑的输入框


var on_class_name_editing_completed_callable:Callable = Callable(_on_class_name_editing_completed)
var on_teacher_name_editing_completed_callable:Callable = Callable(_on_teacher_name_editing_completed)
var is_in_ready:bool = false ## 控制变量，防止在 _ready() 里第一次修改 tile_position（用于初始化）时触发 setter 的重排
var is_focus:bool = false ## 当前是否在焦点中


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


@export_subgroup("Name")
@export var name_of_this_class:String = "Class": ## 课程名称
	set(value):
		name_of_this_class = value
		$CenterContainer/VBoxContainer/ClassName.text = value


@export var teacher_name:String = "Teacher": ## 教师名称
	set(value):
		teacher_name = value
		$CenterContainer/VBoxContainer/TeacherName.text = value


@export_subgroup("Panel")
@export var not_selected_panel:StyleBox ## 该 Tile 未被选中时的 [StyleBox]
@export var selected_panel:StyleBox ## 该 Tile 被选中时的 [StyleBox]


func _ready() -> void:
	StatusManager.tile_focus_changed.connect(_on_tile_focus_changed)
	is_in_ready = true
	tile_position = Vector2i(get_index() % 7, get_index() / 7)
	is_in_ready = false
	change_focus_mode(false)


func change_focus_mode(mode:bool) -> void:
	if (selected_panel == null) or (not_selected_panel == null):
		return
	
	if $Panel.get_theme_stylebox("panel") == (selected_panel if mode else not_selected_panel):
		return
	
	if $Panel.has_theme_stylebox_override("panel"):
		$Panel.remove_theme_stylebox_override("panel")
	
	$Panel.add_theme_stylebox_override("panel", selected_panel if mode else not_selected_panel)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("rename_class"):
		if is_focus:
			StatusManager.current_focus_tile = tile_position
			edit_class_name()
	
	if event.is_action_pressed("rename_teacher"):
		if is_focus:
			StatusManager.current_focus_tile = tile_position
			edit_teacher_name()
	
	if (event is InputEventMouseButton) and (event.button_index == MOUSE_BUTTON_LEFT) and event.pressed:
		if Rect2(Vector2.ZERO, size).has_point(get_local_mouse_position()):
			change_focus_mode(true)
			is_focus = true
		else:
			change_focus_mode(false)
			is_focus = false


func _gui_input(event: InputEvent) -> void:
	if (event is InputEventMouseButton) and (event.button_index == MOUSE_BUTTON_RIGHT) and event.pressed:
		if !StatusManager.is_editing:
			accept_event()
			ClassScheduleManager.emit_signal("class_schedule_popup_menu",tile_position)


func _on_tile_focus_changed(focus_tile:Vector2i) -> void:
	if focus_tile == tile_position:
		is_focus = true
		change_focus_mode(true)
	else:
		is_focus = false
		change_focus_mode(false)


func edit_class_name() -> void: ## 使这个 Tile 进入编辑课程名称
	if has_node("CenterContainer/VBoxContainer/TextEdit"): # 如果存在输入框，则先移除旧的，再加入新的
		get_node("CenterContainer/VBoxContainer/TextEdit").call_deferred("stop_editing") # 这个 call_deferred() 很重要，如果同步执行的话 await 根本来不及收 text_edit_removed
		await text_edit_removed
		print("stop wait")
	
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
	
	text_edit_removed.emit()


func edit_teacher_name() -> void: ## 使这个 Tile 进入编辑教师名称
	if has_node("CenterContainer/VBoxContainer/TextEdit"): # 如果存在输入框，则先移除旧的，再加入新的
		get_node("CenterContainer/VBoxContainer/TextEdit").call_deferred("stop_editing") # 这个 call_deferred() 很重要，如果同步执行的话 await 根本来不及收 text_edit_removed
		await text_edit_removed
		print("stop wait")
	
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
	
	text_edit_removed.emit()
