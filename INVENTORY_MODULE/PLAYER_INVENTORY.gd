class_name Inventory extends Node
# Generic inventory, replace with a proper one

var ammo_inv: Dictionary = {}

var slot_1: CurrentWeaponData
var slot_2: CurrentWeaponData
var slot_3: CurrentWeaponData
var slot_4: CurrentWeaponData
var slot_5: CurrentWeaponData

# References to the weapons, all of then are a CurrentWeaponData resource.
const WEAPON_1 = preload("uid://bmb56ahs7px4m")
const WEAPON_2 = preload("uid://b7rbf8dkbg00x")
const WEAPON_3 = preload("uid://bwl6cx15stch4")
const WEAPON_4 = preload("uid://c8iqufe54yesl")
const WEAPON_5 = preload("uid://uhbagq08s6ba")

func _ready() -> void:
	slot_1 = WEAPON_1
	slot_2 = WEAPON_2
	slot_3 = WEAPON_3
	slot_4 = WEAPON_4
	slot_5 = WEAPON_5

func register_ammo(ammo: AmmoClass, amount: int = 0) -> void:
	ammo_inv[ammo.caliber_id] = amount
	#if ammo_inv[ammo.caliber_id] < 0: ammo_inv[ammo.caliber_id] = 0

func get_ammo_count(ammo_type: AmmoClass) -> int:
	if !ammo_type:
		printerr("AmmoClass not found: " + str(ammo_type))
		return 0
	if !ammo_inv.find_key(ammo_type.caliber_id): register_ammo(ammo_type)
	return ammo_inv[ammo_type.caliber_id]

func set_ammo_count(ammo_type: AmmoClass, amount: int) -> void:
	if !ammo_type: 
		printerr("AmmoClass not found: " + str(ammo_type))
		return
	if !ammo_inv.find_key(ammo_type.caliber_id): register_ammo(ammo_type, amount)
	ammo_inv[ammo_type.caliber_id] += amount
