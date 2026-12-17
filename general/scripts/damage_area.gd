@icon( "res://general/icons/damage_area.svg" )
class_name DamageArea extends Area2D

signal damage_taken( attack_area )

@export var audio : AudioStream



func take_damage( attack_area : AttackArea ) -> void:
	damage_taken.emit( attack_area )
	if audio:
		Audio.play_spatial_sound( audio, global_position )
	pass



func make_invulnerable( duration : float = 1.0 ) -> void:
	process_mode = Node.PROCESS_MODE_DISABLED
	await get_tree().create_timer( duration ).timeout
	process_mode = Node.PROCESS_MODE_INHERIT
	pass


func start_invulnerable() -> void:
	process_mode = Node.PROCESS_MODE_DISABLED
	pass


func end_invulnerable( delay : float = 0.0 ) -> void:
	if delay > 0.0:
		await get_tree().create_timer( delay ).timeout
	process_mode = Node.PROCESS_MODE_INHERIT
	pass
