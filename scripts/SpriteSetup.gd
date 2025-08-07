extends Node
class_name SpriteSetup

## Script para configurar automáticamente los sprites temporales en los personajes

static func setup_fighter_sprites(fighter: FighterController):
	var animated_sprite = fighter.get_node("AnimatedSprite2D")
	if animated_sprite:
		animated_sprite.sprite_frames = TempSpriteGenerator.create_fighter_sprites()
		animated_sprite.play("idle")

static func setup_ki_blast_sprites(ki_blast: KiBlast):
	var animated_sprite = ki_blast.get_node("AnimatedSprite2D")
	if animated_sprite:
		animated_sprite.sprite_frames = TempSpriteGenerator.create_ki_blast_sprites()
		animated_sprite.play("ki_blast")

static func setup_kamehameha_sprites(kamehameha: Kamehameha):
	var animated_sprite = kamehameha.get_node("AnimatedSprite2D")
	if animated_sprite:
		animated_sprite.sprite_frames = TempSpriteGenerator.create_kamehameha_sprites()
		animated_sprite.play("kamehameha")

static func setup_effect_sprites(effect: Node2D, animation_name: String):
	var animated_sprite = effect.get_node("AnimatedSprite2D")
	if animated_sprite:
		animated_sprite.sprite_frames = TempSpriteGenerator.create_effect_sprites()
		animated_sprite.play(animation_name)