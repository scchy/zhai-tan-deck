class_name CardText
extends RefCounted

## Presentation strings for cards. Reads effect tags only; never branches on card id.


static func faction_name(faction: String) -> String:
	if faction == "wulei":
		return "五雷"
	if faction == "paper":
		return "纸扎"
	if faction == "folk":
		return "民俗"
	if faction.is_empty():
		push_error("CardText: empty faction")
		return ""
	return faction


static func status_name(status_id: String) -> String:
	if status_id == Combatant.STATUS_BURN:
		return "灼烧"
	if status_id == Combatant.STATUS_WEAK:
		return "虚弱"
	if status_id == Combatant.STATUS_VULNERABLE:
		return "易伤"
	if status_id == Combatant.STATUS_FRAIL:
		return "脆弱"
	if status_id.is_empty():
		push_error("CardText: empty status")
		return ""
	return status_id


static func deity_name(deity_id: String) -> String:
	if deity_id == "wulei":
		return "五雷"
	if deity_id.is_empty():
		push_error("CardText: empty deity")
		return ""
	return deity_id


static func sha_line(card: CardData) -> String:
	if card == null:
		push_error("CardText: null card")
		return ""
	if card.sha_delta == 0:
		return ""
	if card.sha_delta > 0:
		return "煞+%d" % card.sha_delta
	return "煞%d" % card.sha_delta


static func describe_card(card: CardData) -> String:
	if card == null:
		push_error("CardText: null card")
		return ""
	var lines: PackedStringArray = PackedStringArray()
	for i in card.effects.size():
		var line: String = describe_effect(card.effects[i])
		if not line.is_empty():
			lines.append(line)
	if lines.is_empty():
		return "无额外效果"
	return "\n".join(lines)


static func describe_effect(effect: EffectSpec) -> String:
	if effect == null:
		push_error("CardText: null effect")
		return ""
	if effect.effect_type == EffectSpec.TYPE_DAMAGE:
		return "伤害 %d" % effect.value
	if effect.effect_type == EffectSpec.TYPE_BLOCK:
		return "护体 %d" % effect.value
	if effect.effect_type == EffectSpec.TYPE_DRAW:
		return "抽 %d 张" % effect.value
	if effect.effect_type == EffectSpec.TYPE_MODIFY_SHA:
		if effect.value >= 0:
			return "煞气 +%d" % effect.value
		return "煞气 %d" % effect.value
	if effect.effect_type == EffectSpec.TYPE_APPLY_STATUS:
		return "%s %d" % [status_name(effect.status_id), effect.value]
	if effect.effect_type == EffectSpec.TYPE_SUMMON_PAPER:
		return "召来纸人"
	if effect.effect_type == EffectSpec.TYPE_SACRIFICE_PAPER:
		return "焚纸 %d" % effect.value
	if effect.effect_type == EffectSpec.TYPE_INVOKE_DEITY:
		return "请%s" % deity_name(effect.deity_id)
	push_error("CardText: unknown effect type '%s'" % effect.effect_type)
	return ""
