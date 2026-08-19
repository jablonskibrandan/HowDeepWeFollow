class_name ClickMovePlayer
extends CharacterBody2D


@export_category("Movement")

@export var move_speed: float = 250.0
@export var stopping_distance: float = 4.0


@export_category("References")

@export var click_marker: Node2D
@export var player_resources: PlayerResources


var target_position: Vector2
var is_moving: bool = false


func _ready() -> void:
	target_position = global_position

	if click_marker != null:
		click_marker.visible = false

	_set_moving(false)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if (
			event.button_index == MOUSE_BUTTON_LEFT
			and event.pressed
		):
			_set_target_position(
				get_global_mouse_position()
			)


func _physics_process(_delta: float) -> void:
	if not is_moving:
		velocity = Vector2.ZERO
		return

	var distance_to_target := (
		global_position.distance_to(target_position)
	)

	if distance_to_target <= stopping_distance:
		_finish_movement()
		return

	var direction := global_position.direction_to(
		target_position
	)

	velocity = direction * move_speed

	move_and_slide()

	_check_for_blocked_movement()


func _set_target_position(
	new_target_position: Vector2
) -> void:
	target_position = new_target_position

	_set_moving(true)

	if click_marker != null:
		click_marker.global_position = target_position
		click_marker.visible = true


func _finish_movement() -> void:
	velocity = Vector2.ZERO

	_set_moving(false)

	if click_marker != null:
		click_marker.visible = false


func _check_for_blocked_movement() -> void:
	if get_slide_collision_count() == 0:
		return

	var actual_movement := get_position_delta()

	if actual_movement.length() < 0.1:
		_finish_movement()


func _set_moving(moving: bool) -> void:
	is_moving = moving

	if player_resources != null:
		player_resources.set_player_moving(
			moving
		)
