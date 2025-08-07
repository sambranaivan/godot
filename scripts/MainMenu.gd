extends Control
class_name MainMenu

## Menú principal del juego Dragon Ball Super Butoden

@onready var play_button: Button = $VBoxContainer/PlayButton
@onready var options_button: Button = $VBoxContainer/OptionsButton
@onready var quit_button: Button = $VBoxContainer/QuitButton
@onready var title_label: Label = $VBoxContainer/TitleLabel

func _ready():
	# Conectar señales de los botones
	play_button.pressed.connect(_on_play_button_pressed)
	options_button.pressed.connect(_on_options_button_pressed)
	quit_button.pressed.connect(_on_quit_button_pressed)
	
	# Configurar estilo del título
	setup_title_style()
	
	# Animación de entrada
	animate_menu_entrance()

func setup_title_style():
	# Configurar el estilo del título
	title_label.add_theme_font_size_override("font_size", 32)
	title_label.modulate = Color.YELLOW

func animate_menu_entrance():
	# Animación de entrada del menú
	modulate.a = 0.0
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 1.0, 1.0)
	
	# Animar título con pulse
	animate_title_pulse()

func animate_title_pulse():
	# Animación de pulso para el título
	var tween = create_tween()
	tween.set_loops()
	tween.tween_property(title_label, "scale", Vector2(1.1, 1.1), 2.0)
	tween.tween_property(title_label, "scale", Vector2(1.0, 1.0), 2.0)

func _on_play_button_pressed():
	# Iniciar el juego
	print("Iniciando juego...")
	
	# Animación de salida
	var tween = create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 0.5)
	await tween.finished
	
	# Cargar la escena del juego
	get_tree().change_scene_to_file("res://scenes/MainGame.tscn")

func _on_options_button_pressed():
	# Abrir menú de opciones (por implementar)
	print("Opciones no implementadas aún")
	show_not_implemented_message("Opciones")

func _on_quit_button_pressed():
	# Salir del juego
	print("Saliendo del juego...")
	get_tree().quit()

func show_not_implemented_message(feature: String):
	# Mostrar mensaje de función no implementada
	var dialog = AcceptDialog.new()
	dialog.dialog_text = feature + " no está implementado aún."
	dialog.title = "Próximamente"
	add_child(dialog)
	dialog.popup_centered()
	
	# Eliminar el diálogo después de cerrarlo
	dialog.confirmed.connect(func(): dialog.queue_free())
	dialog.close_requested.connect(func(): dialog.queue_free())

func _input(event):
	# Permitir iniciar con Enter o Escape para salir
	if event.is_action_pressed("ui_accept"):
		_on_play_button_pressed()
	elif event.is_action_pressed("ui_cancel"):
		_on_quit_button_pressed()