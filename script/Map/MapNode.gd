extends Node2D

# 地图节点组件 - 用于显示单个地图节点
class_name MapNode

# 节点数据
var node_data: Dictionary = {}

# 节点状态
var is_unlocked: bool = false
var is_completed: bool = false
var is_current: bool = false

# 节点引用
@onready var node_sprite: Sprite2D = $NodeSprite
@onready var node_label: Label = $NodeLabel
@onready var connection_line: Line2D = $ConnectionLine

# 信号
signal node_clicked(node_id: int)

func _ready():
	# 创建简单的圆形纹理
	create_circle_texture()
	# 创建点击检测区域
	create_click_area()

# 创建简单的圆形纹理
func create_circle_texture():
	if node_sprite:
		# 创建一个简单的圆形纹理
		var image = Image.create(40, 40, false, Image.FORMAT_RGBA8)
		image.fill(Color(1, 1, 1, 1))
		
		# 绘制圆形
		for x in range(40):
			for y in range(40):
				var distance = Vector2(x - 20, y - 20).length()
				if distance > 18:
					image.set_pixel(x, y, Color(0, 0, 0, 0))
		
		var texture = ImageTexture.create_from_image(image)
		node_sprite.texture = texture

# 创建点击检测区域
func create_click_area():
	var area = Area2D.new()
	var collision = CollisionShape2D.new()
	var shape = CircleShape2D.new()
	shape.radius = 25  # 点击区域半径
	
	collision.shape = shape
	area.add_child(collision)
	add_child(area)
	
	# 连接点击信号
	area.input_event.connect(_on_area_input_event)

# 设置节点数据
func set_node_data(data: Dictionary):
	node_data = data
	update_display()

# 更新显示
func update_display():
	if node_data.is_empty():
		return
	
	# 设置节点标签
	if node_label:
		node_label.text = node_data.get("name", "未知节点")
	
	# 更新节点外观
	update_node_appearance()

# 设置节点状态
func set_node_state(unlocked: bool, completed: bool, current: bool):
	is_unlocked = unlocked
	is_completed = completed
	is_current = current
	update_node_appearance()

# 更新节点外观
func update_node_appearance():
	if not node_sprite:
		return
	
	# 根据状态设置颜色
	if is_current:
		# 当前节点 - 蓝色
		node_sprite.modulate = Color(0.2, 0.6, 1.0)
	elif is_completed:
		# 已完成节点 - 绿色
		node_sprite.modulate = Color(0.2, 1.0, 0.2)
	elif is_unlocked:
		# 已解锁节点 - 黄色
		node_sprite.modulate = Color(1.0, 1.0, 0.2)
	else:
		# 未解锁节点 - 灰色
		node_sprite.modulate = Color(0.5, 0.5, 0.5)

# 设置连接线
func set_connection_line(start_pos: Vector2, end_pos: Vector2):
	if connection_line:
		connection_line.points = [start_pos, end_pos]
		
		# 根据解锁状态设置线条颜色
		if is_unlocked:
			connection_line.modulate = Color(1.0, 1.0, 0.2)  # 黄色
		else:
			connection_line.modulate = Color(0.5, 0.5, 0.5)  # 灰色

# 获取节点ID
func get_node_id() -> int:
	return node_data.get("id", -1)

# 获取节点位置
func get_node_position() -> Vector2:
	return node_data.get("position", Vector2.ZERO)

# 区域输入事件
func _on_area_input_event(viewport, event, shape_idx):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			if is_unlocked and not is_completed:
				emit_signal("node_clicked", get_node_id())

# 添加悬停效果
func _on_mouse_entered():
	if is_unlocked and not is_completed:
		scale = Vector2(1.2, 1.2)

func _on_mouse_exited():
	scale = Vector2(1.0, 1.0) 
