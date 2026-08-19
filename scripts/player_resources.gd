class_name PlayerResources
extends Node


signal oxygen_changed(
	current_oxygen: float,
	maximum_oxygen: float
)

signal oxygen_depleted


signal awareness_changed(
	current_awareness: float,
	maximum_awareness: float
)

signal awareness_maxed


@export_category("Oxygen")

@export_range(1.0, 1000.0, 1.0, "or_greater")
var maximum_oxygen: float = 100.0

## Oxygen points lost per second while the player is moving.
@export_range(0.0, 100.0, 0.1, "or_greater")
var drain_per_second: float = 0.2

@export var draining_enabled: bool = true


var current_oxygen: float
var oxygen_has_depleted: bool = false
var player_is_moving: bool = false


@export_category("Monster Awareness")

@export_range(1.0, 1000.0, 1.0, "or_greater")
var maximum_awareness: float = 100.0

## Awareness gained per second.
@export_range(0.0, 100.0, 0.1, "or_greater")
var gain_per_second: float = 0.2

@export var awareness_enabled: bool = true


var current_awareness: float
var awareness_at_max: bool = false


func _ready() -> void:
	current_oxygen = maximum_oxygen
	oxygen_has_depleted = false

	current_awareness = 0.0
	awareness_at_max = false

	_emit_oxygen_changed()
	_emit_awareness_changed()


func _process(delta: float) -> void:
	_process_oxygen(delta)
	_process_awareness(delta)


# ============================================================================
# PLAYER MOVEMENT STATE
# ============================================================================


func set_player_moving(moving: bool) -> void:
	player_is_moving = moving


func is_player_moving() -> bool:
	return player_is_moving


# ============================================================================
# OXYGEN PROCESSING
# ============================================================================


func _process_oxygen(delta: float) -> void:
	if not draining_enabled:
		return

	if oxygen_has_depleted:
		return

	if not player_is_moving:
		return

	var oxygen_to_drain := (
		drain_per_second
		* delta
	)

	drain_oxygen(oxygen_to_drain)


func drain_oxygen(amount: float) -> void:
	if amount <= 0.0:
		return

	if oxygen_has_depleted:
		return

	current_oxygen = clampf(
		current_oxygen - amount,
		0.0,
		maximum_oxygen
	)

	_emit_oxygen_changed()

	if is_zero_approx(current_oxygen):
		_deplete_oxygen()


func refill_oxygen(amount: float) -> void:
	if amount <= 0.0:
		return

	current_oxygen = clampf(
		current_oxygen + amount,
		0.0,
		maximum_oxygen
	)

	if current_oxygen > 0.0:
		oxygen_has_depleted = false

	_emit_oxygen_changed()


func refill_completely() -> void:
	current_oxygen = maximum_oxygen
	oxygen_has_depleted = false

	_emit_oxygen_changed()


func set_oxygen(new_oxygen: float) -> void:
	current_oxygen = clampf(
		new_oxygen,
		0.0,
		maximum_oxygen
	)

	oxygen_has_depleted = is_zero_approx(
		current_oxygen
	)

	_emit_oxygen_changed()

	if oxygen_has_depleted:
		oxygen_depleted.emit()


func reset_oxygen() -> void:
	current_oxygen = maximum_oxygen
	oxygen_has_depleted = false
	draining_enabled = true
	player_is_moving = false

	_emit_oxygen_changed()


func start_draining() -> void:
	draining_enabled = true


func stop_draining() -> void:
	draining_enabled = false


func get_oxygen_ratio() -> float:
	if maximum_oxygen <= 0.0:
		return 0.0

	return clampf(
		current_oxygen / maximum_oxygen,
		0.0,
		1.0
	)


func is_depleted() -> bool:
	return oxygen_has_depleted


func _deplete_oxygen() -> void:
	if oxygen_has_depleted:
		return

	current_oxygen = 0.0
	oxygen_has_depleted = true
	draining_enabled = false

	_emit_oxygen_changed()
	oxygen_depleted.emit()


func _emit_oxygen_changed() -> void:
	oxygen_changed.emit(
		current_oxygen,
		maximum_oxygen
	)


# ============================================================================
# MONSTER AWARENESS PROCESSING
# ============================================================================


func _process_awareness(delta: float) -> void:
	if not awareness_enabled:
		return

	if awareness_at_max:
		return

	var awareness_to_gain := (
		gain_per_second
		* delta
	)

	gain_awareness(awareness_to_gain)


func gain_awareness(amount: float) -> void:
	if amount <= 0.0:
		return

	if awareness_at_max:
		return

	current_awareness = clampf(
		current_awareness + amount,
		0.0,
		maximum_awareness
	)

	_emit_awareness_changed()

	if is_equal_approx(
		current_awareness,
		maximum_awareness
	):
		_max_awareness()


func reduce_awareness(amount: float) -> void:
	if amount <= 0.0:
		return

	current_awareness = clampf(
		current_awareness - amount,
		0.0,
		maximum_awareness
	)

	if current_awareness < maximum_awareness:
		awareness_at_max = false

	_emit_awareness_changed()


func clear_awareness() -> void:
	current_awareness = 0.0
	awareness_at_max = false

	_emit_awareness_changed()


func set_awareness(new_awareness: float) -> void:
	current_awareness = clampf(
		new_awareness,
		0.0,
		maximum_awareness
	)

	awareness_at_max = is_equal_approx(
		current_awareness,
		maximum_awareness
	)

	_emit_awareness_changed()

	if awareness_at_max:
		awareness_maxed.emit()


func reset_awareness() -> void:
	current_awareness = 0.0
	awareness_at_max = false
	awareness_enabled = true

	_emit_awareness_changed()


func start_awareness() -> void:
	awareness_enabled = true


func stop_awareness() -> void:
	awareness_enabled = false


func get_awareness_ratio() -> float:
	if maximum_awareness <= 0.0:
		return 0.0

	return clampf(
		current_awareness / maximum_awareness,
		0.0,
		1.0
	)


func is_awareness_maxed() -> bool:
	return awareness_at_max


func _max_awareness() -> void:
	if awareness_at_max:
		return

	current_awareness = maximum_awareness
	awareness_at_max = true
	awareness_enabled = false

	_emit_awareness_changed()
	awareness_maxed.emit()


func _emit_awareness_changed() -> void:
	awareness_changed.emit(
		current_awareness,
		maximum_awareness
	)
