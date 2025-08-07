extends Node2D
class_name KamehamehaHitEffect

## Efecto visual para impactos del Kamehameha

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var timer: Timer = $Timer

func _ready():
	# Configurar sprites temporales
	SpriteSetup.setup_effect_sprites(self, "kamehameha_hit")
	
	# Conectar señal del timer
	timer.timeout.connect(_on_timer_timeout)
	
	# Reproducir animación de impacto
	if sprite.sprite_frames:
		sprite.play("kamehameha_hit")
	else:
		# Efecto simple con ondas de energía
		create_simple_effect()

func create_simple_effect():
	# Crear múltiples ondas de energía
	for i in range(5):
		create_energy_wave(i)

func create_energy_wave(index: int):
	var wave = ColorRect.new()
	wave.color = Color.BLUE
	wave.color.a = 0.7
	wave.size = Vector2(30, 30)
	wave.position = Vector2(-15, -15)
	add_child(wave)
	
	# Animar onda con retraso
	await get_tree().create_timer(index * 0.1).timeout
	
	var tween = create_tween()
	tween.parallel().tween_property(wave, "scale", Vector2(3, 3), 0.6)
	tween.parallel().tween_property(wave, "modulate:a", 0.0, 0.6)
	tween.parallel().tween_property(wave, "rotation", PI, 0.6)

func _on_timer_timeout():
	queue_free()