class_name WeaponData extends Resource

enum ACTION_TYPES {
	SELF_LOADING, ## Most type of weapons.
	REPEATING ## Bolt action, pump action and lever action weapons.
	}
enum FIRING_MODES {
	SINGLE, ## Single fire.
	AUTO, ## Automatic fire.
	BURST ## 3 round burst.
	}
enum RELOAD_TYPES {
	MAGAZINE, ## Uses a magazine or a clip to reload the weapon.
	SINGLE, ## Loads one projectile at time.
	HYBRID ## Uses a magazine when empty, reloads one projectile at time otherwise.
	}
enum WEAPON_TYPES {
	PISTOL, ## Pistols and revolvers.
	RIFLE, ## Assault rifles, DMR and carbines.
	SNIPER, ## Precion rifles and anti-material rifles.
	SHOTGUN, ## Shotguns.
	LMG, ## Light machine guns.
	SUB ## Sub machine guns.
	}

@export_group("Weapon info")
@export var weapon_name: String ## Weapon's name that will be displayed in-game.
@export var weapon_description: String ## Weapon's description, can be used to display a flavor text on player/merchant inventory.
@export var weapon_scene: PackedScene ## Weapon's scene that contains it's model and every node needed to function.
@export var weapon_type: WEAPON_TYPES = WEAPON_TYPES.RIFLE ## Weapon's type, only SHOTGUN type changes the weapon's behavior.
# Change to .OGG
@export var firing_sound: AudioStreamWAV ## The sound which is played when the weapon is fired.

@export_group("Model transform")
@export var model_rotation: Vector3 ## Custom model rotation.
@export var model_position: Vector3 ## Custom model position.
@export var model_scale: Vector3 ## Custom model scale.

@export_group("Weapon stats")
@export var ammo_type: AmmoClass ## The type of ammo this weapon uses.
@export var max_ammo: int = 30 ## Max amount of ammo this weapon magazine can hold, will be replaced in the future to a method to allow custom types of magazines.
@export var rounds_per_minute: int = 300 ## How fast the weapon fires.
@export var burst_count: int = 3 ## Amount of bullets fired on burst mode. Only used if burst_fire is TRUE.
@export var spread: int = 5 ## Affects only shotguns. How far a projectile can spread far from the center when firing a shotgun.
@export var recoil: Vector3 ## How much the camera rotates, X controls vertical movement, Y controls horizontal movement and Z controls how much the camera rotates (titls), higher values means more movement/rotation
@export var aim_recoil: Vector3 ## How much the camera rotates when the player is aiming, X controls vertical movement, Y controls horizontal movement and Z controls how much the camera rotates (titls), higher values means more movement/rotation
@export var custom_fov: int = 20 ## Target camera FoV when the player is aiming.

@export_group("Firing stats")
@export var reload_type: RELOAD_TYPES = RELOAD_TYPES.MAGAZINE ## How the weapons reload, by a magazine/clip, by putting one projectile at time, or a mix of both: magazine reload when empty, single when incomplete reload.
@export var action_type: ACTION_TYPES = ACTION_TYPES.SELF_LOADING ## Basically tells if the weapon needs to rack after each shot (Repeating) or not (Self Loading).
@export var default_firing_mode: FIRING_MODES = FIRING_MODES.SINGLE ## Firing mode that the weapon starts when it's created on the World.
@export var can_chamber:  bool = true ## If the weapon has a chamber and that chamber can hold an extra ammunition, leading to tactical reload.
@export var single_fire: bool = true ## If the weapon has a single fire mode.
@export var full_auto: bool = true ## If the weapon has automatic fire mode.
@export var burst_fire: bool = false ## If the weapon has a burst fire mode.
