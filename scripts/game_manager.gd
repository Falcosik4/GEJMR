extends Node

enum State { MENU, PLAYING, PAUSED }

const MAIN_MENU_SCENE: String = "res://scenes/main_menu.tscn"
const MAIN_GAME_SCENE: String = "res://scenes/main.tscn"
const AUDIO_TEST_SCENE: String = "res://scenes/audio_test.tscn"
const PAUSE_MENU_SCENE: String = "res://scenes/pause_menu.tscn"

signal state_changed(state: State)

var state: State = State.MENU
var pause_menu: CanvasLayer

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	pause_menu = load(PAUSE_MENU_SCENE).instantiate() as CanvasLayer
	pause_menu.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(pause_menu)
	pause_menu.hide()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F10:
		open_audio_test()
		get_viewport().set_input_as_handled()
		return

	if event.is_action_pressed("ui_cancel"):
		if _hide_visible_settings_panel():
			get_viewport().set_input_as_handled()
			return
		if state == State.PLAYING:
			pause_game()
			get_viewport().set_input_as_handled()
		elif state == State.PAUSED:
			resume_game()
			get_viewport().set_input_as_handled()

func start_game(scene_path: String = MAIN_GAME_SCENE) -> void:
	_prepare_scene_change()
	_set_state(State.PLAYING)
	get_tree().change_scene_to_file(scene_path)

func back_to_menu() -> void:
	_prepare_scene_change()
	_set_state(State.MENU)
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)

func restart_game() -> void:
	var current := get_tree().current_scene
	if not current or current.scene_file_path.is_empty():
		push_warning("Cannot restart: no current scene path.")
		return
	start_game(current.scene_file_path)

func open_audio_test() -> void:
	start_game(AUDIO_TEST_SCENE)

func pause_game() -> void:
	if state != State.PLAYING:
		return
	get_tree().paused = true
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	pause_menu.show()
	_set_state(State.PAUSED)

func resume_game() -> void:
	if state != State.PAUSED:
		return
	_hide_all_settings_panels()
	pause_menu.hide()
	get_tree().paused = false
	_set_state(State.PLAYING)

func quit_game() -> void:
	get_tree().quit()

func get_state() -> State:
	return state

func _prepare_scene_change() -> void:
	get_tree().paused = false
	if pause_menu:
		pause_menu.hide()
	_hide_all_settings_panels()

func _hide_visible_settings_panel() -> bool:
	for panel in get_tree().get_nodes_in_group("settings_panel"):
		if panel is Control and panel.visible:
			panel.hide()
			return true
	return false

func _hide_all_settings_panels() -> void:
	for panel in get_tree().get_nodes_in_group("settings_panel"):
		if panel is Control:
			panel.hide()

func _set_state(next: State) -> void:
	state = next
	state_changed.emit(state)
