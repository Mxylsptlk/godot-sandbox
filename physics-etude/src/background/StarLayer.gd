# I let Hermes code this one.
class_name StarLayer extends Parallax2D

@export var star_types: Array[StarType]
@export var count_range := Vector2i(20, 40)
@export var rng_seed: int = 1701
@export var scale_range := Vector2(0.5, 1.0)
@export_range(0.0, 1.0) var brightness := 1.0
@export var edge_margin := 32.0        # keep sprites from being cut at tile seams

func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = rng_seed
	var weights := PackedFloat32Array(star_types.map(func(t): return t.weight))

	for i in rng.randi_range(count_range.x, count_range.y):
		print(count_range)
		var type: StarType = star_types[rng.rand_weighted(weights)]
		var s := AnimatedSprite2D.new()
		s.sprite_frames = type.frames
		s.position = Vector2(
			rng.randf_range(edge_margin, repeat_size.x - edge_margin),
			rng.randf_range(edge_margin, repeat_size.y - edge_margin))
		s.scale = Vector2.ONE * rng.randf_range(scale_range.x, scale_range.y)
		s.modulate = Color(brightness, brightness, brightness)
		add_child(s)
		s.play()
		# Desync: random start point and speed so stars don't twinkle in unison
		var n := s.sprite_frames.get_frame_count(s.animation)
		s.set_frame_and_progress(rng.randi() % n, rng.randf())
		s.speed_scale = rng.randf_range(0.6, 1.4)
