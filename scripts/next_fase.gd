extends Node

@export var button: Button
@export var next_fase_name: String
@export var number_fase: String
@export var number_of_holes: int
@export var title_bright: Sprite2D
@export var faseLabel: Label
@export var help: HelpPopup
var count_holes = 0

func _ready() -> void:
	if faseLabel:
		faseLabel.text =  number_fase


func _on_play_pressed() -> void:
	var path = "res://fases/" + next_fase_name + ".tscn"
	get_tree().change_scene_to_file(path)


func _on_triangle_hole__on_piece_entered() -> void:
	if button:
		button.show()
		title_bright.show()
	else:
		count_holes+=1
		if count_holes == number_of_holes:
			_on_play_pressed()


func _on_square_hole__on_piece_entered() -> void:
	if button:
		button.show()
	else:
		count_holes+=1
		if count_holes == number_of_holes:
			await get_tree().create_timer(0.5).timeout
			_on_play_pressed()


func _on_reload_pressed() -> void:
	var _reload = get_tree().reload_current_scene()


func _on_help_pressed() -> void:
	help.show_popup()


func _on_square_hole_2__on_piece_entered() -> void:
	if button:
		button.show()
	else:
		count_holes+=1
		if count_holes == number_of_holes:
			await get_tree().create_timer(0.5).timeout
			_on_play_pressed()


func _on_triangle_hole_2__on_piece_entered() -> void:
	if button:
		button.show()
		title_bright.show()
	else:
		count_holes+=1
		if count_holes == number_of_holes:
			_on_play_pressed()
