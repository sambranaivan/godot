extends Node2D
class_name KamehamehaExplosion

## Efecto de explosión al final del Kamehameha

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var timer: Timer = $Timer

func _ready():
	# Configurar sprites temporales
	SpriteSetup.setup_effect_sprites(self, "explosion")
	
	# Conectar señal del timer
	timer.timeout.connect(_on_timer_timeout)
	
	# Reproducir animación de explosión
	if sprite.sprite_frames:
		sprite.play("explosion")
	else:
		# Efecto simple con explosión radial
		create_simple_effect()

func create_simple_effect():
	# Crear explosión con múltiples partículas
	for i in range(12):
		create_explosion_particle(i)
	
	# Crear onda de choque central
	create_shockwave()

func create_explosion_particle(index: int):
	var particle = ColorRect.new()
	var colors = [Color.YELLOW, Color.ORANGE, Color.RED, Color.WHITE]
	particle.color = colors[index % colors.size()]
	particle.size = Vector2(20, 20)
	particle.position = Vector2(-10, -10)
	add_child(particle)
	
	# Calcular dirección radial
	var angle = (index * PI * 2) / 12
	var direction = Vector2(cos(angle), sin(angle))
	
	# Animar partícula
	var tween = create_tween()
	tween.parallel().tween_property(particle, "position", direction * 100, 0.8)
	tween.parallel().tween_property(particle, "scale", Vector2(2, 2), 0.4)
	tween.parallel().tween_property(particle, "modulate:a", 0.0, 0.8)

func create_shockwave():
	var shockwave = ColorRect.new()
	shockwave.color = Color.WHITE
	shockwave.color.a = 0.5
	shockwave.size = Vector2(40, 40)
	shockwave.position = Vector2(-20, -20)
	add_child(shockwave)
	
	# Animar onda de choque
	var tween = create_tween()
	tween.parallel().tween_property(shockwave, "scale", Vector2(8, 8), 1.0)
	tween.parallel().tween_property(shockwave, "modulate:a", 0.0, 1.0)

func _on_timer_timeout():
	queue_free()