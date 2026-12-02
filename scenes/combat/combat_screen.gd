class_name CombatScreen
extends Control

## Opens the HTML fight UI. Rules stay on RunSession / CombatState.
## Godot WRY embeds the page when WebKit is available; otherwise a browser does.

var host: RunSession = null
var presentation_url: String = ""

var _http: CombatHttp = null
var _view: Node = null
var _push_wait: float = 0.0
var _shop_removing: bool = false


func _ready() -> void:
	host = RunSession.new()
	host.start_fight(1)
	if _headless():
		return
	_open_presentation()


func play_hand_index(index: int) -> bool:
	if host == null:
		push_error("CombatScreen: no host")
		return false
	var played: bool = host.play_hand_index(index)
	_push_view()
	return played


func end_player_turn() -> bool:
	if host == null:
		push_error("CombatScreen: no host")
		return false
	var ended: bool = host.end_player_turn()
	_push_view()
	return ended


func choose_reward(index: int) -> bool:
	if host == null:
		push_error("CombatScreen: no host")
		return false
	var chosen: bool = host.choose_reward(index)
	_push_view()
	return chosen


func restart_fight() -> void:
	if host == null:
		return
	host.restart_fight()
	_push_view()


func _unhandled_input(event: InputEvent) -> void:
	if _view != null:
		return
	if not (event is InputEventKey):
		return
	var key_event: InputEventKey = event as InputEventKey
	if not key_event.pressed or key_event.echo:
		return
	if host == null:
		return
	var phase: String = host.run_phase
	if key_event.keycode == KEY_R:
		restart_fight()
		_shop_removing = false
		return
	if phase == RunSession.PHASE_MAP:
		if key_event.keycode >= KEY_1 and key_event.keycode <= KEY_9:
			var road_index: int = int(key_event.keycode) - int(KEY_1)
			_act(host.travel(road_index))
		return
	if phase == RunSession.PHASE_EVENT:
		if key_event.keycode >= KEY_1 and key_event.keycode <= KEY_3:
			var choice_index: int = int(key_event.keycode) - int(KEY_1)
			_act(host.pick_choice(choice_index))
		return
	if phase == RunSession.PHASE_SHOP:
		if key_event.keycode == KEY_X:
			_shop_removing = not _shop_removing
		elif key_event.keycode == KEY_ENTER or key_event.keycode == KEY_SPACE:
			_act(host.leave_shop())
			_shop_removing = false
		elif key_event.keycode >= KEY_1 and key_event.keycode <= KEY_9:
			var shop_index: int = int(key_event.keycode) - int(KEY_1)
			if _shop_removing:
				_act(host.remove_deck_card(shop_index))
			elif key_event.keycode <= KEY_3:
				_act(host.buy_ware(shop_index))
		return
	if phase == RunSession.PHASE_REWARD:
		if key_event.keycode >= KEY_1 and key_event.keycode <= KEY_3:
			var offer_index: int = int(key_event.keycode) - int(KEY_1)
			choose_reward(offer_index)
		return
	if phase == RunSession.PHASE_DONE:
		return
	if key_event.keycode == KEY_ENTER or key_event.keycode == KEY_SPACE:
		end_player_turn()
	elif key_event.keycode >= KEY_1 and key_event.keycode <= KEY_9:
		var index: int = int(key_event.keycode) - int(KEY_1)
		play_hand_index(index)


func _open_presentation() -> void:
	_http = CombatHttp.new()
	add_child(_http)
	var port: int = _http.start(host)
	if port <= 0:
		push_error("CombatScreen: HTML bridge did not start")
		_show_fallback("界面服务没有起来")
		return
	presentation_url = "http://127.0.0.1:%d/ui/combat/index.html?live=1" % port
	if _try_webview(presentation_url):
		return
	_show_fallback(presentation_url)
	var opened: int = OS.shell_open(presentation_url)
	if opened != OK:
		push_error("CombatScreen: could not open the browser. Open %s" % presentation_url)


func _try_webview(url: String) -> bool:
	if not ClassDB.class_exists("WebView"):
		return false
	if OS.get_name() == "Linux" and not _webkit_present():
		return false
	var created: Object = ClassDB.instantiate("WebView")
	if created == null or not (created is Control):
		push_error("CombatScreen: WebView could not be created")
		return false
	_view = created as Control
	_view.set_anchors_preset(Control.PRESET_FULL_RECT)
	_view.set("full_window_size", true)
	_view.set("data_directory", "user://wry")
	_view.set("url", url)
	if _view.has_signal("ipc_message"):
		_view.connect("ipc_message", _on_ipc)
	add_child(_view)
	return true


func _on_ipc(message: String) -> void:
	if host == null:
		return
	host.apply_command(message)
	_push_view()


func _process(delta: float) -> void:
	if _view == null or host == null:
		return
	_push_wait += delta
	if _push_wait < 0.3:
		return
	_push_wait = 0.0
	_push_view()


func _push_view() -> void:
	if _view == null or host == null:
		return
	if not _view.has_method("post_message"):
		return
	_view.call("post_message", host.snapshot_json())


func _show_fallback(url: String) -> void:
	var backdrop: ColorRect = ColorRect.new()
	backdrop.color = Color("8e241c")
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)
	var label: Label = Label.new()
	label.text = "纸符志\n对戏在浏览器中打开\n%s" % url
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 28)
	label.add_theme_color_override("font_color", Color("fff6e4"))
	label.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(label)


func _act(ok: bool) -> void:
	if ok:
		_push_view()


func _headless() -> bool:
	return DisplayServer.get_name() == "headless"


func _webkit_present() -> bool:
	if FileAccess.file_exists("/usr/lib/x86_64-linux-gnu/libwebkit2gtk-4.1.so.0"):
		return true
	if FileAccess.file_exists("/usr/lib/aarch64-linux-gnu/libwebkit2gtk-4.1.so.0"):
		return true
	return false
