extends Node
class_name TempSpriteGenerator

## Generador de sprites temporales para testing del juego

# Crear sprites básicos para los personajes usando formas simples
static func create_fighter_sprites():
	var sprite_frames = SpriteFrames.new()
	
	# Configurar animaciones básicas
	sprite_frames.add_animation("idle")
	sprite_frames.add_animation("walk")
	sprite_frames.add_animation("jump")
	sprite_frames.add_animation("crouch")
	sprite_frames.add_animation("punch")
	sprite_frames.add_animation("kick")
	sprite_frames.add_animation("block")
	sprite_frames.add_animation("hit")
	sprite_frames.add_animation("defeat")
	sprite_frames.add_animation("ki_blast")
	sprite_frames.add_animation("kamehameha_charge")
	
	# Crear texturas simples (rectángulos de colores)
	var idle_texture = create_simple_character_texture(Color.BLUE)
	var walk_texture = create_simple_character_texture(Color.CYAN)
	var attack_texture = create_simple_character_texture(Color.RED)
	var block_texture = create_simple_character_texture(Color.GREEN)
	var hit_texture = create_simple_character_texture(Color.YELLOW)
	
	# Añadir frames a las animaciones
	sprite_frames.add_frame("idle", idle_texture)
	sprite_frames.add_frame("walk", walk_texture)
	sprite_frames.add_frame("jump", idle_texture)
	sprite_frames.add_frame("crouch", idle_texture)
	sprite_frames.add_frame("punch", attack_texture)
	sprite_frames.add_frame("kick", attack_texture)
	sprite_frames.add_frame("block", block_texture)
	sprite_frames.add_frame("hit", hit_texture)
	sprite_frames.add_frame("defeat", hit_texture)
	sprite_frames.add_frame("ki_blast", attack_texture)
	sprite_frames.add_frame("kamehameha_charge", attack_texture)
	
	return sprite_frames

static func create_simple_character_texture(color: Color) -> ImageTexture:
	# Crear una imagen simple para representar el personaje
	var image = Image.create(40, 80, false, Image.FORMAT_RGBA8)
	image.fill(color)
	
	# Añadir algunos detalles básicos
	# Cabeza
	for y in range(10):
		for x in range(15, 25):
			if x >= 0 and x < 40 and y >= 0 and y < 80:
				image.set_pixel(x, y, color.lightened(0.3))
	
	# Cuerpo
	for y in range(10, 60):
		for x in range(10, 30):
			if x >= 0 and x < 40 and y >= 0 and y < 80:
				image.set_pixel(x, y, color)
	
	# Piernas
	for y in range(60, 80):
		for x in range(15, 25):
			if x >= 0 and x < 40 and y >= 0 and y < 80:
				image.set_pixel(x, y, color.darkened(0.2))
	
	var texture = ImageTexture.new()
	texture.create_from_image(image)
	return texture

static func create_ki_blast_sprites():
	var sprite_frames = SpriteFrames.new()
	sprite_frames.add_animation("ki_blast")
	
	var ki_texture = create_ki_blast_texture()
	sprite_frames.add_frame("ki_blast", ki_texture)
	
	return sprite_frames

static func create_ki_blast_texture() -> ImageTexture:
	var image = Image.create(20, 20, false, Image.FORMAT_RGBA8)
	
	# Crear una esfera de energía simple
	var center = Vector2(10, 10)
	var radius = 8.0
	
	for y in range(20):
		for x in range(20):
			var pos = Vector2(x, y)
			var distance = pos.distance_to(center)
			
			if distance <= radius:
				var intensity = 1.0 - (distance / radius)
				var color = Color.CYAN
				color.a = intensity
				image.set_pixel(x, y, color)
			else:
				image.set_pixel(x, y, Color.TRANSPARENT)
	
	var texture = ImageTexture.new()
	texture.create_from_image(image)
	return texture

static func create_kamehameha_sprites():
	var sprite_frames = SpriteFrames.new()
	sprite_frames.add_animation("kamehameha")
	
	var beam_texture = create_kamehameha_texture()
	sprite_frames.add_frame("kamehameha", beam_texture)
	
	return sprite_frames

static func create_kamehameha_texture() -> ImageTexture:
	var image = Image.create(200, 80, false, Image.FORMAT_RGBA8)
	
	# Crear un rayo de energía
	for y in range(80):
		for x in range(200):
			var distance_from_center = abs(y - 40)
			
			if distance_from_center < 30:
				var intensity = 1.0 - (distance_from_center / 30.0)
				var color = Color.BLUE.lerp(Color.WHITE, intensity)
				color.a = intensity
				image.set_pixel(x, y, color)
			else:
				image.set_pixel(x, y, Color.TRANSPARENT)
	
	var texture = ImageTexture.new()
	texture.create_from_image(image)
	return texture

static func create_effect_sprites():
	var sprite_frames = SpriteFrames.new()
	
	# Efecto de golpe
	sprite_frames.add_animation("hit")
	var hit_texture = create_hit_effect_texture()
	sprite_frames.add_frame("hit", hit_texture)
	
	# Efecto de bloqueo
	sprite_frames.add_animation("block")
	var block_texture = create_block_effect_texture()
	sprite_frames.add_frame("block", block_texture)
	
	# Efecto de Kamehameha
	sprite_frames.add_animation("kamehameha_hit")
	var kamehameha_hit_texture = create_kamehameha_hit_texture()
	sprite_frames.add_frame("kamehameha_hit", kamehameha_hit_texture)
	
	# Efecto de explosión
	sprite_frames.add_animation("explosion")
	var explosion_texture = create_explosion_texture()
	sprite_frames.add_frame("explosion", explosion_texture)
	
	return sprite_frames

static func create_hit_effect_texture() -> ImageTexture:
	var image = Image.create(40, 40, false, Image.FORMAT_RGBA8)
	
	# Crear efecto de impacto con forma de estrella
	var center = Vector2(20, 20)
	
	for y in range(40):
		for x in range(40):
			var pos = Vector2(x, y)
			var distance = pos.distance_to(center)
			
			if distance < 15:
				var intensity = 1.0 - (distance / 15.0)
				var color = Color.YELLOW
				color.a = intensity
				image.set_pixel(x, y, color)
	
	var texture = ImageTexture.new()
	texture.create_from_image(image)
	return texture

static func create_block_effect_texture() -> ImageTexture:
	var image = Image.create(60, 80, false, Image.FORMAT_RGBA8)
	
	# Crear efecto de escudo
	for y in range(80):
		for x in range(60):
			if x > 5 and x < 55 and y > 5 and y < 75:
				var color = Color.CYAN
				color.a = 0.7
				image.set_pixel(x, y, color)
	
	var texture = ImageTexture.new()
	texture.create_from_image(image)
	return texture

static func create_kamehameha_hit_texture() -> ImageTexture:
	var image = Image.create(60, 60, false, Image.FORMAT_RGBA8)
	
	# Crear ondas de energía
	var center = Vector2(30, 30)
	
	for y in range(60):
		for x in range(60):
			var pos = Vector2(x, y)
			var distance = pos.distance_to(center)
			
			# Crear ondas concéntricas
			var wave = sin(distance * 0.5) * 0.5 + 0.5
			if distance < 25:
				var color = Color.BLUE.lerp(Color.WHITE, wave)
				color.a = 1.0 - (distance / 25.0)
				image.set_pixel(x, y, color)
	
	var texture = ImageTexture.new()
	texture.create_from_image(image)
	return texture

static func create_explosion_texture() -> ImageTexture:
	var image = Image.create(100, 100, false, Image.FORMAT_RGBA8)
	
	# Crear explosión radial
	var center = Vector2(50, 50)
	
	for y in range(100):
		for x in range(100):
			var pos = Vector2(x, y)
			var distance = pos.distance_to(center)
			
			if distance < 40:
				var intensity = 1.0 - (distance / 40.0)
				var colors = [Color.YELLOW, Color.ORANGE, Color.RED]
				var color_index = int(distance / 13.33) % colors.size()
				var color = colors[color_index]
				color.a = intensity
				image.set_pixel(x, y, color)
	
	var texture = ImageTexture.new()
	texture.create_from_image(image)
	return texture