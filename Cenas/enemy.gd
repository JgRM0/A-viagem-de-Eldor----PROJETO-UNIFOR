extends Area2D
class_name Enemy

var h_speed = 100
var direction = -1   # -1 = esquerda, 1 = direita

@onready var ray_ground: RayCast2D = $RayCast2D
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D

const MIN_WALL_CHECK = 8.0

func _process(delta: float) -> void:
	# movimento horizontal
	position.x += h_speed * direction * delta

	# se não tem chão, cai (ray_ground deve apontar pra baixo)
	if not ray_ground.is_colliding():
		position.y += h_speed * delta

	# checa parede à frente com ray físico
	var ray_len = max(MIN_WALL_CHECK, h_speed * delta + 2)
	var from = global_position
	var to = from + Vector2(direction * ray_len, 0)
	var space_state = get_world_2d().direct_space_state

	var params = PhysicsRayQueryParameters2D.create(from, to)
	params.exclude = [self]  # ignora o próprio inimigo

	var hit = space_state.intersect_ray(params)

	if hit:
		# inverte direção ao colidir
		direction *= -1

	# ajusta sprite de acordo com a direção (frame padrão olha pra direita)
	animated_sprite_2d.flip_h = direction < 0


func _die():
	h_speed = 0
	animated_sprite_2d.play("death")
	
func _die_from_hit():
	h_speed = 0
	rotation_degrees = 180
	
	set_collision_layer_value(3, false)
	set_collision_layer_value(1, false)
	
	var die_tween = get_tree().create_tween()
	die_tween.tween_property(self, "position", position + Vector2(0, -40), 0.4)
	die_tween.chain().tween_property(self, "position", position + Vector2(0, 300), 2)
