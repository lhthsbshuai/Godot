extends Node2D

# 主地图场景脚本 - 负责整体地图管理

# 管理器引用
var map_manager

	# 节点引用
@onready var player: MapPlayer = $Player
@onready var nodes_container: Node2D = $NodesContainer
@onready var camera: Camera2D = $Camera2D
@onready var battle_button: Button = $UICanvas/BattleButton
@onready var back_button: Button = $UICanvas/BackButton
@onready var progress_label: Label = $UICanvas/ProgressLabel
@onready var control_label: Label = $UICanvas/ControlLabel
@onready var reset_button: Button = $UICanvas/ResetButton

# 地图节点
var map_nodes: Array = []
var map_node_scene: PackedScene

# 拖拽相关
var is_dragging: bool = false
var drag_start_pos: Vector2
var camera_start_pos: Vector2

func _ready():
	# 初始化地图管理器
	var MapManagerScript = load("res://script/Map/MapManager.gd")
	if MapManagerScript:
		map_manager = MapManagerScript.new()
		add_child(map_manager)
	else:
		print("错误: 无法加载MapManager脚本")
		return
	
	# 加载地图节点场景
	map_node_scene = preload("res://scenes/Map/MapNode.tscn") if ResourceLoader.exists("res://scenes/Map/MapNode.tscn") else null
	
	# 连接信号
	connect_signals()
	
	# 初始化地图
	initialize_map()
	
	# 检查战斗结果
	check_battle_result()
	
	# 更新显示
	update_map_display()

# 连接信号
func connect_signals():
	# 地图管理器信号
	map_manager.node_unlocked.connect(_on_node_unlocked)
	map_manager.node_completed.connect(_on_node_completed)
	map_manager.battle_started.connect(_on_battle_started)
	map_manager.map_completed.connect(_on_map_completed)
	
	# 玩家信号
	if player:
		player.movement_completed.connect(_on_player_movement_completed)
	
	# 按钮信号
	if battle_button:
		battle_button.pressed.connect(_on_battle_button_pressed)
	
	if back_button:
		back_button.pressed.connect(_on_back_button_pressed)
	
	if reset_button:
		reset_button.pressed.connect(_on_reset_button_pressed)

# 初始化地图
func initialize_map():
	# 创建地图节点
	create_map_nodes()
	
	# 创建连接线
	create_connection_lines()

# 创建地图节点
func create_map_nodes():
	var all_nodes = map_manager.get_all_nodes()
	
	for node_data in all_nodes:
		var map_node
		if map_node_scene:
			map_node = map_node_scene.instantiate()
		else:
			map_node = MapNode.new()
			# 创建简单的圆形精灵
			var sprite = Sprite2D.new()
			var circle = CircleShape2D.new()
			circle.radius = 20
			sprite.add_child(circle)
			map_node.add_child(sprite)
			map_node.node_sprite = sprite
		
		nodes_container.add_child(map_node)
		map_node.set_node_data(node_data)
		map_node.position = node_data.get("position", Vector2.ZERO)
		map_node.node_clicked.connect(_on_map_node_clicked)
		
		map_nodes.append(map_node)

# 创建连接线
func create_connection_lines():
	for i in range(map_nodes.size() - 1):
		var current_node = map_nodes[i]
		var next_node = map_nodes[i + 1]
		
		# 创建连接线
		var line = Line2D.new()
		line.width = 3
		line.default_color = Color(0.5, 0.5, 0.5)
		nodes_container.add_child(line)
		
		# 设置连接线位置
		line.points = [current_node.position, next_node.position]

# 更新地图显示
func update_map_display():
	# 更新所有节点状态
	for i in range(map_nodes.size()):
		var node = map_nodes[i]
		var is_unlocked = map_manager.is_node_unlocked(i)
		var is_completed = map_manager.is_node_completed(i)
		var is_current = (i == map_manager.current_node)
		
		node.set_node_state(is_unlocked, is_completed, is_current)
	
	# 更新玩家位置
	update_player_position()
	
	# 更新进度标签
	update_progress_label()
	
	# 更新战斗按钮状态
	update_battle_button()

# 更新玩家位置
func update_player_position():
	if player:
		var current_node_data = map_manager.get_current_node_data()
		if not current_node_data.is_empty():
			var node_position = current_node_data.get("position", Vector2.ZERO)
			player.set_player_position(node_position)
			# 移动摄像机跟随玩家
			move_camera_to_player(node_position)

# 移动摄像机到玩家位置
func move_camera_to_player(player_position: Vector2):
	if camera:
		# 计算摄像机目标位置（保持Y轴居中）
		var target_camera_pos = Vector2(player_position.x, 400)
		
		# 限制摄像机范围，确保不会超出地图边界
		target_camera_pos.x = clamp(target_camera_pos.x, 700, 1300)
		
		# 平滑移动摄像机
		camera.position = target_camera_pos

# 更新进度标签
func update_progress_label():
	if progress_label:
		var completed = map_manager.completed_nodes.size()
		var total = map_manager.TOTAL_NODES
		progress_label.text = "进度: " + str(completed) + "/" + str(total)

# 更新战斗按钮状态
func update_battle_button():
	if battle_button:
		var current_node_data = map_manager.get_current_node_data()
		if not current_node_data.is_empty():
			var is_completed = map_manager.is_node_completed(map_manager.current_node)
			battle_button.visible = not is_completed
			battle_button.text = "与 " + current_node_data.get("name", "敌人") + " 战斗"
			print("战斗按钮状态 - 当前节点: ", map_manager.current_node, " 名称: ", current_node_data.get("name"), " 已完成: ", is_completed, " 按钮可见: ", not is_completed)
		else:
			battle_button.visible = false
			print("战斗按钮状态 - 当前节点数据为空")

# 节点解锁
func _on_node_unlocked(node_id: int):
	update_map_display()

# 节点完成
func _on_node_completed(node_id: int):
	update_map_display()

# 地图节点点击
func _on_map_node_clicked(node_id: int):
	# 检查是否可以移动到该节点
	if map_manager.is_node_unlocked(node_id) and not map_manager.is_node_completed(node_id):
		# 移动到该节点
		map_manager.current_node = node_id
		update_map_display()

# 战斗按钮点击
func _on_battle_button_pressed():
	# 开始战斗
	map_manager.start_battle()

# 战斗开始
func _on_battle_started(enemy_id: int):
	print("开始战斗 - 敌人ID: ", enemy_id, " 当前节点: ", map_manager.current_node)
	# 设置全局敌人ID
	Engine.set_meta("current_enemy_id", enemy_id)
	# 跳转到战斗场景
	get_tree().change_scene_to_file("res://scenes/Battle/Battle.tscn")

# 模拟战斗胜利
func simulate_battle_victory():
	# 完成当前节点
	map_manager.complete_current_node()
	
	# 移动到下一个节点
	if map_manager.move_to_next_node():
		# 玩家移动到下一个节点
		var next_node_data = map_manager.get_current_node_data()
		if not next_node_data.is_empty():
			player.move_to_position(next_node_data.get("position", Vector2.ZERO))
	
	update_map_display()

# 玩家移动完成
func _on_player_movement_completed():
	update_map_display()

# 地图完成
func _on_map_completed():
	print("恭喜！你完成了整个地图！")
	# 这里可以显示胜利界面或跳转到其他场景

# 返回按钮点击
func _on_back_button_pressed():
	# 这里应该返回主菜单或上一个场景
	print("返回主菜单")

# 重置按钮点击
func _on_reset_button_pressed():
	# 重置地图进度
	map_manager.reset_map()
	
	# 重新初始化地图显示
	update_map_display()
	
	print("进度已重置")

# 检查战斗结果
func check_battle_result():
	if Engine.has_meta("battle_victory") and Engine.get_meta("battle_victory", false):
		print("=== 战斗结果检查开始 ===")
		print("当前节点索引: ", map_manager.current_node)
		print("已完成节点: ", map_manager.completed_nodes)
		print("已解锁节点: ", map_manager.unlocked_nodes)
		
		# 记录当前节点索引
		var current_node_index = map_manager.current_node
		
		# 完成当前节点（这会自动解锁下一个节点）
		map_manager.complete_current_node()
		
		print("完成节点后 - 已完成节点: ", map_manager.completed_nodes)
		print("完成节点后 - 已解锁节点: ", map_manager.unlocked_nodes)
		
		# 自动移动到下一个节点
		var next_node_index = current_node_index + 1
		print("计算下一个节点索引: ", current_node_index, " + 1 = ", next_node_index)
		print("总节点数量: ", map_manager.get_all_nodes().size())
		
		if next_node_index < map_manager.get_all_nodes().size():
			map_manager.current_node = next_node_index
			print("成功移动到节点: ", next_node_index)
			# 保存状态到全局
			map_manager.save_to_global_state()
			print("移动后状态已保存到全局")
		else:
			print("已到达最后一个节点")
		
		print("最终状态 - 当前节点: ", map_manager.current_node)
		print("最终状态 - 已完成节点: ", map_manager.completed_nodes)
		print("最终状态 - 已解锁节点: ", map_manager.unlocked_nodes)
		
		# 清除战斗结果
		Engine.set_meta("battle_victory", false)
		Engine.set_meta("completed_enemy_id", 0)
		
		# 更新地图显示
		update_map_display()
		print("=== 战斗结果检查完成 ===")


# 处理输入
func _input(event):
	# 键盘控制摄像机移动
	if event is InputEventKey and event.pressed:
		var camera_speed = 50.0
		var new_camera_pos = camera.position
		
		match event.keycode:
			KEY_LEFT:
				new_camera_pos.x -= camera_speed
			KEY_RIGHT:
				new_camera_pos.x += camera_speed
			KEY_HOME:
				# 回到起点
				new_camera_pos.x = 700
			KEY_END:
				# 跳到终点
				new_camera_pos.x = 1300
		
		# 限制摄像机范围
		new_camera_pos.x = clamp(new_camera_pos.x, 700, 1300)
		camera.position = new_camera_pos
	
	# 鼠标拖拽控制
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				# 开始拖拽
				is_dragging = true
				drag_start_pos = event.position
				camera_start_pos = camera.position
			else:
				# 结束拖拽
				is_dragging = false
	
	# 鼠标移动
	if event is InputEventMouseMotion and is_dragging:
		var drag_delta = drag_start_pos - event.position
		var new_camera_pos = camera_start_pos + Vector2(drag_delta.x, 0)
		
		# 限制摄像机范围
		new_camera_pos.x = clamp(new_camera_pos.x, 700, 1300)
		camera.position = new_camera_pos

# 保存进度
func _notification(what):
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		pass 
