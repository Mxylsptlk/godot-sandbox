class_name Ship extends CharacterBody2D

const PX_PER_M: int = 16
#const PX_PER_M: int = 8

@export var loadout: ShipLoadout

@export var fuel_l: float = 100
@onready var sprite: Sprite2D = $sprite
@onready var collision: CollisionShape2D = $collision

var mass: float = 0
var wet_mass: float = 0
var rotational_velocity: float = 0

func calc_ship_totals() -> void:
	mass = (
		loadout.hull.mass +
		loadout.thrusters.mass +
		loadout.stearing_thrusters.mass
	)
	mass = max(mass, 1) # To avoid zero divisions
	loadout.total_mass = mass
	loadout.radius = loadout.hull.length_m / 2

func _ready():
	sprite.texture = loadout.hull.texture
	collision.shape = loadout.hull.shape
	calc_ship_totals()
	print("Confirming thrusters: ", is_instance_valid(loadout.thrusters))
	print("Total mass: ", loadout.total_mass)
	print("Radius: ", loadout.radius)

func _physics_process(delta: float) -> void:
	wet_mass = fuel_l + mass
	#print(velocity)
	self.rotate(rotational_velocity * PX_PER_M)
	var collision = move_and_collide(velocity * delta)
	if collision:
		#velocity = velocity.bounce(collision.get_normal())
		var other := collision.get_collider()
		velocity = velocity.bounce(collision.get_normal()) / 2
		if other is RigidBody2D:
			## This will have to change.
			other.apply_central_impulse(-velocity)


func dry_mass(burn_rate: float, delta: float) -> float:
	var fuel_burn = min(fuel_l, burn_rate * delta)
	fuel_l -= fuel_burn
	return wet_mass - fuel_burn


func get_dv(dry_mass: float) -> float:
	return loadout.thrusters.Isp * log(wet_mass / dry_mass) * PX_PER_M

func accelerate(delta: float) -> bool:
	if fuel_l == 0:
		return false
	var dv = get_dv(dry_mass(loadout.thrusters.burn_rate_lps, delta))
	dv = Vector2(0, -dv).rotated(rotation)
	velocity += dv
	print(fuel_l, velocity)
	return true

func accelerate_rotation(dir: int, delta: float) -> void:
	var dv = get_dv(dry_mass(loadout.stearing_thrusters.burn_rate_lps, delta))
	rotational_velocity += dir * dv / (mass * loadout.radius)
	print(rotational_velocity)

func decelerate_rotation(delta) -> void:
	accelerate_rotation(-sign(rotational_velocity), delta)
