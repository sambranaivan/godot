extends Control
class_name FightUI

## Interfaz de usuario para el combate - Barras de vida, ki y timer

# Referencias a elementos UI
@onready var p1_health_bar: ProgressBar = $HBoxContainer/Player1Panel/VBoxContainer/HealthBar
@onready var p1_ki_bar: ProgressBar = $HBoxContainer/Player1Panel/VBoxContainer/KiBar
@onready var p1_name_label: Label = $HBoxContainer/Player1Panel/VBoxContainer/NameLabel
@onready var p1_portrait: TextureRect = $HBoxContainer/Player1Panel/Portrait

@onready var p2_health_bar: ProgressBar = $HBoxContainer/Player2Panel/VBoxContainer/HealthBar
@onready var p2_ki_bar: ProgressBar = $HBoxContainer/Player2Panel/VBoxContainer/KiBar
@onready var p2_name_label: Label = $HBoxContainer/Player2Panel/VBoxContainer/NameLabel
@onready var p2_portrait: TextureRect = $HBoxContainer/Player2Panel/Portrait

@onready var timer_label: Label = $CenterContainer/TimerLabel
@onready var round_label: Label = $CenterContainer/RoundLabel
@onready var fight_message: Label = $CenterContainer/FightMessage

@onready var combo_display: Label = $ComboDisplay
@onready var special_move_display: Label = $SpecialMoveDisplay

# Variables de juego
var match_time: float = 90.0  # 90 segundos por round
var current_time: float
var is_fight_active: bool = false
var current_round: int = 1

# Referencias a jugadores
var player1: FighterController
var player2: FighterController

func _ready():
	current_time = match_time
	update_timer_display()
	round_label.text = "ROUND " + str(current_round)
	fight_message.text = "GET READY!"
	
	# Configurar barras iniciales
	setup_health_bars()
	setup_ki_bars()

func _process(delta):
	if is_fight_active and current_time > 0:
		current_time -= delta
		update_timer_display()
		
		if current_time <= 0:
			current_time = 0
			time_up()

func setup_players(p1: FighterController, p2: FighterController):
	player1 = p1
	player2 = p2
	
	# Conectar señales de vida y ki
	player1.health_changed.connect(_on_p1_health_changed)
	player1.ki_changed.connect(_on_p1_ki_changed)
	player1.special_move_performed.connect(_on_p1_special_move)
	
	player2.health_changed.connect(_on_p2_health_changed)
	player2.ki_changed.connect(_on_p2_ki_changed)
	player2.special_move_performed.connect(_on_p2_special_move)
	
	# Configurar nombres y retratos
	p1_name_label.text = "GOKU"  # Configurable
	p2_name_label.text = "VEGETA"  # Configurable

func setup_health_bars():
	# Configurar barras de vida
	p1_health_bar.min_value = 0
	p1_health_bar.max_value = 100
	p1_health_bar.value = 100
	
	p2_health_bar.min_value = 0
	p2_health_bar.max_value = 100
	p2_health_bar.value = 100
	
	# Estilos de las barras de vida
	var health_style = StyleBoxFlat.new()
	health_style.bg_color = Color.RED
	health_style.border_width_top = 2
	health_style.border_width_bottom = 2
	health_style.border_width_left = 2
	health_style.border_width_right = 2
	health_style.border_color = Color.WHITE
	
	p1_health_bar.add_theme_stylebox_override("fill", health_style)
	p2_health_bar.add_theme_stylebox_override("fill", health_style)

func setup_ki_bars():
	# Configurar barras de ki
	p1_ki_bar.min_value = 0
	p1_ki_bar.max_value = 100
	p1_ki_bar.value = 100
	
	p2_ki_bar.min_value = 0
	p2_ki_bar.max_value = 100
	p2_ki_bar.value = 100
	
	# Estilos de las barras de ki
	var ki_style = StyleBoxFlat.new()
	ki_style.bg_color = Color.CYAN
	ki_style.border_width_top = 2
	ki_style.border_width_bottom = 2
	ki_style.border_width_left = 2
	ki_style.border_width_right = 2
	ki_style.border_color = Color.WHITE
	
	p1_ki_bar.add_theme_stylebox_override("fill", ki_style)
	p2_ki_bar.add_theme_stylebox_override("fill", ki_style)

func start_fight():
	fight_message.text = "FIGHT!"
	is_fight_active = true
	
	# Ocultar mensaje después de 2 segundos
	await get_tree().create_timer(2.0).timeout
	fight_message.text = ""

func update_timer_display():
	var minutes = int(current_time) / 60
	var seconds = int(current_time) % 60
	timer_label.text = "%02d:%02d" % [minutes, seconds]
	
	# Cambiar color cuando queda poco tiempo
	if current_time <= 10:
		timer_label.modulate = Color.RED
	elif current_time <= 30:
		timer_label.modulate = Color.YELLOW
	else:
		timer_label.modulate = Color.WHITE

func time_up():
	is_fight_active = false
	fight_message.text = "TIME UP!"
	
	# Determinar ganador por vida restante
	if player1.current_health > player2.current_health:
		show_round_result("PLAYER 1 WINS!")
	elif player2.current_health > player1.current_health:
		show_round_result("PLAYER 2 WINS!")
	else:
		show_round_result("DRAW!")

func show_round_result(message: String):
	fight_message.text = message
	
	# Esperar y continuar o terminar
	await get_tree().create_timer(3.0).timeout
	next_round()

func next_round():
	current_round += 1
	if current_round <= 3:  # Mejor de 3 rounds
		reset_round()
	else:
		end_match()

func reset_round():
	current_time = match_time
	is_fight_active = false
	round_label.text = "ROUND " + str(current_round)
	fight_message.text = "GET READY!"
	
	# Restaurar vida de los jugadores
	if player1:
		player1.current_health = player1.max_health
		player1.health_changed.emit(player1.current_health)
	if player2:
		player2.current_health = player2.max_health
		player2.health_changed.emit(player2.current_health)
	
	# Esperar y empezar nuevo round
	await get_tree().create_timer(3.0).timeout
	start_fight()

func end_match():
	fight_message.text = "MATCH COMPLETE!"
	# Aquí se podría volver al menú principal

func player_defeated(defeated_player: FighterController):
	is_fight_active = false
	
	if defeated_player == player1:
		show_round_result("PLAYER 2 WINS!")
	else:
		show_round_result("PLAYER 1 WINS!")

# Señales de los jugadores
func _on_p1_health_changed(new_health: int):
	p1_health_bar.value = new_health
	
	# Efecto de parpadeo cuando la vida es baja
	if new_health <= 20:
		create_low_health_effect(p1_health_bar)
	
	# Comprobar derrota
	if new_health <= 0:
		player_defeated(player1)

func _on_p1_ki_changed(new_ki: int):
	p1_ki_bar.value = new_ki

func _on_p1_special_move(move_name: String):
	show_special_move_message("PLAYER 1: " + move_name)

func _on_p2_health_changed(new_health: int):
	p2_health_bar.value = new_health
	
	# Efecto de parpadeo cuando la vida es baja
	if new_health <= 20:
		create_low_health_effect(p2_health_bar)
	
	# Comprobar derrota
	if new_health <= 0:
		player_defeated(player2)

func _on_p2_ki_changed(new_ki: int):
	p2_ki_bar.value = new_ki

func _on_p2_special_move(move_name: String):
	show_special_move_message("PLAYER 2: " + move_name)

func create_low_health_effect(health_bar: ProgressBar):
	# Efecto de parpadeo para vida baja
	var tween = create_tween()
	tween.set_loops(3)
	tween.tween_property(health_bar, "modulate", Color.WHITE, 0.2)
	tween.tween_property(health_bar, "modulate", Color.RED, 0.2)
	tween.tween_property(health_bar, "modulate", Color.WHITE, 0.0)

func show_special_move_message(message: String):
	special_move_display.text = message
	special_move_display.modulate = Color.YELLOW
	
	# Animar mensaje
	var tween = create_tween()
	tween.tween_property(special_move_display, "scale", Vector2(1.2, 1.2), 0.2)
	tween.tween_property(special_move_display, "scale", Vector2(1.0, 1.0), 0.2)
	
	# Ocultar después de 2 segundos
	await get_tree().create_timer(2.0).timeout
	special_move_display.text = ""

func show_combo_counter(hits: int):
	if hits > 1:
		combo_display.text = str(hits) + " HIT COMBO!"
		combo_display.modulate = Color.ORANGE
		
		# Animar combo
		var tween = create_tween()
		tween.tween_property(combo_display, "scale", Vector2(1.5, 1.5), 0.1)
		tween.tween_property(combo_display, "scale", Vector2(1.0, 1.0), 0.1)
		
		# Ocultar después de 1 segundo
		await get_tree().create_timer(1.0).timeout
		combo_display.text = ""