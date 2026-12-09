extends CharacterBody2D


const SPEED = 300.0
const BULLET_SPEED = 2000
const BULLET_RELOAD_TIME = 0.25
var bullet_reload_time = 0
var bullet = preload("uid://diesp58lsivuv")
#var bullet = preload("res://Bullet.tscn")


func _physics_process(delta: float) -> void:
	velocity = Vector2.ZERO
	var direction := Input.get_vector("strafe_left","strafe_right","move_forward","move_back")
	if direction:
		velocity = direction.normalized() * SPEED
	bullet_reload_time = max(0, bullet_reload_time - delta)
	print(delta)

	move_and_slide()
	look_at(get_global_mouse_position())
	if Input.is_action_pressed("LMB") and bullet_reload_time == 0:
		bullet_reload_time = BULLET_RELOAD_TIME
		fire()

func fire() -> void:
	var bullet_instance = bullet.instantiate()
	bullet_instance.position = $Hand.get_global_position()
	bullet_instance.rotation = rotation
	bullet_instance.apply_central_impulse(Vector2(BULLET_SPEED, 0).rotated(rotation))
	get_tree().get_root().call_deferred("add_child", bullet_instance)
	
func kill() -> void:
	get_tree().reload_current_scene()


func _on_area_2d_area_entered(area: Area2D) -> void:
	kill()
