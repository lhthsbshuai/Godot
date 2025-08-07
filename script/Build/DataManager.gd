extends Node

# 数据管理器 - 负责加载和管理所有游戏数据
# class_name DataManager

# 单例模式
static var instance: DataManager

# 数据存储
var all_cards: Array = []
var all_careers: Array = []
var all_artifacts: Array = []
var all_equipments: Array = []
var all_enemys: Array = []

# 信号
signal data_loaded

func _ready():
	instance = self
	load_all_data()

# 加载所有数据
func load_all_data():
	all_cards = load_json_data("res://data/all_cards.json")
	all_careers = load_json_data("res://data/all_careers.json")
	all_artifacts = load_json_data("res://data/all_artifacts.json")
	all_equipments = load_json_data("res://data/all_equipments.json")
	all_enemys = load_json_data("res://data/all_enemys.json")
	
	print("数据加载完成:")
	print("  卡牌数量: ", all_cards.size())
	print("  职业数量: ", all_careers.size())
	print("  神器数量: ", all_artifacts.size())
	print("  装备数量: ", all_equipments.size())
	print("  敌人数量: ", all_enemys.size())
	
	emit_signal("data_loaded")

# 加载JSON数据
func load_json_data(file_path: String) -> Array:
	var file = FileAccess.open(file_path, FileAccess.READ)
	if file:
		var json_string = file.get_as_text()
		file.close()
		var json = JSON.new()
		var parse_result = json.parse(json_string)
		if parse_result == OK:
			return json.data
		else:
			print("JSON解析错误: ", file_path)
			return []
	else:
		print("文件读取错误: ", file_path)
		return []

# 获取卡牌数据
func get_card_by_id(card_id: int) -> Dictionary:
	for card in all_cards:
		if card.get("id") == card_id:
			return card
	return {}

# 获取所有卡牌
func get_all_cards() -> Array:
	return all_cards

# 根据类型筛选卡牌
func get_cards_by_type(card_type: String) -> Array:
	var filtered_cards = []
	for card in all_cards:
		if card.get("type") == card_type:
			filtered_cards.append(card)
	return filtered_cards

# 根据名称搜索卡牌
func search_cards_by_name(search_text: String) -> Array:
	var search_results = []
	for card in all_cards:
		if search_text.to_lower() in card.get("name", "").to_lower():
			search_results.append(card)
	return search_results

# 获取所有敌人数据
func get_all_enemies() -> Array:
	return all_enemys

# 根据ID获取敌人数据
func get_enemy_by_id(enemy_id: int) -> Dictionary:
	for enemy in all_enemys:
		if enemy.get("id") == enemy_id:
			return enemy
	return {} 
