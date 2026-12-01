class_name CombatState
extends RefCounted

## Headless battle state. Yang resets every player turn; sha only moves through modify_sha.
## Call methods to change state. Listen to signals to update a view. No scene tree.

signal yang_changed(current: int, maximum: int)
signal sha_changed(current: int, applied_delta: int)
signal sha_threshold_reached(threshold: int, current: int)
signal card_played(card_id: String)
signal card_rejected(card_id: String, reason: String)
signal damage_dealt(target_id: String, amount: int, hp_loss: int, source_id: String)
signal block_gained(target_id: String, amount: int)
signal status_applied(target_id: String, status_id: String, stacks: int, total: int)
signal burn_ticked(target_id: String, amount: int)
signal turn_started(turn_number: int)
signal turn_ended(turn_number: int)
signal enemy_acted(enemy_id: String, intent: String)
signal paper_summoned(paper_id: String)
signal paper_sacrificed(paper_id: String, count: int)
signal deity_invoked(deity_id: String)
signal combat_ended(victory: bool)

const SHA_MIN: int = 0
const SHA_MAX: int = 10
const SHA_THRESHOLDS: Array[int] = [5, 8, 10]
const DEFAULT_MAX_YANG: int = 3
const DEFAULT_DRAW: int = 5

const PHASE_IDLE: String = "idle"
const PHASE_PLAYER: String = "player"
const PHASE_ENEMY: String = "enemy"
const PHASE_ENDED: String = "ended"
const REJECT_YANG: String = "insufficient_yang"

var max_yang_qi: int = DEFAULT_MAX_YANG
var draw_per_turn: int = DEFAULT_DRAW
var phase: String = PHASE_IDLE
var turn_number: int = 0
var player: Combatant = null
var enemies: Array[Combatant] = []
var deck: DeckManager = null
var selected_enemy_index: int = 0
var papers: Array[String] = []
var invoked_deities: Array[String] = []

var _yang_qi: int = DEFAULT_MAX_YANG
var _sha_qi: int = 0

var yang_qi: int:
	get:
		return _yang_qi
	set(value):
		push_error("CombatState: refusing direct yang_qi write (%d); turns and play_card own it" % int(value))

var sha_qi: int:
	get:
		return _sha_qi
	set(value):
		push_error("CombatState: refusing direct sha_qi write (%d); use modify_sha()" % int(value))


func start_combat(player_max_hp: int, deck_list: Array[CardData], roster: Array[EnemyData], rng_seed: int = 1) -> bool:
	if phase != PHASE_IDLE and phase != PHASE_ENDED:
		push_error("CombatState.start_combat: combat already running")
		return false
	if player_max_hp <= 0:
		push_error("CombatState.start_combat: player_max_hp must be positive")
		return false
	if max_yang_qi < 0:
		push_error("CombatState.start_combat: max_yang_qi must be >= 0")
		return false
	if draw_per_turn < 0:
		push_error("CombatState.start_combat: draw_per_turn must be >= 0")
		return false
	if roster.is_empty():
		push_error("CombatState.start_combat: roster is empty")
		return false
	var spawned: Array[Combatant] = []
	for i in roster.size():
		var body: Combatant = _combatant_from_enemy(roster[i])
		if body == null:
			return false
		spawned.append(body)
	for i in deck_list.size():
		if deck_list[i] == null:
			push_error("CombatState.start_combat: null card in deck")
			return false
	var next_deck: DeckManager = DeckManager.new()
	if not next_deck.setup(deck_list, rng_seed):
		return false
	if _sha_qi != 0:
		modify_sha(-_sha_qi)
	var next_player: Combatant = Combatant.new()
	next_player.id = "player"
	next_player.display_name = "旅人"
	next_player.max_hp = player_max_hp
	next_player.hp = player_max_hp
	next_player.is_player = true
	player = next_player
	enemies = spawned
	deck = next_deck
	selected_enemy_index = 0
	papers = []
	invoked_deities = []
	turn_number = 0
	phase = PHASE_IDLE
	_start_player_turn()
	return true


func play_card(hand_index: int, enemy_index: int = -1) -> bool:
	if phase != PHASE_PLAYER:
		push_error("CombatState.play_card: not the player phase (%s)" % phase)
		return false
	if deck == null:
		push_error("CombatState.play_card: no deck")
		return false
	if hand_index < 0 or hand_index >= deck.hand.size():
		push_error("CombatState.play_card: hand index %d out of range" % hand_index)
		return false
	var card: CardData = deck.hand[hand_index]
	if card == null:
		push_error("CombatState.play_card: null card in hand")
		return false
	if enemy_index >= 0:
		if enemy_index >= enemies.size():
			push_error("CombatState.play_card: enemy index %d out of range" % enemy_index)
			return false
		selected_enemy_index = enemy_index
	if _yang_qi < card.yang_cost:
		card_rejected.emit(card.id, REJECT_YANG)
		return false
	_yang_qi -= card.yang_cost
	yang_changed.emit(_yang_qi, max_yang_qi)
	deck.discard_from_hand(hand_index)
	if card.sha_delta != 0:
		modify_sha(card.sha_delta)
	EffectResolver.resolve_all(card.effects, self)
	card_played.emit(card.id)
	_check_outcome()
	return true


func end_turn() -> bool:
	if phase != PHASE_PLAYER:
		push_error("CombatState.end_turn: not the player phase (%s)" % phase)
		return false
	_decay_timed_statuses(player)
	turn_ended.emit(turn_number)
	if deck != null:
		deck.discard_hand()
	phase = PHASE_ENEMY
	_run_enemy_phase()
	if phase == PHASE_ENDED:
		return true
	_start_player_turn()
	return true


func modify_sha(delta: int) -> int:
	var previous: int = _sha_qi
	var updated: int = previous + delta
	if updated < SHA_MIN:
		updated = SHA_MIN
	elif updated > SHA_MAX:
		updated = SHA_MAX
	var applied: int = updated - previous
	if applied == 0:
		return _sha_qi
	_sha_qi = updated
	sha_changed.emit(updated, applied)
	if applied > 0:
		for i in SHA_THRESHOLDS.size():
			var threshold: int = SHA_THRESHOLDS[i]
			if previous < threshold and updated >= threshold:
				sha_threshold_reached.emit(threshold, updated)
	return _sha_qi


func deal_damage(target: Combatant, amount: int, source: Combatant) -> int:
	if target == null:
		push_error("CombatState.deal_damage: null target")
		return 0
	if amount < 0:
		push_error("CombatState.deal_damage: amount must be >= 0")
		return 0
	var adjusted: int = amount
	if source != null and source.get_status(Combatant.STATUS_WEAK) > 0:
		adjusted = int(float(adjusted) * 0.75)
	if target.get_status(Combatant.STATUS_VULNERABLE) > 0:
		adjusted = int(float(adjusted) * 1.5)
	var blocked: int = adjusted
	if blocked > target.block:
		blocked = target.block
	target.block -= blocked
	var hp_loss: int = adjusted - blocked
	target.hp -= hp_loss
	if target.hp < 0:
		target.hp = 0
	var source_id: String = ""
	if source != null:
		source_id = source.id
	damage_dealt.emit(target.id, adjusted, hp_loss, source_id)
	return hp_loss


func gain_block(target: Combatant, amount: int) -> int:
	if target == null:
		push_error("CombatState.gain_block: null target")
		return 0
	if amount < 0:
		push_error("CombatState.gain_block: amount must be >= 0")
		return 0
	var granted: int = amount
	if target.get_status(Combatant.STATUS_FRAIL) > 0:
		granted = int(float(amount) * 0.75)
	target.block += granted
	block_gained.emit(target.id, granted)
	return granted


func apply_status(target: Combatant, status_id: String, stacks: int) -> int:
	if target == null:
		push_error("CombatState.apply_status: null target")
		return 0
	if status_id.is_empty():
		push_error("CombatState.apply_status: missing status")
		return 0
	if stacks == 0:
		push_error("CombatState.apply_status: stacks must be non-zero")
		return 0
	var total: int = target.add_status(status_id, stacks)
	status_applied.emit(target.id, status_id, stacks, total)
	return total


func draw_cards(count: int) -> Array[CardData]:
	var none: Array[CardData] = []
	if deck == null:
		push_error("CombatState.draw_cards: no deck")
		return none
	return deck.draw(count)


func summon_paper(paper_id: String) -> bool:
	if paper_id.is_empty():
		push_error("CombatState.summon_paper: missing paper_id")
		return false
	papers.append(paper_id)
	paper_summoned.emit(paper_id)
	return true


func sacrifice_paper(count: int, paper_id: String) -> bool:
	if count <= 0:
		push_error("CombatState.sacrifice_paper: count must be positive")
		return false
	var matches: Array[int] = []
	for i in papers.size():
		if paper_id.is_empty() or papers[i] == paper_id:
			matches.append(i)
	if matches.size() < count:
		push_error("CombatState.sacrifice_paper: need %d of '%s' but have %d" % [count, paper_id, matches.size()])
		return false
	var removed: int = 0
	var cursor: int = matches.size() - 1
	while removed < count:
		papers.remove_at(matches[cursor])
		cursor -= 1
		removed += 1
	paper_sacrificed.emit(paper_id, removed)
	return true


func invoke_deity(deity_id: String) -> bool:
	if deity_id.is_empty():
		push_error("CombatState.invoke_deity: missing deity_id")
		return false
	invoked_deities.append(deity_id)
	deity_invoked.emit(deity_id)
	return true


func hand_index_of(card_id: String) -> int:
	if deck == null:
		return -1
	for i in deck.hand.size():
		var card: CardData = deck.hand[i]
		if card != null and card.id == card_id:
			return i
	return -1


func selected_enemy() -> Combatant:
	if enemies.is_empty():
		push_error("CombatState: there are no enemies")
		return null
	if selected_enemy_index < 0 or selected_enemy_index >= enemies.size():
		push_error("CombatState: selected enemy index %d is out of range" % selected_enemy_index)
		return null
	return enemies[selected_enemy_index]


func _start_player_turn() -> void:
	turn_number += 1
	phase = PHASE_PLAYER
	if player != null:
		player.block = 0
	_yang_qi = max_yang_qi
	yang_changed.emit(_yang_qi, max_yang_qi)
	if player != null:
		_tick_burn(player)
	if phase == PHASE_ENDED:
		return
	if deck != null and draw_per_turn > 0:
		deck.draw(draw_per_turn)
	turn_started.emit(turn_number)


func _run_enemy_phase() -> void:
	for i in enemies.size():
		var enemy: Combatant = enemies[i]
		if enemy.hp <= 0:
			continue
		enemy.block = 0
		_tick_burn(enemy)
		if enemy.hp <= 0:
			continue
		var intent: String = EnemyAI.perform(enemy, self)
		if not intent.is_empty():
			enemy_acted.emit(enemy.id, intent)
		_decay_timed_statuses(enemy)
		if player != null and player.hp <= 0:
			break
	_check_outcome()


## Burn ticks at the start of that combatant's turn and ignores block.
func _tick_burn(target: Combatant) -> void:
	if target == null:
		return
	var stacks: int = target.get_status(Combatant.STATUS_BURN)
	if stacks <= 0:
		return
	target.hp -= stacks
	if target.hp < 0:
		target.hp = 0
	burn_ticked.emit(target.id, stacks)
	target.decay_status(Combatant.STATUS_BURN)
	_check_outcome()


## Weak, vulnerable, and frail each lose one stack at the end of that combatant's turn.
func _decay_timed_statuses(target: Combatant) -> void:
	if target == null:
		return
	target.decay_status(Combatant.STATUS_WEAK)
	target.decay_status(Combatant.STATUS_VULNERABLE)
	target.decay_status(Combatant.STATUS_FRAIL)


func _check_outcome() -> void:
	if phase == PHASE_ENDED or player == null:
		return
	if player.hp <= 0:
		phase = PHASE_ENDED
		combat_ended.emit(false)
		return
	if enemies.is_empty():
		return
	for i in enemies.size():
		if enemies[i].hp > 0:
			return
	phase = PHASE_ENDED
	combat_ended.emit(true)


func _combatant_from_enemy(data: EnemyData) -> Combatant:
	if data == null:
		push_error("CombatState: null enemy data")
		return null
	if data.id.is_empty():
		push_error("CombatState: enemy missing id")
		return null
	if data.max_hp <= 0:
		push_error("CombatState: enemy '%s' max_hp must be positive" % data.id)
		return null
	if data.attack_damage < 0 or data.defend_block < 0:
		push_error("CombatState: enemy '%s' has a negative attack or block value" % data.id)
		return null
	if data.intent_pattern.is_empty():
		push_error("CombatState: enemy '%s' missing intent pattern" % data.id)
		return null
	for i in data.intent_pattern.size():
		var intent: String = data.intent_pattern[i]
		if not EnemyData.is_known_intent(intent):
			push_error("CombatState: enemy '%s' unknown intent '%s'" % [data.id, intent])
			return null
	var body: Combatant = Combatant.new()
	body.id = data.id
	body.display_name = data.display_name
	body.max_hp = data.max_hp
	body.hp = data.max_hp
	body.attack_damage = data.attack_damage
	body.defend_block = data.defend_block
	var pattern: Array[String] = []
	for j in data.intent_pattern.size():
		pattern.append(data.intent_pattern[j])
	body.intent_pattern = pattern
	body.is_player = false
	return body
