class_name WeaponData extends Resource

enum ACTION_TYPES {SELF_LOADING, REPEATING}
enum FIRING_MODES {SINGLE, AUTO, BURST}
enum RELOAD_TYPES {MAGAZINE, SINGLE, HYBRID}
enum WEAPON_TYPES {PISTOL, RIFLE, SNIPER, SHOTGUN, LMG, SUB}

@export_group("Weapon info")
@export var weapon_name: String
@export var weapon_description: String
@export var weapon_scene: PackedScene
@export var weapon_type: WEAPON_TYPES = WEAPON_TYPES.RIFLE
@export var firing_sound: AudioStreamWAV # Change to .OGG
#@export var reload_sound: AudioStreamWAV

@export_group("Model transform")
@export var model_rotation: Vector3
@export var model_position: Vector3
@export var model_scale: Vector3

@export_group("Weapon stats")
@export var ammo_type: AmmoClass
@export var max_ammo: int = 30
@export var rounds_per_minute: int = 300
@export var spread: int = 5
## How much the camera rotates, X controls vertical movement, Y controls horizontal movement and Z controls how much the camera rotates (titls), higher values means more movement/rotation
@export var recoil: Vector3
## How much the camera rotates when the player is aiming, X controls vertical movement, Y controls horizontal movement and Z controls how much the camera rotates (titls), higher values means more movement/rotation
@export var aim_recoil: Vector3
## Target camera FoV when the player is aiming.
@export var custom_fov: int = 20

@export_group("Firing stats")
## How the weapons reload, by a magazine/clip, by putting one projectile at time, or a mix of both: magazine reload when empty, single when incomplete reload.
@export var reload_type: RELOAD_TYPES = RELOAD_TYPES.MAGAZINE
@export var action_type: ACTION_TYPES = ACTION_TYPES.SELF_LOADING
@export var default_firing_mode: FIRING_MODES = FIRING_MODES.SINGLE
## If the weapon has a chamber and that chamber can hold an extra ammunition, leading to tactical reload.
@export var can_chamber:  bool = true
## If the weapon has a single fire mode.
@export var single_fire: bool = true
## If the weapon has automatic fire mode.
@export var full_auto: bool = true
## If the weapon has a burst fire mode.
@export var burst_fire: bool = false
