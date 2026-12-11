extends Node3D

const DUNGEON_SCENE: PackedScene = preload("res://dungeon/dungeon.tscn")
const PLAYER_SCENE: PackedScene = preload("res://player/player.tscn")

@onready var players_container: Node3D = $PlayersContainer
@onready var dungeon_container: Node3D = $DungeonContainer


func _ready() -> void:
	NetworkManager.player_connected.connect(_on_player_game_joined)
	NetworkManager.player_disconnected.connect(_on_player_game_left)


var _next_spawn_index: int = 0


@rpc("authority", "call_local", "reliable")
func _load_dungeon_on_all_peers() -> void:
	if dungeon_container.get_child_count() > 0:
		return

	var dungeon := DUNGEON_SCENE.instantiate()
	dungeon.name = "DungeonRoom"
	dungeon_container.add_child(dungeon)


func _on_player_game_joined(peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	_load_dungeon_on_all_peers.rpc_id(peer_id)
	_spawn_player_in_dungeon(peer_id)


func _on_player_game_left(peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	var player := players_container.get_node_or_null(str(peer_id))
	if player != null:
		player.queue_free()


func _spawn_player_in_dungeon(peer_id: int) -> void:
	if players_container.has_node(str(peer_id)):
		return

	var player := PLAYER_SCENE.instantiate()
	player.name = str(peer_id)
	players_container.add_child(player, true)
	player.global_position = _get_dungeon_spawn_position()


func _get_dungeon_spawn_position() -> Vector3:
	return Vector3(0, 1, 0)
