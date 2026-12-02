extends GutTest

const Factory = preload("res://tests/helpers/combat_factory.gd")


func test_damage_and_block_and_draw() -> void:
	var state: CombatState = _state(30, 20, 1)
	var effects: Array[EffectSpec] = []
	effects.append(Factory.effect(EffectSpec.TYPE_BLOCK, 5, EffectSpec.TARGET_PLAYER))
	effects.append(Factory.effect(EffectSpec.TYPE_DAMAGE, 8, EffectSpec.TARGET_SELECTED_ENEMY))
	effects.append(Factory.effect(EffectSpec.TYPE_DRAW, 1))
	var before_hand: int = state.deck.hand.size()
	assert_true(EffectResolver.resolve_all(effects, state))
	assert_eq(state.player.block, 5)
	assert_eq(state.enemies[0].hp, 12)
	assert_eq(state.deck.hand.size(), before_hand + 1)


func test_damage_is_reduced_by_block() -> void:
	var state: CombatState = _state(30, 20, 0)
	state.enemies[0].block = 5
	var effects: Array[EffectSpec] = []
	effects.append(Factory.effect(EffectSpec.TYPE_DAMAGE, 8, EffectSpec.TARGET_SELECTED_ENEMY))
	assert_true(EffectResolver.resolve_all(effects, state))
	assert_eq(state.enemies[0].hp, 17)
	assert_eq(state.enemies[0].block, 0)


func test_modify_sha_goes_through_combat_state_and_clamps() -> void:
	var state: CombatState = _state(20, 20, 0)
	watch_signals(state)
	var effects: Array[EffectSpec] = []
	effects.append(Factory.effect(EffectSpec.TYPE_MODIFY_SHA, 50))
	assert_true(EffectResolver.resolve_all(effects, state))
	assert_eq(state.sha_qi, CombatState.SHA_MAX)
	assert_signal_emit_count(state, "sha_threshold_reached", 3)
	assert_signal_emitted_with_parameters(state, "sha_threshold_reached", [5, 10], 0)
	assert_signal_emitted_with_parameters(state, "sha_threshold_reached", [8, 10], 1)
	assert_signal_emitted_with_parameters(state, "sha_threshold_reached", [10, 10], 2)


func test_apply_status_weak_reduces_later_damage() -> void:
	var state: CombatState = _state(30, 30, 0)
	var weaken: Array[EffectSpec] = []
	weaken.append(Factory.effect(EffectSpec.TYPE_APPLY_STATUS, 1, EffectSpec.TARGET_PLAYER, Combatant.STATUS_WEAK))
	assert_true(EffectResolver.resolve_all(weaken, state))
	assert_eq(state.player.get_status(Combatant.STATUS_WEAK), 1)
	var hit: Array[EffectSpec] = []
	hit.append(Factory.effect(EffectSpec.TYPE_DAMAGE, 8, EffectSpec.TARGET_SELECTED_ENEMY))
	assert_true(EffectResolver.resolve_all(hit, state))
	assert_eq(state.enemies[0].hp, 24)


func test_vulnerable_and_frail() -> void:
	var state: CombatState = _state(30, 30, 0)
	var marks: Array[EffectSpec] = []
	marks.append(Factory.effect(EffectSpec.TYPE_APPLY_STATUS, 2, EffectSpec.TARGET_SELECTED_ENEMY, Combatant.STATUS_VULNERABLE))
	marks.append(Factory.effect(EffectSpec.TYPE_APPLY_STATUS, 1, EffectSpec.TARGET_PLAYER, Combatant.STATUS_FRAIL))
	marks.append(Factory.effect(EffectSpec.TYPE_BLOCK, 8, EffectSpec.TARGET_PLAYER))
	marks.append(Factory.effect(EffectSpec.TYPE_DAMAGE, 8, EffectSpec.TARGET_SELECTED_ENEMY))
	assert_true(EffectResolver.resolve_all(marks, state))
	assert_eq(state.player.block, 6)
	assert_eq(state.enemies[0].hp, 18)


func test_unknown_effect_stops_the_list() -> void:
	var state: CombatState = _state(20, 20, 0)
	var effects: Array[EffectSpec] = []
	effects.append(Factory.effect("not_a_real_effect", 1))
	effects.append(Factory.effect(EffectSpec.TYPE_DAMAGE, 5, EffectSpec.TARGET_SELECTED_ENEMY))
	assert_false(EffectResolver.resolve_all(effects, state))
	assert_eq(state.enemies[0].hp, 20)


func test_missing_damage_value_returns_early() -> void:
	var state: CombatState = _state(20, 20, 0)
	var effects: Array[EffectSpec] = []
	effects.append(Factory.effect(EffectSpec.TYPE_DAMAGE, 0, EffectSpec.TARGET_SELECTED_ENEMY, "", "", "", false))
	assert_false(EffectResolver.resolve_all(effects, state))
	assert_eq(state.enemies[0].hp, 20)


func test_summon_sacrifice_and_invoke() -> void:
	var state: CombatState = _state(40, 40, 0)
	var summon: Array[EffectSpec] = []
	summon.append(Factory.effect(EffectSpec.TYPE_SUMMON_PAPER, 0, "", "", "paper_doll"))
	assert_true(EffectResolver.resolve_all(summon, state))
	assert_eq(state.papers.size(), 1)
	assert_eq(state.papers[0], "paper_doll")
	var pay: Array[EffectSpec] = []
	pay.append(Factory.effect(EffectSpec.TYPE_SACRIFICE_PAPER, 1, "", "", "paper_doll"))
	pay.append(Factory.effect(EffectSpec.TYPE_DAMAGE, 9, EffectSpec.TARGET_SELECTED_ENEMY))
	pay.append(Factory.effect(EffectSpec.TYPE_INVOKE_DEITY, 0, "", "", "", "wulei"))
	assert_true(EffectResolver.resolve_all(pay, state))
	assert_eq(state.papers.size(), 0)
	assert_eq(state.enemies[0].hp, 31)
	assert_eq(state.invoked_deities.size(), 1)
	assert_eq(state.invoked_deities[0], "wulei")


func test_sacrifice_failure_does_not_resolve_later_effects() -> void:
	var state: CombatState = _state(20, 20, 0)
	var effects: Array[EffectSpec] = []
	effects.append(Factory.effect(EffectSpec.TYPE_SACRIFICE_PAPER, 1, "", "", "paper_doll"))
	effects.append(Factory.effect(EffectSpec.TYPE_DAMAGE, 9, EffectSpec.TARGET_SELECTED_ENEMY))
	assert_false(EffectResolver.resolve_all(effects, state))
	assert_eq(state.enemies[0].hp, 20)


func test_all_enemies_takes_damage() -> void:
	var pattern: Array[String] = [EnemyData.INTENT_ATTACK]
	var roster: Array[EnemyData] = []
	roster.append(Factory.enemy("left", 15, 0, 0, pattern))
	roster.append(Factory.enemy("right", 12, 0, 0, pattern))
	var deck: Array[CardData] = []
	deck.append(Factory.filler("only"))
	var state: CombatState = CombatState.new()
	state.draw_per_turn = 0
	assert_true(state.start_combat(20, deck, roster, 1))
	var effects: Array[EffectSpec] = []
	effects.append(Factory.effect(EffectSpec.TYPE_DAMAGE, 4, EffectSpec.TARGET_ALL_ENEMIES))
	assert_true(EffectResolver.resolve_all(effects, state))
	assert_eq(state.enemies[0].hp, 11)
	assert_eq(state.enemies[1].hp, 8)


func _state(player_hp: int, enemy_hp: int, draw_count: int) -> CombatState:
	var pattern: Array[String] = [EnemyData.INTENT_ATTACK]
	var roster: Array[EnemyData] = []
	roster.append(Factory.enemy("doll", enemy_hp, 0, 0, pattern))
	var deck: Array[CardData] = []
	for i in 6:
		deck.append(Factory.filler("filler_%d" % i))
	var state: CombatState = CombatState.new()
	state.draw_per_turn = draw_count
	assert_true(state.start_combat(player_hp, deck, roster, 2))
	return state
