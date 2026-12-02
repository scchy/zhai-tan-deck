extends GutTest

const Factory = preload("res://tests/helpers/combat_factory.gd")


func test_intent_cycles_attack_then_defend() -> void:
	var state: CombatState = _battle(12, 0, 5)
	var enemy: Combatant = state.enemies[0]
	var first: String = EnemyAI.perform(enemy, state)
	assert_eq(first, EnemyData.INTENT_ATTACK)
	assert_eq(state.player.hp, 12)
	assert_eq(enemy.intent_index, 1)
	var second: String = EnemyAI.perform(enemy, state)
	assert_eq(second, EnemyData.INTENT_DEFEND)
	assert_eq(enemy.block, 5)
	assert_eq(enemy.intent_index, 0)


func test_attack_damage_hits_player() -> void:
	var state: CombatState = _battle(20, 8, 3)
	var enemy: Combatant = state.enemies[0]
	EnemyAI.perform(enemy, state)
	assert_eq(state.player.hp, 12)


func test_unknown_intent_does_not_advance() -> void:
	var state: CombatState = _battle(10, 4, 2)
	var enemy: Combatant = state.enemies[0]
	var pattern: Array[String] = []
	pattern.append("stare")
	enemy.intent_pattern = pattern
	enemy.intent_index = 0
	var intent: String = EnemyAI.perform(enemy, state)
	assert_eq(intent, "")
	assert_eq(enemy.intent_index, 0)
	assert_eq(state.player.hp, 10)
	assert_eq(enemy.block, 0)


func _battle(player_hp: int, attack: int, defend: int) -> CombatState:
	var pattern: Array[String] = [EnemyData.INTENT_ATTACK, EnemyData.INTENT_DEFEND]
	var roster: Array[EnemyData] = []
	roster.append(Factory.enemy("doll", 20, attack, defend, pattern))
	var deck: Array[CardData] = []
	deck.append(Factory.filler("only"))
	var state: CombatState = CombatState.new()
	state.draw_per_turn = 0
	assert_true(state.start_combat(player_hp, deck, roster, 1))
	return state
