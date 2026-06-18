extends Node2D
@onready var anim = $AnimationPlayer
var sleep = 3
var cron = 0
var anim_duration = 5

var anim_playing = false
var finish = false
func _process(delta: float) -> void:
	if not finish:
		cron += delta
		if anim_playing:
			if cron >= 6:
				anim.play("RESET")
				cron = 0
				anim_playing = false
		else:
			if cron >=sleep:
				anim.play("demo_menu")
				cron = 0
				anim_playing = true


func _on_triangle_hole__on_piece_entered() -> void:
	anim.stop()
	finish = true
