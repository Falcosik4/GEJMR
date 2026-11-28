extends Control

signal back_pressed

@onready var volume_slider: HSlider = %VOLUME
@onready var sfx_slider: HSlider = %SFX
@onready var music_slider: HSlider = %MUSIC

func _ready() -> void:
	add_to_group("settings_panel")

	volume_slider.value = AudioManager.get_bus_volume_linear("Master")
	sfx_slider.value = AudioManager.get_bus_volume_linear("SFX")
	music_slider.value = AudioManager.get_bus_volume_linear("Music")

	volume_slider.value_changed.connect(_on_volume_changed)
	sfx_slider.value_changed.connect(_on_sfx_changed)
	music_slider.value_changed.connect(_on_music_changed)

	hide()

func _on_volume_changed(value: float) -> void:
	AudioManager.set_bus_volume_linear("Master", value)
	AudioManager.save_audio_settings()

func _on_sfx_changed(value: float) -> void:
	AudioManager.set_bus_volume_linear("SFX", value)
	AudioManager.save_audio_settings()

func _on_music_changed(value: float) -> void:
	AudioManager.set_bus_volume_linear("Music", value)
	AudioManager.save_audio_settings()

func _on_back_pressed() -> void:
	hide()
	back_pressed.emit()
