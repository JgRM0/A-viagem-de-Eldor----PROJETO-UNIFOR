extends CharacterBody2D
class_name player

@export_group("Locomotion")
@export var speed = 200
@export var jump_velocity = -350
@export var run_speed_damping = 0.5

@export_group("Stomping Enemies")
@export var min_stomp_dregree = 35
@export var max_stomp_dregree = 145
@export var stomp_y_velocity = -150

var is_dead = false
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")

@onready var tempoRestante: Timer = $timerGameOver
@onready var labelTempo: Label = $labelTempo

func _physics_process(delta: float) -> void:
	if is_dead:
		return  # Para toda física quando morto

	# Física normal
	if not is_on_floor():
		velocity.y += gravity * delta
		
	if Input.is_action_just_pressed("Jump") and is_on_floor():
		velocity.y = jump_velocity
		
	if Input.is_action_just_pressed("Space") and is_on_floor():
		velocity.y = jump_velocity
		
	if Input.is_action_just_released("Jump") and velocity.y < 0:
		velocity.y *= 0.5
		
	if Input.is_action_just_released("Space") and velocity.y < 0:
		velocity.y *= 0.5
		
	var direction = Input.get_axis("Left", "Right")
	if direction:
		velocity.x = lerp(velocity.x, speed * direction, run_speed_damping * delta)
	else:
		velocity.x = move_toward(velocity.x, 0, speed * delta)
	
	$AnimatedSprite2D.trigger_animation(velocity, direction)
	
	move_and_slide()

func _on_area_2d_area_entered(area: Area2D) -> void:
	if is_dead:
		return

	# Portal
	if area == $"../Portal":
		call_deferred("mudar_de_cena")
		return

	# Colisão com inimigos
	if not (area is Enemy):
		return
	
	var enemy := area as Enemy
	var angle = rad_to_deg(position.angle_to_point(enemy.position))
	
	if angle > min_stomp_dregree and angle < max_stomp_dregree:
		enemy._die()
		velocity.y = stomp_y_velocity
	else:
		_die()

func mudar_de_cena():
	get_tree().change_scene_to_file("res://Cenas/win.tscn")

func _die():
	if is_dead:
		return  # evita executar _die() mais de uma vez

	is_dead = true

	# Para física
	velocity = Vector2.ZERO
	set_physics_process(false)
	set_collision_layer_value(1, false)
	set_collision_layer_value(3, false)
	set_collision_layer_value(4, false)

	# Toca animação de morte
	$AnimatedSprite2D.play("small_death")

	# Conecta o callback uma única vez (Godot 4)
	var death_callable = Callable(self, "_on_death_animation_finished")
	if not $AnimatedSprite2D.is_connected("animation_finished", death_callable):
		$AnimatedSprite2D.animation_finished.connect(death_callable)

func _on_death_animation_finished() -> void:
	get_tree().change_scene_to_file("res://Cenas/gameover.tscn")

func _process(delta):
	if tempoRestante != null and labelTempo != null and tempoRestante.time_left > 0:
		labelTempo.text = "TEMPO: " + str(int(tempoRestante.time_left))
