class_name CombatHttp
extends Node

## Localhost bridge so the HTML HUD can read a snapshot and send commands.
## It does not decide damage, costs, or 煞气.

var host: CombatPresenter = null
var port: int = 0

var _server: TCPServer = null
var _clients: Array[Dictionary] = []


func start(next_host: CombatPresenter) -> int:
	host = next_host
	_server = TCPServer.new()
	var candidate: int = 8741
	var tries: int = 0
	while tries < 20:
		var err: int = _server.listen(candidate, "127.0.0.1")
		if err == OK:
			port = candidate
			return port
		candidate += 1
		tries += 1
	push_error("CombatHttp: could not listen on localhost")
	port = 0
	return 0


func stop() -> void:
	for i in _clients.size():
		var peer: StreamPeerTCP = _clients[i]["peer"] as StreamPeerTCP
		if peer != null:
			peer.disconnect_from_host()
	_clients.clear()
	if _server != null:
		_server.stop()
		_server = null
	port = 0


func _process(_delta: float) -> void:
	if _server == null:
		return
	while _server.is_connection_available():
		var peer: StreamPeerTCP = _server.take_connection()
		var row: Dictionary = {}
		row["peer"] = peer
		row["buf"] = PackedByteArray()
		_clients.append(row)
	var index: int = 0
	while index < _clients.size():
		if _pump(index):
			_clients.remove_at(index)
		else:
			index += 1


func _pump(index: int) -> bool:
	var row: Dictionary = _clients[index]
	var peer: StreamPeerTCP = row["peer"] as StreamPeerTCP
	if peer == null or peer.get_status() != StreamPeerTCP.STATUS_CONNECTED:
		return true
	var avail: int = peer.get_available_bytes()
	if avail <= 0:
		return false
	var chunk: Array = peer.get_data(avail)
	if int(chunk[0]) != OK:
		return true
	var buf: PackedByteArray = row["buf"] as PackedByteArray
	buf.append_array(chunk[1])
	if buf.size() > 1048576:
		push_error("CombatHttp: request too large")
		return true
	row["buf"] = buf
	var header_end: int = _find_header_end(buf)
	if header_end < 0:
		return false
	var header_text: String = buf.slice(0, header_end).get_string_from_utf8()
	var length: int = _content_length(header_text)
	var body_start: int = header_end + 4
	if buf.size() < body_start + length:
		return false
	var body: PackedByteArray = buf.slice(body_start, body_start + length)
	_handle(peer, header_text, body)
	return true


func _handle(peer: StreamPeerTCP, header_text: String, body: PackedByteArray) -> void:
	var first: String = header_text.split("\r\n")[0]
	var parts: PackedStringArray = first.split(" ")
	if parts.size() < 2:
		_reply(peer, "400 Bad Request", "text/plain", "bad request".to_utf8_buffer())
		return
	var method: String = parts[0]
	var target: String = parts[1]
	var path: String = target.split("?")[0]
	if method == "GET" and path == "/state":
		var json: String = "{}"
		if host != null:
			json = host.snapshot_json()
		_reply(peer, "200 OK", "application/json; charset=utf-8", json.to_utf8_buffer())
		return
	if method == "POST" and path == "/action":
		if host == null:
			push_error("CombatHttp: no host for action")
			_reply(peer, "500 Internal Server Error", "text/plain", "no host".to_utf8_buffer())
			return
		host.apply_command(body.get_string_from_utf8())
		_reply(peer, "200 OK", "application/json; charset=utf-8", host.snapshot_json().to_utf8_buffer())
		return
	if method != "GET":
		_reply(peer, "405 Method Not Allowed", "text/plain", "method".to_utf8_buffer())
		return
	var res_path: String = _safe_path(path)
	if res_path.is_empty() or not FileAccess.file_exists(res_path):
		_reply(peer, "404 Not Found", "text/plain", "missing".to_utf8_buffer())
		return
	var file: FileAccess = FileAccess.open(res_path, FileAccess.READ)
	if file == null:
		_reply(peer, "404 Not Found", "text/plain", "missing".to_utf8_buffer())
		return
	var bytes: PackedByteArray = file.get_buffer(file.get_length())
	file.close()
	_reply(peer, "200 OK", _mime(res_path), bytes)


func _safe_path(path: String) -> String:
	if path.contains(".."):
		push_error("CombatHttp: rejected path '%s'" % path)
		return ""
	if path == "/":
		path = "/ui/combat/index.html"
	if path.begins_with("/ui/combat/"):
		return "res://%s" % path.trim_prefix("/")
	if path == "/assets/fonts/ZhaiTanText-Regular.ttf":
		return "res://assets/fonts/ZhaiTanText-Regular.ttf"
	return ""


func _mime(path: String) -> String:
	if path.ends_with(".html"):
		return "text/html; charset=utf-8"
	if path.ends_with(".css"):
		return "text/css; charset=utf-8"
	if path.ends_with(".js"):
		return "text/javascript; charset=utf-8"
	if path.ends_with(".json"):
		return "application/json; charset=utf-8"
	if path.ends_with(".svg"):
		return "image/svg+xml"
	if path.ends_with(".png"):
		return "image/png"
	if path.ends_with(".jpg") or path.ends_with(".jpeg"):
		return "image/jpeg"
	if path.ends_with(".ttf"):
		return "font/ttf"
	return "application/octet-stream"


func _content_length(header_text: String) -> int:
	var lines: PackedStringArray = header_text.split("\r\n")
	for i in lines.size():
		var line: String = lines[i]
		if line.to_lower().begins_with("content-length:"):
			return int(line.substr(15).strip_edges())
	return 0


func _find_header_end(buf: PackedByteArray) -> int:
	var marker: PackedByteArray = "\r\n\r\n".to_utf8_buffer()
	if buf.size() < marker.size():
		return -1
	for i in buf.size() - marker.size() + 1:
		var matched: bool = true
		for j in marker.size():
			if buf[i + j] != marker[j]:
				matched = false
				break
		if matched:
			return i
	return -1


func _reply(peer: StreamPeerTCP, status: String, mime: String, body: PackedByteArray) -> void:
	var header: String = "HTTP/1.1 %s\r\nContent-Type: %s\r\nContent-Length: %d\r\nConnection: close\r\nCache-Control: no-store\r\n\r\n" % [status, mime, body.size()]
	peer.put_data(header.to_utf8_buffer())
	if body.size() > 0:
		peer.put_data(body)
	peer.disconnect_from_host()
