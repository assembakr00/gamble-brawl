extends Node2D

@onready var center_text = $UI/CenterText
@onready var karens_husband = $Karens_Husband
@onready var player = $Player

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().paused = true
	center_text.text = "MY WIFE SAID YOU STOLE OUR COIN!\n(Scream or hold SPACE to charge Lv.11 Punch!)"
	center_text.show()
	
	await get_tree().create_timer(2.5).timeout
	get_tree().paused = false
	center_text.hide()

func _process(_delta):
	if Input.is_key_pressed(KEY_R) and get_tree().paused:
		get_tree().paused = false
		get_tree().reload_current_scene()

func on_boss_defeated():
	get_tree().paused = true
	center_text.text = "YOU BEAT KAREN'S HUSBAND!\n\nTO BE CONTINUED...\n(Press R to Play Again)"
	center_text.show()

func on_player_defeated():
	get_tree().paused = true
	center_text.text = "YOU GOT KNOCKED OUT!\n\nPress R to Retry"
	center_text.show()
