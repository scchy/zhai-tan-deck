extends GutTest


func test_snapshot_shows_the_paper_doll_and_plays() -> void:
	var host: CombatHost = CombatHost.new()
	assert_true(host.start_fight(1))
	var snap: Dictionary = host.snapshot()
	var enemy: Dictionary = snap["enemy"]
	var player: Dictionary = snap["player"]
	assert_eq(str(enemy["name"]), "纸扎童子")
	assert_eq(int(enemy["intentValue"]), 7)
	assert_eq(str(enemy["intent"]), "attack")
	assert_eq(int(snap["turn"]), 1)
	assert_true(str(player["shaCaption"]).find("煞气") >= 0)
	assert_eq(int(snap["drawCount"]), StarterEncounter.deck_plan().size() - StarterEncounter.DRAW_PER_TURN)
	var hand: Array = snap["hand"]
	assert_eq(hand.size(), StarterEncounter.DRAW_PER_TURN)
	assert_true(host.play_hand_index(0))
	snap = host.snapshot()
	assert_true(_join_log(snap).find("打出") >= 0)
	assert_true(host.end_player_turn())
	snap = host.snapshot()
	assert_eq(int(snap["turn"]), 2)
	assert_true(_join_log(snap).find("纸扎童子") >= 0)
	assert_eq(int((snap["enemy"] as Dictionary)["intentValue"]), 6)


func test_screen_boots_without_a_webview() -> void:
	var packed: PackedScene = load("res://scenes/combat/combat_screen.tscn") as PackedScene
	var screen: CombatScreen = packed.instantiate() as CombatScreen
	add_child(screen)
	assert_not_null(screen.host)
	assert_eq(screen.host.run_phase, RunSession.PHASE_MAP)
	assert_true(screen.host.travel(0))
	assert_eq(str((screen.host.snapshot()["enemy"] as Dictionary)["name"]), "纸扎童子")
	assert_true(screen.play_hand_index(0))
	screen.free()


func test_unknown_command_is_rejected() -> void:
	var host: CombatHost = CombatHost.new()
	host.start_fight(1)
	var before: int = int(host.snapshot()["turn"])
	host.apply_command("{\"cmd\":\"dance\"}")
	assert_eq(int(host.snapshot()["turn"]), before)


func _join_log(snap: Dictionary) -> String:
	var logs: Array = snap["log"]
	var text: String = ""
	for i in logs.size():
		text += str(logs[i])
	return text
