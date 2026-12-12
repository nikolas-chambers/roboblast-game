extends Node

var left_pad: Control
var right_pad: Control
var move_axis := Vector2.ZERO
var look_axis := Vector2.ZERO
var actions_held: Dictionary = {}

func _ready() -> void:
	if not OS.has_feature("mobile"):
		return
	await get_tree().process_frame
	_build_controls()

func _build_controls() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	left_pad = StickPad.new(false)
	right_pad = StickPad.new(true)
	layer.add_child(left_pad)
	layer.add_child(right_pad)
	var pad := ButtonPad.new()
	layer.add_child(pad)

func _physics_process(_delta: float) -> void:
	if not OS.has_feature("mobile"):
		return
	var axis: Vector2 = left_pad.get("axis") if left_pad != null else Vector2.ZERO
	SetAction(&"move_up", axis.y > 0.2)
	SetAction(&"move_down", axis.y < -0.2)
	SetAction(&"move_right", axis.x > 0.2)
	SetAction(&"move_left", axis.x < -0.2)
	var look: Vector2 = right_pad.get("axis") if right_pad != null else Vector2.ZERO
	if look.length() > 0.02:
		var event := InputEventMouseMotion.new()
		event.relative = Vector2(look.x * 5.0, look.y * 5.0)
		Input.parse_input_event(event)

func SetAction(action: StringName, pressed: bool) -> void:
	if pressed and not actions_held.get(action, false):
		Input.action_press(action)
	elif not pressed and actions_held.get(action, false):
		Input.action_release(action)
	actions_held[action] = pressed

class StickPad extends Control:
	var origin := Vector2.ZERO
	var active := false
	var axis := Vector2.ZERO
	var is_look := false

	func _init(look: bool) -> void:
		is_look = look

	func _ready() -> void:
		if is_look:
			anchor_left = 0.55
			anchor_right = 1.0
			anchor_top = 0.0
			anchor_bottom = 0.45
		else:
			anchor_left = 0.0
			anchor_right = 0.45
			anchor_top = 0.0
			anchor_bottom = 1.0
		offset_left = 0.0
		offset_top = 0.0
		offset_right = 0.0
		offset_bottom = 0.0
		mouse_filter = Control.MOUSE_FILTER_STOP

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventScreenTouch:
			if event.pressed and not active:
				origin = event.position
				active = true
			elif not event.pressed and active:
				active = false
				axis = Vector2.ZERO
				queue_redraw()
			accept_event()
		elif event is InputEventScreenDrag and active:
			var delta: Vector2 = event.position - origin
			axis = Vector2(delta.x, -delta.y).limit_length(80.0) / 80.0
			queue_redraw()
			accept_event()

	func _draw() -> void:
		var s: Vector2 = get_size()
		var center: Vector2 = origin if active else Vector2(s.x * 0.5, s.y * (0.7 if not is_look else 0.5))
		draw_circle(center, 76.0, Color(1, 1, 1, 0.14))
		draw_arc(center, 76.0, 0.0, TAU, 32, Color(1, 1, 1, 0.4), 3.0)
		draw_circle(center + axis * 66.0, 26.0, Color(1, 0.7, 0.3, 0.7))

class ButtonPad extends Control:
	var buttons: Array = []

	func _ready() -> void:
		anchor_left = 0.62
		anchor_top = 0.48
		anchor_right = 1.0
		anchor_bottom = 1.0
		offset_left = 0.0
		offset_top = 0.0
		offset_right = 0.0
		offset_bottom = 0.0
		mouse_filter = Control.MOUSE_FILTER_STOP
		buttons = [
			{"action": &"attack", "label": "FIRE", "x": 0.62, "y": 0.68},
			{"action": &"aim", "label": "AIM", "x": 0.26, "y": 0.68},
			{"action": &"jump", "label": "JUMP", "x": 0.26, "y": 0.26},
			{"action": &"swap_weapons", "label": "SWAP", "x": 0.62, "y": 0.26}
		]

	func _center(b: Dictionary) -> Vector2:
		var s: Vector2 = get_size()
		return Vector2(s.x * float(b["x"]), s.y * float(b["y"]))

	func _gui_input(event: InputEvent) -> void:
		if not event is InputEventScreenTouch:
			return
		for b in buttons:
			if _center(b).distance_to(event.position) <= 52.0:
				if event.pressed:
					Input.action_press(b["action"])
				else:
					Input.action_release(b["action"])
				accept_event()
				return

	func _draw() -> void:
		for b in buttons:
			var center: Vector2 = _center(b)
			draw_circle(center, 52.0, Color(0.2, 0.5, 0.9, 0.35))
			draw_arc(center, 52.0, 0.0, TAU, 32, Color(1, 1, 1, 0.6), 3.0)
