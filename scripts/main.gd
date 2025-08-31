extends Node2D


@onready var animation_player = $CanvasLayer/AnimationPlayer
@onready var death_sound = $CanvasLayer/DeathSound

func _ready():
	SignalBus.player_died.connect(_on_player_died)

func _on_player_died():
	animation_player.play("SignalLoss")

	await animation_player.animation_finished
	
	get_tree().reload_current_scene()
