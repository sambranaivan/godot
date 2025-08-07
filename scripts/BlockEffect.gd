extends Node2D
class_name BlockEffect

## Efecto visual para bloqueos exitosos

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var timer: Timer = $Timer

func _ready():
	# Configurar sprites temporales
	SpriteSetup.setup_effect_sprites(self, "block")
	
	# Conectar señal del timer
	timer.timeout.connect(_on_timer_timeout)
	
	# Reproducir animación de bloqueo
	if sprite.sprite_frames:
		sprite.play("block")
	else:
		# Efecto simple con parpadeo azul
		create_simple_effect()

func create_simple_effect():
	# Crear efecto simple con un rectángulo azul que parpadea
	var rect = ColorRect.new()
	rect.color = Color.CYAN
	rect.size = Vector2(60, 80)
	rect.position = Vector2(-30, -40)
	add_child(rect)
	
	# Animar parpadeo
	var tween = create_tween()
	tween.set_loops(3)
	tween.tween_property(rect, "modulate:a", 0.0, 0.1)
	tween.tween_property(rect, "modulate:a", 1.0, 0.1)

func _on_timer_timeout():
	queue_free()