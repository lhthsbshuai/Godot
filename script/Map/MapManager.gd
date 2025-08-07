extends Node

# 地图管理器 - 负责管理地图进度和节点状态
# class_name MapManager

# 地图配置
const TOTAL_NODES = 7
const NODE_SPACING = 200  # 节点间距

# 地图状态
var current_node: int = 0  # 当前所在节点 (0-6)
var unlocked_nodes: Array = [0]  # 已解锁的节点
var completed_nodes: Array = []  # 已完成的节点

# 节点数据
var node_data: Array = [
	{"id": 0, "name": "起点", "enemy_id": 1, "position": Vector2(100, 300)},
	{"id": 1, "name": "森林守卫", "enemy_id": 2, "position": Vector2(300, 300)},
	{"id": 2, "name": "洞穴巨魔", "enemy_id": 3, "position": Vector2(500, 300)},
	{"id": 3, "name": "暗影刺客", "enemy_id": 1, "position": Vector2(700, 300)},
	{"id": 4, "name": "火焰法师", "enemy_id": 2, "position": Vector2(900, 300)},
	{"id": 5, "name": "冰霜巨人", "enemy_id": 3, "position": Vector2(1100, 300)},
	{"id": 6, "name": "最终Boss", "enemy_id": 1, "position": Vector2(1300, 300)}
]

# 信号
signal node_unlocked(node_id: int)
signal node_completed(node_id: int)
signal battle_started(enemy_id: int)
signal map_completed

func _ready():
	pass

# 获取当前节点数据
func get_current_node_data() -> Dictionary:
	if current_node >= 0 and current_node < node_data.size():
		return node_data[current_node]
	return {}

# 获取指定节点数据
func get_node_data(node_id: int) -> Dictionary:
	if node_id >= 0 and node_id < node_data.size():
		return node_data[node_id]
	return {}

# 检查节点是否已解锁
func is_node_unlocked(node_id: int) -> bool:
	return node_id in unlocked_nodes

# 检查节点是否已完成
func is_node_completed(node_id: int) -> bool:
	return node_id in completed_nodes

# 解锁下一个节点
func unlock_next_node():
	var next_node = current_node + 1
	if next_node < TOTAL_NODES and next_node not in unlocked_nodes:
		unlocked_nodes.append(next_node)
		emit_signal("node_unlocked", next_node)

# 解锁指定节点
func unlock_node(node_id: int):
	if node_id >= 0 and node_id < TOTAL_NODES and node_id not in unlocked_nodes:
		unlocked_nodes.append(node_id)
		emit_signal("node_unlocked", node_id)

# 完成当前节点
func complete_current_node():
	if current_node not in completed_nodes:
		completed_nodes.append(current_node)
		emit_signal("node_completed", current_node)
		
		# 解锁下一个节点
		unlock_next_node()
		
		# 检查是否完成所有节点
		if completed_nodes.size() >= TOTAL_NODES:
			emit_signal("map_completed")

# 移动到下一个节点
func move_to_next_node():
	if current_node < TOTAL_NODES - 1:
		current_node += 1
		return true
	return false

# 开始战斗
func start_battle():
	var current_data = get_current_node_data()
	if not current_data.is_empty():
		emit_signal("battle_started", current_data.get("enemy_id", 1))

# 获取所有节点数据
func get_all_nodes() -> Array:
	return node_data

# 重置地图
func reset_map():
	current_node = 0
	unlocked_nodes = [0]
	completed_nodes = []

# 保存地图进度
func save_progress():
	var save_data = {
		"current_node": current_node,
		"unlocked_nodes": unlocked_nodes,
		"completed_nodes": completed_nodes
	}
	
	var file = FileAccess.open("user://map_progress.json", FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(save_data))
		file.close()

# 加载地图进度
func load_progress():
	var file = FileAccess.open("user://map_progress.json", FileAccess.READ)
	if file:
		var json_string = file.get_as_text()
		file.close()
		var json = JSON.new()
		var parse_result = json.parse(json_string)
		if parse_result == OK:
			var data = json.data
			current_node = data.get("current_node", 0)
			unlocked_nodes = data.get("unlocked_nodes", [0])
			completed_nodes = data.get("completed_nodes", []) 
