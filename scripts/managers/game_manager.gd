extends Node

## High-level game-flow states.
enum State {
	MENU, ## No gameplay scene is active.
	PLAYING, ## A gameplay scene is active and the scene tree is running.
	PAUSED, ## Gameplay is paused and the shared pause menu is visible.
}

## Scene loaded by [code]back_to_menu()[/code].
const MAIN_MENU_SCENE: String = "res://scenes/main_menu.tscn"
## Default scene loaded by [code]start_game()[/code].
const MAIN_GAME_SCENE: String = "res://scenes/main.tscn"
## Scene loaded by [code]open_audio_test()[/code] or [code]F10[/code].
const AUDIO_TEST_SCENE: String = "res://scenes/audio_test.tscn"
## Scene instanced once and reused as the shared pause menu.
const PAUSE_MENU_SCENE: String = "res://scenes/pause_menu.tscn"

## Emitted after [code]state[/code] changes.
signal state_changed(state: State)

## Current state. Read it with [code]get_state()[/code] from other scripts.
var state: State = State.MENU
## The shared pause menu instance. Do not instance [code]pause_menu.tscn[/code] in game scenes.
var pause_menu: CanvasLayer
var _mouse_mode_before_pause: int = Input.MOUSE_MODE_VISIBLE

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	pause_menu = load(PAUSE_MENU_SCENE).instantiate() as CanvasLayer
	pause_menu.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(pause_menu)
	pause_menu.hide()

func _unhandled_input(event: InputEvent) -> void:
	if OS.is_debug_build():
		if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F10:
			open_audio_test()
			get_viewport().set_input_as_handled()
			return

	if event.is_action_pressed("ui_cancel"):
		if _hide_visible_overlay():
			get_viewport().set_input_as_handled()
			return
		if state == State.PLAYING:
			pause_game()
			get_viewport().set_input_as_handled()
		elif state == State.PAUSED:
			resume_game()
			get_viewport().set_input_as_handled()

## Starts the game by loading [code]scene_path[/code].
##
## Unpauses the tree, hides the pause menu and any overlay panels, changes
## state to [code]State.PLAYING[/code], then changes the current scene.
## Defaults to [code]MAIN_GAME_SCENE[/code].
func start_game(scene_path: String = MAIN_GAME_SCENE) -> void:
	_prepare_scene_change()
	_set_state(State.PLAYING)
	get_tree().change_scene_to_file(scene_path)

## Returns to [code]MAIN_MENU_SCENE[/code] and sets the state to [code]State.MENU[/code].
func back_to_menu() -> void:
	_prepare_scene_change()
	_set_state(State.MENU)
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)

## Reloads the current scene from its path to restart gameplay.
##
## Does nothing and prints a warning if the current scene has no file path.
func restart_game() -> void:
	var current := get_tree().current_scene
	if not current or current.scene_file_path.is_empty():
		push_warning("Cannot restart: no current scene path.")
		return
	start_game(current.scene_file_path)

## Opens [code]AUDIO_TEST_SCENE[/code] through [code]start_game()[/code].
func open_audio_test() -> void:
	start_game(AUDIO_TEST_SCENE)

## Pauses the tree, reveals the mouse cursor, and shows the shared pause menu.
##
## Only works from [code]State.PLAYING[/code].
func pause_game() -> void:
	if state != State.PLAYING:
		return
	get_tree().paused = true
	_mouse_mode_before_pause = Input.get_mouse_mode()
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	pause_menu.show()
	_set_state(State.PAUSED)

## Hides overlay panels and the pause menu, then unpauses the tree.
##
## Only works from [code]State.PAUSED[/code].
func resume_game() -> void:
	if state != State.PAUSED:
		return
	_hide_all_overlays()
	pause_menu.hide()
	get_tree().paused = false
	Input.set_mouse_mode(_mouse_mode_before_pause)
	_set_state(State.PLAYING)

## Quits the game.
func quit_game() -> void:
	get_tree().quit()

## Returns the current [code]State[/code].
func get_state() -> State:
	return state

func _prepare_scene_change() -> void:
	get_tree().paused = false
	if pause_menu:
		pause_menu.hide()
	_hide_all_overlays()

func _hide_visible_overlay() -> bool:
	for panel in get_tree().get_nodes_in_group("overlay_panel"):
		if panel is Control and panel.visible:
			panel.hide()
			return true
	return false

func _hide_all_overlays() -> void:
	for panel in get_tree().get_nodes_in_group("overlay_panel"):
		if panel is Control:
			panel.hide()

func _set_state(next: State) -> void:
	state = next
	state_changed.emit(state)
