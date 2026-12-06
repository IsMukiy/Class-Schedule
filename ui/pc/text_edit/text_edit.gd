extends LineEdit


signal editing_completed(text:String) ## 完成编辑时发出信号


@export var font_size:int = 30: ## 字体大小
	set(value):
		if has_theme_font_size_override("font_size"):
			remove_theme_font_size_override("font_size")
		
		add_theme_font_size_override("font_size", value)
		font_size = value


func _process(delta: float) -> void:
	if Input.is_action_just_pressed("mouse_right"):
		if Rect2(Vector2.ZERO,size).has_point(get_local_mouse_position()):
			if !has_node("TextEditPopupMenu"):
				self.add_child(load("res://ui/pc/text_edit_popup_menu/text_edit_popup_menu.tscn").instantiate())
				var popup_menu_node = get_node("TextEditPopupMenu")
				popup_menu_node.position = get_viewport().get_mouse_position()
				if (popup_menu_node.position.y + popup_menu_node.size.y) > get_window().size.y: # 防止在底部时菜单被遮挡
					popup_menu_node.position.y -= popup_menu_node.size.y
		
				popup_menu_node.line_edit_node = self
	
	if Input.is_action_just_pressed("pc_editing_completed"):
		stop_editing()


func _input(event: InputEvent) -> void:
	if (event is InputEventMouseButton) and (event.button_index == MouseButton.MOUSE_BUTTON_LEFT):
		if !Rect2(Vector2.ZERO, size).has_point(get_local_mouse_position()):
			if !has_node("TextEditPopupMenu"):
				stop_editing()


func stop_editing() -> void:
	release_focus()
	editing_completed.emit(text)
