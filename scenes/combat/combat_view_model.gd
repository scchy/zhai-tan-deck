class_name CombatViewModel
extends RefCounted

## Read-only picture of a fight for the HTML HUD.
## It does not apply damage, spend 阳气, or move 煞气.


static func build(state: CombatState, log_lines: Array[String]) -> Dictionary:
	var snap: Dictionary = {}
	snap["preview"] = false
	if state == null:
		push_error("CombatViewModel: null combat state")
		snap["turn"] = 0
		snap["phase"] = ""
		snap["log"] = []
		snap["result"] = ""
		return snap
	snap["turn"] = state.turn_number
	snap["phase"] = state.phase
	snap["log"] = _copy_log(log_lines)
	snap["result"] = _result(state)
	snap["drawCount"] = 0
	snap["discardCount"] = 0
	if state.deck != null:
		snap["drawCount"] = state.deck.draw_pile.size()
		snap["discardCount"] = state.deck.discard_pile.size()
	snap["player"] = _player(state)
	snap["enemy"] = _enemy(state)
	snap["hand"] = _hand(state)
	return snap


static func to_json(state: CombatState, log_lines: Array[String]) -> String:
	return JSON.stringify(build(state, log_lines))


static func _player(state: CombatState) -> Dictionary:
	var body: Dictionary = {}
	if state.player == null:
		body["name"] = ""
		body["hp"] = 0
		body["maxHp"] = 0
		body["block"] = 0
		body["statuses"] = []
		body["yang"] = 0
		body["yangMax"] = 0
		body["sha"] = 0
		body["shaMax"] = CombatState.SHA_MAX
		body["shaCaption"] = "煞气 0/%d" % CombatState.SHA_MAX
		body["papers"] = 0
		body["deity"] = ""
		return body
	var player: Combatant = state.player
	body["name"] = player.display_name
	body["hp"] = player.hp
	body["maxHp"] = player.max_hp
	body["block"] = player.block
	body["statuses"] = _statuses(player)
	body["yang"] = state.yang_qi
	body["yangMax"] = state.max_yang_qi
	body["sha"] = state.sha_qi
	body["shaMax"] = CombatState.SHA_MAX
	body["shaCaption"] = "煞气 %d/%d" % [state.sha_qi, CombatState.SHA_MAX]
	body["papers"] = state.papers.size()
	body["deity"] = ""
	if not state.invoked_deities.is_empty():
		var last: String = state.invoked_deities[state.invoked_deities.size() - 1]
		body["deity"] = CardText.deity_name(last)
	return body


static func _enemy(state: CombatState) -> Dictionary:
	var body: Dictionary = {}
	if state.enemies.is_empty():
		body["name"] = ""
		body["hp"] = 0
		body["maxHp"] = 0
		body["block"] = 0
		body["statuses"] = []
		body["id"] = ""
		body["intent"] = ""
		body["intentValue"] = 0
		return body
	var index: int = state.selected_enemy_index
	if index < 0 or index >= state.enemies.size():
		index = 0
	var enemy: Combatant = state.enemies[index]
	var intent: String = EnemyAI.peek_intent(enemy)
	var value: int = 0
	if intent == EnemyData.INTENT_ATTACK:
		value = enemy.attack_damage
	elif intent == EnemyData.INTENT_DEFEND:
		value = enemy.defend_block
	body["id"] = enemy.id
	body["name"] = enemy.display_name
	body["hp"] = enemy.hp
	body["maxHp"] = enemy.max_hp
	body["block"] = enemy.block
	body["statuses"] = _statuses(enemy)
	body["intent"] = intent
	body["intentValue"] = value
	return body


static func card_view(card: CardData, index: int, affordable: bool) -> Dictionary:
	var entry: Dictionary = {}
	if card == null:
		push_error("CombatViewModel: null card")
		entry["index"] = index
		entry["name"] = ""
		entry["cost"] = 0
		entry["sha"] = ""
		entry["faction"] = ""
		entry["factionName"] = ""
		entry["rules"] = ""
		entry["affordable"] = false
		return entry
	entry["index"] = index
	entry["id"] = card.id
	entry["name"] = card.card_name
	entry["cost"] = card.yang_cost
	entry["sha"] = CardText.sha_line(card)
	entry["faction"] = card.faction
	entry["factionName"] = CardText.faction_name(card.faction)
	entry["rules"] = CardText.describe_card(card)
	entry["affordable"] = affordable
	return entry


static func _hand(state: CombatState) -> Array:
	var cards: Array = []
	if state.deck == null:
		return cards
	var playable: bool = state.phase == CombatState.PHASE_PLAYER
	for i in state.deck.hand.size():
		var card: CardData = state.deck.hand[i]
		if card == null:
			continue
		var affordable: bool = playable and state.yang_qi >= card.yang_cost
		cards.append(card_view(card, i, affordable))
	return cards


static func _statuses(body: Combatant) -> Array:
	var list: Array = []
	_push_status(list, body, Combatant.STATUS_BURN)
	_push_status(list, body, Combatant.STATUS_WEAK)
	_push_status(list, body, Combatant.STATUS_VULNERABLE)
	_push_status(list, body, Combatant.STATUS_FRAIL)
	return list


static func _push_status(list: Array, body: Combatant, status_id: String) -> void:
	var stacks: int = body.get_status(status_id)
	if stacks <= 0:
		return
	var item: Dictionary = {}
	item["id"] = status_id
	item["name"] = CardText.status_name(status_id)
	item["stacks"] = stacks
	list.append(item)


static func _result(state: CombatState) -> String:
	if state.phase != CombatState.PHASE_ENDED or state.player == null:
		return ""
	if state.player.hp > 0:
		return "victory"
	return "defeat"


static func _copy_log(log_lines: Array[String]) -> Array:
	var copy: Array = []
	for i in log_lines.size():
		copy.append(log_lines[i])
	return copy
