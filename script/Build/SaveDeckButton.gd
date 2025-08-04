extends Button

# 保存卡组按钮脚本

func _ready():
	# 连接按钮点击信号
	pressed.connect(_on_pressed)

func _on_pressed():
	# 获取DeckBuilder实例
	var deck_builder = null
	
	# 尝试从当前场景的Build脚本中获取DeckBuilder
	var build_script = get_parent()
	if build_script and build_script.has_method("get_deck_builder"):
		deck_builder = build_script.get_deck_builder()
	
	# 如果还是找不到，尝试直接查找
	if not deck_builder:
		deck_builder = get_parent().get_node_or_null("DeckBuilder")
	
	# 如果还是找不到，创建一个新的实例
	if not deck_builder:
		deck_builder = preload("res://script/Build/DeckBuilder.gd").new()
		get_parent().add_child(deck_builder)
	
	if deck_builder:
		# 保存卡组
		var success = deck_builder.save_deck()
		if success:
			print("卡组保存成功！")
			# 显示成功提示
			show_success_message()
		else:
			print("卡组保存失败！")
			# 显示错误提示
			show_error_message()
	else:
		print("找不到DeckBuilder实例！")
		show_error_message()

# 显示成功消息
func show_success_message():
	# 创建一个临时的成功提示
	var success_label = Label.new()
	success_label.text = "卡组保存成功！"
	success_label.add_theme_color_override("font_color", Color.GREEN)
	success_label.position = Vector2(400, 300)
	get_parent().add_child(success_label)
	
	# 2秒后移除提示
	var timer = Timer.new()
	timer.wait_time = 2.0
	timer.one_shot = true
	timer.timeout.connect(func(): success_label.queue_free(); timer.queue_free())
	add_child(timer)
	timer.start()

# 显示错误消息
func show_error_message():
	# 创建一个临时的错误提示
	var error_label = Label.new()
	error_label.text = "卡组保存失败！"
	error_label.add_theme_color_override("font_color", Color.RED)
	error_label.position = Vector2(400, 300)
	get_parent().add_child(error_label)
	
	# 2秒后移除提示
	var timer = Timer.new()
	timer.wait_time = 2.0
	timer.one_shot = true
	timer.timeout.connect(func(): error_label.queue_free(); timer.queue_free())
	add_child(timer)
	timer.start() 