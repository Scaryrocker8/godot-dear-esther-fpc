extends SpotLight3D
class_name Flashlight

@export var flashlight_sound: AudioStreamPlayer

func _ready() -> void:
    hide()

func _process(_delta: float) -> void:
    if Input.is_action_just_pressed("flashlight"):
        if !visible:
            show()
        else:
            hide()
            
        flashlight_sound.play()
