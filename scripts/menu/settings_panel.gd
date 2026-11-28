extends Control

## Path for video settings. Audio settings stay in AudioManager's own config.
const VIDEO_SETTINGS_PATH: String = "user://video_settings.cfg"

const DEFAULT_VOLUME: float = 1.0
const DEFAULT_FULLSCREEN: bool = false
const DEFAULT_VSYNC: bool = true
const DEFAULT_MAX_FPS: int = 0

const FPS_OPTIONS: Array[int] = [0, 30, 60, 120, 144]

signal back_pressed

@onready var volume_slider: HSlider = %VOLUME
@onready var sfx_slider: HSlider = %SFX
@onready var music_slider: HSlider = %MUSIC
@onready var fullscreen_check: CheckButton = %FULLSCREEN
@onready var vsync_check: CheckButton = %VSYNC
@onready var fps_option: OptionButton = %FPS_CAP
@onready var reset_button: Button = %RESET

func _ready() -> void:
	add_to_group("overlay_panel")

	_populate_fps_options()
	_load_audio_values()
	_load_video_settings()

	volume_slider.value_changed.connect(_on_volume_changed)
	sfx_slider.value_changed.connect(_on_sfx_changed)
	music_slider.value_changed.connect(_on_music_changed)
	fullscreen_check.toggled.connect(_on_fullscreen_toggled)
	vsync_check.toggled.connect(_on_vsync_toggled)
	fps_option.item_selected.connect(_on_fps_selected)
	reset_button.pressed.connect(_on_reset_pressed)
	visibility_changed.connect(_on_visibility_changed)

	hide()

# --- Audio ---

func _load_audio_values() -> void:
	volume_slider.value = AudioManager.get_bus_volume_linear(AudioManager.master_bus)
	sfx_slider.value = AudioManager.get_bus_volume_linear(AudioManager.sfx_bus)
	music_slider.value = AudioManager.get_bus_volume_linear(AudioManager.bgm_bus)

func _on_volume_changed(value: float) -> void:
	AudioManager.set_bus_volume_linear(AudioManager.master_bus, value)
	AudioManager.save_audio_settings()

func _on_sfx_changed(value: float) -> void:
	AudioManager.set_bus_volume_linear(AudioManager.sfx_bus, value)
	AudioManager.save_audio_settings()

func _on_music_changed(value: float) -> void:
	AudioManager.set_bus_volume_linear(AudioManager.bgm_bus, value)
	AudioManager.save_audio_settings()

# --- Video ---

func _populate_fps_options() -> void:
	fps_option.clear()
	for fps in FPS_OPTIONS:
		fps_option.add_item("Uncapped" if fps == 0 else "%d FPS" % fps)

func _load_video_settings() -> void:
	var config := ConfigFile.new()
	if config.load(VIDEO_SETTINGS_PATH) != OK:
		_reset_video_controls()
		_apply_video_settings()
		return

	fullscreen_check.button_pressed = bool(config.get_value("video", "fullscreen", DEFAULT_FULLSCREEN))
	vsync_check.button_pressed = bool(config.get_value("video", "vsync", DEFAULT_VSYNC))
	_select_fps(int(config.get_value("video", "max_fps", DEFAULT_MAX_FPS)))
	_apply_video_settings()

func _save_video_settings() -> void:
	var config := ConfigFile.new()
	config.set_value("video", "fullscreen", fullscreen_check.button_pressed)
	config.set_value("video", "vsync", vsync_check.button_pressed)
	config.set_value("video", "max_fps", _selected_fps())
	config.save(VIDEO_SETTINGS_PATH)

func _apply_video_settings() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen_check.button_pressed else DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if vsync_check.button_pressed else DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = _selected_fps()

func _select_fps(fps: int) -> void:
	var index := FPS_OPTIONS.find(fps)
	fps_option.select(maxi(index, 0))

func _selected_fps() -> int:
	return FPS_OPTIONS[clampi(fps_option.selected, 0, FPS_OPTIONS.size() - 1)]

func _on_fullscreen_toggled(_pressed: bool) -> void:
	_apply_video_settings()
	_save_video_settings()

func _on_vsync_toggled(_pressed: bool) -> void:
	_apply_video_settings()
	_save_video_settings()

func _on_fps_selected(_index: int) -> void:
	_apply_video_settings()
	_save_video_settings()

# --- Reset / close ---

func _on_visibility_changed() -> void:
	if not visible:
		return
	_load_audio_values()
	_load_video_settings()

func _reset_video_controls() -> void:
	fullscreen_check.button_pressed = DEFAULT_FULLSCREEN
	vsync_check.button_pressed = DEFAULT_VSYNC
	_select_fps(DEFAULT_MAX_FPS)

func _on_reset_pressed() -> void:
	volume_slider.value = DEFAULT_VOLUME
	sfx_slider.value = DEFAULT_VOLUME
	music_slider.value = DEFAULT_VOLUME
	_reset_video_controls()
	_apply_video_settings()
	AudioManager.save_audio_settings()
	_save_video_settings()

func _on_back_pressed() -> void:
	hide()
	back_pressed.emit()
