extends CharacterBody2D

const SPEED = 110.0
const JUMP_VELOCITY = -240.0
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")

var hp = 100
var scream_charge = 0.0
var mic_bus_index = -1

@onready var sprite = $Sprite2D
@onready var punch_box = $PunchBox
@onready var punch_offset_x = abs($PunchBox.position.x)
@onready var hp_bar = get_tree().current_scene.get_node_or_null("UI/PlayerHP")
@onready var scream_bar = get_tree().current_scene.get_node_or_null("UI/ScreamBar")

func _ready():
	add_to_group("player")
	mic_bus_index = AudioServer.get_bus_index("Mic")
	if hp_bar:
		hp_bar.max_value = 100
		hp_bar.value = hp
	if scream_bar:
		scream_bar.max_value = 11

func _physics_process(delta):
	if not is_on_floor():
		velocity.y += gravity * delta

	if (Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)) and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var dir = 0.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		dir -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		dir += 1.0

	if dir != 0:
		velocity.x = dir * SPEED
		sprite.flip_h = dir < 0
		punch_box.position.x = -punch_offset_x if dir < 0 else punch_offset_x
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)

	move_and_slide()
	handle_scream(delta)

func handle_scream(delta):
	var mic_loudness = 0.0
	if mic_bus_index != -1:
		var db = AudioServer.get_bus_peak_volume_left_db(mic_bus_index, 0)
		mic_loudness = clamp(db_to_linear(db) * 8.0, 0.0, 1.0)
	
	if mic_loudness > 0.25 or Input.is_key_pressed(KEY_SPACE):
		scream_charge = min(scream_charge + delta * 5.5, 11.0)
		if scream_charge >= 11.0:
			sprite.modulate = Color.CYAN
	if scream_bar:
		scream_bar.value = scream_charge

func _input(event):
	if (event is InputEventKey and event.pressed and not event.echo and (event.keycode == KEY_J or event.keycode == KEY_Z)) \
	or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		punch()

func punch():
	var is_lv11 = scream_charge >= 11.0
	var damage = 15
	var knockback = 250.0
	var fist_color = Color.WHITE
	
	if is_lv11:
		damage = 75
		knockback = 700.0
		fist_color = Color.CYAN
		scream_charge = 0.0
		if scream_bar:
			scream_bar.value = 0
		sprite.modulate = Color.WHITE
	elif randf() < 0.25:
		damage = 40
		fist_color = Color.GOLD

	
	var push_dir = -1.0 if sprite.flip_h else 1.0
	var fist = ColorRect.new()
	fist.size = Vector2(12, 8) if is_lv11 else Vector2(8, 6)
	fist.position = Vector2(push_dir * 8, -4)
	fist.color = fist_color
	add_child(fist)
	
	
	sprite.position.x = push_dir * 5.0

	
	for body in punch_box.get_overlapping_bodies():
		if body.has_method("take_damage") and body != self:
			body.take_damage(damage, push_dir * knockback)

	
	await get_tree().create_timer(0.12).timeout
	sprite.position.x = 0.0
	if is_instance_valid(fist):
		fist.queue_free()


func take_damage(amount: int, knockback_x: float):
	hp -= amount
	if hp_bar:
		hp_bar.value = hp
	velocity.x = knockback_x
	velocity.y = -150
	sprite.modulate = Color.RED
	await get_tree().create_timer(0.12).timeout
	sprite.modulate = Color.CYAN if scream_charge >= 11.0 else Color.WHITE
	
	if hp <= 0 and get_tree().current_scene.has_method("on_player_defeated"):
		get_tree().current_scene.on_player_defeated()
