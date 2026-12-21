class_name MainGame
extends Node

## Main entry point for the game.
## Responsible for setting up teh World layers and coordinating high-level systems

const LEVEL_SCENE_UID     : String = "uid://cuvxplv7nn65r"
const COUNT_SCORE_UID     : String = "uid://b3m4a6w6q6764"
const MAIN_MENU_SCENE     : String = "uid://cugbd0gchmoe7"
const PAUSE_MENU_SCENE    : String = "uid://dn8fo0dsajirv"
const SHOP_HUB_UID        : String = "uid://bjo3rstmax8wa"
const GAME_OVER_UID       : String = "uid://cqy2c0p8rbfgv"

const PLAYER_SCENE_UID    : String = "uid://bovh403sqglwm"
const HUD_SCENE_UID       : String = "uid://dnof5csgfeu1f"

const FADE_SCENE_UID      : String = "uid://dm0tmox46yh5l"

const STARTING_DIFFICULTY : int = 2

var player         : Player = null
var asteroid       : Destructor = null
var hud            : Control = null
var fadeTransition : CanvasLayer = null
  
var _current_level : BaseLevel = null
var _current_menu  : BaseMenu = null

var rng = RandomNumberGenerator.new()

# Game World root nodes
@onready var level_root  : Node2D = $World/LevelRoot
@onready var entity_root : Node2D = $World/EntityRoot
@onready var effect_root : Node2D = $World/EffectRoot

# UI Root Nodes
@onready var hud_root        : Control = $HudLayer/HudRoot
@onready var pause_root      : Control = $PauseLayer/PauseRoot
@onready var transition_root : Control = $TransitionLayer/TransitionRoot

# System Nodes
@onready var level_end_timer     : Timer = $Systems/LevelEndTimer
@onready var fire_cooldown_timer : Timer = $Systems/FireCooldownTimer
@onready var asteroid_manager    : Node  = $Systems/AsteroidManager

# Preload Scenes
@onready var laser          = preload("res://Scenes/Laser/laser.tscn")
@onready var safeLaser      = preload("res://Scenes/Laser/safeLaser.tscn")
@onready var money_crystal  = preload("res://Scenes/Crystals/MoneyCrystal/MoneyCrystal.tscn")
@onready var health_crystal = preload("res://Scenes/Crystals/HealthCrystal/HealthCrystal.tscn")

# State
var score             : int = 0
var overallScore      : int = 0
var lives             : int = 3
var money             : int = 0
var current_level     : int = 1

func _ready() -> void:
	load_level(MAIN_MENU_SCENE)
	load_menu(PAUSE_MENU_SCENE)
	load_transitions()


func _process(_delta):
	if Input.is_action_just_pressed("debug_destroy_ass"):
		debug_destroy_asteroids()
	
	if Input.is_action_just_pressed("debug_finish_level"):
		debug_finish_level()
	
	if Input.is_action_just_pressed("debug_add_money"):
		debug_money_added()


func load_menu(menu_scene: String) -> void:
	_deferred_load_menu.call_deferred(menu_scene)


func _deferred_load_menu(menu_scene_uid : String) -> void:
	if _current_menu != null:
		_current_menu.queue_free()
		_current_menu = null

	await get_tree().process_frame

	var new_menu_packed : PackedScene =\
		ResourceLoader.load(menu_scene_uid, "PackedScene") as PackedScene

	if new_menu_packed == null:
		push_error("Could not load menu as a packed scene" + menu_scene_uid)
		return

	_current_menu = new_menu_packed.instantiate() as BaseMenu

	if _current_menu is PauseMenu:
		_current_menu.request_main_menu.connect(_on_request_main_menu)

	pause_root.add_child(_current_menu)

func close_menu():
	_deferred_close_menu.call_deferred()

func _deferred_close_menu():
	if _current_menu != null:
		_current_menu.queue_free()
		_current_menu = null


func load_transitions() -> void:
	var new_fade_packed : PackedScene =\
	ResourceLoader.load(FADE_SCENE_UID, "PackedScene") as PackedScene

	if new_fade_packed == null:
		push_error("Could not load fade transition as a packed scene" + FADE_SCENE_UID)
		return

	fadeTransition = new_fade_packed.instantiate() as CanvasLayer
	transition_root.add_child(fadeTransition)


func _init_player() -> void:
	var player_scene : PackedScene = ResourceLoader.load(PLAYER_SCENE_UID) as PackedScene
	if player_scene == null:
		push_error("Could not load playerscene: " + PLAYER_SCENE_UID)
		return
	
	player = player_scene.instantiate() as Player
	if player == null:
		push_error("Loaded player scene does not extend player or DNE: " + PLAYER_SCENE_UID)
		return
	
	# TODO: make a setup() method for easier setting of Player properties
	player.health = 3
	
	
	# Connecting Player Signals
	player.update_health.connect(_on_update_health)
	player.laser_fired.connect(_on_laser_fired)
	player.died.connect(_on_player_died)
	player.collect_health.connect(_on_health_added)
	player.collect_money.connect(_on_money_added)
	player.deduct_money.connect(_on_deduct_money)
	player.max_health_changed.connect(_on_max_health_changed)
	
	entity_root.call_deferred("add_child", player)


func _init_hud() -> void:
	var hud_scene : PackedScene = ResourceLoader.load(HUD_SCENE_UID) as PackedScene
	if hud_scene == null:
		push_error("Could not load hudscene: " + HUD_SCENE_UID)
		return
	
	hud = hud_scene.instantiate() as Control
	if hud == null:
		push_error("Loaded hud scene does not extend Control or DNE: " + HUD_SCENE_UID)
		return
	
	hud_root.add_child(hud)
	hud.update_level_label(current_level)
	hud.update_lives_label(lives)
	hud.update_score_label(0)


## Called for loading a level scene.
## NOTE: The input level_scene must extend BaseLevel
func load_level(level_scene : String) -> void:
	# Make sure this is called during idle time
	_deferred_load_level.call_deferred(level_scene)


func _deferred_load_level(level_scene_uid : String) -> void:
	
	if _current_level != null:
		_current_level.queue_free()
		_current_level = null
	
	#Allow the old level to finish freeing before adding the new one
	await get_tree().process_frame
	
	var new_level_packed : PackedScene =\
		ResourceLoader.load(level_scene_uid, "PackedScene") as PackedScene
	
	if new_level_packed == null:
		push_error("Could not load level as a packed scene: " + level_scene_uid)
		return
		#TODO (main menu) : Should have fall back scene
	
	_current_level = new_level_packed.instantiate() as BaseLevel
	
	_current_level.request_scene_change.connect(_on_request_scene_change)
	_current_level.complete_current_level.connect(_on_complete_current_level)
	
	# Level is the main gameplay level (I'm too lazy to change the name right now)
	if _current_level is Level:
		_current_level.num_asteroids = STARTING_DIFFICULTY + current_level
		_current_level.spawn_asteroid_request.connect(on_spawn_asteroid_request)
	
	if _current_level is CountScoreLevel:
		_current_level.currentScore = overallScore
		_current_level.levelScore = score
		_current_level.reset_level_score.connect(_on_reset_level_score)
		_current_level.set_overall_score.connect(_on_set_overall_score)
	
	if _current_level is GameOverLevel:
		_current_level.request_main_menu.connect(_on_request_main_menu)
		_current_level.set_game_score.connect(_int_on_set_overall_score)
	
	if _current_level is MainMenu:
		_current_level.start_game.connect(_on_start_game)
	
	level_root.add_child(_current_level)
	
	#Allow level to fully proces before accessing it
	await get_tree().process_frame
	if level_scene_uid != GAME_OVER_UID && level_scene_uid != MAIN_MENU_SCENE:
		_place_player_at_level_spawn()


func _on_request_scene_change(levelUid : String) -> void:
	await fadeTransition.fade(1.0, 1.0).finished
	
	if player != null:
		player.reset_position()
	
	load_level(levelUid)
	if levelUid != GAME_OVER_UID && levelUid != MAIN_MENU_SCENE:
		_place_player_at_level_spawn()
	
	fadeTransition.fade(0, 0.5)


func _on_complete_current_level() -> void:
	_complete_level()


## Finds the default spawn location in currently loaded leevl, and places
## the player at that position 
func _place_player_at_level_spawn() -> void:
	if player == null:
		push_error("Cannot place player in level because player is null")
		return
	if _current_level == null:
		push_error("Cannot place player into level because level is null")
		print("The current level is null")
		return
	
	player.global_position = _current_level.get_default_player_spawn()


func _on_laser_fired(position : Vector2, rotation : float, safeEnabled : bool, triEnabled : bool, longEnabled : bool) -> void:
	
	if !fire_cooldown_timer.is_stopped():
		return
	
	fire_cooldown_timer.start()
	
	var l
	var l2
	var l3
	var laser_lifespan : float = 2.15 if longEnabled else 1.15
	if safeEnabled:
		l = safeLaser.instantiate()
		if triEnabled:
			l2 = safeLaser.instantiate()
			l3 = safeLaser.instantiate()
	else:
		l = laser.instantiate()
		if triEnabled:
			l2 = safeLaser.instantiate()
			l3 = safeLaser.instantiate()
	
	
	spawn_laser(position, rotation, laser_lifespan, l)
	
	if triEnabled:
		spawn_laser(position, rotation + 0.2, laser_lifespan, l2)
		spawn_laser(position, rotation - 0.2, laser_lifespan, l3)


func spawn_laser(position : Vector2, rotation : float, lifespan : float, instantiatedLaser):
	instantiatedLaser.global_position = position
	instantiatedLaser.rotation = rotation
	instantiatedLaser.timer_length = lifespan
	entity_root.add_child(instantiatedLaser)

# Spawn any number of asteroids based on the number of positions received.
# positionx : An array of one or more positions
# assType   : What concrete class the asteroid is (Asteroid_lg, Asteroid_md, Asteroid_sm)
#
func on_spawn_asteroid_request(positionx : Array, assType : Script) -> void:
	for position in positionx:
		var new_asteroid
		if assType == Asteroid_lg:
			new_asteroid = asteroid_manager.asteroid_lg.instantiate()
			asteroid_manager.setup_asteroid(new_asteroid, position)
		elif assType == Asteroid_md:
			new_asteroid = asteroid_manager.asteroid_md.instantiate()
			asteroid_manager.setup_asteroid(new_asteroid, position)
		elif assType == Asteroid_sm:
			new_asteroid = asteroid_manager.asteroid_sm.instantiate()
			asteroid_manager.setup_asteroid(new_asteroid, position)

func spawn_crystal(position: Vector2, crystalType : PackedScene):
	var new_crystal = crystalType.instantiate()
	new_crystal.position = position
	entity_root.call_deferred("add_child", new_crystal)

func _on_money_added():
	money += 1
	hud.update_money_label(money)

func _on_deduct_money(amount : int):
	money -= amount
	hud.update_money_label(money)

func _update_money(amount: int):
	money = amount
	hud.update_money_label(money)

func _on_health_added(health : int):
	hud.update_shield_bar(health)

func _on_update_score(points : int):
	score += points


func _on_update_health(health : int):
	hud.update_shield_bar(health)

func _on_max_health_changed(newMax : int):
	hud.update_shield_bar_max(newMax)


func _on_player_died(position : Vector2):
	lives -= 1
	hud.update_lives_label(lives)
	hud.update_shield_bar_max(3)
	var droppedMoney = int(money * 0.75)
	for crystal in droppedMoney:
		print(crystal)
		spawn_crystal(position, money_crystal)
	_update_money(0)
	
	
	
	if lives < 1:
		game_over()
	else:
		_init_player()
		_place_player_at_level_spawn()


func _on_start_game():
	_reset_game()
	
	_init_hud()
	
	_init_player()
	
	load_level(LEVEL_SCENE_UID)

func _reset_game():
	score = 0
	overallScore = 0
	lives = 3
	money = 0
	current_level = 1

func update_score(points : int):
	score += points
	hud.update_score_label(score)

func _on_set_overall_score(newScore : int):
	overallScore = newScore

func _int_on_set_overall_score():
	overallScore += score

func _on_reset_level_score():
	score = 0
	hud.update_score_label(score)

# Check if there are any asteroids left in EntityRoot, if there aren't end the level.
func _on_level_end_timer_timeout():
	var entities = entity_root.get_children()
	for entity in entities:
		if entity is Asteroid_lg or entity is Asteroid_md or entity is Asteroid_sm:
			return
	_complete_level()


func _complete_level():
	await fadeTransition.fade(1.0, 1.0).finished
	var entities = entity_root.get_children()
	
	# Hide the controls on the first level change
	hud.hide_controls()
	
	# Iterate the level number after you're done shopping
	if _current_level is Level:
		# Clear crystals / enemies from the entity root
		for entity in entities:
			if entity is Player:
				continue
			entity.queue_free()
		load_level(COUNT_SCORE_UID)
	elif _current_level is CountScoreLevel:
		load_level(SHOP_HUB_UID)
	elif _current_level is ShopHubLevel:
		up_level()
		hud.update_level_label(current_level)
		load_level(LEVEL_SCENE_UID)
	
	if player != null:
		player.reset_position()
	
	fadeTransition.fade(0, 0.5)

func up_level():
	current_level += 1

func game_over():
	await fadeTransition.fade(1.0, 1.0).finished
	var entities = entity_root.get_children()
	for entity in entities:
		entity.queue_free()
	load_level(GAME_OVER_UID)


func _on_request_main_menu():	
	await fadeTransition.fade(1.0, 1.0).finished
	
	if is_instance_valid(hud):
		hud.queue_free()
		hud = null
	
	await _deferred_load_level(MAIN_MENU_SCENE)
	clear_entities()
	
	fadeTransition.fade(0, 0.5)


func clear_entities():
	for child in entity_root.get_children():
		child.queue_free()

### DEBUG ACTIONS ###

func debug_destroy_asteroids():
		var entities = entity_root.get_children()
		for entity in entities:
			if (entity is Asteroid_lg || entity is Asteroid_md || entity is Asteroid_sm):
				entity.destroy()

func debug_finish_level():
	_complete_level()

func debug_money_added():
	money += 5
	hud.update_money_label(money)


























