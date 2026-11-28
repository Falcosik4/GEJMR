# Template notes

This is the ultimate G.E.J.M.R.™ template project for game jams made in Godot.

## Controls

- `Play` in the main menu loads `res://scenes/main.tscn`.
- `Esc` opens/closes the in-game pause menu; it also closes an open settings panel first.
- `F10` opens `res://scenes/audio_test.tscn` from anywhere.
- `AudioManager` is autoloaded and contains no UI.
- `GameManager` auto-adds `res://scenes/pause_menu.tscn`; do not instance it manually in game scenes.
- Sound settings live in `res://scenes/settings_panel.tscn` and are instanced by both menus.
