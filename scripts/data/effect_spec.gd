class_name EffectSpec
extends Resource

## One entry in a card's effects array. Behavior is selected only by effect_type.

const TYPE_DAMAGE: String = "damage"
const TYPE_BLOCK: String = "block"
const TYPE_DRAW: String = "draw"
const TYPE_MODIFY_SHA: String = "modify_sha"
const TYPE_APPLY_STATUS: String = "apply_status"
const TYPE_SUMMON_PAPER: String = "summon_paper"
const TYPE_SACRIFICE_PAPER: String = "sacrifice_paper"
const TYPE_INVOKE_DEITY: String = "invoke_deity"

const TARGET_SELECTED_ENEMY: String = "selected_enemy"
const TARGET_ALL_ENEMIES: String = "all_enemies"
const TARGET_PLAYER: String = "player"

var effect_type: String = ""
var value: int = 0
var has_value: bool = false
var target: String = ""
var status_id: String = ""
var paper_id: String = ""
var deity_id: String = ""


static func is_known_type(kind: String) -> bool:
	return kind == TYPE_DAMAGE \
		or kind == TYPE_BLOCK \
		or kind == TYPE_DRAW \
		or kind == TYPE_MODIFY_SHA \
		or kind == TYPE_APPLY_STATUS \
		or kind == TYPE_SUMMON_PAPER \
		or kind == TYPE_SACRIFICE_PAPER \
		or kind == TYPE_INVOKE_DEITY


static func is_known_target(target_name: String) -> bool:
	return target_name == TARGET_SELECTED_ENEMY \
		or target_name == TARGET_ALL_ENEMIES \
		or target_name == TARGET_PLAYER


func clone() -> EffectSpec:
	var copy: EffectSpec = EffectSpec.new()
	copy.effect_type = effect_type
	copy.value = value
	copy.has_value = has_value
	copy.target = target
	copy.status_id = status_id
	copy.paper_id = paper_id
	copy.deity_id = deity_id
	return copy
