extends Node2D

# 玩家角色组件 - 用于在地图上移动
class_name MapPlayer

# 移动相关
var target_position: Vector2
var is_moving: bool = false
var move_speed: float = 200.0  # 移动速度

# 节点引用
@onready var player_sprite: Sprite2D = $PlayerSprite

# 信号
signal movement_completed

func _ready():
	# 创建简单的圆形纹理
	create_circle_texture()
	# 初始化玩家位置
	position = Vector2(100, 300)  # 起点位置

# 创建简单的圆形纹理
func create_circle_texture():
	if player_sprite:
		# 创建一个简单的圆形纹理
		var image = Image.create(30, 30, false, Image.FORMAT_RGBA8)
		image.fill(Color(1, 1, 1, 1))
		
		# 绘制圆形
		for x in range(30):
			for y in range(30):
				var distance = Vector2(x - 15, y - 15).length()
				if distance > 13:
					image.set_pixel(x, y, Color(0, 0, 0, 0))
		
		var texture = ImageTexture.create_from_image(image)
		player_sprite.texture = texture

func _process(delta):
	if is_moving:
		move_to_target(delta)

# 移动到指定位置
func move_to_position(new_position: Vector2):
	target_position = new_position
	is_moving = true

# 移动到目标位置
func move_to_target(delta: float):
	var direction = (target_position - position).normalized()
	var distance = position.distance_to(target_position)
	
	if distance > 5.0:  # 如果距离目标还有一定距离
		position += direction * move_speed * delta
	else:
		# 到达目标位置
		position = target_position
		is_moving = false
		emit_signal("movement_completed")

# 设置玩家位置
func set_player_position(new_position: Vector2):
	position = new_position
	target_position = new_position
	is_moving = false

# 获取当前位置
func get_player_position() -> Vector2:
	return position

# 检查是否正在移动
func is_player_moving() -> bool:
	return is_moving 
