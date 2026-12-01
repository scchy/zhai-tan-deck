extends GutTest

const Factory = preload("res://tests/helpers/combat_factory.gd")


func test_yang_resets_and_sha_persists_across_turns() -> void:
	var state: CombatState = _started(40, 3, 0)
	assert_eq(state.phase, CombatState.PHASE_PLAYER)
	assert_eq(state.yang_qi, 3)
	assert_eq(state.turn_number, 1)
	var spent: bool = state.play_card(state.hand_index_of("strike"), 0)
	assert_true(spent)
	assert_eq(state.yang_qi, 2)
	state.modify_sha(4)
	assert_eq(state.sha_qi, 4)
	assert_true(state.end_turn())
	assert_eq(state.phase, CombatState.PHASE_PLAYER)
	assert_eq(state.turn_number, 2)
	assert_eq(state.yang_qi, state.max_yang_qi)
	assert_eq(state.sha_qi, 4)


func test_cannot_play_without_enough_yang() -> void:
	var costly: CardData = Factory.card("costly", 3, [] as Array[EffectSpec], 0)
	var state: CombatState = _started_with(costly, 20, 1)
	var index: int = state.hand_index_of("costly")
	watch_signals(state)
	var played: bool = state.play_card(index, 0)
	assert_false(played)
	assert_eq(state.yang_qi, 1)
	assert_eq(state.deck.hand.size(), 1)
	assert_signal_emitted_with_parameters(state, "card_rejected", ["costly", CombatState.REJECT_YANG])


func test_direct_sha_and_yang_writes_are_refused() -> void:
	var state: CombatState = CombatState.new()
	state.sha_qi = 9
	state.yang_qi = 1
	assert_eq(state.sha_qi, 0)
	assert_eq(state.yang_qi, CombatState.DEFAULT_MAX_YANG)


func test_sha_thresholds_fire_only_when_crossing_upward() -> void:
	var state: CombatState = CombatState.new()
	watch_signals(state)
	assert_eq(state.modify_sha(5), 5)
	assert_signal_emitted_with_parameters(state, "sha_threshold_reached", [5, 5])
	assert_eq(state.modify_sha(3), 8)
	assert_signal_emit_count(state, "sha_threshold_reached", 2)
	assert_eq(state.modify_sha(-4), 4)
	assert_signal_emit_count(state, "sha_threshold_reached", 2)
	assert_eq(state.modify_sha(100), 10)
	assert_signal_emit_count(state, "sha_threshold_reached", 5)
	assert_eq(state.modify_sha(1), 10)
	assert_signal_emit_count(state, "sha_changed", 4)


func test_card_sha_delta_uses_modify_sha() -> void:
	var hit: CardData = Factory.card("corrupt", 1, [] as Array[EffectSpec], 6)
	var state: CombatState = _started_with(hit, 20, 3)
	watch_signals(state)
	assert_true(state.play_card(state.hand_index_of("corrupt"), 0))
	assert_eq(state.sha_qi, 6)
	assert_signal_emitted_with_parameters(state, "sha_threshold_reached", [5, 6])
	assert_signal_emitted(state, "card_played")


func test_block_absorbs_enemy_attack() -> void:
	var armor: Array[EffectSpec] = []
	armor.append(Factory.effect(EffectSpec.TYPE_BLOCK, 7, EffectSpec.TARGET_PLAYER))
	var card: CardData = Factory.card("armor", 1, armor, 0)
	var state: CombatState = _started_with(card, 40, 3)
	assert_true(state.play_card(state.hand_index_of("armor"), 0))
	assert_eq(state.player.block, 7)
	assert_true(state.end_turn())
	assert_eq(state.player.hp, 40)


func test_unblocked_enemy_attack_hurts_player() -> void:
	var state: CombatState = _started(10, 3, 7)
	assert_true(state.end_turn())
	assert_eq(state.player.hp, 3)


func test_burn_ticks_on_the_enemy_turn() -> void:
	var effects: Array[EffectSpec] = []
	effects.append(Factory.effect(EffectSpec.TYPE_APPLY_STATUS, 2, EffectSpec.TARGET_SELECTED_ENEMY, Combatant.STATUS_BURN))
	var card: CardData = Factory.card("kindle", 1, effects, 0)
	var state: CombatState = _started_with(card, 30, 3)
	assert_true(state.play_card(state.hand_index_of("kindle"), 0))
	assert_eq(state.enemies[0].get_status(Combatant.STATUS_BURN), 2)
	assert_true(state.end_turn())
	assert_eq(state.enemies[0].hp, 18)
	assert_eq(state.enemies[0].get_status(Combatant.STATUS_BURN), 1)


func test_victory_when_the_enemy_is_defeated() -> void:
	var effects: Array[EffectSpec] = []
	effects.append(Factory.effect(EffectSpec.TYPE_DAMAGE, 20, EffectSpec.TARGET_SELECTED_ENEMY))
	var card: CardData = Factory.card("finisher", 1, effects, 0)
	var state: CombatState = _started_with(card, 30, 3)
	watch_signals(state)
	assert_true(state.play_card(state.hand_index_of("finisher"), 0))
	assert_eq(state.enemies[0].hp, 0)
	assert_eq(state.phase, CombatState.PHASE_ENDED)
	assert_signal_emitted_with_parameters(state, "combat_ended", [true])
	assert_false(state.end_turn())


func test_defeat_when_the_player_dies() -> void:
	var state: CombatState = _started(5, 1, 9)
	watch_signals(state)
	assert_true(state.end_turn())
	assert_eq(state.player.hp, 0)
	assert_eq(state.phase, CombatState.PHASE_ENDED)
	assert_signal_emitted_with_parameters(state, "combat_ended", [false])


func test_sample_talisman_and_armor_resolve_from_json() -> void:
	var talisman: CardData = JsonLoader.load_card("res://data/cards/card_fire_talisman.json")
	var armor: CardData = JsonLoader.load_card("res://data/cards/card_yellow_paper_armor.json")
	var enemy: EnemyData = JsonLoader.load_enemy("res://data/enemies/enemy_paper_doll.json")
	var deck: Array[CardData] = []
	deck.append(talisman)
	deck.append(armor)
	var roster: Array[EnemyData] = []
	roster.append(enemy)
	var state: CombatState = CombatState.new()
	state.draw_per_turn = 2
	state.max_yang_qi = 3
	assert_true(state.start_combat(40, deck, roster, 1))
	assert_true(state.play_card(state.hand_index_of("card_yellow_paper_armor"), 0))
	assert_true(state.play_card(state.hand_index_of("card_fire_talisman"), 0))
	assert_eq(state.yang_qi, 1)
	assert_eq(state.sha_qi, 1)
	assert_eq(state.player.block, 7)
	assert_eq(state.enemies[0].hp, 24)
	assert_eq(state.enemies[0].get_status(Combatant.STATUS_BURN), 2)
	assert_true(state.end_turn())
	assert_eq(state.enemies[0].hp, 22)
	assert_eq(state.enemies[0].get_status(Combatant.STATUS_BURN), 1)
	assert_eq(state.player.hp, 40)
	assert_eq(state.sha_qi, 1)
	assert_eq(state.yang_qi, 3)


func test_summon_then_sacrifice_card_from_json() -> void:
	var summon: CardData = JsonLoader.load_card("res://data/cards/card_summon_doll.json")
	var sacrifice: CardData = JsonLoader.load_card("res://data/cards/card_sacrifice_paper.json")
	var enemy: EnemyData = JsonLoader.load_enemy("res://data/enemies/enemy_paper_doll.json")
	var deck: Array[CardData] = []
	deck.append(summon)
	deck.append(sacrifice)
	var roster: Array[EnemyData] = []
	roster.append(enemy)
	var state: CombatState = CombatState.new()
	state.draw_per_turn = 2
	assert_true(state.start_combat(40, deck, roster, 1))
	assert_true(state.play_card(state.hand_index_of("card_summon_doll"), 0))
	assert_eq(state.papers.size(), 1)
	assert_eq(state.sha_qi, 1)
	assert_true(state.play_card(state.hand_index_of("card_sacrifice_paper"), 0))
	assert_eq(state.papers.size(), 0)
	assert_eq(state.enemies[0].hp, 21)


func test_invite_deity_hits_every_enemy() -> void:
	var invite: CardData = JsonLoader.load_card("res://data/cards/card_invite_wulei.json")
	var enemy: EnemyData = JsonLoader.load_enemy("res://data/enemies/enemy_paper_doll.json")
	var other: EnemyData = enemy.clone()
	other.id = "enemy_paper_doll_b"
	var deck: Array[CardData] = []
	deck.append(invite)
	var roster: Array[EnemyData] = []
	roster.append(enemy)
	roster.append(other)
	var state: CombatState = CombatState.new()
	state.draw_per_turn = 1
	state.max_yang_qi = 3
	assert_true(state.start_combat(40, deck, roster, 1))
	assert_true(state.play_card(state.hand_index_of("card_invite_wulei"), 0))
	assert_eq(state.yang_qi, 1)
	assert_eq(state.sha_qi, 2)
	assert_eq(state.invoked_deities[0], "wulei")
	assert_eq(state.enemies[0].hp, 18)
	assert_eq(state.enemies[1].hp, 18)


func _started(player_hp: int, yang: int, enemy_attack: int) -> CombatState:
	var strike: CardData = Factory.card("strike", 1, [] as Array[EffectSpec], 0)
	return _started_with_attack(strike, player_hp, yang, enemy_attack)


func _started_with(focus: CardData, player_hp: int, yang: int) -> CombatState:
	return _started_with_attack(focus, player_hp, yang, 7)


func _started_with_attack(focus: CardData, player_hp: int, yang: int, enemy_attack: int) -> CombatState:
	var pattern: Array[String] = [EnemyData.INTENT_ATTACK]
	var roster: Array[EnemyData] = []
	roster.append(Factory.enemy("doll", 20, enemy_attack, 4, pattern))
	var deck: Array[CardData] = []
	deck.append(focus)
	var state: CombatState = CombatState.new()
	state.max_yang_qi = yang
	state.draw_per_turn = 1
	assert_true(state.start_combat(player_hp, deck, roster, 1))
	assert_eq(state.hand_index_of(focus.id), 0)
	return state
