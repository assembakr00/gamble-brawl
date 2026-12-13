extends CharacterBody2D

const SPEED = 160.0
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var hp = 150
var can_attack = true
var is_lunging = false

@onready var sprite = $Sprite2D
@onready var hp_bar = get_tree().current_scene.get_node_or_null("UI/BossHP")
@onready var player = get_tree().get_first_node_in_group("player")

func _ready():
	if hp_bar:
		hp_bar.max_value = 150
		hp_bar.value = hp

func _physics_process(delta):
	if not is_on_floor():
		velocity.y += gravity * delta

	if not player:
		return

	var dist_x = player.global_position.x - global_position.x
	var dir = sign(dist_x)

	if not is_lunging:
		if abs(dist_x) > 70:
			velocity.x = dir * SPEED
		else:
			velocity.x = move_toward(velocity.x, 0, SPEED)
			if can_attack:
				lunge(dir)

		if dir != 0:
			sprite.flip_h = dir < 0

	move_and_slide()

func lunge(dir: float):
	can_attack = false
	is_lunging = true
	velocity.x = 0
	sprite.modulate = Color.YELLOW
	await get_tree().create_timer(0.35).timeout
	
	sprite.modulate = Color.WHITE
	velocity.x = dir * 450.0
	
	await get_tree().create_timer(0.15).timeout
	if player and global_position.distance_to(player.global_position) < 95:
		player.take_damage(15, dir * 300.0)
		
	is_lunging = false
	await get_tree().create_timer(1.1).timeout
	can_attack = true

func take_damage(amount: int, knockback_x: float):
	hp -= amount
	if hp_bar:
		hp_bar.value = hp
	velocity.x = knockback_x
	velocity.y = -180
	sprite.modulate = Color.RED
	await get_tree().create_timer(0.12).timeout
	sprite.modulate = Color.WHITE
	
	if hp <= 0:
		if get_tree().current_scene.has_method("on_boss_defeated"):
			get_tree().current_scene.on_boss_defeated()
		queue_free()
