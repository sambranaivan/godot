extends Node2D
class_name HitEffect

## Efecto visual para impactos y golpes

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var timer: Timer = $Timer

func _ready():
	# Configurar sprites temporales
	SpriteSetup.setup_effect_sprites(self, "hit")
	
	# Conectar señal del timer
	timer.timeout.connect(_on_timer_timeout)
	
	# Reproducir animación de efecto
	if sprite.sprite_frames:
		sprite.play("hit")
	else:
		# Efecto simple con escalado si no hay sprite
		create_simple_effect()

func create_simple_effect():
	# Crear efecto simple con un círculo que se expande
	var circle = ColorRect.new()
	circle.color = Color.YELLOW
	circle.size = Vector2(20, 20)
	circle.position = Vector2(-10, -10)
	add_child(circle)
	
	# Animar expansión
	var tween = create_tween()
	tween.parallel().tween_property(circle, "scale", Vector2(3, 3), 0.3)
	tween.parallel().tween_property(circle, "modulate:a", 0.0, 0.3)

func _on_timer_timeout():
	queue_free()