class_name QuoteIntro
extends Control


@export_category("Audio")

## AudioStreamPlayer containing the water ambience.
@export var water_music: AudioStreamPlayer

## Final volume of the water ambience after fading in.
@export_range(-80.0, 0.0, 1.0)
var water_music_target_volume_db: float = -8.0

## How long the water ambience takes to fade in.
@export_range(0.1, 10.0, 0.1)
var water_music_fade_in_duration: float = 3.0

## How long the water ambience takes to fade out.
@export_range(0.1, 10.0, 0.1)
var water_music_fade_out_duration: float = 3.5


@export_category("Timing")

## Time between each quote line appearing.
@export_range(0.0, 5.0, 0.1)
var line_delay: float = 1.0

## How long the main reveal portion of each line takes.
@export_range(0.1, 5.0, 0.1)
var line_fade_duration: float = 1.25

## How long the initial dark emergence takes.
@export_range(0.1, 5.0, 0.1)
var dark_emergence_duration: float = 0.55

## Pause before the attribution appears.
@export_range(0.0, 5.0, 0.1)
var attribution_delay: float = 0.9

## How long the water/sand atmosphere takes to emerge.
@export_range(0.1, 10.0, 0.1)
var atmosphere_fade_duration: float = 3.0


@export_category("Atmosphere")

## Maximum opacity of the cool water overlay.
@export_range(0.0, 0.8, 0.01)
var water_strength: float = 0.22

## Maximum opacity of the warm sand overlay.
@export_range(0.0, 0.8, 0.01)
var sand_strength: float = 0.16

## Small amount of vertical movement when a line appears.
@export_range(0.0, 40.0, 1.0)
var line_drift_distance: float = 10.0


@export_category("Text Ripple")

## Ripple strength when each line first appears.
## Keep this low. Around 0.008 to 0.012 works well.
@export_range(0.0, 0.05, 0.001)
var starting_ripple_amount: float = 0.010


@export_category("Optional Exit")

## If enabled, the quote fades away after the attribution.
@export var auto_fade_out: bool = false

## How long the completed quote remains visible.
@export_range(0.0, 10.0, 0.1)
var hold_after_attribution: float = 3.0

## How long the text and atmosphere take to fade away.
@export_range(0.1, 10.0, 0.1)
var fade_out_duration: float = 2.5

## Optional scene to load after everything fades out.
@export_file("*.tscn")
var next_scene_path: String = ""


@onready var water_tint: ColorRect = $WaterTint
@onready var sand_tint: ColorRect = $SandTint

@onready var line_1: Label = (
	$Center/QuoteGroup/Line1
)

@onready var line_2: Label = (
	$Center/QuoteGroup/Line2
)

@onready var line_3: Label = (
	$Center/QuoteGroup/Line3
)

@onready var line_4: Label = (
	$Center/QuoteGroup/Line4
)

@onready var attribution: Label = (
	$Center/QuoteGroup/Attribution
)


var quote_lines: Array[Label] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	quote_lines = [
		line_1,
		line_2,
		line_3,
		line_4
	]

	# Start all text invisible.
	for line in quote_lines:
		line.modulate.a = 0.0

	attribution.modulate.a = 0.0

	# Start environmental overlays invisible.
	water_tint.modulate.a = 0.0
	sand_tint.modulate.a = 0.0

	# Start water ambience completely silent.
	if water_music != null:
		water_music.stop()

		water_music.volume_db = -80.0

		water_music.play()

	_play_intro()


# ============================================================
# INTRO SEQUENCE
# ============================================================


func _play_intro() -> void:
	# Atmosphere and audio begin together.
	_start_atmosphere()
	_fade_in_water_music()

	# Reveal each line individually.
	for line in quote_lines:
		await _reveal_line(
			line
		)

		await get_tree().create_timer(
			line_delay,
			true,
			false,
			true
		).timeout

	# Attribution gets its own pause.
	await get_tree().create_timer(
		attribution_delay,
		true,
		false,
		true
	).timeout

	await _reveal_attribution()

	# Optional automatic ending.
	if auto_fade_out:
		await get_tree().create_timer(
			hold_after_attribution,
			true,
			false,
			true
		).timeout

		await _fade_everything_out()

		if not next_scene_path.is_empty():
			get_tree().change_scene_to_file(
				next_scene_path
			)


# ============================================================
# WATER AUDIO
# ============================================================


func _fade_in_water_music() -> void:
	if water_music == null:
		return

	var tween := create_tween()

	tween.set_pause_mode(
		Tween.TWEEN_PAUSE_PROCESS
	)

	tween.tween_property(
		water_music,
		"volume_db",
		water_music_target_volume_db,
		water_music_fade_in_duration
	).set_trans(
		Tween.TRANS_SINE
	).set_ease(
		Tween.EASE_OUT
	)


# ============================================================
# ATMOSPHERE
# ============================================================


func _start_atmosphere() -> void:
	var tween := create_tween()

	tween.set_pause_mode(
		Tween.TWEEN_PAUSE_PROCESS
	)

	tween.set_parallel(
		true
	)

	tween.tween_property(
		water_tint,
		"modulate:a",
		water_strength,
		atmosphere_fade_duration
	).set_trans(
		Tween.TRANS_SINE
	).set_ease(
		Tween.EASE_IN_OUT
	)

	tween.tween_property(
		sand_tint,
		"modulate:a",
		sand_strength,
		atmosphere_fade_duration
	).set_trans(
		Tween.TRANS_SINE
	).set_ease(
		Tween.EASE_IN_OUT
	)


# ============================================================
# QUOTE LINE REVEAL
# ============================================================


func _reveal_line(
	label: Label
) -> void:
	var start_y := label.position.y

	# Start slightly below the resting position.
	label.position.y = (
		start_y
		+ line_drift_distance
	)

	# The text initially emerges extremely dark,
	# almost as if it is still submerged in the black.
	label.modulate = Color(
		0.16,
		0.16,
		0.16,
		0.0
	)

	var material := (
		label.material
		as ShaderMaterial
	)

	# Begin with visible distortion.
	if material != null:
		material.set_shader_parameter(
			"ripple_amount",
			starting_ripple_amount
		)

	# ========================================================
	# STAGE 1:
	# Barely visible emergence from darkness.
	# ========================================================

	var dark_tween := create_tween()

	dark_tween.set_pause_mode(
		Tween.TWEEN_PAUSE_PROCESS
	)

	dark_tween.set_parallel(
		true
	)

	dark_tween.tween_property(
		label,
		"modulate",
		Color(
			0.38,
			0.38,
			0.38,
			0.22
		),
		dark_emergence_duration
	).set_trans(
		Tween.TRANS_SINE
	).set_ease(
		Tween.EASE_IN
	)

	dark_tween.tween_property(
		label,
		"position:y",
		start_y + 5.0,
		dark_emergence_duration
	).set_trans(
		Tween.TRANS_SINE
	).set_ease(
		Tween.EASE_OUT
	)

	await dark_tween.finished

	# ========================================================
	# STAGE 2:
	# Become fully readable while the water distortion settles.
	# ========================================================

	var reveal_tween := create_tween()

	reveal_tween.set_pause_mode(
		Tween.TWEEN_PAUSE_PROCESS
	)

	reveal_tween.set_parallel(
		true
	)

	reveal_tween.tween_property(
		label,
		"modulate",
		Color.WHITE,
		line_fade_duration
	).set_trans(
		Tween.TRANS_SINE
	).set_ease(
		Tween.EASE_OUT
	)

	reveal_tween.tween_property(
		label,
		"position:y",
		start_y,
		line_fade_duration
	).set_trans(
		Tween.TRANS_SINE
	).set_ease(
		Tween.EASE_OUT
	)

	# Slowly settle the ripple to zero.
	if material != null:
		reveal_tween.tween_method(
			func(
				amount: float
			) -> void:
				material.set_shader_parameter(
					"ripple_amount",
					amount
				),
			starting_ripple_amount,
			0.0,
			line_fade_duration
		)

	await reveal_tween.finished


# ============================================================
# ATTRIBUTION
# ============================================================


func _reveal_attribution() -> void:
	var start_y := attribution.position.y

	attribution.position.y = (
		start_y + 8.0
	)

	attribution.modulate.a = 0.0

	var tween := create_tween()

	tween.set_pause_mode(
		Tween.TWEEN_PAUSE_PROCESS
	)

	tween.set_parallel(
		true
	)

	tween.tween_property(
		attribution,
		"modulate:a",
		0.82,
		1.3
	).set_trans(
		Tween.TRANS_SINE
	).set_ease(
		Tween.EASE_OUT
	)

	tween.tween_property(
		attribution,
		"position:y",
		start_y,
		1.3
	).set_trans(
		Tween.TRANS_SINE
	).set_ease(
		Tween.EASE_OUT
	)

	await tween.finished


# ============================================================
# ENDING
# ============================================================


func _fade_everything_out() -> void:
	var tween := create_tween()

	tween.set_pause_mode(
		Tween.TWEEN_PAUSE_PROCESS
	)

	tween.set_parallel(
		true
	)

	# Fade all quote lines.
	for line in quote_lines:
		tween.tween_property(
			line,
			"modulate:a",
			0.0,
			fade_out_duration
		).set_trans(
			Tween.TRANS_SINE
		).set_ease(
			Tween.EASE_IN
		)

	# Fade attribution.
	tween.tween_property(
		attribution,
		"modulate:a",
		0.0,
		fade_out_duration
	).set_trans(
		Tween.TRANS_SINE
	).set_ease(
		Tween.EASE_IN
	)

	# Fade water atmosphere.
	tween.tween_property(
		water_tint,
		"modulate:a",
		0.0,
		fade_out_duration
	).set_trans(
		Tween.TRANS_SINE
	).set_ease(
		Tween.EASE_IN
	)

	# Fade sand atmosphere.
	tween.tween_property(
		sand_tint,
		"modulate:a",
		0.0,
		fade_out_duration
	).set_trans(
		Tween.TRANS_SINE
	).set_ease(
		Tween.EASE_IN
	)

	# Let the water ambience recede into silence.
	if water_music != null:
		tween.tween_property(
			water_music,
			"volume_db",
			-80.0,
			water_music_fade_out_duration
		).set_trans(
			Tween.TRANS_SINE
		).set_ease(
			Tween.EASE_IN
		)

	await tween.finished

	if water_music != null:
		water_music.stop()
