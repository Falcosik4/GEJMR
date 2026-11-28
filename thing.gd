extends Node3D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	get_tree().create_timer(1.0).timeout.connect(func(): AudioManager.play_sfx_at_3d("kick", global_position))

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
