extends Node

signal player_connected(peer_id: int)
signal player_disconnected(peer_id: int)
signal connected_ok()
signal connection_failed()
signal server_disconnected()

const DEFAULT_PORT: int = 8910
const MAX_CLIENTS: int = 2

var peer: ENetMultiplayerPeer = null


func _ready() -> void:
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.server_disconnected.connect(_on_server_disconnected)

	if OS.has_environment("SERVER_MODE"):
		host_game()


func host_game(port: int = DEFAULT_PORT) -> Error:
	peer = ENetMultiplayerPeer.new()
	var err := peer.create_server(port, MAX_CLIENTS)
	if err != OK:
		peer = null
		push_error("Failed to start server on port %d (error %d)" % [port, err])
		return err

	multiplayer.multiplayer_peer = peer
	print("Hosting server on port: %d (ID: %d)" % [port, multiplayer.get_unique_id()])
	return OK


func join_game(address: String = "127.0.0.1", port: int = DEFAULT_PORT) -> Error:
	peer = ENetMultiplayerPeer.new()
	var err := peer.create_client(address, port)
	if err != OK:
		peer = null
		push_error("Failed to connect to %s:%d (error: %d)" % [address, port, err])
	multiplayer.multiplayer_peer = peer
	print("Connecting to %s:%d" % [address, port])
	return OK


func close_connection() -> void:
	if multiplayer.multiplayer_peer != null:
		multiplayer.multiplayer_peer.close()
		multiplayer.multiplayer_peer = null
	peer = null


func _on_peer_connected(id: int) -> void:
	print("Peer connected id: %d" % id)
	player_connected.emit(id)


func _on_peer_disconnected(id: int) -> void:
	print("Peer disconnected id: %d" % id)
	player_disconnected.emit(id)


func _on_connected_to_server() -> void:
	print("Succesfully connected to server with ID: %d" % multiplayer.get_unique_id())
	connected_ok.emit()


func _on_connection_failed() -> void:
	print("Connection attempt failed")
	close_connection()
	connection_failed.emit()


func _on_server_disconnected() -> void:
	print("Disconnected from server.")
	close_connection()
	server_disconnected.emit()
