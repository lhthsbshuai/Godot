extends Node

# 卡组管理器 - 负责管理玩家的卡组构建
# class_name DeckBuilder

# 卡组限制
const MAX_DECK_SIZE = 20
const MAX_CARD_COUNT = 4

# 当前卡组数据 {card_id: count}
var current_deck: Dictionary = {}

# 信号
signal deck_changed
signal deck_full
signal deck_invalid

func _ready():
	pass

# 添加卡牌到卡组
func add_card(card_id: int) -> bool:
	var total_count = get_total_count()
	
	# 检查卡组是否已满
	if total_count >= MAX_DECK_SIZE:
		emit_signal("deck_invalid", "卡组已满，无法添加更多卡牌")
		return false
	
	# 检查单卡数量限制
	var current_count = current_deck.get(card_id, 0)
	if current_count >= MAX_CARD_COUNT:
		emit_signal("deck_invalid", "该卡牌已达到最大数量限制")
		return false
	
	# 添加卡牌
	current_deck[card_id] = current_count + 1
	emit_signal("deck_changed")
	
	# 检查是否卡组已满
	if get_total_count() >= MAX_DECK_SIZE:
		emit_signal("deck_full")
	
	return true

# 从卡组移除卡牌
func remove_card(card_id: int) -> bool:
	if not current_deck.has(card_id):
		return false
	
	current_deck[card_id] -= 1
	if current_deck[card_id] <= 0:
		current_deck.erase(card_id)
	
	emit_signal("deck_changed")
	return true

# 获取卡组总数量
func get_total_count() -> int:
	var total = 0
	for count in current_deck.values():
		total += count
	return total

# 获取指定卡牌的数量
func get_card_count(card_id: int) -> int:
	return current_deck.get(card_id, 0)

# 获取当前卡组
func get_current_deck() -> Dictionary:
	return current_deck.duplicate()

# 清空卡组
func clear_deck():
	current_deck.clear()
	emit_signal("deck_changed")

# 检查卡组是否有效（正好20张）
func is_deck_valid() -> bool:
	return get_total_count() == MAX_DECK_SIZE

# 获取卡组信息
func get_deck_info() -> Dictionary:
	return {
		"total_count": get_total_count(),
		"max_size": MAX_DECK_SIZE,
		"is_valid": is_deck_valid(),
		"cards": current_deck.duplicate()
	}

# 保存卡组到文件
func save_deck(deck_name: String = "default") -> bool:
	# 检查卡组是否有效
	if not is_deck_valid():
		print("卡组无效，无法保存")
		return false
	
	var save_data = {
		"name": deck_name,
		"cards": current_deck.duplicate(),
		"timestamp": Time.get_datetime_string_from_system(),
		"total_count": get_total_count()
	}
	
	# 确保目录存在
	var dir = DirAccess.open("user://")
	if not dir.dir_exists("decks"):
		dir.make_dir("decks")
	
	var file = FileAccess.open("user://decks/" + deck_name + ".json", FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(save_data))
		file.close()
		print("卡组已保存到: user://decks/" + deck_name + ".json")
		return true
	else:
		print("保存卡组失败：无法创建文件")
		return false

# 加载卡组
func load_deck(deck_name: String = "default"):
	var file = FileAccess.open("user://decks/" + deck_name + ".json", FileAccess.READ)
	if file:
		var json_string = file.get_as_text()
		file.close()
		var json = JSON.new()
		var parse_result = json.parse(json_string)
		if parse_result == OK:
			var data = json.data
			current_deck = data.get("cards", {})
			emit_signal("deck_changed")
			return true
	return false 
