class_name EnemyAI
extends RefCounted

## Cycles an enemy's intent pattern. Unknown intents push_error and do not advance.


static func peek_intent(enemy: Combatant) -> String:
	if enemy == null:
		push_error("EnemyAI.peek_intent: null enemy")
		return ""
	if enemy.intent_pattern.is_empty():
		push_error("EnemyAI.peek_intent: '%s' has an empty intent pattern" % enemy.id)
		return ""
	var index: int = enemy.intent_index % enemy.intent_pattern.size()
	if index < 0:
		index = 0
	return enemy.intent_pattern[index]


static func perform(enemy: Combatant, state: CombatState) -> String:
	if state == null:
		push_error("EnemyAI.perform: null combat state")
		return ""
	var intent: String = peek_intent(enemy)
	if intent.is_empty():
		return ""
	if intent == EnemyData.INTENT_ATTACK:
		if state.player == null:
			push_error("EnemyAI.perform: no player to attack")
			return ""
		state.deal_damage(state.player, enemy.attack_damage, enemy)
	elif intent == EnemyData.INTENT_DEFEND:
		state.gain_block(enemy, enemy.defend_block)
	else:
		push_error("EnemyAI.perform: unknown intent '%s' on '%s'" % [intent, enemy.id])
		return ""
	enemy.intent_index = (enemy.intent_index + 1) % enemy.intent_pattern.size()
	return intent
