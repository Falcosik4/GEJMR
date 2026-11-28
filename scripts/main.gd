extends Node3D

const TEST_AUDIO_LIBRARY = preload("uid://c3poo3ancif5n")
@onready var h_slider: HSlider = $Control/HSlider

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	get_tree().create_timer(randi_range(1, 3)).timeout.connect(fart)
	get_tree().create_timer(randi_range(1, 3)).timeout.connect(fart)
	get_tree().create_timer(randi_range(1, 3)).timeout.connect(fart)
	h_slider.value_changed.connect(func(v): AudioManager.set_bus_volume_linear("Master", v))
	AudioManager.audio_library = TEST_AUDIO_LIBRARY
	AudioManager.play_sfx("wow")
	AudioManager.play_bgm("amen", 0.0)
	await get_tree().create_timer(5).timeout
	AudioManager.play_bgm("bm", 5.0)

func fart():
	AudioManager.play_sfx_at_3d("fart", Vector3(randi_range(-5,5), randi_range(-5,5), randi_range(-5,5)))
	get_tree().create_timer(randi_range(1, 3)).timeout.connect(fart)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
