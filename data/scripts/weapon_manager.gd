class_name WeaponManager extends Node3D

# Mandatory elements for the system to work
@export_group("Mandatory")
@export var weapon_holder: Node3D ## Which node will be responsible to hold the weapon model and render it.[br][br][color=red][b]CAUTION[/b][/color]: THE NODE CAN'T HAVE ANY CHILDREN.
@export var raycast: RayCast3D ## Raycast from wich we will check for collisions and call apropiate methods.
@export var inv: Inventory ## Inventory node to check for ammunition.
# Those options are optional and should only be given a value if the current user is a Player.
@export_group("Player only") 
@export var head: Node3D ## The node which holds the camera.
@export var cam: Camera3D ## [Camera3D] node.
@export var rig: Node3D ## Your first person rig scene.

signal playing_anim(anim_name: String)
signal weapon_changed(new_weapon: CurrentWeaponData)
signal aiming(aim: bool)

# How fast the weapon transition from aiming-not aiming.
const ADS_SPEED: int = 10
# Replace DEFAULT_PLAYER_FOV with some singleton holding player configs 
const DEFAULT_PLAYER_FOV: int = 75

var rof_timer: Timer
var audio_player: AudioStreamPlayer3D
# Reference to the current equipped weapon.
var current_weapon: CurrentWeaponData
# Direct reference to the WeaponData from current_weapon to reduce code lenght.
var data: WeaponData

var current_rotation: Vector3
var target_rotation: Vector3
var def_wpn_pos: Vector3

var pivot_sight_difference: float
var animation_player: AnimationPlayer

var is_reloading: bool = false
var trigger_down: bool = false
var break_reload: bool = false
var can_change: bool   = true
var is_aiming: bool    = false
var can_shoot: bool    = true

func _ready() -> void:
	def_wpn_pos = weapon_holder.position
	
	# Creates a Timer and AudioStreamPlayer3D as child. Used for weapon RoF and sound playing.
	rof_timer = Timer.new()
	add_child(rof_timer)
	audio_player = AudioStreamPlayer3D.new()
	add_child(audio_player)

func _physics_process(delta: float) -> void:
	if trigger_down:
		if current_weapon.firing_mode == data.FIRING_MODES.BURST: fire(data.burst_count)
		else: fire()
		if current_weapon.firing_mode != data.FIRING_MODES.AUTO: trigger_down = false
	
	# Recoil, how this will work for enemies?
	target_rotation = lerp(target_rotation, Vector3.ZERO, 25 * delta)
	current_rotation = lerp(current_rotation, target_rotation, 10 * delta)
	if head: head.rotation = current_rotation
	
	if cam: aim_down_sights(delta)

func update_weapon(weapon: CurrentWeaponData) -> void:
	if !can_change: return
	
	if is_reloading:
		is_reloading = false
		animation_player.stop()
	
	can_change = false
	is_aiming = false
	can_shoot = false
	
	if current_weapon: 
		if play_animation("store_weapon", false) == true: await animation_player.animation_finished
	
	for i in weapon_holder.get_children():
		i.queue_free()
	if weapon == current_weapon or weapon == null:
		current_weapon = null
		weapon_changed.emit(null)
		can_change = true
		return
	
	current_weapon = weapon
	weapon_changed.emit(weapon)
	data = current_weapon.data
	var model = load(data.weapon_scene.resource_path).instantiate()
	weapon_holder.add_child(model)
	
	animation_player = model.get_node("AnimationPlayer")
	pivot_sight_difference = model.position.y - model.get_node("SightCenter").position.y
	#particles = model.get_node("CPUParticles3D")
	
	if play_animation("equip_weapon", false) == true: await animation_player.animation_finished
	rof_timer.wait_time = 60/float(data.rounds_per_minute)
	audio_player.stream = data.firing_sound
	
	if data.model_position != Vector3.ZERO: model.position = data.model_position
	if data.model_rotation != Vector3.ZERO: model.rotation = data.model_rotation
	if data.model_scale    != Vector3.ZERO: model.scale    = data.model_scale 
	
	if weapon.new == true:
		weapon.new = false
		weapon.current_ammo = weapon.data.max_ammo
		weapon.firing_mode = weapon.data.default_firing_mode
	
	can_shoot = true
	can_change = true

func fire(shoots: int = 1) -> void:
	if data.reload_type != data.RELOAD_TYPES.MAGAZINE: check_reload_break()
	if !can_shoot or is_reloading: return
	if current_weapon.current_ammo <= 0: reload()
	
	can_shoot = false
	for i in shoots:
		if current_weapon.current_ammo == 0: break
		
		# Exclusive condition only for buckshot, we got no slug in this house
		if data.weapon_type == data.WEAPON_TYPES.SHOTGUN:
			for j in range(8):
				var random_spread: Vector3 = Vector3(randi_range(-data.spread, data.spread), randi_range(-data.spread, data.spread), 0)
				raycast.rotation_degrees = random_spread
				raycast.force_raycast_update()
		audio_player.play()
		#if particles: print("Oi") # REPLACE WITH PARTICLE STUFF
		current_weapon.current_ammo -= 1
		apply_recoil()
		play_animation("fire", true)
		
		rof_timer.start()
		await rof_timer.timeout
		
		if data.action_type == data.ACTION_TYPES.REPEATING:
			rack()
		else:
			can_shoot = true

func rack() -> void:
	if play_animation("rack", false) == true: await animation_player.animation_finished
	can_shoot = true

func apply_recoil() -> void:
	if is_aiming:
		target_rotation += Vector3(
			data.aim_recoil.x, 
			randf_range(-data.aim_recoil.y, data.aim_recoil.y), 
			randf_range(-data.aim_recoil.z, data.aim_recoil.z))
	else:
		target_rotation += Vector3(
			data.recoil.x, 
			randf_range(-data.recoil.y, data.recoil.y), 
			randf_range(-data.recoil.z, data.recoil.z))

func reload() -> void:
	if is_reloading || !can_shoot: return
	if inv.get_ammo_count(data.ammo_type) <= 0 || current_weapon.current_ammo == data.max_ammo + 1: return
	if current_weapon.current_ammo == data.max_ammo && !data.can_chamber: return
	
	is_reloading = true
	
	var is_empty: bool = true if current_weapon.current_ammo == 0 else false
	var reload_amount: int = data.max_ammo - current_weapon.current_ammo
	
	match data.reload_type:
		data.RELOAD_TYPES.MAGAZINE: reload_magazine(reload_amount, is_empty, data.can_chamber)
		data.RELOAD_TYPES.SINGLE: reload_single(reload_amount, is_empty, data.can_chamber)
		data.RELOAD_TYPES.HYBRID: 
			if current_weapon.current_ammo == 0:
				reload_magazine(reload_amount, is_empty, data.can_chamber) 
			else:
				reload_single(reload_amount, is_empty, data.can_chamber)

func reload_magazine(reload_amount: int, empty: bool, chamber: bool) -> void:
	if chamber && !empty: reload_amount += 1
	can_shoot = false
	
	if play_animation("reload_magazine", true) == true: await animation_player.animation_finished
	apply_reload_change(reload_amount)

func reload_single(reload_amount: int, empty: bool, chamber: bool) -> void:
	if chamber && !empty: reload_amount += 1
	can_shoot = false
	
	if play_animation("open", false) == true: await animation_player.animation_finished
	
	if empty:
		if play_animation("reload_projectile", false) == true: await animation_player.animation_finished
		current_weapon.current_ammo += 1
		reload_amount -= 1
		if play_animation("rack", false) == true: await animation_player.animation_finished
		inv.set_ammo_count(data.ammo_type, -1)
	
	for i in reload_amount:
		if inv.get_ammo_count(data.ammo_type) == 0 || break_reload: break
		if play_animation("reload_projectile", false) == true: await animation_player.animation_finished
		current_weapon.current_ammo += 1
		inv.set_ammo_count(data.ammo_type, -1)
		
	if play_animation("close", false) == true: await animation_player.animation_finished
	
	is_reloading = false
	can_shoot = true
	break_reload = false

func apply_reload_change(reload_amount: int) -> void:
	if(reload_amount > inv.get_ammo_count(data.ammo_type)):
		current_weapon.current_ammo += inv.get_ammo_count(data.ammo_type)
		inv.set_ammo_count(data.ammo_type, -reload_amount)
	else:
		current_weapon.current_ammo += reload_amount
		inv.set_ammo_count(data.ammo_type, -reload_amount)
	
	is_reloading = false
	can_shoot = true

func check_reload_break() -> void:
	if !is_reloading or data.reload_type == data.RELOAD_TYPES.MAGAZINE: return
	if data.reload_type == data.RELOAD_TYPES.HYBRID && current_weapon.current_ammo == 0: return
	break_reload = true

func change_aim() -> void:
	is_aiming = !is_aiming
	aiming.emit(is_aiming)

func aim_down_sights(delta: float) -> void:
	var cam_fov: int = data.custom_fov if is_aiming else DEFAULT_PLAYER_FOV
	var wpn_pos: Vector3 = Vector3(0, 0 + pivot_sight_difference, weapon_holder.position.z) \
		if is_aiming else def_wpn_pos
	var rig_pos: Vector3 = Vector3(-def_wpn_pos.x, -def_wpn_pos.y + pivot_sight_difference, 0) \
		if is_aiming else Vector3.ZERO
	
	cam.fov = move_toward(cam.fov, cam_fov, 10)
	weapon_holder.position = lerp(weapon_holder.position, wpn_pos, ADS_SPEED * delta)
	rig.position = lerp(rig.position, rig_pos, ADS_SPEED * delta)

func change_fire_mode() -> void:
	if is_reloading || trigger_down: return
	
	match current_weapon.firing_mode:
		data.FIRING_MODES.SINGLE: 
			if data.full_auto:
				current_weapon.firing_mode = data.FIRING_MODES.AUTO
			elif data.burst_fire:
				current_weapon.firing_mode = data.FIRING_MODES.BURST
			else:
				return
		data.FIRING_MODES.AUTO:
			if data.burst_fire:
				current_weapon.firing_mode = data.FIRING_MODES.BURST
			elif data.single_fire:
				current_weapon.firing_mode = data.FIRING_MODES.SINGLE
			else:
				return
		data.FIRING_MODES.BURST:
			if data.single_fire:
				current_weapon.firing_mode = data.FIRING_MODES.SINGLE
			elif data.full_auto:
				current_weapon.firing_mode = data.FIRING_MODES.AUTO
			else:
				return

func play_animation(anim_name: String, force: bool, send_out_a_signal: bool = false) -> bool:
	# My Arecibo
	if !animation_player.has_animation(anim_name):
		printerr("No animation found with name: " + anim_name + " on weapon: " + data.weapon_name)
		return false
	
	if send_out_a_signal: playing_anim.emit(anim_name)
	if force == true: animation_player.stop()
	animation_player.play(anim_name)
	return true
