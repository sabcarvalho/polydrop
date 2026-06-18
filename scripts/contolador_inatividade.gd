extends Node2D

signal timeout
signal stop
@onready var timer = %TimerInatividade

func _on_timer_inatividade_timeout() -> void:
	timeout.emit()

func _input(event: InputEvent) -> void:
	if (event is InputEventScreenTouch and event.is_pressed()) or (event is InputEventMouseButton and event.is_pressed()):
		timer.start()
		
		stop.emit()
