extends Control
class_name Pause

@export_group("Pause Nodes")
@export var pause_control: Control
@export var title: Label
@export var pause_player: AudioStreamPlayer
@export var pause_sounds: Array[AudioStreamWAV]

var paused: bool

func _ready() -> void:
	_initialize()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if !get_tree().paused:
			_pause()
		else:
			_resume()

#region Pause Functions

func _initialize() -> void:
	title.text = ProjectSettings.get_setting("application/config/name")
	_resume()

func _pause() -> void:
	paused = true
	pause_control.show()
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	
func _resume() -> void:
	paused = false
	pause_control.hide()
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

#endregion

#region Pause Callbacks

func _on_resume_game_pressed() -> void:
	_resume()

func _on_quit_pressed() -> void:
	get_tree().quit()

func _on_mouse_entered() -> void:
	pause_player.stream = pause_sounds[0]
	pause_player.play()

func _on_pressed() -> void:
	pause_player.stream = pause_sounds[1]
	pause_player.play()

#endregion
