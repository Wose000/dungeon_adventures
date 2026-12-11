extends Node3D

const DUNGEON_SCENE: PackedScene = preload("res://dungeon/dungeon.tscn")
const PLAYER_SCENE: PackedScene = preload("res://player/player.tscn")

@onready var players_container: Node3D = $PlayersContainer
@onready var dungeon_container: Node3D = $DungeonContainer


func _ready() -> void:
	pass


@rpc("authority", "call_local", "reliable")
func _load_dungeon_on_all_peers(peer_id: int) -> void:
	if dungeon_container.get_child_count() > 0:
		return

	var dungeon := DUNGEON_SCENE.instantiate()
	dungeon_container.add_child(dungeon)


func _on_player_game_joined(peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	_load_dungeon_on_all_peers.rpc_id(peer_id)
