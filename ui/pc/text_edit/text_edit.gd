extends LineEdit


signal editing_completed(text:String) ## 完成编辑时发出信号


@export var font_size:int = 30: ## 字体大小
	set(value):
		add_theme_font_size_override("font_size", value)
		font_size = value


func _process(delta: float) -> void:
	if Input.is_action_just_pressed("mouse_right"):
		if Rect2(Vector2.ZERO,size).has_point(get_local_mouse_position()):
			if !has_node("TextEditPopupMenu"):
				self.add_child(load("res://ui/pc/text_edit_popup_menu/text_edit_popup_menu.tscn").instantiate())
				get_node("TextEditPopupMenu").position = get_viewport().get_mouse_position()
				get_node("TextEditPopupMenu").line_edit_node = self
	
	if Input.is_action_just_pressed("pc_editing_completed"):
		release_focus()
		emit_signal("editing_completed",self.text)


func _input(event: InputEvent) -> void:
	if (event is InputEventMouseButton) and (event.button_index == MouseButton.MOUSE_BUTTON_LEFT):
		if !Rect2(Vector2.ZERO, size).has_point(get_local_mouse_position()):
			if !has_node("TextEditPopupMenu"):
				release_focus()
				emit_signal("editing_completed",self.text)
