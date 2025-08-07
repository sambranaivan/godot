extends Area2D
class_name KiBlast

## Proyectil básico de ki para el juego de lucha

@export var speed: float = 400.0
@export var lifetime: float = 3.0

var direction: Vector2 = Vector2.RIGHT
var damage: int = 8
var shooter: FighterController

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision: CollisionShape2D = $CollisionShape2D
@onready var lifetime_timer: Timer = $LifetimeTimer

func _ready():
	# Configurar sprites temporales
	SpriteSetup.setup_ki_blast_sprites(self)
	
	# Configurar colisiones
	collision_layer = 4  # Layer de proyectiles
	collision_mask = 1 | 2  # Detectar jugadores y suelo
	
	# Configurar timer de vida
	lifetime_timer.wait_time = lifetime
	lifetime_timer.one_shot = true
	lifetime_timer.timeout.connect(_on_lifetime_timeout)
	lifetime_timer.start()
	
	# Conectar señales
	area_entered.connect(_on_area_entered)
	body_entered.connect(_on_body_entered)
	
	# Configurar sprite
	sprite.play("ki_blast")
	
	# Orientar según dirección
	if direction.x < 0:
		sprite.flip_h = true

func _physics_process(delta):
	# Mover proyectil
	position += direction * speed * delta

func _on_area_entered(area: Area2D):
	# Colisión con hurtbox de otro personaje
	var target = area.get_parent()
	if target is FighterController and target != shooter:
		target.take_damage(damage, shooter)
		create_hit_effect()
		queue_free()

func _on_body_entered(body: Node2D):
	# Colisión con el escenario o límites
	if body.collision_layer & 2:  # Layer de suelo
		create_hit_effect()
		queue_free()

func _on_lifetime_timeout():
	# Destruir después del tiempo de vida
	queue_free()

func create_hit_effect():
	# Crear efecto de impacto
	var effect = preload("res://scenes/HitEffect.tscn").instantiate()
	effect.position = position
	get_parent().add_child(effect)