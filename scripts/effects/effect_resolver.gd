class_name EffectResolver
extends RefCounted

## Dispatches a card's effects array by effect type. Never branches on card id.
## A missing field or an unknown type pushes an error and stops the rest of the list.


static func resolve_all(effects: Array[EffectSpec], state: CombatState) -> bool:
	if state == null:
		push_error("EffectResolver: null combat state")
		return false
	for i in effects.size():
		if not resolve(effects[i], state):
			return false
	return true


static func resolve(effect: EffectSpec, state: CombatState) -> bool:
	if state == null:
		push_error("EffectResolver: null combat state")
		return false
	if effect == null:
		push_error("EffectResolver: null effect")
		return false
	if effect.effect_type.is_empty():
		push_error("EffectResolver: missing effect type")
		return false
	if effect.effect_type == EffectSpec.TYPE_DAMAGE:
		return _damage(effect, state)
	if effect.effect_type == EffectSpec.TYPE_BLOCK:
		return _block(effect, state)
	if effect.effect_type == EffectSpec.TYPE_DRAW:
		return _draw(effect, state)
	if effect.effect_type == EffectSpec.TYPE_MODIFY_SHA:
		return _modify_sha(effect, state)
	if effect.effect_type == EffectSpec.TYPE_APPLY_STATUS:
		return _apply_status(effect, state)
	if effect.effect_type == EffectSpec.TYPE_SUMMON_PAPER:
		return _summon_paper(effect, state)
	if effect.effect_type == EffectSpec.TYPE_SACRIFICE_PAPER:
		return _sacrifice_paper(effect, state)
	if effect.effect_type == EffectSpec.TYPE_INVOKE_DEITY:
		return _invoke_deity(effect, state)
	push_error("EffectResolver: unknown effect type '%s'" % effect.effect_type)
	return false


static func _damage(effect: EffectSpec, state: CombatState) -> bool:
	if not effect.has_value:
		push_error("EffectResolver: damage missing value")
		return false
	if effect.value < 0:
		push_error("EffectResolver: damage value must be >= 0")
		return false
	var targets: Array[Combatant] = _collect_targets(effect, state, "damage")
	if targets.is_empty():
		return effect.target == EffectSpec.TARGET_ALL_ENEMIES
	for i in targets.size():
		state.deal_damage(targets[i], effect.value, state.player)
	return true


static func _block(effect: EffectSpec, state: CombatState) -> bool:
	if not effect.has_value:
		push_error("EffectResolver: block missing value")
		return false
	if effect.value < 0:
		push_error("EffectResolver: block value must be >= 0")
		return false
	var targets: Array[Combatant] = _collect_targets(effect, state, "block")
	if targets.is_empty():
		return effect.target == EffectSpec.TARGET_ALL_ENEMIES
	for i in targets.size():
		state.gain_block(targets[i], effect.value)
	return true


static func _draw(effect: EffectSpec, state: CombatState) -> bool:
	if not effect.has_value:
		push_error("EffectResolver: draw missing value")
		return false
	if effect.value < 0:
		push_error("EffectResolver: draw value must be >= 0")
		return false
	state.draw_cards(effect.value)
	return true


static func _modify_sha(effect: EffectSpec, state: CombatState) -> bool:
	if not effect.has_value:
		push_error("EffectResolver: modify_sha missing value")
		return false
	state.modify_sha(effect.value)
	return true


static func _apply_status(effect: EffectSpec, state: CombatState) -> bool:
	if effect.status_id.is_empty():
		push_error("EffectResolver: apply_status missing status")
		return false
	if not effect.has_value or effect.value == 0:
		push_error("EffectResolver: apply_status missing stacks")
		return false
	var targets: Array[Combatant] = _collect_targets(effect, state, "apply_status")
	if targets.is_empty():
		return effect.target == EffectSpec.TARGET_ALL_ENEMIES
	for i in targets.size():
		state.apply_status(targets[i], effect.status_id, effect.value)
	return true


static func _summon_paper(effect: EffectSpec, state: CombatState) -> bool:
	if effect.paper_id.is_empty():
		push_error("EffectResolver: summon_paper missing paper_id")
		return false
	return state.summon_paper(effect.paper_id)


static func _sacrifice_paper(effect: EffectSpec, state: CombatState) -> bool:
	if not effect.has_value or effect.value <= 0:
		push_error("EffectResolver: sacrifice_paper missing count")
		return false
	return state.sacrifice_paper(effect.value, effect.paper_id)


static func _invoke_deity(effect: EffectSpec, state: CombatState) -> bool:
	if effect.deity_id.is_empty():
		push_error("EffectResolver: invoke_deity missing deity_id")
		return false
	return state.invoke_deity(effect.deity_id)


static func _collect_targets(effect: EffectSpec, state: CombatState, label: String) -> Array[Combatant]:
	var found: Array[Combatant] = []
	if not EffectSpec.is_known_target(effect.target):
		push_error("EffectResolver: %s has unknown target '%s'" % [label, effect.target])
		return found
	if effect.target == EffectSpec.TARGET_PLAYER:
		if state.player == null:
			push_error("EffectResolver: %s has no player" % label)
			return found
		found.append(state.player)
		return found
	if effect.target == EffectSpec.TARGET_SELECTED_ENEMY:
		var selected: Combatant = state.selected_enemy()
		if selected == null or selected.hp <= 0:
			push_error("EffectResolver: %s has no living selected enemy" % label)
			return found
		found.append(selected)
		return found
	for i in state.enemies.size():
		var enemy: Combatant = state.enemies[i]
		if enemy.hp > 0:
			found.append(enemy)
	return found
