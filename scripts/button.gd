extends Button

@export_category("Hover")
@export var hover_scale: Vector2 = Vector2(1.5,1.5)
@export var hover_animation_length: float = 0.1
@export var un_hover_animation_length: float = 0.1

@export_category("Press")
@export var press_scale: Vector2 = Vector2(0.95, 0.95)
@export var press_animation_length_1: float = 0.1
@export var press_animation_length_2: float = 0.1

@onready var initial_scale = self.scale

var animation_tween: Tween

func _ready() -> void:
	pressed.connect(_button_press)
	
	mouse_entered.connect(_button_hover)
	mouse_exited.connect(_button_un_hover)
	
	focus_entered.connect(_button_hover)
	focus_exited.connect(_button_un_hover)
	
	pivot_offset_ratio = Vector2.ONE/2.0
	
	

func _button_press() -> void:
	if animation_tween:
		animation_tween.kill()
	animation_tween = create_tween().set_trans(Tween.TRANS_SINE)

	animation_tween.tween_property(self, "scale", press_scale, press_animation_length_1)
	animation_tween.chain().tween_property(self, "scale", press_scale, press_animation_length_2)

func _button_hover() -> void:
	if animation_tween:
		animation_tween.kill()
	animation_tween = create_tween().set_trans(Tween.TRANS_SINE)

	animation_tween.tween_property(self, "scale", hover_scale, hover_animation_length)
	

func _button_un_hover() -> void:
	if animation_tween:
		animation_tween.kill()
	animation_tween = create_tween().set_trans(Tween.TRANS_SINE)

	animation_tween. tween_property(self, "scale", initial_scale, un_hover_animation_length)
