class_name EnemyData
extends Resource

## Encounter definition loaded from data/enemies/*.json.

const INTENT_ATTACK: String = "attack"
const INTENT_DEFEND: String = "defend"

var id: String = ""
var display_name: String = ""
var max_hp: int = 0
var attack_damage: int = 0
var defend_block: int = 0
var intent_pattern: Array[String] = []


static func is_known_intent(intent: String) -> bool:
	return intent == INTENT_ATTACK or intent == INTENT_DEFEND


func clone() -> EnemyData:
	var copy: EnemyData = EnemyData.new()
	copy.id = id
	copy.display_name = display_name
	copy.max_hp = max_hp
	copy.attack_damage = attack_damage
	copy.defend_block = defend_block
	var pattern: Array[String] = []
	for i in intent_pattern.size():
		pattern.append(intent_pattern[i])
	copy.intent_pattern = pattern
	return copy
