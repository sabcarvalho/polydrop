extends Control

@export var feedbackButton: Button
@export var reloadButton: Button
@export var homeButton: Button



func _on_feedback_pressed() -> void:
	OS.shell_open("https://forms.gle/6swfasNF5kNPMVv1A")
	


func _on_home_pressed() -> void:
	get_tree().change_scene_to_file("res://menu.tscn")


func _on_reload_pressed() -> void:
	get_tree().change_scene_to_file("res://fases/fase1.tscn")
