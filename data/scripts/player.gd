extends CharacterBody3D

# References for player camera, to apply recoil and camera shake, and WeaponManager node for all
# weapon related stuff.
@export var camera: Camera3D
@export var weapon_manager: WeaponManager

# How fast the camera moves when the player moves mouse, put it on a player settings file.
const MOUSE_SENSITIVITY = 0.01

var mouse_input: Vector2

# Reference to the current weapon, not really needed, only used to reduce code line size.
var crt_wpn: CurrentWeaponData

# Only for debugging purposes, replace with a proper HUD.
@onready var firing_mode: Label = $HUD/VBoxContainer/FiringMode
@onready var ammo: Label = $HUD/VBoxContainer/Ammo
@onready var reserves: Label = $HUD/VBoxContainer/Reserves
@onready var inventory: Inventory = $Inventory

@onready var animation_tree: AnimationTree = $AnimationTree

const _9MM = preload("uid://yld0m44qovmr")
const _12G = preload("uid://dhtydrcmn8sv0")
const _556 = preload("uid://vqlf7ifpydho")
const _762 = preload("uid://duo0clc34kxpd")

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	weapon_manager.playing_anim.connect(play_animation_)
	weapon_manager.weapon_changed.connect(change_wpn_)
	inventory.register_ammo(_9MM, 60)
	inventory.register_ammo(_12G, 30)
	inventory.register_ammo(_556, 300)
	inventory.register_ammo(_762, 25)

func _input(event: InputEvent) -> void:
	# All weapons related code, first we check if we have a weapon equiped.
	if crt_wpn:
		if event.is_action_pressed("shoot"):
			weapon_manager.trigger_down = true
		if event.is_action_released("shoot"):
			weapon_manager.trigger_down = false
		if event.is_action_pressed("aim_down_sights"):
			weapon_manager.change_aim()
		if event.is_action_pressed("reload"):
			weapon_manager.reload()
		if event.is_action_pressed("change_fire_mode"):
			weapon_manager.change_fire_mode()
	
	# Weapon equipping.
	if event.is_action_pressed("slot_1"):
		weapon_manager.update_weapon(inventory.slot_1)
	elif event.is_action_pressed("slot_2"):
		weapon_manager.update_weapon(inventory.slot_2)
	elif event.is_action_pressed("slot_3"):
		weapon_manager.update_weapon(inventory.slot_3)
	elif event.is_action_pressed("slot_4"):
		weapon_manager.update_weapon(inventory.slot_4)
	elif event.is_action_pressed("slot_5"):
		weapon_manager.update_weapon(inventory.slot_5)
	
	# Debugging purposes.
	if event.is_action_pressed("ui_up"):
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	if event.is_action_released("ui_down"):
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	if event.is_action_pressed("ui_cancel"):
		get_tree().quit()
	
	# Basic FPS camera
	if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		player_look(event.relative)

func _process(_delta: float) -> void:
	# Only for debugging purposes, replace with a proper HUD
	if crt_wpn:
		#if weapon_manager.is_aiming: 
			#animation_tree.set("parameters/Aim/blend_amount", move_toward(animation_tree.get("parameters/Aim/blend_amount"), 1, 0.1))
		#else:
			#animation_tree.set("parameters/Aim/blend_amount", move_toward(animation_tree.get("parameters/Aim/blend_amount"), 0, 0.1))
		animation_tree.set("parameters/IdleHold/blend_amount", move_toward(animation_tree.get("parameters/IdleHold/blend_amount"), 1, 0.1))
		if crt_wpn.current_ammo > crt_wpn.data.max_ammo:
			ammo.text = str(crt_wpn.data.max_ammo) + " + " + str(crt_wpn.current_ammo - crt_wpn.data.max_ammo) + " / " + str(crt_wpn.data.max_ammo)
		else:
			ammo.text = str(crt_wpn.current_ammo) + " / " + str(crt_wpn.data.max_ammo)
		reserves.text = str(inventory.get_ammo_count(crt_wpn.data.ammo_type))
		firing_mode.text = str(crt_wpn.data.FIRING_MODES.find_key(weapon_manager.current_weapon.firing_mode))
	else:
		animation_tree.set("parameters/IdleHold/blend_amount", move_toward(animation_tree.get("parameters/IdleHold/blend_amount"), 0, 0.1))
		firing_mode.text = "---"
		ammo.text = "-- / --"
		reserves.text = "---"

func player_look(pixels: Vector2) -> void:
	self.rotate_y(-pixels.x * MOUSE_SENSITIVITY)
	camera.rotation.x = clampf(camera.rotation.x - pixels.y * MOUSE_SENSITIVITY, deg_to_rad(-40), deg_to_rad(40))
	mouse_input = pixels

# Used to sync animations betwix player model and weapon model.
func play_animation_(anim_name: String) -> void:
	print(anim_name)

# Update current weapon reference
func change_wpn_(new_weapon: CurrentWeaponData) -> void:
	crt_wpn = new_weapon 
