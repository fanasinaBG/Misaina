extends CharacterBody3D

@export var speed := 8.0
@export var jump_impulse := 18.0
@export var fall_acceleration := 50.0
@export var mouse_sensitivity := 0.003

@onready var pivot := $CameraOrigin
@onready var mesh := $Pivot  # ton personnage meshinstance3D placé dans "Pivot"

var yaw := 0.0     # rotation horizontale
var pitch := 0.0   # rotation verticale

var mesh_offset_y := deg_to_rad(90)

func _ready():
	# mesh.rotation_degrees.y = -90
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	print("Mesh forward vector = ",mesh.transform.basis.z)


func _input(event):
	if event is InputEventMouseMotion:
		yaw -= event.relative.x * mouse_sensitivity
		pitch -= event.relative.y * mouse_sensitivity

		# Clamp vertical camera rotation
		pitch = clamp(pitch, deg_to_rad(-40), deg_to_rad(50))

		# rotate the player horizontally
		rotation.y = yaw

		# rotate pivot vertically only
		pivot.rotation.x = pitch


func _physics_process(delta):
	var input_dir = Vector2.ZERO

	if Input.is_action_pressed("up"):
		input_dir.y += 1
	if Input.is_action_pressed("down"):
		input_dir.y -= 1
	if Input.is_action_pressed("left"):
		input_dir.x -= 1
	if Input.is_action_pressed("right"):
		input_dir.x += 1
		
	if Input.is_action_just_pressed("quit"): 
		get_tree().quit()

	# Si pas d'entrée → pas de mouvement
	if input_dir.length() > 0:
		input_dir = input_dir.normalized()

		# Convertir la direction caméra → direction 3D
		var cam_forward = -transform.basis.z
		var cam_right = transform.basis.x

		var move_dir = (cam_forward * input_dir.y + cam_right * input_dir.x)
		move_dir.y = 0
		move_dir = move_dir.normalized()

		# Rotation du personnage vers la direction (style Fortnite)
		
		var moving_backward = input_dir.y < 0
		if not moving_backward:
			mesh.look_at(global_transform.origin + move_dir, Vector3.UP)
			mesh.rotate_y(mesh_offset_y)
		

		# mouvement horizontal
		velocity.x = move_dir.x * speed
		velocity.z = move_dir.z * speed
	else:
		velocity.x = 0
		velocity.z = 0

	# Gravité
	if not is_on_floor():
		velocity.y -= fall_acceleration * delta

	# Saut
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_impulse

	move_and_slide()
