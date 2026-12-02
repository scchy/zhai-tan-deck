extends RefCounted

## Builds in-memory cards and enemies for combat tests. Not a GUT script.


static func effect(
	effect_type: String,
	value: int,
	target: String = "",
	status_id: String = "",
	paper_id: String = "",
	deity_id: String = "",
	include_value: bool = true
) -> EffectSpec:
	var spec: EffectSpec = EffectSpec.new()
	spec.effect_type = effect_type
	spec.value = value
	spec.has_value = include_value
	spec.target = target
	spec.status_id = status_id
	spec.paper_id = paper_id
	spec.deity_id = deity_id
	return spec


static func card(card_id: String, yang_cost: int, effects: Array[EffectSpec], sha_delta: int = 0) -> CardData:
	var built: CardData = CardData.new()
	built.id = card_id
	built.card_name = card_id
	built.faction = "test"
	built.yang_cost = yang_cost
	built.sha_delta = sha_delta
	built.effects = effects
	return built


static func enemy(enemy_id: String, max_hp: int, attack_damage: int, defend_block: int, pattern: Array[String]) -> EnemyData:
	var built: EnemyData = EnemyData.new()
	built.id = enemy_id
	built.display_name = enemy_id
	built.max_hp = max_hp
	built.attack_damage = attack_damage
	built.defend_block = defend_block
	built.intent_pattern = pattern
	return built


static func filler(card_id: String) -> CardData:
	var effects: Array[EffectSpec] = []
	return card(card_id, 1, effects, 0)
