extends Node
class_name PlayerStats

# 玩家属性管理器 - 统一管理所有人物属性

# 基础属性（固定值，通过升级、装备等改变）
var base_attack: int
var max_hp: int
var max_energy: int
var luck: int

# 等级系统
var current_level: int = 1    # 当前等级
var current_exp: int = 0      # 当前经验值
var exp_to_next_level: int = 100  # 升级所需经验值
var max_level: int = 10       # 最大等级

# 战斗属性（当前状态，会变化）
var current_hp: int
var current_energy: int

# 信号
signal stats_changed
signal hp_changed(current: int, max_hp: int)
signal energy_changed(current: int, max_energy: int)
signal level_changed(level: int)
signal exp_changed(current: int, required: int)

func _ready():
	pass

# ==================== 配置文件加载 ====================

# 从默认配置文件加载属性
func load_from_default_config():
	var config_path = "res://data/default_player_stats.json"
	var file = FileAccess.open(config_path, FileAccess.READ)
	if file:
		var json_string = file.get_as_text()
		file.close()
		var json = JSON.new()
		var parse_result = json.parse(json_string)
		if parse_result == OK:
			var config_data = json.data
			apply_config_data(config_data)
			print("成功加载默认玩家属性配置")
		else:
			print("JSON解析错误: ", config_path)
	else:
		print("文件读取错误: ", config_path)

# 应用配置数据
func apply_config_data(config_data: Dictionary):
	var base_stats = config_data.get("base_stats", {})
	var level_system = config_data.get("level_system", {})
	
	# 设置基础属性
	base_attack = base_stats.get("base_attack")
	max_hp = base_stats.get("base_hp")
	max_energy = base_stats.get("base_mana_cap")
	luck = base_stats.get("luck")
	
	# 设置等级系统
	current_level = level_system.get("current_level", 1)
	current_exp = level_system.get("current_exp", 0)
	exp_to_next_level = level_system.get("exp_to_next_level", 100)
	max_level = level_system.get("max_level", 10)
	
	# 计算当前等级的实际属性（包含等级加成）
	calculate_level_stats()
	
	# 初始化当前状态
	current_hp = max_hp
	current_energy = max_energy
	
	emit_signal("stats_changed")
	emit_signal("hp_changed", current_hp, max_hp)
	emit_signal("energy_changed", current_energy, max_energy)
	emit_signal("level_changed", current_level)
	emit_signal("exp_changed", current_exp, exp_to_next_level)

# 计算等级属性（包含所有等级加成）
func calculate_level_stats():
	var total_hp_bonus = 0
	var total_attack_bonus = 0
	var total_mana_bonus = 0
	
	# 计算从1级到当前等级的所有属性加成
	for level in range(2, current_level + 1):
		var growth_data = get_level_growth(level)
		if growth_data:
			total_hp_bonus += growth_data.get("hp_growth", 0)
			total_attack_bonus += growth_data.get("attack_growth", 0)
			total_mana_bonus += growth_data.get("mana_growth", 0)
	
	# 从配置文件获取基础值
	var config_path = "res://data/default_player_stats.json"
	var file = FileAccess.open(config_path, FileAccess.READ)
	if file:
		var json_string = file.get_as_text()
		file.close()
		var json = JSON.new()
		var parse_result = json.parse(json_string)
		if parse_result == OK:
			var config_data = json.data
			var base_stats = config_data.get("base_stats", {})
			var base_hp = base_stats.get("base_hp")
			var base_attack = base_stats.get("base_attack")
			var base_mana = base_stats.get("base_mana_cap")
			
			# 应用属性加成
			max_hp = base_hp + total_hp_bonus
			base_attack = base_attack + total_attack_bonus
			max_energy = base_mana + total_mana_bonus
			
			print("等级 ", current_level, " 属性计算完成:")
			print("  生命值: ", base_hp, " + ", total_hp_bonus, " = ", max_hp)
			print("  攻击力: ", base_attack, " + ", total_attack_bonus, " = ", base_attack)
			print("  能量值: ", base_mana, " + ", total_mana_bonus, " = ", max_energy)

# 获取指定等级的成长数据
func get_level_growth(level: int) -> Dictionary:
	var config_path = "res://data/default_player_stats.json"
	var file = FileAccess.open(config_path, FileAccess.READ)
	if file:
		var json_string = file.get_as_text()
		file.close()
		var json = JSON.new()
		var parse_result = json.parse(json_string)
		if parse_result == OK:
			var config_data = json.data
			var level_system = config_data.get("level_system", {})
			var level_growth = level_system.get("level_growth", {})
			return level_growth.get(str(level), {})
	return {}

# ==================== 基础属性管理 ====================

# 获取基础攻击力
func get_base_attack() -> int:
	return base_attack

# 获取最大生命值
func get_max_hp() -> int:
	return max_hp

# 获取最大能量值
func get_max_energy() -> int:
	return max_energy

# 获取幸运值
func get_luck() -> int:
	return luck

# 获取当前等级
func get_current_level() -> int:
	return current_level

# 获取当前经验值
func get_current_exp() -> int:
	return current_exp

# 获取升级所需经验值
func get_exp_to_next_level() -> int:
	return exp_to_next_level

# 设置基础攻击力
func set_base_attack(value: int):
	base_attack = value
	emit_signal("stats_changed")

# 设置最大生命值
func set_max_hp(value: int):
	max_hp = value
	# 确保当前生命值不超过新的最大值
	current_hp = min(current_hp, max_hp)
	emit_signal("hp_changed", current_hp, max_hp)
	emit_signal("stats_changed")

# 设置最大能量值
func set_max_energy(value: int):
	max_energy = value
	# 确保当前能量值不超过新的最大值
	current_energy = min(current_energy, max_energy)
	emit_signal("energy_changed", current_energy, max_energy)
	emit_signal("stats_changed")

# 设置幸运值
func set_luck(value: int):
	luck = value
	emit_signal("stats_changed")

# 设置当前等级
func set_current_level(value: int):
	current_level = clamp(value, 1, max_level)
	calculate_level_stats()
	emit_signal("level_changed", current_level)
	emit_signal("stats_changed")

# 设置当前经验值
func set_current_exp(value: int):
	current_exp = max(0, value)
	emit_signal("exp_changed", current_exp, exp_to_next_level)
	emit_signal("stats_changed")

# ==================== 战斗属性管理 ====================

# 获取当前生命值
func get_current_hp() -> int:
	return current_hp

# 获取当前能量值
func get_current_energy() -> int:
	return current_energy

# 设置当前生命值
func set_current_hp(value: int):
	current_hp = clamp(value, 0, max_hp)
	emit_signal("hp_changed", current_hp, max_hp)

# 设置当前能量值
func set_current_energy(value: int):
	current_energy = clamp(value, 0, max_energy)
	emit_signal("energy_changed", current_energy, max_energy)

# 回复生命值
func heal(amount: int):
	var old_hp = current_hp
	set_current_hp(current_hp + amount)
	var actual_heal = current_hp - old_hp
	print("回复生命值: ", actual_heal, " 点")
	return actual_heal

# 受到伤害
func take_damage(damage: int) -> int:
	current_hp -= damage
	current_hp = max(0, current_hp)
	
	emit_signal("hp_changed", current_hp, max_hp)
	
	print("受到伤害: ", damage, " 点，剩余生命值: ", current_hp)
	return damage

# 消耗能量
func consume_energy(amount: int) -> bool:
	if current_energy >= amount:
		set_current_energy(current_energy - amount)
		return true
	return false

# ==================== 回合管理 ====================

# 回合开始
func on_turn_start():
	set_current_energy(max_energy)
	print("回合开始，能量恢复至: ", current_energy)

# 回合结束
func on_turn_end():
	print("回合结束")

# ==================== 状态检查 ====================

# 检查是否死亡
func is_dead() -> bool:
	return current_hp <= 0

# 检查是否有足够能量
func has_enough_energy(amount: int) -> bool:
	return current_energy >= amount

# 获取生命值百分比
func get_hp_percentage() -> float:
	return float(current_hp) / float(max_hp)

# ==================== 等级系统管理 ====================

# 获得经验值
func gain_exp(amount: int):
	current_exp += amount
	print("获得经验值: ", amount, "，当前经验: ", current_exp, "/", exp_to_next_level)
	
	# 检查是否可以升级
	while current_exp >= exp_to_next_level and current_level < max_level:
		level_up()
	
	emit_signal("exp_changed", current_exp, exp_to_next_level)

# 升级
func level_up():
	if current_level >= max_level:
		print("已达到最大等级")
		return
	
	current_level += 1
	current_exp -= exp_to_next_level
	
	# 重新计算属性（包含新等级的加成）
	calculate_level_stats()
	
	# 更新升级所需经验值（这里可以设置不同的经验值需求）
	exp_to_next_level = 100 + (current_level - 1) * 50
	
	print("升级！当前等级: ", current_level)
	print("新属性 - 生命值: ", max_hp, "，攻击力: ", base_attack, "，能量值: ", max_energy)
	
	emit_signal("level_changed", current_level)
	emit_signal("exp_changed", current_exp, exp_to_next_level)
	emit_signal("hp_changed", current_hp, max_hp)
	emit_signal("energy_changed", current_energy, max_energy)

# 检查是否可以升级
func can_level_up() -> bool:
	return current_exp >= exp_to_next_level and current_level < max_level

# 获取经验值百分比
func get_exp_percentage() -> float:
	return float(current_exp) / float(exp_to_next_level)
