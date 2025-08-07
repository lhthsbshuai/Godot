extends Node

# 卡牌效果管理器 - 专门处理各种卡牌效果
# 这个文件包含了所有卡牌效果的具体实现，方便后续维护和更新

# 引用战斗管理器
var battle_manager: BattleManager

func _ready():
	pass

# 初始化，设置战斗管理器引用
func initialize(battle_mgr: BattleManager):
	battle_manager = battle_mgr

# 执行卡牌效果的主函数
func execute_card_effect(card_data: Dictionary):
	var card_name = card_data.get("name", "")
	
	# 根据卡牌名称执行对应效果
	match card_name:
		"普通攻击":
			execute_normal_attack(card_data)
		"双重攻击":
			execute_double_attack(card_data)
		"小回复术":
			execute_minor_heal(card_data)
		"愤怒":
			execute_angry(card_data)
		_:
			# 默认处理：根据卡牌类型执行基础效果
			execute_default_effect(card_data)

# ==================== 具体卡牌效果实现 ====================

# 普通攻击效果
func execute_normal_attack(_card_data: Dictionary):
	var base_attack = battle_manager.player_stats.get_base_attack()
	print("执行普通攻击，基础攻击力: ", base_attack)
	battle_manager.enemy_take_damage(base_attack)

# 双重攻击效果
func execute_double_attack(_card_data: Dictionary):
	var base_attack = battle_manager.player_stats.get_base_attack()
	print("执行双重攻击，每次攻击基础攻击力: ", base_attack)
	
	# 第一次攻击
	battle_manager.enemy_take_damage(base_attack)
	
	# 第二次攻击
	battle_manager.enemy_take_damage(base_attack)
	
	print("双重攻击完成，总伤害: ", base_attack * 2)

# 小回复术效果
func execute_minor_heal(_card_data: Dictionary):
	var base_attack = battle_manager.player_stats.get_base_attack()
	var heal_amount = base_attack  # 回复量等于基础攻击力
	print("执行小回复术，基础攻击力: ", base_attack, "，回复量: ", heal_amount)
	
	battle_manager.player_stats.heal(heal_amount)

# 愤怒效果
func execute_angry(_card_data: Dictionary):
	var base_attack = battle_manager.player_stats.get_base_attack()
	print("执行愤怒，基础攻击力: ", base_attack, "，本回合攻击力翻倍")
	
	# 愤怒效果：本回合攻击力翻倍（这里简化处理，实际可以通过临时属性实现）
	# 暂时直接造成双倍伤害
	battle_manager.enemy_take_damage(base_attack * 2)

# ==================== 默认效果处理 ====================

# 默认卡牌效果（根据卡牌类型）
func execute_default_effect(card_data: Dictionary):
	var card_type = card_data.get("type", "")
	var description = card_data.get("description", "")
	
	match card_type:
		"攻击":
			# 默认攻击效果 - 从卡牌数据读取伤害值
			var damage = card_data.get("damage")
			battle_manager.enemy_take_damage(damage)
		"回复":
			# 默认回复效果 - 从卡牌数据读取回复值
			var heal = card_data.get("heal")
			battle_manager.player_stats.heal(heal)
		_:
			print("未知卡牌类型: ", card_type)

# ==================== 辅助函数 ====================

# 检查卡牌是否可以使用的辅助函数
func can_use_card(card_data: Dictionary) -> bool:
	var card_name = card_data.get("name", "")
	
	# 特殊卡牌的使用条件检查
	match card_name:
		"愤怒":
			# 愤怒卡牌现在只是临时加成，没有使用限制
			return true
		_:
			return true

# 获取卡牌效果的描述文本
func get_card_effect_description(card_data: Dictionary) -> String:
	var card_name = card_data.get("name", "")
	
	match card_name:
		"普通攻击":
			return "对敌人造成等同于基础攻击力的伤害"
		"双重攻击":
			return "对敌人造成2次等同于基础攻击力的伤害"
		"小回复术":
			return "回复等同于基础攻击力的生命值"
		"愤怒":
			return "对敌人造成双倍基础攻击力的伤害"
		_:
			return card_data.get("description", "未知效果") 
