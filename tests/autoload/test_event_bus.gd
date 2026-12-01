extends GutTest


func test_publish_emits_threshold_and_notice() -> void:
	var bus: EventBus = EventBus.new()
	watch_signals(bus)
	bus.publish_sha_threshold(8, 8)
	bus.publish_notice("纸人苏醒")
	assert_signal_emitted_with_parameters(bus, "sha_threshold_reached", [8, 8])
	assert_signal_emitted_with_parameters(bus, "combat_notice", ["纸人苏醒"])


func test_empty_notice_is_rejected() -> void:
	var bus: EventBus = EventBus.new()
	watch_signals(bus)
	bus.publish_notice("")
	assert_signal_not_emitted(bus, "combat_notice")


func test_combat_threshold_can_be_forwarded_without_the_scene_tree() -> void:
	var state: CombatState = CombatState.new()
	var bus: EventBus = EventBus.new()
	state.sha_threshold_reached.connect(bus.publish_sha_threshold)
	watch_signals(bus)
	state.modify_sha(8)
	assert_signal_emit_count(bus, "sha_threshold_reached", 2)
	assert_signal_emitted_with_parameters(bus, "sha_threshold_reached", [5, 8], 0)
	assert_signal_emitted_with_parameters(bus, "sha_threshold_reached", [8, 8], 1)


func test_autoload_forwards_publications() -> void:
	var node: GameEvents = get_node("/root/EventBusSingleton") as GameEvents
	assert_not_null(node)
	watch_signals(node)
	node.publish_sha_threshold(10, 10)
	node.publish_notice("五雷")
	assert_signal_emitted_with_parameters(node, "sha_threshold_reached", [10, 10])
	assert_signal_emitted_with_parameters(node, "combat_notice", ["五雷"])
