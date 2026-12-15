class_name GameFlow
extends RefCounted
## Which scene comes after which. Only scene changes live here, no gameplay (co-op: every player runs the same flow).

const HOME := "res://scenes/home_screen.tscn"
const INTRO := "res://scenes/intro.tscn"
const WORLD := "res://main.tscn"          # the first world

const HOME_VIDEO := "res://assets/video/home.ogv"
const INTRO_VIDEO := "res://assets/video/intro.ogv"

## Web EDIT: Editor Mode (free attribute points). Set by the home screen buttons.
static var editor := false

## How the world should open: "new", "continue", or "" (opened directly from the Godot editor: no saving).
static var start_mode := ""

## Web getSave(): is there a saved game?
static func has_save() -> bool:
	return SaveStore.has(false)

static func go(tree: SceneTree, path: String) -> void:
	if path == WORLD:   # the big one: a loading screen with progress instead of a frozen picture
		LoadingScreen.start(tree, path)
		return
	tree.change_scene_to_file(path)
