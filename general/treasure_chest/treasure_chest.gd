class_name TreasureChest extends Node2D

const TREASURE_OPEN = preload("uid://bfiipxxvlxciy")

@export_enum( "hp", "attack" ) var upgrade_type : String = "hp"

@onready var treasure_chest_sprite: Sprite2D = $TreasureChestSprite
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var upgrade_animation_player: AnimationPlayer = $UpgradeSprite/AnimationPlayer
@onready var area_2d: Area2D = $Area2D



func _ready() -> void:
	if SaveManager.persistent_data.get_or_add( _unique_name(), "closed" ) == "open":
		treasure_chest_sprite.frame = 6
		area_2d.queue_free()
	else:
		area_2d.body_entered.connect( _on_player_entered )
		area_2d.body_exited.connect( _on_player_exited )
	pass



func _on_player_entered( _n : Node2D ) -> void:
	Messages.input_hint_changed.emit( "interact" )
	Messages.player_interacted.connect( _on_player_interacted )
	pass


func _on_player_exited( _n : Node2D ) -> void:
	Messages.input_hint_changed.emit( "" )
	Messages.player_interacted.disconnect( _on_player_interacted )
	pass



func _on_player_interacted( player : Player ) -> void:
	Audio.play_spatial_sound( TREASURE_OPEN, global_position )
	animation_player.play( "open_chest" )
	area_2d.queue_free()
	SaveManager.persistent_data[ _unique_name() ] = "open"
	match upgrade_type:
		"hp":
			upgrade_animation_player.play( "hp" )
			player.max_hp += 10
			player.hp += 999
		"attack":
			upgrade_animation_player.play( "attack" )
			player.attack_damage += 1
	pass



func _unique_name() -> String:
	var u_name : String = ResourceUID.path_to_uid( owner.scene_file_path )
	u_name += "/" + get_parent().name + "/" + name
	return u_name
