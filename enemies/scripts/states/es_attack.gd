class_name ESAttack
extends EnemyState

@export var attack_range : float = 100
@export var attack_range_min : float = 0
@export var cooldown : float = 3.0
@export var attack_area : AttackArea
@export var move_speed : float = 200
@export var move_speed_curve : Curve

var timer : float = 0
var duration : float = 0
var on_cooldown : bool = false



func enter() -> void:
	if blackboard.target:
		var dir : float = sign( blackboard.target.global_position.x - enemy.global_position.x )
		enemy.change_dir( dir )
	
	enemy.play_animation( animation_name if animation_name else "attack" )
	duration = enemy.animation.current_animation_length
	timer = 0
	blackboard.can_decide = false
	on_cooldown = true
	enemy.velocity.x = move_speed * blackboard.dir
	if attack_area:
		attack_area.flip( blackboard.dir )
	
	pass


func re_enter() -> void:
	# What happens if the state is called again?
	pass


func exit() -> void:
	blackboard.can_decide = true
	run_cooldown()
	pass


func physics_update( _delta : float ) -> void:
	timer += _delta
	if timer >= duration:
		blackboard.can_decide = true
	if move_speed_curve:
		var sample : float = move_speed_curve.sample( timer / duration )
		enemy.velocity.x = move_speed * sample * blackboard.dir
	pass


func can_attack() -> bool:
	if not on_cooldown:
		var dist : float = blackboard.distance_to_target
		if dist <= attack_range and dist >= attack_range_min:
			return true
	return false


func run_cooldown() -> void:
	await get_tree().create_timer( cooldown ).timeout
	on_cooldown = false
	pass
