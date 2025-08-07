extends Area2D
class_name Kamehameha

## Ataque especial Kamehameha - Rayo de energía poderoso

@export var speed: float = 600.0
@export var lifetime: float = 4.0
@export var beam_width: float = 80.0

var direction: Vector2 = Vector2.RIGHT
var damage: int = 30
var shooter: FighterController
var has_hit: Array[FighterController] = []

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision: CollisionShape2D = $CollisionShape2D
@onready var lifetime_timer: Timer = $LifetimeTimer
@onready var damage_timer: Timer = $DamageTimer

func _ready():
	# Configurar sprites temporales
	SpriteSetup.setup_kamehameha_sprites(self)
	
	# Configurar colisiones
	collision_layer = 4  # Layer de proyectiles
	collision_mask = 1 | 2  # Detectar jugadores y suelo
	
	# Configurar timer de vida
	lifetime_timer.wait_time = lifetime
	lifetime_timer.one_shot = true
	lifetime_timer.timeout.connect(_on_lifetime_timeout)
	lifetime_timer.start()
	
	# Timer para daño continuo
	damage_timer.wait_time = 0.2
	damage_timer.timeout.connect(_on_damage_timer_timeout)
	damage_timer.start()
	
	# Conectar señales
	area_entered.connect(_on_area_entered)
	area_exited.connect(_on_area_exited)
	body_entered.connect(_on_body_entered)
	
	# Configurar sprite
	sprite.play("kamehameha")
	
	# Orientar según dirección
	if direction.x < 0:
		sprite.flip_h = true
	
	# Ajustar forma de colisión
	if collision.shape is RectangleShape2D:
		collision.shape.size = Vector2(200, beam_width)

func _physics_process(delta):
	# Mover el rayo
	position += direction * speed * delta

func _on_area_entered(area: Area2D):
	# Añadir objetivo al rayo
	var target = area.get_parent()
	if target is FighterController and target != shooter:
		if target not in has_hit:
			has_hit.append(target)

func _on_area_exited(area: Area2D):
	# Remover objetivo del rayo
	var target = area.get_parent()
	if target is FighterController and target in has_hit:
		has_hit.erase(target)

func _on_damage_timer_timeout():
	# Aplicar daño continuo a todos los objetivos en el rayo
	for target in has_hit:
		if is_instance_valid(target):
			target.take_damage(damage / 4, shooter)  # Daño reducido pero continuo
			create_hit_effect(target.position)

func _on_body_entered(body: Node2D):
	# Colisión con el escenario
	if body.collision_layer & 2:  # Layer de suelo
		create_explosion_effect()
		queue_free()

func _on_lifetime_timeout():
	# Destruir después del tiempo de vida
	create_explosion_effect()
	queue_free()

func create_hit_effect(hit_position: Vector2):
	# Crear efecto de impacto en la posición del golpe
	var effect = preload("res://scenes/KamehamehaHitEffect.tscn").instantiate()
	effect.position = hit_position
	get_parent().add_child(effect)

func create_explosion_effect():
	# Crear efecto de explosión al final
	var effect = preload("res://scenes/KamehamehaExplosion.tscn").instantiate()
	effect.position = position
	get_parent().add_child(effect)