extends SceneTree
# Renders r/fourwd's community art into docs/brand/ from the game's own pieces
# (the striped Cobalt & Sun backdrop, the racer from scripts/car_look.gd, a
# TrackDiagram, the FOURWD title):
#   icon.png    500 x 500, the racer pivoting (axles opposed), everything inside
#               the circle Reddit crops an icon to
#   banner.png  1920 x 384, title + a circuit + the racer, kept to the middle
#               1300 px (phones crop the sides)
#   banner_mobile.png  1600 x 480 (10:3), the same pieces for the app's taller
#               header: the title and tag on the left, the circuit and racer on
#               the right
# Each is drawn at 2x in its own SubViewport and scaled down (Lanczos), which
# smooths the polygon edges the Compatibility renderer leaves hard.
#
# It needs a real window, so run it on its own invisible desktop (PowerShell):
#   .\tests\run_offscreen.ps1 -CommandLine '"<godot.exe>" --path "<project>" --log-file "<log>" -s tools/brand_art.gd'
# This folder is .gdignore'd: never imported or exported.

const SS := 2   # supersampling

var _out: String


func _initialize() -> void:
	_out = ProjectSettings.globalize_path("res://docs/brand")
	DirAccess.make_dir_recursive_absolute(_out)
	_run.call_deferred()


func _run() -> void:
	# The autoloads' own layers (the mute button, the curtain) sit in the root
	# window, not in these viewports; nothing to hide.
	await _render("icon", Vector2i(500, 500), _icon)
	await _render("banner", Vector2i(1920, 384), _banner)
	await _render("banner_mobile", Vector2i(1600, 480), _banner_mobile)
	quit()


func _render(name: String, size: Vector2i, build: Callable) -> void:
	var vp := SubViewport.new()
	vp.size = size * SS
	vp.size_2d_override = size
	vp.size_2d_override_stretch = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var screen := Control.new()
	screen.size = Vector2(size)
	vp.add_child(screen)
	HudStyle.add_backdrop(screen)
	build.call(screen)
	for i in 8:
		await process_frame
	await RenderingServer.frame_post_draw
	var img := vp.get_texture().get_image()
	img.resize(size.x, size.y, Image.INTERPOLATE_LANCZOS)
	img.convert(Image.FORMAT_RGB8)
	var path := "%s/%s.png" % [_out, name]
	img.save_png(path)
	print("saved %s (%d x %d, %d KB)" % [path, size.x, size.y, FileAccess.get_file_as_bytes(path).size() / 1024])
	vp.queue_free()


## The racer as drawn in a race, `scale` times its size, wheels turned.
func _car(parent: Node, at: Vector2, scale: float, angle_deg: float, front: float, rear: float) -> Node2D:
	var look: Node2D = load("res://scripts/car_look.gd").new()
	look.position = at
	look.scale = Vector2.ONE * scale
	look.rotation = deg_to_rad(angle_deg)
	look.front_steer = front
	look.rear_steer = rear
	parent.add_child(look)
	return look


func _icon(screen: Control) -> void:
	# A soft gold light behind the car, then the car pivoting: front wheels one
	# way, rear the other (the game's idea in one picture).
	var glow := TextureRect.new()
	glow.texture = HudStyle.glow()
	glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	glow.size = Vector2(420, 420)
	glow.position = Vector2(40, 40)
	glow.modulate = Color(root.get_node("Palette").GOLD, 0.35)
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	glow.material = add
	screen.add_child(glow)
	_car(screen, Vector2(250, 262), 5.0, -28.0, deg_to_rad(-30.0), deg_to_rad(30.0))


func _banner(screen: Control) -> void:
	var game := root.get_node("Game")
	# A circuit on the left of the middle.
	var map: Control = load("res://scripts/track_diagram.gd").new()
	map.track = game.get_level(3)["track"]
	map.position = Vector2(318, 78)
	map.size = Vector2(330, 228)
	screen.add_child(map)

	# The title and the strap line in the middle.
	var title := Label.new()
	title.text = "FOURWD"
	title.add_theme_font_size_override("font_size", 132)
	HudStyle.style_title(title)
	title.add_theme_constant_override("shadow_offset_y", 8)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.position = Vector2(660, 52)
	title.size = Vector2(600, 170)
	screen.add_child(title)
	var tag := HudStyle.tag("A NEW CIRCUIT EVERY DAY", root.get_node("Palette").GOLD, 30)
	var row := CenterContainer.new()
	row.position = Vector2(660, 236)
	row.size = Vector2(600, 70)
	row.add_child(tag)
	screen.add_child(row)

	# The racer on the right, crabbing (both axles turned the same way).
	_car(screen, Vector2(1468, 192), 3.6, 32.0, deg_to_rad(24.0), deg_to_rad(24.0))


func _banner_mobile(screen: Control) -> void:
	var game := root.get_node("Game")
	var title := Label.new()
	title.text = "FOURWD"
	title.add_theme_font_size_override("font_size", 150)
	HudStyle.style_title(title)
	title.add_theme_constant_override("shadow_offset_y", 9)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.position = Vector2(130, 92)
	title.size = Vector2(660, 196)
	screen.add_child(title)
	var tag := HudStyle.tag("A NEW CIRCUIT EVERY DAY", root.get_node("Palette").GOLD, 34)
	var row := CenterContainer.new()
	row.position = Vector2(130, 292)
	row.size = Vector2(660, 80)
	row.add_child(tag)
	screen.add_child(row)

	var map: Control = load("res://scripts/track_diagram.gd").new()
	map.track = game.get_level(3)["track"]
	map.position = Vector2(840, 128)
	map.size = Vector2(330, 228)
	screen.add_child(map)
	_car(screen, Vector2(1330, 240), 3.9, 32.0, deg_to_rad(24.0), deg_to_rad(24.0))
