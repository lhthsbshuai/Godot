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
	# 从全局状态恢复地图进度
	restore_from_global_state()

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
	var completed = node_id in completed_nodes
	print("检查节点 ", node_id, " 是否已完成: ", completed, " (已完成节点列表: ", completed_nodes, ")")
	return completed

# 解锁下一个节点
func unlock_next_node():
	var next_node = current_node + 1
	print("尝试解锁下一个节点: ", next_node)
	print("总节点数: ", TOTAL_NODES)
	print("已解锁节点: ", unlocked_nodes)
	
	if next_node < TOTAL_NODES and next_node not in unlocked_nodes:
		unlocked_nodes.append(next_node)
		print("成功解锁节点: ", next_node)
		emit_signal("node_unlocked", next_node)
	else:
		if next_node >= TOTAL_NODES:
			print("下一个节点超出总节点数范围")
		if next_node in unlocked_nodes:
			print("下一个节点已经在已解锁列表中")

# 解锁指定节点
func unlock_node(node_id: int):
	if node_id >= 0 and node_id < TOTAL_NODES and node_id not in unlocked_nodes:
		unlocked_nodes.append(node_id)
		emit_signal("node_unlocked", node_id)

# 完成当前节点
func complete_current_node():
	print("=== 完成当前节点开始 ===")
	print("当前节点: ", current_node)
	print("已完成节点列表: ", completed_nodes)
	
	if current_node not in completed_nodes:
		completed_nodes.append(current_node)
		print("节点 ", current_node, " 已添加到已完成列表")
		emit_signal("node_completed", current_node)
		
		# 解锁下一个节点
		unlock_next_node()
		
		# 检查是否完成所有节点
		if completed_nodes.size() >= TOTAL_NODES:
			emit_signal("map_completed")
	else:
		print("节点 ", current_node, " 已经在已完成列表中")
	
	print("完成节点后 - 已完成节点: ", completed_nodes)
	print("完成节点后 - 已解锁节点: ", unlocked_nodes)
	
	# 保存状态到全局
	save_to_global_state()
	print("状态已保存到全局")
	
	print("=== 完成当前节点结束 ===")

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

# 保存到全局状态
func save_to_global_state():
	Engine.set_meta("map_current_node", current_node)
	Engine.set_meta("map_unlocked_nodes", unlocked_nodes)
	Engine.set_meta("map_completed_nodes", completed_nodes)
	print("保存状态到全局 - 当前节点: ", current_node, " 已解锁: ", unlocked_nodes, " 已完成: ", completed_nodes)

# 从全局状态恢复
func restore_from_global_state():
	print("=== 恢复地图状态 ===")
	if Engine.has_meta("map_current_node"):
		current_node = Engine.get_meta("map_current_node", 0)
		unlocked_nodes = Engine.get_meta("map_unlocked_nodes", [0])
		completed_nodes = Engine.get_meta("map_completed_nodes", [])
		print("从全局状态恢复 - 当前节点: ", current_node, " 已解锁: ", unlocked_nodes, " 已完成: ", completed_nodes)
	else:
		# 如果没有保存的状态，使用默认值
		current_node = 0
		unlocked_nodes = [0]
		completed_nodes = []
		print("使用默认状态 - 当前节点: ", current_node, " 已解锁: ", unlocked_nodes, " 已完成: ", completed_nodes)
	print("=== 地图状态恢复完成 ===") 
