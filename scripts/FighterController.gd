extends CharacterBody2D
class_name FighterController

## Sistema principal de control para personajes luchadores
## Inspirado en Dragon Ball Super Butoden

signal health_changed(new_health: int)
signal ki_changed(new_ki: int)
signal special_move_performed(move_name: String)

# Enums para estados
enum FighterState {
	IDLE,
	WALKING,
	JUMPING,
	CROUCHING,
	ATTACKING,
	BLOCKING,
	STUNNED,
	SPECIAL_MOVE,
	DEFEATED
}

enum AttackType {
	PUNCH,
	KICK,
	KI_BLAST,
	SPECIAL
}

# Variables de movimiento
@export var move_speed: float = 200.0
@export var jump_velocity: float = -400.0
@export var gravity: float = 980.0

# Variables de combate
@export var max_health: int = 100
@export var max_ki: int = 100
@export var punch_damage: int = 10
@export var kick_damage: int = 15
@export var ki_blast_damage: int = 8

# Estado actual
var current_state: FighterState = FighterState.IDLE
var current_health: int
var current_ki: int
var facing_direction: int = 1  # 1 = derecha, -1 = izquierda
var is_blocking: bool = false
var attack_cooldown: float = 0.0
var stun_time: float = 0.0

# Referencias de input
var player_id: int = 1  # 1 o 2
var input_left: String
var input_right: String
var input_up: String
var input_down: String
var input_punch: String
var input_kick: String
var input_ki_blast: String
var input_block: String

# Referencias a nodos
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var hitbox: Area2D = $Hitbox
@onready var hurtbox: Area2D = $Hurtbox
@onready var ground_detector: RayCast2D = $GroundDetector
@onready var attack_timer: Timer = $AttackTimer

func _ready():
	# Configurar sprites temporales
	SpriteSetup.setup_fighter_sprites(self)
	
	# Inicializar estadísticas
	current_health = max_health
	current_ki = max_ki
	
	# Configurar inputs según el jugador
	setup_input_maps()
	
	# Conectar señales
	attack_timer.timeout.connect(_on_attack_timer_timeout)
	hurtbox.area_entered.connect(_on_hurtbox_area_entered)
	
	# Emitir señales iniciales
	health_changed.emit(current_health)
	ki_changed.emit(current_ki)

func setup_input_maps():
	if player_id == 1:
		input_left = "p1_left"
		input_right = "p1_right"
		input_up = "p1_up"
		input_down = "p1_down"
		input_punch = "p1_punch"
		input_kick = "p1_kick"
		input_ki_blast = "p1_ki_blast"
		input_block = "p1_block"
	else:
		input_left = "p2_left"
		input_right = "p2_right"
		input_up = "p2_up"
		input_down = "p2_down"
		input_punch = "p2_punch"
		input_kick = "p2_kick"
		input_ki_blast = "p2_ki_blast"
		input_block = "p2_block"

func _physics_process(delta):
	# Actualizar timers
	if attack_cooldown > 0:
		attack_cooldown -= delta
	if stun_time > 0:
		stun_time -= delta
		if stun_time <= 0:
			change_state(FighterState.IDLE)
	
	# Procesar estado actual
	process_current_state(delta)
	
	# Aplicar física
	apply_physics(delta)
	
	# Mover personaje
	move_and_slide()

func process_current_state(delta):
	match current_state:
		FighterState.IDLE:
			handle_idle_state()
		FighterState.WALKING:
			handle_walking_state()
		FighterState.JUMPING:
			handle_jumping_state()
		FighterState.CROUCHING:
			handle_crouching_state()
		FighterState.ATTACKING:
			handle_attacking_state()
		FighterState.BLOCKING:
			handle_blocking_state()
		FighterState.STUNNED:
			handle_stunned_state()
		FighterState.SPECIAL_MOVE:
			handle_special_move_state()

func handle_idle_state():
	# Comprobar inputs
	if Input.is_action_pressed(input_block):
		change_state(FighterState.BLOCKING)
	elif Input.is_action_pressed(input_down):
		change_state(FighterState.CROUCHING)
	elif Input.is_action_just_pressed(input_up) and is_on_floor():
		jump()
	elif Input.is_action_pressed(input_left) or Input.is_action_pressed(input_right):
		change_state(FighterState.WALKING)
	elif Input.is_action_just_pressed(input_punch) and attack_cooldown <= 0:
		perform_attack(AttackType.PUNCH)
	elif Input.is_action_just_pressed(input_kick) and attack_cooldown <= 0:
		perform_attack(AttackType.KICK)
	elif Input.is_action_just_pressed(input_ki_blast) and attack_cooldown <= 0 and current_ki >= 20:
		perform_attack(AttackType.KI_BLAST)

func handle_walking_state():
	var move_direction = 0
	
	if Input.is_action_pressed(input_left):
		move_direction = -1
		facing_direction = -1
	elif Input.is_action_pressed(input_right):
		move_direction = 1
		facing_direction = 1
	
	if move_direction == 0:
		change_state(FighterState.IDLE)
		return
	
	velocity.x = move_direction * move_speed
	sprite.flip_h = facing_direction < 0
	
	# Comprobar otros inputs
	if Input.is_action_just_pressed(input_up) and is_on_floor():
		jump()
	elif Input.is_action_pressed(input_block):
		change_state(FighterState.BLOCKING)
	elif Input.is_action_just_pressed(input_punch) and attack_cooldown <= 0:
		perform_attack(AttackType.PUNCH)

func handle_jumping_state():
	# Control aéreo limitado
	var air_control = 0.3
	if Input.is_action_pressed(input_left):
		velocity.x = -move_speed * air_control
		facing_direction = -1
	elif Input.is_action_pressed(input_right):
		velocity.x = move_speed * air_control
		facing_direction = 1
	
	sprite.flip_h = facing_direction < 0
	
	# Ataques aéreos
	if Input.is_action_just_pressed(input_punch) and attack_cooldown <= 0:
		perform_attack(AttackType.PUNCH)
	elif Input.is_action_just_pressed(input_kick) and attack_cooldown <= 0:
		perform_attack(AttackType.KICK)
	
	# Cambiar a idle al tocar el suelo
	if is_on_floor() and velocity.y >= 0:
		change_state(FighterState.IDLE)

func handle_crouching_state():
	velocity.x = 0
	
	if not Input.is_action_pressed(input_down):
		change_state(FighterState.IDLE)
	elif Input.is_action_pressed(input_block):
		change_state(FighterState.BLOCKING)
	elif Input.is_action_just_pressed(input_punch) and attack_cooldown <= 0:
		perform_attack(AttackType.PUNCH)  # Ataque agachado

func handle_attacking_state():
	velocity.x = 0
	# El estado de ataque se maneja por el timer

func handle_blocking_state():
	velocity.x = 0
	is_blocking = true
	
	if not Input.is_action_pressed(input_block):
		is_blocking = false
		change_state(FighterState.IDLE)

func handle_stunned_state():
	velocity.x = 0
	# Esperando a que termine el stun_time

func handle_special_move_state():
	velocity.x = 0
	# Los movimientos especiales tienen su propia lógica

func jump():
	velocity.y = jump_velocity
	change_state(FighterState.JUMPING)

func perform_attack(attack_type: AttackType):
	change_state(FighterState.ATTACKING)
	attack_cooldown = 0.5  # Cooldown base
	
	match attack_type:
		AttackType.PUNCH:
			sprite.play("punch")
			attack_timer.wait_time = 0.3
			create_hitbox(punch_damage, Vector2(50 * facing_direction, 0))
		AttackType.KICK:
			sprite.play("kick")
			attack_timer.wait_time = 0.4
			create_hitbox(kick_damage, Vector2(60 * facing_direction, 0))
		AttackType.KI_BLAST:
			sprite.play("ki_blast")
			attack_timer.wait_time = 0.6
			fire_ki_blast()
			consume_ki(20)
		AttackType.SPECIAL:
			perform_special_move()
	
	attack_timer.start()

func create_hitbox(damage: int, offset: Vector2):
	# Crear área de daño temporal
	var hitbox_area = Area2D.new()
	var collision_shape = CollisionShape2D.new()
	var shape = RectangleShape2D.new()
	
	shape.size = Vector2(40, 60)
	collision_shape.shape = shape
	hitbox_area.add_child(collision_shape)
	
	hitbox_area.position = position + offset
	hitbox_area.collision_layer = 8  # Layer de hitboxes
	hitbox_area.collision_mask = 2   # Detectar hurtboxes
	
	get_parent().add_child(hitbox_area)
	
	# Configurar el hitbox con datos de daño
	hitbox_area.set_meta("damage", damage)
	hitbox_area.set_meta("attacker", self)
	
	# Eliminar hitbox después de un breve tiempo
	await get_tree().create_timer(0.1).timeout
	if is_instance_valid(hitbox_area):
		hitbox_area.queue_free()

func fire_ki_blast():
	# Crear proyectil de ki
	var ki_blast = preload("res://scenes/KiBlast.tscn").instantiate()
	ki_blast.position = position + Vector2(30 * facing_direction, -20)
	ki_blast.direction = Vector2(facing_direction, 0)
	ki_blast.damage = ki_blast_damage
	ki_blast.shooter = self
	get_parent().add_child(ki_blast)

func perform_special_move():
	# Ejemplo: Kamehameha
	if current_ki >= 50:
		change_state(FighterState.SPECIAL_MOVE)
		sprite.play("kamehameha_charge")
		special_move_performed.emit("Kamehameha")
		
		# Lógica del Kamehameha
		await get_tree().create_timer(1.0).timeout
		fire_kamehameha()
		consume_ki(50)
		
		await get_tree().create_timer(0.5).timeout
		change_state(FighterState.IDLE)

func fire_kamehameha():
	var kamehameha = preload("res://scenes/Kamehameha.tscn").instantiate()
	kamehameha.position = position + Vector2(50 * facing_direction, -20)
	kamehameha.direction = Vector2(facing_direction, 0)
	kamehameha.damage = 30
	kamehameha.shooter = self
	get_parent().add_child(kamehameha)

func take_damage(damage: int, attacker: FighterController):
	if is_blocking and attacker.position.x * facing_direction < position.x * facing_direction:
		# Bloqueo exitoso - reducir daño
		damage = damage / 3
		create_block_effect()
	
	current_health -= damage
	current_health = max(0, current_health)
	health_changed.emit(current_health)
	
	if current_health <= 0:
		change_state(FighterState.DEFEATED)
	else:
		# Stun breve
		stun_time = 0.3
		change_state(FighterState.STUNNED)
		
		# Knockback
		var knockback_force = 100
		velocity.x = (position.x - attacker.position.x) * knockback_force / abs(position.x - attacker.position.x)

func consume_ki(amount: int):
	current_ki -= amount
	current_ki = max(0, current_ki)
	ki_changed.emit(current_ki)

func regenerate_ki(amount: int):
	current_ki += amount
	current_ki = min(max_ki, current_ki)
	ki_changed.emit(current_ki)

func create_block_effect():
	# Efecto visual de bloqueo
	var effect = preload("res://scenes/BlockEffect.tscn").instantiate()
	effect.position = position
	get_parent().add_child(effect)

func change_state(new_state: FighterState):
	if current_state == new_state:
		return
	
	# Salir del estado anterior
	match current_state:
		FighterState.BLOCKING:
			is_blocking = false
	
	current_state = new_state
	
	# Entrar al nuevo estado
	match new_state:
		FighterState.IDLE:
			sprite.play("idle")
		FighterState.WALKING:
			sprite.play("walk")
		FighterState.JUMPING:
			sprite.play("jump")
		FighterState.CROUCHING:
			sprite.play("crouch")
		FighterState.BLOCKING:
			sprite.play("block")
		FighterState.STUNNED:
			sprite.play("hit")
		FighterState.DEFEATED:
			sprite.play("defeat")

func apply_physics(delta):
	# Aplicar gravedad
	if not is_on_floor():
		velocity.y += gravity * delta
	
	# Fricción en el suelo
	if is_on_floor() and current_state in [FighterState.IDLE, FighterState.CROUCHING, FighterState.BLOCKING]:
		velocity.x = move_toward(velocity.x, 0, 300 * delta)

func _on_attack_timer_timeout():
	if current_state == FighterState.ATTACKING:
		change_state(FighterState.IDLE)

func _on_hurtbox_area_entered(area: Area2D):
	# Recibir daño de hitboxes
	if area.has_meta("damage") and area.has_meta("attacker"):
		var damage = area.get_meta("damage")
		var attacker = area.get_meta("attacker")
		
		if attacker != self:  # No auto-dañarse
			take_damage(damage, attacker)

# Método para regeneración gradual de ki
func _on_ki_regen_timer_timeout():
	if current_state == FighterState.IDLE:
		regenerate_ki(2)