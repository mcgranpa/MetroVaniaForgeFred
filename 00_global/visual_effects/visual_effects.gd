#VisualEffects
extends Node

const DUST_EFFECT = preload("uid://bdeirhy1k01kf")
const HIT_PARTICLES = preload("uid://be5fcekbi4y84")

signal camera_shook( strength : float )



# Spawn all particles on load to prevent stutter in-game
func _ready() -> void:
	var init_settings : HitParticleSettings = HitParticleSettings.new()
	hit_particles( Vector2( -100, -100 ), Vector2.LEFT, init_settings )
	SceneManager.scene_entered.connect( _on_scene_entered )
	pass



func _on_scene_entered( _uid : String) -> void:
	for c in get_children():
		c.queue_free()
	pass


# Create dust effects
# Create new instance of a dust effect
func _create_dust_effect( pos : Vector2 ) -> DustEffect:
	var dust : DustEffect = DUST_EFFECT.instantiate()
	add_child( dust )
	dust.global_position = pos
	return dust


# Create Jump Dust
func jump_dust( pos : Vector2 ) -> void:
	var dust: DustEffect = _create_dust_effect( pos )
	dust.start( DustEffect.TYPE.JUMP )
	pass

# Create Land Dust
func land_dust( pos : Vector2 ) -> void:
	var dust: DustEffect = _create_dust_effect( pos )
	dust.start( DustEffect.TYPE.LAND )
	pass

# Hit Dust
func hit_dust( pos : Vector2 ) -> void:
	var dust: DustEffect = _create_dust_effect( pos )
	dust.start( DustEffect.TYPE.HIT )
	pass


func hit_particles( pos : Vector2, dir : Vector2, settings : HitParticleSettings ) -> void:
	var p : HitParticles = HIT_PARTICLES.instantiate()
	add_child( p )
	p.global_position = pos
	p.start( dir, settings )
	pass


func camera_shake( strength : float = 1.0 ) -> void:
	camera_shook.emit( strength )
	pass


func hit_stop( duration : float = 0.1 ) -> void:
	Engine.time_scale = 0.05
	await get_tree().create_timer( duration, true, false, true ).timeout
	Engine.time_scale = 1.0
	pass
