extends Control

@onready var start_button: Button = $VBoxContainer2/MarginContainer2/VBoxContainer/StartButton
@onready var options_button: Button = $VBoxContainer2/MarginContainer2/VBoxContainer/OptionsButton
@onready var quit_button: Button = $VBoxContainer2/MarginContainer2/VBoxContainer/QuitButton

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
    start_button.button_down.connect(_on_start_button_down)
    quit_button.button_down.connect(_on_quit_button_down)
    start_button.grab_focus()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
    pass

func _on_start_button_down():
    VFX.fadeout()
    await VFX.fadeout_finished
    get_tree().change_scene_to_file("res://game.tscn")

func _on_quit_button_down():
    get_tree().quit()
