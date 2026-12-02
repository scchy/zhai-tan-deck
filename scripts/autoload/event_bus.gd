class_name EventBus
extends RefCounted

## Lightweight bus for presentation code. Combat never looks this up.
## Views connect CombatState signals and forward them here.

signal sha_threshold_reached(threshold: int, current: int)
signal combat_notice(message: String)


func publish_sha_threshold(threshold: int, current: int) -> void:
	sha_threshold_reached.emit(threshold, current)


func publish_notice(message: String) -> void:
	if message.is_empty():
		push_error("EventBus.publish_notice: empty message")
		return
	combat_notice.emit(message)
