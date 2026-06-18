extends CanvasLayer
class_name HelpPopup
@export var anim: AnimationPlayer

func show_popup():
	self.show()
	anim.play("help")
	
	
func _on_button_pressed() -> void:
	self.hide()
	anim.stop()
