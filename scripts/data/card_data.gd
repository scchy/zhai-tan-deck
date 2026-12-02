class_name CardData
extends Resource

## Immutable card definition loaded from data/cards/*.json.
## card_name is the JSON "name" field (Resource has no display-name of its own).

var id: String = ""
var card_name: String = ""
var faction: String = ""
var yang_cost: int = 0
var sha_delta: int = 0
var effects: Array[EffectSpec] = []


func clone() -> CardData:
	var copy: CardData = CardData.new()
	copy.id = id
	copy.card_name = card_name
	copy.faction = faction
	copy.yang_cost = yang_cost
	copy.sha_delta = sha_delta
	var cloned: Array[EffectSpec] = []
	for i in effects.size():
		var effect: EffectSpec = effects[i]
		if effect == null:
			push_error("CardData.clone: null effect on '%s'" % id)
			continue
		cloned.append(effect.clone())
	copy.effects = cloned
	return copy
