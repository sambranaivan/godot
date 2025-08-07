extends Node
class_name GameManager

## Controlador principal del juego de lucha Dragon Ball

signal match_started
signal match_ended(winner: String)
signal round_ended(winner: String)

# Referencias a nodos
@onready var player1: FighterController = $FightStage/Player1
@onready var player2: FighterController = $FightStage/Player2
@onready var fight_ui: FightUI = $FightUI
@onready var camera: Camera2D = $FightStage/FightCamera
@onready var stage_bounds: StaticBody2D = $FightStage/StageBounds

# Variables del juego
var match_active: bool = false
var current_round: int = 1
var max_rounds: int = 3
var p1_wins: int = 0
var p2_wins: int = 0

# Configuración de cámara
var camera_smoothing: float = 5.0
var camera_zoom_min: float = 0.8
var camera_zoom_max: float = 1.2
var stage_width: float = 1000.0

func _ready():
	setup_game()
	
func setup_game():
	# Configurar jugadores
	setup_players()
	
	# Configurar UI
	fight_ui.setup_players(player1, player2)
	
	# Configurar cámara
	setup_camera()
	
	# Configurar límites del escenario
	setup_stage_bounds()
	
	# Conectar señales
	connect_signals()
	
	# Iniciar el primer round
	start_round()

func setup_players():
	# Configurar player 1
	player1.player_id = 1
	player1.position = Vector2(-200, 0)
	player1.facing_direction = 1
	
	# Configurar player 2  
	player2.player_id = 2
	player2.position = Vector2(200, 0)
	player2.facing_direction = -1
	
	# Asegurar que los jugadores se miran entre sí
	update_player_facing()

func setup_camera():
	camera.enabled = true
	camera.position = Vector2(0, -50)
	camera.zoom = Vector2(1.0, 1.0)

func setup_stage_bounds():
	# Crear límites invisibles del escenario
	var left_wall = CollisionShape2D.new()
	var right_wall = CollisionShape2D.new()
	var ground = CollisionShape2D.new()
	
	# Configurar forma de las paredes
	var wall_shape = RectangleShape2D.new()
	wall_shape.size = Vector2(20, 400)
	
	left_wall.shape = wall_shape
	left_wall.position = Vector2(-stage_width/2, 0)
	
	right_wall.shape = wall_shape  
	right_wall.position = Vector2(stage_width/2, 0)
	
	# Configurar suelo
	var ground_shape = RectangleShape2D.new()
	ground_shape.size = Vector2(stage_width, 20)
	ground.shape = ground_shape
	ground.position = Vector2(0, 200)
	
	stage_bounds.add_child(left_wall)
	stage_bounds.add_child(right_wall)
	stage_bounds.add_child(ground)
	
	# Configurar layer de colisión
	stage_bounds.collision_layer = 2  # Layer de suelo/límites

func connect_signals():
	# Conectar señales de los jugadores
	player1.health_changed.connect(_on_player1_health_changed)
	player2.health_changed.connect(_on_player2_health_changed)

func start_round():
	print("Iniciando Round ", current_round)
	
	# Resetear posiciones
	player1.position = Vector2(-200, 0)
	player2.position = Vector2(200, 0)
	
	# Resetear estados
	player1.change_state(FighterController.FighterState.IDLE)
	player2.change_state(FighterController.FighterState.IDLE)
	
	# Restaurar vida si es necesario
	if current_round > 1:
		player1.current_health = player1.max_health
		player2.current_health = player2.max_health
		player1.health_changed.emit(player1.current_health)
		player2.health_changed.emit(player2.current_health)
	
	# Iniciar UI
	await get_tree().create_timer(1.0).timeout
	fight_ui.start_fight()
	match_active = true

func _process(delta):
	if match_active:
		update_camera(delta)
		update_player_facing()

func update_camera(delta):
	# Calcular posición promedio entre jugadores
	var target_x = (player1.position.x + player2.position.x) / 2
	var target_y = min(player1.position.y, player2.position.y) - 50
	var target_position = Vector2(target_x, target_y)
	
	# Suavizar movimiento de cámara
	camera.position = camera.position.lerp(target_position, camera_smoothing * delta)
	
	# Ajustar zoom según distancia entre jugadores
	var distance = abs(player1.position.x - player2.position.x)
	var target_zoom = lerp(camera_zoom_max, camera_zoom_min, distance / 400.0)
	target_zoom = clamp(target_zoom, camera_zoom_min, camera_zoom_max)
	
	camera.zoom = camera.zoom.lerp(Vector2(target_zoom, target_zoom), 3.0 * delta)

func update_player_facing():
	# Los jugadores siempre se miran entre sí
	if player1.position.x < player2.position.x:
		player1.facing_direction = 1
		player2.facing_direction = -1
	else:
		player1.facing_direction = -1
		player2.facing_direction = 1
	
	# Actualizar sprites
	player1.sprite.flip_h = player1.facing_direction < 0
	player2.sprite.flip_h = player2.facing_direction < 0

func end_round(winner: FighterController):
	match_active = false
	
	if winner == player1:
		p1_wins += 1
		round_ended.emit("Player 1")
	else:
		p2_wins += 1
		round_ended.emit("Player 2")
	
	print("Round terminado. P1 wins: ", p1_wins, " P2 wins: ", p2_wins)
	
	# Comprobar si el match ha terminado
	if p1_wins >= 2 or p2_wins >= 2:
		end_match()
	else:
		# Siguiente round
		current_round += 1
		await get_tree().create_timer(3.0).timeout
		start_round()

func end_match():
	var winner = "Player 1" if p1_wins > p2_wins else "Player 2"
	match_ended.emit(winner)
	print("Match terminado. Ganador: ", winner)
	
	# Aquí se podría mostrar pantalla de resultados
	show_match_results(winner)

func show_match_results(winner: String):
	# Crear pantalla de resultados
	var results_scene = preload("res://scenes/MatchResults.tscn").instantiate()
	results_scene.setup_results(winner, p1_wins, p2_wins)
	get_tree().current_scene.add_child(results_scene)

func restart_match():
	# Reiniciar estadísticas
	current_round = 1
	p1_wins = 0
	p2_wins = 0
	
	# Reiniciar el juego
	setup_game()

# Señales de los jugadores
func _on_player1_health_changed(new_health: int):
	if new_health <= 0 and match_active:
		end_round(player2)

func _on_player2_health_changed(new_health: int):
	if new_health <= 0 and match_active:
		end_round(player1)

# Señal de inicio removida - se maneja directamente

# Métodos para pause/unpause
func pause_game():
	get_tree().paused = true

func unpause_game():
	get_tree().paused = false

# Métodos para debugging
func debug_info():
	print("=== DEBUG INFO ===")
	print("Match Active: ", match_active)
	print("Current Round: ", current_round)
	print("P1 Health: ", player1.current_health)
	print("P1 Ki: ", player1.current_ki)
	print("P1 State: ", player1.current_state)
	print("P2 Health: ", player2.current_health)
	print("P2 Ki: ", player2.current_ki)
	print("P2 State: ", player2.current_state)
	print("Camera Position: ", camera.position)
	print("Camera Zoom: ", camera.zoom)

func _input(event):
	# Teclas de debug (solo en modo debug)
	if OS.is_debug_build():
		if event.is_action_pressed("ui_accept"):
			debug_info()
		elif event.is_action_pressed("ui_cancel"):
			restart_match()