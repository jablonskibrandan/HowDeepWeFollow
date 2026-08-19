class_name PlayerResourcesHUD
extends CanvasLayer


@export_category("Resources")

@export var player_resources: PlayerResources


@export_category("Oxygen")

@export var oxygen_bar: ProgressBar
@export var oxygen_label: Label


@export_category("Monster Awareness")

@export var awareness_bar: ProgressBar
@export var awareness_label: Label


func _ready() -> void:
	if player_resources == null:
		push_error(
			"PlayerResourcesHUD: Player Resources has not been assigned."
		)
		return

	if oxygen_bar == null:
		push_error(
			"PlayerResourcesHUD: Oxygen Bar has not been assigned."
		)
		return

	if awareness_bar == null:
		push_error(
			"PlayerResourcesHUD: Awareness Bar has not been assigned."
		)
		return

	player_resources.oxygen_changed.connect(
		_on_oxygen_changed
	)

	player_resources.awareness_changed.connect(
		_on_awareness_changed
	)

	_update_oxygen(
		player_resources.current_oxygen,
		player_resources.maximum_oxygen
	)

	_update_awareness(
		player_resources.current_awareness,
		player_resources.maximum_awareness
	)


func _on_oxygen_changed(
	current_oxygen: float,
	maximum_oxygen: float
) -> void:
	_update_oxygen(
		current_oxygen,
		maximum_oxygen
	)


func _on_awareness_changed(
	current_awareness: float,
	maximum_awareness: float
) -> void:
	_update_awareness(
		current_awareness,
		maximum_awareness
	)


func _update_oxygen(
	current_oxygen: float,
	maximum_oxygen: float
) -> void:
	oxygen_bar.max_value = maximum_oxygen
	oxygen_bar.value = current_oxygen

	if oxygen_label != null:
		oxygen_label.text = "OXYGEN"


func _update_awareness(
	current_awareness: float,
	maximum_awareness: float
) -> void:
	awareness_bar.max_value = maximum_awareness
	awareness_bar.value = current_awareness

	if awareness_label != null:
		awareness_label.text = "MONSTER AWARENESS"
