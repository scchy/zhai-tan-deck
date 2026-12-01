class_name GameEvents
extends Node

## Autoload shell for EventBus.
## The singleton name is EventBusSingleton so it does not hide class_name EventBus.

signal sha_threshold_reached(threshold: int, current: int)
signal combat_notice(message: String)

var bus: EventBus = EventBus.new()


func _ready() -> void:
	bus.sha_threshold_reached.connect(_on_sha_threshold)
	bus.combat_notice.connect(_on_notice)


func publish_sha_threshold(threshold: int, current: int) -> void:
	bus.publish_sha_threshold(threshold, current)


func publish_notice(message: String) -> void:
	bus.publish_notice(message)


func _on_sha_threshold(threshold: int, current: int) -> void:
	sha_threshold_reached.emit(threshold, current)


func _on_notice(message: String) -> void:
	combat_notice.emit(message)
