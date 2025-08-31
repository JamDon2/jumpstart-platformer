extends Camera2D

func _ready() -> void:
	SignalBus.camera_shake_requested.connect(shake)

func shake(strength: float, duration: float):
	var tween = create_tween()
	tween.tween_method(Callable(self, "_apply_shake"), 0.0, strength, duration)
	tween.tween_property(self, "offset", Vector2.ZERO, 0.1).set_trans(Tween.TRANS_SINE)

func _apply_shake(strength: float):
	offset = Vector2(randf_range(-strength, strength), randf_range(-strength, strength))
