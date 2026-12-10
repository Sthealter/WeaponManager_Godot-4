extends CenterContainer

@export var weapon_manager: WeaponManager

func _ready() -> void:
	queue_redraw()
	if weapon_manager:
		weapon_manager.aiming.connect(_on_aiming)

func _draw() -> void:
	draw_circle(Vector2(0, 0), 1, Color.WHITE)

func _on_aiming(is_aiming: bool) -> void:
	if is_aiming:
		visible = false
	else:
		visible = true
