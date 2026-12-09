extends CharacterBody2D


const SPEED = 200.0


func _physics_process(delta: float) -> void:
	var player = get_parent().get_node("Player")
	var player_position = player.position
	velocity = (player.position - position).normalized() * SPEED
	move_and_collide(velocity*delta)


func _on_mob_hitbox_area_body_entered(body: Node2D) -> void:
	if "Bullet" in body.name:
		queue_free()
