class_name RootAttack extends Node2D

@export var hp : float = 2.0

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var hazard_area: HazardArea = $HazardArea
@onready var damage_area: DamageArea = $DamageArea


func _ready() -> void:
	animation_player.animation_finished.connect( _on_animation_finished )
	damage_area.damage_taken.connect( _on_damage_taken )
	pass



func _on_animation_finished( a : String ) -> void:
	if a == "default":
		animation_player.play( "idle" )
	elif a == "destroy":
		queue_free()
	pass



func _on_damage_taken( attack_area : AttackArea ) -> void:
	hp -= attack_area.damage
	if hp <= 0:
		animation_player.play( "destroy" )
		hazard_area.queue_free()
		damage_area.queue_free()
	pass
