class_name Player extends CharacterBody2D

const DEBUG_JUMP_INDICATOR = preload("uid://1n5lkptfbcul")

#region // signals
signal damage_taken
#endregion

#region /// on ready variables
@onready var sprite: PlayerSprite = $Sprite2D
@onready var attack_sprite: Sprite2D = %AttackSprite2D
@onready var collision_stand: CollisionShape2D = $CollisionStand
@onready var collision_crouch: CollisionShape2D = $CollisionCrouch
@onready var da_stand: CollisionShape2D = %DAStand
@onready var da_crouch: CollisionShape2D = %DACrouch
@onready var one_way_platform_shape_cast: ShapeCast2D = $OneWayPlatformShapeCast
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var attack_area: AttackArea = %AttackArea
@onready var damage_area: DamageArea = %DamageArea
#endregion

#region /// export variables
@export var move_speed : float = 150
@export var max_fall_velocity : float = 600.0
@export var test_all_abilities : bool = false
#endregion


#region /// State Machine Variables
var states : Array[ PlayerState ]
var current_state : PlayerState :
	get : return states.front()
var previous_state : PlayerState :
	get : return states[ 1 ]
#endregion

#region /// player stats
var hp : float = 20 :
	set( value ):
		hp = clampf( value, 0, max_hp )
		Messages.player_health_changed.emit( hp, max_hp )

var max_hp : float = 20 :
	set( value ):
		max_hp = value
		Messages.player_health_changed.emit( hp, max_hp )

var gold : int = 0 :
	set( value ):
		gold = value
		Messages.gold_changed.emit( gold )

var attack_damage : float = 1.0:
	set( value ):
		attack_damage = value
		attack_area.damage = value

var dash : bool = false
var dash_count : int = 0
var double_jump : bool = false
var jump_count : int = 0
var ground_slam : bool = false
var morph_roll : bool = false
var can_interact : bool = false
#endregion

#region /// standard variables
var direction : Vector2 = Vector2.ZERO
var gravity : float = 980
var gravity_mulitplier : float = 1.0
var recoil : Vector2 = Vector2.ZERO
#endregion



func _ready() -> void:
	if get_tree().get_first_node_in_group("Player") != self:
		self.queue_free()
	initialize_states()
	self.call_deferred( "reparent", get_tree().root )
	Messages.player_healed.connect( _on_player_healed )
	Messages.back_to_title_screen.connect( queue_free )
	Messages.input_hint_changed.connect( _on_input_hint_changed )
	damage_area.damage_taken.connect( _on_damage_taken )
	attack_area.damage_dealt.connect( _on_damage_dealt )
	hp = max_hp
	
	SceneManager.load_scene_started.connect( _on_load_scene_started )
	SceneManager.load_scene_finished.connect( _on_load_scene_finished )
	
	if OS.is_debug_build():
		if test_all_abilities:
			dash = true
			double_jump = true
			morph_roll = true
			ground_slam = true
	pass



func _unhandled_input( event: InputEvent ) -> void:
	if event.is_action_released("jump") and velocity.y < 0:
		velocity.y *= 0.5
	if event.is_action_pressed( "action" ):
		Messages.player_interacted.emit( self )
	elif event.is_action_pressed( "pause" ):
		get_tree().paused = true
		var pause_menu : PauseMenu = load( "res://pause_menu/pause_menu.tscn" ).instantiate()
		add_child( pause_menu )
		return
	
	# DEBUG
	if OS.is_debug_build():
		if event is InputEventKey and event.pressed:
			if event.keycode == KEY_MINUS:
				if Input.is_key_pressed( KEY_SHIFT ):
					max_hp -= 10
				else:
					hp -= 2
			elif event.keycode == KEY_EQUAL:
				if Input.is_key_pressed( KEY_SHIFT ):
					max_hp += 10
				else:
					hp += 2
	# end DEBUG
	
	change_state( current_state.handle_input( event ) )
	pass



func _process( _delta: float ) -> void:
	update_direction()
	change_state( current_state.process( _delta ) )
	pass



func _physics_process( _delta: float ) -> void:
	velocity.y += gravity * _delta * gravity_mulitplier
	velocity.y = clampf( velocity.y, -1000.0, max_fall_velocity )
	move_and_slide()
	change_state( current_state.physics_process( _delta ) )
	# Add recoil velocity
	velocity += recoil
	# Reduce recoil velocity
	recoil = recoil.lerp( Vector2.ZERO, 1.0 - exp( _delta * -50 ) )
	pass



func initialize_states() -> void:
	states = []
	
	for c in $States.get_children():
		if c is PlayerState:
			states.append( c )
			c.player = self
		pass
	
	if states.size() == 0:
		return
	
	for state in states:
		state.init()
	
	change_state( current_state )
	current_state.enter()
	$Label.text = current_state.name
	pass



func change_state( new_state : PlayerState ) -> void:
	if new_state == null:
		return
	elif new_state == current_state:
		return
	
	if current_state:
		current_state.exit()
	
	states.push_front( new_state )
	current_state.enter()
	states.resize( 3 )
	$Label.text = current_state.name
	pass



func update_direction() -> void:
	var prev_direction : Vector2 = direction
	
	var x_axis = Input.get_axis("left", "right")
	var y_axis = Input.get_axis("up", "down")
	direction = Vector2(x_axis, y_axis)
	
	if prev_direction.x != direction.x:
		attack_area.flip( direction.x )
		if direction.x < 0:
			#LEFT
			sprite.flip_h = true
			attack_sprite.flip_h = true
			attack_sprite.position.x = -24
		elif direction.x > 0:
			sprite.flip_h = false
			attack_sprite.flip_h = false
			attack_sprite.position.x = 24
	pass



func add_debug_indicator( color : Color = Color.RED ) -> void:
	var d : Node2D = DEBUG_JUMP_INDICATOR.instantiate()
	get_tree().root.add_child( d )
	d.global_position = global_position
	d.modulate = color
	await get_tree().create_timer( 3.0 ).timeout
	d.queue_free()
	pass


func _on_player_healed( amount : float ) -> void:
	hp += amount
	pass


func _on_damage_taken( a : AttackArea ) -> void:
	if current_state == PlayerStateDeath:
		return
	hp -= a.damage
	damage_taken.emit()
	VisualEffects.hit_stop()
	pass


func _on_damage_dealt( dir : Vector2 ) -> void:
	recoil = dir.normalized() * Vector2( 500, 0 ) * -1
	pass



func _on_input_hint_changed( prompt_name : String ) -> void:
	if prompt_name == "interact":
		can_interact = true
	else:
		can_interact = false
	pass


func can_dash() -> bool:
	if dash == false or dash_count > 0:
		return false
	return true


func can_morph() -> bool:
	if morph_roll == false or can_interact == true:
		return false
	return true



func _on_load_scene_started() -> void:
	set_collision_layer_value( 5, false )
	pass



func _on_load_scene_finished() -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame
	set_collision_layer_value( 5, true )
	pass
