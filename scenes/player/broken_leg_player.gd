extends Node3D
class_name BrokenLegPlayer

const SCHEME_01 = preload("res://scenes/player/controls/simple_01_getting_over_it.gd")
const SCHEME_02 = preload("res://scenes/player/controls/simple_02_golf_putt.gd")
const SCHEME_03 = preload("res://scenes/player/controls/simple_03_qwop_rhythm.gd")
const SCHEME_04 = preload("res://scenes/player/controls/simple_04_mario_arcade.gd")
const SCHEME_05 = preload("res://scenes/player/controls/simple_05_chained_tug.gd")
const SCHEME_06 = preload("res://scenes/player/controls/simple_06_pogostuck.gd")
const SCHEME_07 = preload("res://scenes/player/controls/simple_07_angry_birds.gd")
const SCHEME_08 = preload("res://scenes/player/controls/simple_08_spiderman_swing.gd")
const SCHEME_09 = preload("res://scenes/player/controls/simple_09_fall_guys_dive.gd")
const SCHEME_10 = preload("res://scenes/player/controls/simple_10_diablo_click.gd")
const SCHEME_LIFECYCLE = preload("res://scenes/player/controls/lifecycle_cast_vault.gd")

const SCHEME_CLASSES := [
	SCHEME_01,
	SCHEME_02,
	SCHEME_03,
	SCHEME_LIFECYCLE,
	SCHEME_05,
	SCHEME_06,
	SCHEME_07,
	SCHEME_08,
	SCHEME_09,
	SCHEME_10,
]

const DEFAULT_SCHEME_INDEX: int = 3
const YOUNG_WALK_CRAWL_SCRIPT = preload("res://scenes/player/controls/young_walk_crawl.gd")
const YOUNG_HEALTH_HUD_SCRIPT = preload("res://scenes/ui/young_health_hud.gd")
const AgePowerupCatalog := preload("res://scenes/afterlife/age_powerup_catalog.gd")
const YoungMeleePickup := preload("res://scenes/levels/young_melee_pickup.gd")

enum AgeStage {
	YOUNG = 0,
	MIDDLE_AGE = 1,
	OLD = 2,
}

enum PlayerState {
	CLIMBING = 0,
	SKY_LAUNCH_DEATH = 1,
	AFTERLIFE_FERRY = 2,
	WATER_GRABBED = 3,
}

## Exposed physics tuning parameters for rapid squad playtesting.
@export_group("Body & Third Leg Masses")
@export var torso_mass: float = 2.6
@export var thigh_mass: float = 5.0
@export var shin_mass: float = 6.4
@export var foot_mass: float = 4.0

@export_group("Tumble & Respawn")
@export var fall_drop_for_tumble: float = 3.5
@export var respawn_y_threshold: float = -12.0

@export_group("Sky-Launch Death")
@export var sky_launch_duration: float = 2.1
@export var death_explosion_speed: float = 3.8
@export var death_explosion_up_pop: float = 3.2

@export_group("Health & Melee")
@export var max_hp: int = 100
@export var damage_invuln_duration: float = 1.15
@export var young_max_hp: int = 3
@export var young_bite_invuln_duration: float = 1.25
@export var young_melee_swing_duration: float = 0.28
@export var young_melee_swing_cooldown: float = 0.36
@export var young_melee_direct_range: float = 2.4
@export var young_melee_glancing_range: float = 3.6

signal stats_updated(
	altitude: float,
	best_altitude: float,
	tumbles: int,
	bar_title: String,
	bar_ratio: float,
	is_bracing: bool,
	status_text: String
)
signal tool_hud_updated(prompt_text: String, powerup_active: bool, alert_text: String)
signal summit_reached()
signal death_sky_launch_started(reason: String)
signal sky_launch_completed()
signal manual_respawn_requested()

@onready var torso: RigidBody3D = $Torso
@onready var giant_thigh: RigidBody3D = $GiantThigh
@onready var broken_shin: RigidBody3D = $BrokenShin
@onready var giant_foot: RigidBody3D = $GiantFoot
@onready var camera_rig: Node3D = $CameraRig
@onready var camera: Camera3D = $CameraRig/SpringArm3D/Camera3D
@onready var grab_tether: MeshInstance3D = $GrabTether
@onready var grab_target_marker: MeshInstance3D = $GrabTargetMarker

var _spawn_transforms: Dictionary = {}
var _baseline_damping: Dictionary = {}
var _torso_mat: PhysicsMaterial
var _tether_mat: StandardMaterial3D
var _best_altitude: float = 0.0
var _peak_since_tumble: float = 0.0
var _tumbles: int = 0
var _won: bool = false
var _start_y: float = 0.0

var _player_state: int = PlayerState.CLIMBING
var _sky_launch_timer: float = 0.0
var _sky_launch_completed_emitted: bool = false
var _joint_cache: Array[Dictionary] = []
var _is_dismembered: bool = false
var _pending_joint_reattach: bool = false
var _pending_scale_reattach: bool = false
var _pending_unfreeze_frames: int = 0
var _last_teleport_xform: Transform3D = Transform3D.IDENTITY
var _hip_local_pos: Vector3 = Vector3(0.0, -0.30, 0.16)
var _leg_body_offsets: Dictionary = {}
var _leg_collider_baselines: Array[Dictionary] = []
var _applied_third_leg_scale: float = -1.0
var _age_stage: int = AgeStage.MIDDLE_AGE
var _saved_adult_scheme_index: int = DEFAULT_SCHEME_INDEX
var _third_leg_collision_cache: Dictionary = {}
var _red_fx_root: Node3D = null
var _red_particles: Array[Dictionary] = []
var _physics_gibs: Array[RigidBody3D] = []
var _red_mat: StandardMaterial3D = null
var _red_cloud_mat: StandardMaterial3D = null
var _red_drip_timer: float = 0.0

# Active Control Scheme instance
var _scheme_index: int = -1
var _active_scheme: Variant = null

# Active Chariot Power-Up state
var _active_wheelbarrow: Node3D = null
var _alert_text: String = ""
var _alert_timer: float = 0.0

# Dynamic 3rd-leg scaling (Adult defaults BIG, Old defaults SMALL; ED Pill / Wank It persist until next checkpoint/pickup/reset)
var _base_third_leg_scale: float = 1.35
var _elixir_scale: float = 1.0
var _elixir_timer: float = 0.0
var _hitstop_timer: float = 0.0
var _dust_puffs: Array[Dictionary] = []
var _dust_mat: StandardMaterial3D = null
var _age_powerups: Dictionary = {}  # age_stage (int) -> active powerup Dictionary (persists for that Age!)

# Unified Health (all 3 Ages) & Young Melee Weapon state
var _hp: int = 100
var _max_hp: int = 100
var _damage_invuln_timer: float = 0.0
var _young_health_hud: CanvasLayer = null
var _young_melee_weapon_id: String = ""
var _young_melee_weapon_name: String = ""
var _young_melee_spec: Dictionary = {}
var _melee_weapon_pivot: Node3D = null
var _melee_swing_timer: float = 0.0
var _melee_swing_cooldown_timer: float = 0.0

# 3D Drop-Shadow Landing Ring (helps players judge 3D platform landings)
var _drop_shadow_root: Node3D = null

# Active moving-platform rider velocity lock (so flat moving platforms feel like solid ground)
var _platform_carry_vel: Vector3 = Vector3.ZERO
var _platform_carry_frames: int = 0
var _prev_torso_world_pos: Vector3 = Vector3.INF


func set_platform_carry(plat_vel: Vector3) -> void:
	if plat_vel.is_finite():
		_platform_carry_vel = plat_vel
		_platform_carry_frames = 3


func get_platform_carry_vel() -> Vector3:
	return _platform_carry_vel if _platform_carry_frames > 0 else Vector3.ZERO


func _ready() -> void:
	_apply_masses()
	_torso_mat = PhysicsMaterial.new()
	_torso_mat.friction = 0.75
	_torso_mat.bounce = 0.05
	torso.physics_material_override = _torso_mat

	_tether_mat = StandardMaterial3D.new()
	_tether_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_tether_mat.albedo_color = Color(1.0, 0.86, 0.2, 1.0)
	grab_tether.material_override = _tether_mat
	grab_target_marker.material_override = _tether_mat

	for body in _all_bodies():
		_spawn_transforms[body] = body.global_transform
		_baseline_damping[body] = {
			"linear": body.linear_damp,
			"angular": body.angular_damp,
		}
	for ccd_body in [torso, giant_thigh, broken_shin, giant_foot]:
		if is_instance_valid(ccd_body):
			ccd_body.continuous_cd = true
	for leg_body in [giant_thigh, broken_shin, giant_foot]:
		if is_instance_valid(leg_body):
			_third_leg_collision_cache[leg_body] = {
				"layer": leg_body.collision_layer,
				"mask": leg_body.collision_mask,
			}
	_start_y = torso.global_position.y
	_cache_rig_joints()
	_cache_third_leg_baselines()

	if _active_scheme == null:
		set_control_scheme(DEFAULT_SCHEME_INDEX)
	_apply_third_leg_scale_visuals(get_third_leg_scale())

	if not is_in_group("players"):
		add_to_group("players")
	_max_hp = maxi(1, max_hp)
	_hp = _max_hp
	_damage_invuln_timer = 0.0
	_young_health_hud = YOUNG_HEALTH_HUD_SCRIPT.new()
	_young_health_hud.name = "YoungHealthHud"
	add_child(_young_health_hud)
	_sync_young_hud(false)
	_setup_drop_shadow_ring()


func _apply_masses() -> void:
	torso.mass = torso_mass
	giant_thigh.mass = thigh_mass
	broken_shin.mass = shin_mass
	giant_foot.mass = foot_mass


func _all_bodies() -> Array[RigidBody3D]:
	if _age_stage == AgeStage.YOUNG:
		return [torso]
	return [torso, giant_thigh, broken_shin, giant_foot]


func get_age_stage() -> int:
	return _age_stage


func set_age_stage(stage: int) -> Dictionary:
	var clamped_stage := clampi(stage, AgeStage.YOUNG, AgeStage.OLD)
	if clamped_stage == _age_stage:
		_reset_young_health()
		_sync_young_hud(false)
		if _age_stage == AgeStage.YOUNG:
			return {
				"name": str(YOUNG_WALK_CRAWL_SCRIPT.get_display_name()),
				"help": str(YOUNG_WALK_CRAWL_SCRIPT.get_controls_help()),
			}
		return set_control_scheme(_scheme_index if _scheme_index >= 0 else DEFAULT_SCHEME_INDEX)

	_age_stage = clamped_stage
	_reset_young_health()

	if _age_stage == AgeStage.YOUNG:
		# Save adult scheme so toggling back restores it seamlessly.
		_saved_adult_scheme_index = _scheme_index if _scheme_index >= 0 else DEFAULT_SCHEME_INDEX
		_set_third_leg_enabled(false)
		if _active_scheme != null:
			_active_scheme.deactivate(self)
		hide_tether()
		_active_scheme = YOUNG_WALK_CRAWL_SCRIPT.new()
		_active_scheme.activate(self)
		_sync_young_hud(false)
		return {
			"name": str(YOUNG_WALK_CRAWL_SCRIPT.get_display_name()),
			"help": str(YOUNG_WALK_CRAWL_SCRIPT.get_controls_help()),
		}
	else:
		_clear_young_melee_weapon()
		_elixir_timer = 0.0
		_base_third_leg_scale = 0.48 if _age_stage == AgeStage.OLD else 1.35
		_set_third_leg_enabled(true)
		_apply_third_leg_scale_visuals(get_third_leg_scale())
		_sync_young_hud(false)
		var restore_idx: int = _saved_adult_scheme_index if _saved_adult_scheme_index >= 0 else DEFAULT_SCHEME_INDEX
		return set_control_scheme(restore_idx)


func get_third_leg_scale() -> float:
	if _age_stage == AgeStage.YOUNG:
		return 0.0
	return _base_third_leg_scale


func set_third_leg_scale(scale_mult: float, reason: String = "explicit") -> void:
	var prev_scale := get_third_leg_scale()
	var next_scale := clampf(scale_mult, 0.35, 2.2)
	_base_third_leg_scale = next_scale
	_elixir_scale = next_scale
	_elixir_timer = 0.0
	if _age_stage != AgeStage.YOUNG:
		if not is_equal_approx(prev_scale, next_scale):
			print("[LegScale] Changed %.2f -> %.2f reason=%s" % [prev_scale, next_scale, reason])
		_apply_third_leg_scale_visuals(_base_third_leg_scale)


func apply_size_elixir(target_scale: float = 1.6, _duration: float = 15.0) -> void:
	if _player_state != PlayerState.CLIMBING or not visible:
		return
	refill_health()
	if _age_stage == AgeStage.YOUNG:
		trigger_trick_callout("FULL HEAL!", 2.0)
		return
	var prev_scale := get_third_leg_scale()
	var pwr := get_active_age_powerup_id()
	var is_shrink := target_scale < 1.0
	var final_scale := target_scale
	if not is_shrink and pwr == "elixir_colossus":
		final_scale = 2.0
	var next_scale := clampf(final_scale, 0.4, 2.2)
	# ED Pill and Wank It are permanent until the next checkpoint persona, pickup, or level reset.
	_base_third_leg_scale = next_scale
	_elixir_scale = next_scale
	_elixir_timer = 0.0
	print("[LegScale] Changed %.2f -> %.2f reason=%s" % [prev_scale, next_scale, "wank_it" if is_shrink else "ed_pill"])
	_apply_third_leg_scale_visuals(_base_third_leg_scale)
	if is_shrink:
		trigger_trick_callout("WANK IT! COMPACT 3RD LEG & FULL HEAL!", 2.4)
	else:
		trigger_trick_callout("ED PILL! MASSIVE 3RD LEG & FULL HEAL!", 2.4)


func set_active_age_powerup(powerup: Dictionary) -> void:
	if powerup.is_empty():
		return
	var p_age := int(powerup.get("age", _age_stage))
	_age_powerups[p_age] = powerup.duplicate(true)
	if p_age == _age_stage:
		trigger_trick_callout("OSIRIS BOON: %s!" % str(powerup.get("name", "")), 2.8)


func get_active_age_powerup() -> Dictionary:
	if _age_powerups.has(_age_stage):
		return _age_powerups[_age_stage] as Dictionary
	return AgePowerupCatalog.get_default_for_age(_age_stage)


func get_active_age_powerup_id() -> String:
	return str(get_active_age_powerup().get("id", ""))


func _cache_third_leg_baselines() -> void:
	_leg_collider_baselines.clear()
	for lb in [giant_thigh, broken_shin, giant_foot]:
		if not is_instance_valid(lb):
			continue
		for child in lb.get_children():
			if child is CollisionShape3D:
				var col := child as CollisionShape3D
				if col.shape != null:
					col.shape = col.shape.duplicate()
					var entry: Dictionary = {
						"collider": col,
						"shape": col.shape,
						"base_pos": col.position,
					}
					if col.shape is CapsuleShape3D:
						var cap := col.shape as CapsuleShape3D
						entry["kind"] = "capsule"
						entry["base_radius"] = cap.radius
						entry["base_height"] = cap.height
					elif col.shape is BoxShape3D:
						var box := col.shape as BoxShape3D
						entry["kind"] = "box"
						entry["base_size"] = box.size
					elif col.shape is CylinderShape3D:
						var cyl := col.shape as CylinderShape3D
						entry["kind"] = "cylinder"
						entry["base_radius"] = cyl.radius
						entry["base_height"] = cyl.height
					elif col.shape is SphereShape3D:
						var sph := col.shape as SphereShape3D
						entry["kind"] = "sphere"
						entry["base_radius"] = sph.radius
					_leg_collider_baselines.append(entry)
			elif child is Node3D and not (child is Joint3D):
				_ensure_visual_child_baseline(child as Node3D)
		if not lb.child_entered_tree.is_connected(_on_leg_body_child_entered):
			lb.child_entered_tree.connect(_on_leg_body_child_entered)


func _ensure_visual_child_baseline(node: Node3D) -> void:
	if not node.has_meta("_base_scale"):
		node.set_meta("_base_scale", node.scale)
	if not node.has_meta("_base_pos"):
		node.set_meta("_base_pos", node.position)


func _on_leg_body_child_entered(child: Node) -> void:
	if not (child is Node3D) or (child is CollisionShape3D) or (child is Joint3D):
		return
	if not (child is MeshInstance3D or child.name == "VisualSkin"):
		return
	var n3d := child as Node3D
	_ensure_visual_child_baseline(n3d)
	if _age_stage != AgeStage.YOUNG:
		var s := clampf(get_third_leg_scale(), 0.35, 2.2)
		var base_scale: Vector3 = n3d.get_meta("_base_scale", Vector3.ONE)
		var base_pos: Vector3 = n3d.get_meta("_base_pos", Vector3.ZERO)
		n3d.scale = base_scale * s
		n3d.position = base_pos * s


func _apply_third_leg_scale_visuals(s: float) -> void:
	var clamped := clampf(s, 0.35, 2.2)
	var prev_scale := _applied_third_leg_scale
	var scale_changed := not is_equal_approx(prev_scale, clamped)
	_applied_third_leg_scale = clamped

	var mass_mult := lerpf(0.38, 1.55, clampf((clamped - 0.35) / 1.65, 0.0, 1.0))
	if is_instance_valid(giant_thigh):
		giant_thigh.mass = thigh_mass * mass_mult
	if is_instance_valid(broken_shin):
		broken_shin.mass = shin_mass * mass_mult
	if is_instance_valid(giant_foot):
		giant_foot.mass = foot_mass * mass_mult

	# 1. Uniformly scale visual meshes & sub-pieces (including local offsets so bandages, splints, and toes stay snug).
	for lb in [giant_thigh, broken_shin, giant_foot]:
		if not is_instance_valid(lb):
			continue
		for child in lb.get_children():
			if child is Node3D and not (child is CollisionShape3D) and not (child is Joint3D):
				var n3d := child as Node3D
				_ensure_visual_child_baseline(n3d)
				var base_scale: Vector3 = n3d.get_meta("_base_scale", Vector3.ONE)
				var base_pos: Vector3 = n3d.get_meta("_base_pos", Vector3.ZERO)
				n3d.scale = base_scale * clamped
				n3d.position = base_pos * clamped

	# 2. Uniformly scale CollisionShape3D dimensions to match the visual scale cleanly.
	for col_entry in _leg_collider_baselines:
		var col: CollisionShape3D = col_entry.get("collider") as CollisionShape3D
		if not is_instance_valid(col):
			continue
		var base_pos: Vector3 = col_entry.get("base_pos", Vector3.ZERO)
		col.position = base_pos * clamped
		var kind: String = str(col_entry.get("kind", ""))
		if kind == "capsule":
			var cap := col_entry.get("shape") as CapsuleShape3D
			if cap != null:
				cap.radius = float(col_entry["base_radius"]) * clamped
				cap.height = float(col_entry["base_height"]) * clamped
		elif kind == "box":
			var box := col_entry.get("shape") as BoxShape3D
			if box != null:
				box.size = (col_entry["base_size"] as Vector3) * clamped
		elif kind == "cylinder":
			var cyl := col_entry.get("shape") as CylinderShape3D
			if cyl != null:
				cyl.radius = float(col_entry["base_radius"]) * clamped
				cyl.height = float(col_entry["base_height"]) * clamped
		elif kind == "sphere":
			var sph := col_entry.get("shape") as SphereShape3D
			if sph != null:
				sph.radius = float(col_entry["base_radius"]) * clamped

	# 3. Scale chain offsets & re-bind Jolt joints end-to-end so small sizes have zero gaps and large sizes have zero overlap.
	if not scale_changed or _age_stage == AgeStage.YOUNG or _is_dismembered or not is_instance_valid(torso):
		return

	# Detach joints first so Jolt drops the old unscaled anchor frames cleanly.
	for entry in _joint_cache:
		var joint: Joint3D = entry.get("joint") as Joint3D
		if is_instance_valid(joint):
			joint.node_a = NodePath("")
			joint.node_b = NodePath("")

	# Compute an upright yaw-only basis and exact ground clearance so the 3rd leg
	# ALWAYS snaps 100% upright and cleanly above the terrain surface on every size change.
	var torso_pos := torso.global_position
	var b := torso.global_transform.basis
	var fwd := Vector3(-b.z.x, 0.0, -b.z.z)
	if fwd.length_squared() > 0.0001:
		fwd = fwd.normalized()
	else:
		fwd = Vector3.FORWARD
	var upright_basis := Basis.looking_at(fwd, Vector3.UP)

	var ground_y := torso_pos.y - 0.6
	var world := torso.get_world_3d()
	if world != null and world.direct_space_state != null and torso_pos.is_finite():
		var exclude: Array[RID] = []
		for rb in _all_bodies():
			if is_instance_valid(rb):
				exclude.append(rb.get_rid())
		var ray_from := torso_pos + Vector3(0.0, 2.0, 0.0)
		var ray_to := torso_pos - Vector3(0.0, 8.0, 0.0)
		var query := PhysicsRayQueryParameters3D.create(ray_from, ray_to, 1)
		query.exclude = exclude
		var hit := world.direct_space_state.intersect_ray(query)
		if not hit.is_empty():
			var hit_pos: Vector3 = hit["position"]
			if hit_pos.is_finite():
				ground_y = hit_pos.y

	var scale_up_delta := maxf(0.0, clamped - prev_scale) if prev_scale > 0.0 else 0.0
	var safe_y := maxf(torso_pos.y + scale_up_delta * 0.6, ground_y + 1.15 + maxf(0.0, clamped - 0.80) * 1.05)
	var target_torso_xf := Transform3D(upright_basis, Vector3(torso_pos.x, safe_y, torso_pos.z))
	if target_torso_xf.is_finite():
		torso.global_transform = target_torso_xf
		PhysicsServer3D.body_set_state(torso.get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, target_torso_xf)
		torso.linear_velocity = Vector3.ZERO
		torso.angular_velocity = Vector3.ZERO
		PhysicsServer3D.body_set_state(torso.get_rid(), PhysicsServer3D.BODY_STATE_LINEAR_VELOCITY, Vector3.ZERO)
		PhysicsServer3D.body_set_state(torso.get_rid(), PhysicsServer3D.BODY_STATE_ANGULAR_VELOCITY, Vector3.ZERO)

	_snap_third_leg_chain_to_torso(target_torso_xf, clamped, Vector3.ZERO)
	# Use clean 1-tick freeze-bind reattach so scale changes take effect immediately with zero physics explosion!
	for rb in [torso, giant_thigh, broken_shin, giant_foot]:
		if is_instance_valid(rb):
			rb.freeze = true
	_pending_scale_reattach = false
	_pending_unfreeze_frames = 0
	_pending_joint_reattach = true


func trigger_trick_callout(label: String, duration: float = 1.6) -> void:
	if label.strip_edges().is_empty():
		return
	_alert_text = label
	_alert_timer = maxf(0.6, duration)


func trigger_impact_crunch(world_pos: Vector3, intensity: float = 0.7) -> void:
	var clamped := clampf(intensity, 0.2, 1.0)
	if clamped >= 0.75 and _hitstop_timer <= 0.0:
		_hitstop_timer = 0.032
		Engine.time_scale = 0.28
	_spawn_dust_puff(world_pos, clamped)


func _spawn_dust_puff(world_pos: Vector3, intensity: float) -> void:
	if _dust_mat == null:
		_dust_mat = StandardMaterial3D.new()
		_dust_mat.albedo_color = Color(0.92, 0.88, 0.80, 0.75)
		_dust_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_dust_mat.roughness = 0.95
	var count := clampi(int(round(5.0 + intensity * 6.0)), 4, 10)
	for i in range(count):
		var sm := SphereMesh.new()
		var r := randf_range(0.14, 0.30) * (0.7 + intensity * 0.5)
		sm.radius = r
		sm.height = r * 2.0
		sm.radial_segments = 8
		sm.rings = 4
		var mi := MeshInstance3D.new()
		mi.mesh = sm
		mi.material_override = _dust_mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
		mi.global_position = world_pos + Vector3(randf_range(-0.3, 0.3), randf_range(0.05, 0.35), randf_range(-0.3, 0.3))
		var ang := randf_range(0.0, TAU)
		var spd := randf_range(1.6, 4.2) * (0.6 + intensity * 0.6)
		_dust_puffs.append({
			"node": mi,
			"vel": Vector3(cos(ang) * spd, randf_range(1.2, 3.2), sin(ang) * spd),
			"life": 0.45,
			"max_life": 0.45,
		})


func _update_juice_fx(delta: float) -> void:
	if _hitstop_timer > 0.0:
		_hitstop_timer -= delta / maxf(0.1, Engine.time_scale)
		if _hitstop_timer <= 0.0:
			_hitstop_timer = 0.0
			Engine.time_scale = 1.0

	var idx := _dust_puffs.size() - 1
	while idx >= 0:
		var p: Dictionary = _dust_puffs[idx]
		var n: MeshInstance3D = p["node"] as MeshInstance3D
		var life: float = float(p["life"]) - delta
		p["life"] = life
		if life <= 0.0 or not is_instance_valid(n):
			if is_instance_valid(n):
				n.queue_free()
			_dust_puffs.remove_at(idx)
		else:
			var vel: Vector3 = p["vel"]
			n.global_position += vel * delta
			p["vel"] = vel * maxf(0.0, 1.0 - delta * 4.5)
			var ratio := clampf(life / float(p["max_life"]), 0.0, 1.0)
			n.scale = Vector3.ONE * lerpf(1.8, 0.7, ratio)
		idx -= 1


func launch_chariot_ram() -> void:
	# Chariot / wheelbarrow mechanic disabled.
	pass


func _set_third_leg_enabled(enabled: bool) -> void:
	var leg_bodies: Array[RigidBody3D] = [giant_thigh, broken_shin, giant_foot]
	if not enabled:
		_pending_joint_reattach = false
		_pending_scale_reattach = false
		for entry in _joint_cache:
			var joint: Joint3D = entry.get("joint") as Joint3D
			if is_instance_valid(joint):
				joint.node_a = NodePath("")
				joint.node_b = NodePath("")
		for lb in leg_bodies:
			if not is_instance_valid(lb):
				continue
			lb.freeze = true
			lb.collision_layer = 0
			lb.collision_mask = 0
			lb.visible = false
			lb.linear_velocity = Vector3.ZERO
			lb.angular_velocity = Vector3.ZERO
	else:
		for lb in leg_bodies:
			if not is_instance_valid(lb):
				continue
			lb.visible = true
			lb.freeze = false
			var cached: Dictionary = _third_leg_collision_cache.get(lb, {})
			if not cached.is_empty():
				lb.collision_layer = int(cached["layer"])
				lb.collision_mask = int(cached["mask"])
		# Snap full rig & joints cleanly at the player's current Torso position before re-attaching joints.
		var cur_torso_xform := Transform3D(Basis.IDENTITY, torso.global_position + Vector3(0.0, 0.35, 0.0))
		_teleport_rig_to(cur_torso_xform, Vector3.ZERO)
		_pending_joint_reattach = true


func set_control_scheme(index: int) -> Dictionary:
	var clamped := clampi(index, 0, SCHEME_CLASSES.size() - 1)
	_saved_adult_scheme_index = clamped
	if _age_stage == AgeStage.YOUNG:
		return {
			"name": str(YOUNG_WALK_CRAWL_SCRIPT.get_display_name()),
			"help": str(YOUNG_WALK_CRAWL_SCRIPT.get_controls_help()),
		}
	if _active_scheme != null:
		_active_scheme.deactivate(self)
	hide_tether()
	_scheme_index = clamped
	var scheme_script: Variant = SCHEME_CLASSES[clamped]
	_active_scheme = scheme_script.new()
	_active_scheme.activate(self)
	return {
		"name": str(scheme_script.get_display_name()),
		"help": str(scheme_script.get_controls_help()),
	}


func _unhandled_input(event: InputEvent) -> void:
	if _player_state == PlayerState.CLIMBING or _player_state == PlayerState.AFTERLIFE_FERRY:
		if _active_scheme != null:
			_active_scheme.handle_input(self, event)


func _physics_process(delta: float) -> void:
	if _alert_timer > 0.0:
		_alert_timer = maxf(0.0, _alert_timer - delta)
		if _alert_timer <= 0.0:
			_alert_text = ""

	if _active_wheelbarrow != null and not is_instance_valid(_active_wheelbarrow):
		_active_wheelbarrow = null

	if _pending_unfreeze_frames > 0:
		_pending_unfreeze_frames -= 1
		if _pending_unfreeze_frames <= 0:
			for rb in [torso, giant_thigh, broken_shin, giant_foot]:
				if is_instance_valid(rb):
					if rb == torso or _age_stage != AgeStage.YOUNG:
						rb.freeze = false
						rb.linear_velocity = Vector3.ZERO
						rb.angular_velocity = Vector3.ZERO
						rb.sleeping = false
						PhysicsServer3D.body_set_state(rb.get_rid(), PhysicsServer3D.BODY_STATE_LINEAR_VELOCITY, Vector3.ZERO)
						PhysicsServer3D.body_set_state(rb.get_rid(), PhysicsServer3D.BODY_STATE_ANGULAR_VELOCITY, Vector3.ZERO)
	elif _pending_joint_reattach:
		_finish_joint_reattach()
	elif _pending_scale_reattach:
		_finish_scale_reattach()

	_update_red_fx(delta)
	_update_juice_fx(delta)
	_update_young_combat(delta)
	_enforce_anti_tunnel_floor()
	_update_drop_shadow_ring()
	if _platform_carry_frames > 0:
		_platform_carry_frames -= 1
		if _platform_carry_frames <= 0:
			_platform_carry_vel = Vector3.ZERO

	match _player_state:
		PlayerState.SKY_LAUNCH_DEATH:
			_apply_ragdoll_damping(0.08, 0.15, 0.3)
			_sky_launch_timer -= delta
			if _sky_launch_timer <= 0.0 and not _sky_launch_completed_emitted:
				_sky_launch_completed_emitted = true
				if camera_rig != null and camera_rig.has_method("set_sky_launch_mode"):
					camera_rig.set_sky_launch_mode(false)
				sky_launch_completed.emit()
			_emit_non_climbing_hud("SKY LAUNCHED!")
			return

		PlayerState.WATER_GRABBED:
			# Buoyant drag while floating before the rip, then heavier underwater drag while sinking.
			if _is_dismembered:
				_apply_ragdoll_damping(1.35, 1.15, 0.3)
				_emit_non_climbing_hud("RIPPED APART!")
			else:
				_apply_ragdoll_damping(2.8, 2.0, 0.3)
				_emit_non_climbing_hud("SWARMED!")
			return

		PlayerState.AFTERLIFE_FERRY:
			if Input.is_action_just_pressed("reset_player"):
				manual_respawn_requested.emit()
				return
			var ferry_hud: Dictionary = {
				"bar_title": "SAILING DUAT RIVER" if bool(get_meta("steering_duat_boat", false)) else "ON DUAT BOAT",
				"bar_ratio": 1.0,
				"status_text": "",
				"is_bracing": false,
			}
			if not bool(get_meta("steering_duat_boat", false)) and _active_scheme != null:
				var res: Variant = _active_scheme.step_physics(self, delta)
				if typeof(res) == TYPE_DICTIONARY:
					ferry_hud = res
			_emit_ferry_hud(ferry_hud)
			return

		PlayerState.CLIMBING:
			if Input.is_action_just_pressed("reset_player"):
				respawn_to_hill_start()
				return

			var hud_state: Dictionary = {
				"bar_title": "READY",
				"bar_ratio": 1.0,
				"status_text": "",
				"is_bracing": false,
			}
			if _active_scheme != null:
				var res: Variant = _active_scheme.step_physics(self, delta)
				if typeof(res) == TYPE_DICTIONARY:
					hud_state = res

			_track_progress_and_tumbles(hud_state, false, false)


# --- Helpers exposed to all modular Control Schemes ---

func _enforce_anti_tunnel_floor() -> void:
	if _player_state != PlayerState.CLIMBING or not is_instance_valid(torso) or torso.freeze:
		_prev_torso_world_pos = Vector3.INF
		return
	var cur := torso.global_position
	if not cur.is_finite():
		_prev_torso_world_pos = Vector3.INF
		return
	if _prev_torso_world_pos.is_finite():
		var dy := _prev_torso_world_pos.y - cur.y
		# Only sweep when descending fast or moving significantly so overhangs/arches never false-trigger!
		if dy > 0.18 and _prev_torso_world_pos.distance_squared_to(cur) < 64.0:
			var world := get_world_3d()
			if world != null and world.direct_space_state != null:
				var exclude: Array[RID] = []
				for rb in _all_bodies():
					if is_instance_valid(rb):
						exclude.append(rb.get_rid())
				var from := _prev_torso_world_pos + Vector3.UP * 0.15
				var to := cur + Vector3.DOWN * 0.66
				var query := PhysicsRayQueryParameters3D.create(from, to, 1)
				query.exclude = exclude
				var hit := world.direct_space_state.intersect_ray(query)
				if not hit.is_empty():
					var hit_y: float = (hit["position"] as Vector3).y
					var hit_n: Vector3 = (hit.get("normal", Vector3.UP) as Vector3)
					if hit_n.y > 0.35 and cur.y < hit_y + 0.62:
						var lift := (hit_y + 0.66) - cur.y
						for rb in _all_bodies():
							if is_instance_valid(rb) and not rb.freeze:
								var xf := rb.global_transform
								xf.origin.y += lift
								PhysicsServer3D.body_set_state(rb.get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, xf)
								rb.global_transform = xf
								if rb.linear_velocity.y < 0.0:
									var v := rb.linear_velocity
									v.y = 0.0
									rb.linear_velocity = v
						cur.y += lift
	_prev_torso_world_pos = cur


func is_torso_grounded() -> bool:
	var world := get_world_3d()
	if world == null or world.direct_space_state == null:
		return false
	var space_state := world.direct_space_state
	var exclude: Array[RID] = []
	for rb in _all_bodies():
		if is_instance_valid(rb):
			exclude.append(rb.get_rid())
	var origin := torso.global_position
	var offsets: Array[Vector3] = [
		Vector3.ZERO,
		Vector3(0.20, 0.0, 0.0),
		Vector3(-0.20, 0.0, 0.0),
		Vector3(0.0, 0.0, 0.20),
		Vector3(0.0, 0.0, -0.20),
	]
	for off in offsets:
		var start := origin + off
		var query := PhysicsRayQueryParameters3D.create(start, start + Vector3.DOWN * 1.08, 5)
		query.exclude = exclude
		var hit: Dictionary = space_state.intersect_ray(query)
		if not hit.is_empty():
			return true
	return false


func is_leg_grounded() -> bool:
	return get_leg_ground_contact() != Vector3.ZERO


func get_leg_ground_contact() -> Vector3:
	var space_state := get_world_3d().direct_space_state
	var reach := maxf(0.95, 0.95 * get_third_leg_scale())
	for part: RigidBody3D in [giant_foot, broken_shin]:
		var origin := part.global_position
		var query := PhysicsRayQueryParameters3D.create(origin, origin + Vector3.DOWN * reach, 5)
		var hit: Dictionary = space_state.intersect_ray(query)
		if not hit.is_empty():
			return hit["position"] as Vector3
	return Vector3.ZERO


func set_torso_grip(friction: float, linear_damp_val: float) -> void:
	if _torso_mat != null:
		_torso_mat.friction = friction
	torso.linear_damp = linear_damp_val


func keep_torso_upright(strength: float) -> void:
	var up_axis := torso.global_transform.basis.y
	var tilt_axis := up_axis.cross(Vector3.UP)
	torso.apply_torque(tilt_axis * strength)


func steer_torso_yaw(dir: Vector3, torque: float) -> void:
	if dir.length_squared() < 0.001:
		return
	var target_yaw := atan2(-dir.x, -dir.z)
	var current_yaw := torso.global_rotation.y
	var yaw_err := wrapf(target_yaw - current_yaw, -PI, PI)
	torso.apply_torque(Vector3.UP * yaw_err * torque)


func update_tether(start_pos: Vector3, end_pos: Vector3, tension: float) -> void:
	grab_target_marker.visible = true
	grab_target_marker.global_position = end_pos
	var diff := end_pos - start_pos
	var dist := diff.length()
	if dist < 0.05:
		grab_tether.visible = false
		return

	grab_tether.visible = true
	grab_tether.global_position = start_pos.lerp(end_pos, 0.5)
	var up_dir := diff.normalized()
	var ref_axis := Vector3.RIGHT if absf(up_dir.dot(Vector3.UP)) > 0.95 else Vector3.UP
	var x_axis := ref_axis.cross(up_dir).normalized()
	var z_axis := x_axis.cross(up_dir).normalized()
	grab_tether.global_basis = Basis(x_axis, up_dir, z_axis).scaled(Vector3(1.0, dist, 1.0))

	var t := clampf(tension, 0.0, 1.0)
	_tether_mat.albedo_color = Color(1.0, lerpf(0.88, 0.2, t), lerpf(0.22, 0.12, t), 1.0)


func hide_tether() -> void:
	if grab_tether != null:
		grab_tether.visible = false
	if grab_target_marker != null:
		grab_target_marker.visible = false


# --- Wheelbarrow Integration (Disabled) ---

func is_wheelbarrow_active() -> bool:
	return false


func get_active_wheelbarrow() -> Node3D:
	return null


func drive_wheelbarrow(_move_dir: Vector3, _is_bracing: bool) -> void:
	pass


func trigger_wheelbarrow_turbo(_move_dir: Vector3, _cam_basis: Basis) -> void:
	pass


func _find_nearby_wheelbarrow() -> Node3D:
	return null


func dock_into_wheelbarrow(_wb: Node3D) -> void:
	pass


func on_wheelbarrow_undocked(wb: Node3D, reason: String) -> void:
	if _active_wheelbarrow == wb:
		_active_wheelbarrow = null
	if not reason.is_empty():
		_alert_text = reason
		_alert_timer = 2.8


func _track_progress_and_tumbles(hud_state: Dictionary, wb_active: bool, near_wb: bool) -> void:
	var altitude := maxf(0.0, torso.global_position.y - _start_y)
	if altitude > _best_altitude:
		_best_altitude = altitude
	if altitude > _peak_since_tumble:
		_peak_since_tumble = altitude

	var drop_now := _peak_since_tumble - altitude
	if drop_now >= fall_drop_for_tumble:
		_tumbles += 1
		if drop_now >= 5.5:
			trigger_trick_callout("PAINFUL TUMBLE: -%.1fm!" % drop_now, 1.8)
		_peak_since_tumble = altitude

	if torso.global_position.y < respawn_y_threshold:
		_tumbles += 1
		trigger_sky_launch_death("FELL INTO THE ABYSS!")
		return

	var bar_title: String = str(hud_state.get("bar_title", "READY"))
	var bar_ratio: float = clampf(float(hud_state.get("bar_ratio", 1.0)), 0.0, 1.0)
	var is_bracing: bool = bool(hud_state.get("is_bracing", false))
	var status_text: String = str(hud_state.get("status_text", ""))

	stats_updated.emit(altitude, _best_altitude, _tumbles, bar_title, bar_ratio, is_bracing, status_text)

	var prompt := ""
	var boon_name := str(get_active_age_powerup().get("name", ""))
	if not boon_name.is_empty():
		prompt = "AGE POWERUP: %s  (Die in Death River to swap!)" % boon_name
	tool_hud_updated.emit(prompt, false, _alert_text)


func _emit_non_climbing_hud(status_text: String) -> void:
	stats_updated.emit(0.0, _best_altitude, _tumbles, "DEAD", 0.0, false, status_text)
	tool_hud_updated.emit("", false, _alert_text)


func _emit_ferry_hud(hud_state: Dictionary) -> void:
	var steering := bool(get_meta("steering_duat_boat", false))
	var bar_title: String = "SAILING (WASD)" if steering else "ON BOAT"
	stats_updated.emit(0.0, _best_altitude, _tumbles, bar_title, 1.0, false, "")
	var prompt := "WASD: SAIL INTO A PORTAL  |  [F] RELEASE WHEEL" if steering else "[F] GRAB STEERING WHEEL TO SAIL"
	tool_hud_updated.emit(prompt, steering, "")


func _apply_ragdoll_damping(lin_damp: float, ang_damp: float, torso_friction: float) -> void:
	if _torso_mat != null:
		_torso_mat.friction = torso_friction
	for body in _all_bodies():
		body.linear_damp = lin_damp
		body.angular_damp = ang_damp


func get_player_state() -> int:
	return _player_state


func trigger_sky_launch_death(reason: String) -> void:
	if _player_state != PlayerState.CLIMBING:
		return

	_player_state = PlayerState.SKY_LAUNCH_DEATH
	_sky_launch_timer = maxf(0.1, sky_launch_duration)
	_sky_launch_completed_emitted = false

	hide_tether()
	if _active_wheelbarrow != null and is_instance_valid(_active_wheelbarrow):
		_active_wheelbarrow.undock_player("")
	_active_wheelbarrow = null
	if is_inside_tree():
		get_tree().call_group("bite_coordinators", "release_all_hazards")

	if camera_rig != null and camera_rig.has_method("set_sky_launch_mode"):
		camera_rig.set_sky_launch_mode(true)

	death_sky_launch_started.emit(reason)

	_apply_ragdoll_damping(0.25, 0.35, 0.3)

	# Detach all 3 joints & hide attached limbs so the player pops apart into real physics pieces.
	var explode_origin := torso.global_position if torso.global_position.is_finite() else global_position
	_detach_rig_for_explosion()

	# Red spray burst + real RigidBody3D physics pieces for head, arms, and stubby legs.
	spawn_red_burst(explode_origin, 26, 4.2)
	_spawn_physics_explosion_pieces(explode_origin)

	var am := get_node_or_null("/root/AudioManager")
	if am != null and am.has_method("play_death"):
		am.play_death(false)

	# Very light pop on Torso, GiantThigh, BrokenShin, and GiantFoot so pieces scatter nearby & bounce.
	var pop_out: float = clampf(death_explosion_speed, 1.0, 12.0)
	var pop_up: float = clampf(death_explosion_up_pop, 0.5, 10.0)
	var bodies := _all_bodies()
	for i in range(bodies.size()):
		var body := bodies[i]
		if not is_instance_valid(body):
			continue
		body.sleeping = false
		var ang := (TAU * float(i) / float(maxi(1, bodies.size()))) + randf_range(-0.4, 0.4)
		var out_spd := randf_range(pop_out * 0.45, pop_out)
		var up_spd := randf_range(pop_up * 0.55, pop_up)
		var vel := Vector3(cos(ang) * out_spd, up_spd, sin(ang) * out_spd)
		if vel.is_finite():
			body.linear_velocity = vel
		var ang_vel := Vector3(
			randf_range(-4.5, 4.5),
			randf_range(-4.0, 4.0),
			randf_range(-4.5, 4.5)
		)
		if ang_vel.is_finite():
			body.angular_velocity = ang_vel


func _detach_rig_for_explosion() -> void:
	_pending_joint_reattach = false
	_pending_scale_reattach = false
	if _is_dismembered:
		return
	_is_dismembered = true
	for entry in _joint_cache:
		var joint: Joint3D = entry.get("joint") as Joint3D
		if is_instance_valid(joint):
			joint.node_a = NodePath("")
			joint.node_b = NodePath("")
	if _age_stage == AgeStage.YOUNG:
		var vs := torso.get_node_or_null("VisualSkin") as Node3D
		if is_instance_valid(vs):
			vs.visible = false
	else:
		for part_name in ["Head", "LeftArm", "RightArm", "NormalStubbyLeftLeg", "NormalStubbyRightLeg"]:
			var part_node := torso.get_node_or_null(part_name) as Node3D
			if is_instance_valid(part_node):
				part_node.visible = false


func _spawn_physics_explosion_pieces(origin: Vector3) -> void:
	if not origin.is_finite():
		return
	_ensure_red_fx_nodes()
	if not is_instance_valid(_red_fx_root):
		return

	var rng := RandomNumberGenerator.new()
	rng.randomize()

	var skin_mat := StandardMaterial3D.new()
	skin_mat.albedo_color = Color(0.88, 0.68, 0.54, 1.0)
	skin_mat.roughness = 0.72

	var linen_mat := StandardMaterial3D.new()
	linen_mat.albedo_color = Color(0.92, 0.88, 0.78, 1.0)
	linen_mat.roughness = 0.85

	var eye_mat := StandardMaterial3D.new()
	eye_mat.albedo_color = Color(0.98, 0.98, 0.98, 1.0)
	eye_mat.roughness = 0.25

	var gib_phys := PhysicsMaterial.new()
	gib_phys.friction = 0.75
	gib_phys.bounce = 0.28

	var pop_out: float = clampf(death_explosion_speed, 1.0, 12.0)
	var pop_up: float = clampf(death_explosion_up_pop, 0.5, 10.0)

	# Spawn real colliding RigidBody3D pieces for Head, LeftArm, RightArm, and 2 stubby legs.
	var piece_specs := [
		{"name": "GibHead", "type": "head", "offset": Vector3(0.0, 0.52, 0.0), "mass": 0.9},
		{"name": "GibLeftArm", "type": "arm", "offset": Vector3(-0.36, 0.2, 0.0), "mass": 0.6},
		{"name": "GibRightArm", "type": "arm", "offset": Vector3(0.36, 0.2, 0.0), "mass": 0.6},
		{"name": "GibLeftLeg", "type": "leg", "offset": Vector3(-0.2, -0.25, 0.0), "mass": 0.8},
		{"name": "GibRightLeg", "type": "leg", "offset": Vector3(0.2, -0.25, 0.0), "mass": 0.8},
	]

	for i in range(piece_specs.size()):
		var spec: Dictionary = piece_specs[i]
		var rb := RigidBody3D.new()
		rb.name = str(spec["name"])
		rb.mass = float(spec["mass"])
		rb.collision_layer = 0
		rb.collision_mask = 1
		rb.physics_material_override = gib_phys
		rb.linear_damp = 0.25
		rb.angular_damp = 0.35

		var col := CollisionShape3D.new()
		var mi := MeshInstance3D.new()
		var ptype := str(spec["type"])
		if ptype == "head":
			var sp := SphereShape3D.new()
			sp.radius = 0.26
			col.shape = sp
			var hm := SphereMesh.new()
			hm.radius = 0.26
			hm.height = 0.52
			mi.mesh = hm
			mi.material_override = skin_mat
			# Little startled eyes on the tumbling head!
			var em := SphereMesh.new()
			em.radius = 0.055
			em.height = 0.11
			for sx in [-0.09, 0.09]:
				var eye := MeshInstance3D.new()
				eye.mesh = em
				eye.material_override = eye_mat
				eye.position = Vector3(sx, 0.05, 0.21)
				mi.add_child(eye)
		else:
			var cs := CapsuleShape3D.new()
			cs.radius = 0.11 if ptype == "arm" else 0.13
			cs.height = 0.44
			col.shape = cs
			var cm := CapsuleMesh.new()
			cm.radius = cs.radius
			cm.height = cs.height
			mi.mesh = cm
			mi.material_override = skin_mat if ptype == "arm" else linen_mat

		rb.add_child(col)
		rb.add_child(mi)
		_red_fx_root.add_child(rb)

		var off: Vector3 = spec["offset"]
		rb.global_position = origin + off
		var ang := (TAU * float(i) / float(piece_specs.size())) + rng.randf_range(-0.4, 0.4)
		var spd := rng.randf_range(pop_out * 0.5, pop_out * 1.15)
		rb.linear_velocity = Vector3(cos(ang) * spd, rng.randf_range(pop_up * 0.6, pop_up * 1.2), sin(ang) * spd)
		rb.angular_velocity = Vector3(rng.randf_range(-6.0, 6.0), rng.randf_range(-6.0, 6.0), rng.randf_range(-6.0, 6.0))
		_physics_gibs.append(rb)


func enter_afterlife_ferry(spawn_xform: Transform3D) -> void:
	if is_inside_tree():
		get_tree().call_group("bite_coordinators", "release_all_hazards")
	hide_tether()
	if _active_wheelbarrow != null and is_instance_valid(_active_wheelbarrow):
		_active_wheelbarrow.undock_player("")
	_active_wheelbarrow = null
	_alert_text = ""
	_alert_timer = 0.0

	_player_state = PlayerState.AFTERLIFE_FERRY
	_sky_launch_completed_emitted = true
	if camera_rig != null and camera_rig.has_method("set_sky_launch_mode"):
		camera_rig.set_sky_launch_mode(false)

	if _active_scheme != null:
		_active_scheme.deactivate(self)
		_active_scheme.activate(self)

	_teleport_rig_to(spawn_xform, Vector3.ZERO)
	_restore_dismembered_parts()
	_reset_young_health()
	_clear_young_melee_weapon()
	_sync_young_hud(false)


func on_water_grabbed() -> void:
	_player_state = PlayerState.WATER_GRABBED
	hide_tether()
	_apply_ragdoll_damping(2.8, 2.0, 0.3)
	# Damp initial splashdown velocity so the player bobs at the surface instead of plunging instantly.
	for body in _all_bodies():
		if is_instance_valid(body) and body.linear_velocity.is_finite():
			body.linear_velocity = Vector3(body.linear_velocity.x * 0.35, maxf(body.linear_velocity.y * 0.2, -1.8), body.linear_velocity.z * 0.35)


func dismember_in_water(water_center: Vector3 = Vector3.ZERO) -> void:
	if _is_dismembered:
		return
	_is_dismembered = true
	hide_tether()

	# Temporarily detach the 3 ragdoll joints so the giant leg & body parts tear apart cleanly.
	for entry in _joint_cache:
		var joint: Joint3D = entry.get("joint") as Joint3D
		if is_instance_valid(joint):
			joint.node_a = NodePath("")
			joint.node_b = NodePath("")

	# Hide Torso's attached head/arms/stubby legs while flying detached gibs take over visually.
	for part_name in ["Head", "LeftArm", "RightArm", "NormalStubbyLeftLeg", "NormalStubbyRightLeg"]:
		var part_node := torso.get_node_or_null(part_name) as Node3D
		if is_instance_valid(part_node):
			part_node.visible = false

	# Blast each RigidBody3D apart in distinct outward directions with clamped finite impulses.
	var bodies := _all_bodies()
	var center := water_center if water_center.is_finite() else torso.global_position
	for i in range(bodies.size()):
		var body := bodies[i]
		if not is_instance_valid(body):
			continue
		body.sleeping = false
		var ang := (TAU * float(i) / float(maxi(1, bodies.size()))) + 0.35
		var dir := Vector3(cos(ang), 0.55, sin(ang)).normalized()
		var away := body.global_position - center
		away.y = 0.0
		if away.length_squared() > 0.04:
			dir = (dir + away.normalized() * 0.5).normalized()
		var impulse := dir * clampf(body.mass * 5.2, 12.0, 52.0)
		if impulse.is_finite():
			body.apply_central_impulse(impulse)
		var spin := Vector3(cos(ang * 2.0), 1.2, sin(ang * 2.0)) * clampf(body.mass * 1.1, 2.5, 11.0)
		if spin.is_finite():
			body.apply_torque_impulse(spin)
		# Spray vivid red from every severed body part.
		if body.global_position.is_finite():
			spawn_red_burst(body.global_position, 14, 4.4)


func spawn_red_burst(origin: Vector3, count: int = 24, spread: float = 4.5) -> void:
	## Reusable red FX whenever the player is ripped apart or loses a part.
	## On land: glossy liquid droplets that arc under gravity and stick flat to surfaces as puddles.
	## Underwater (WATER_GRABBED): billowing crimson bubbles/clouds that disperse through the water.
	if not origin.is_finite():
		return
	_ensure_red_fx_nodes()
	if not is_instance_valid(_red_fx_root):
		return

	var rng := RandomNumberGenerator.new()
	rng.randomize()

	var in_water := _player_state == PlayerState.WATER_GRABBED

	var drop_mesh := SphereMesh.new()
	drop_mesh.radius = 0.055
	drop_mesh.height = 0.11
	drop_mesh.radial_segments = 8
	drop_mesh.rings = 4

	var bubble_mesh := SphereMesh.new()
	bubble_mesh.radius = 0.22
	bubble_mesh.height = 0.44
	bubble_mesh.radial_segments = 10
	bubble_mesh.rings = 6

	var puddle_mesh := CylinderMesh.new()
	puddle_mesh.top_radius = 0.16
	puddle_mesh.bottom_radius = 0.18
	puddle_mesh.height = 0.016
	puddle_mesh.radial_segments = 10

	# Cap total active particles for smooth frame rates during repeated splatters.
	while _red_particles.size() > 260:
		var oldest := _red_particles[0]
		var old_node: Node = oldest.get("node") as Node
		if is_instance_valid(old_node):
			old_node.queue_free()
		_red_particles.remove_at(0)

	for i in range(maxi(1, count)):
		var is_water_bubble := in_water
		var mi := MeshInstance3D.new()
		mi.mesh = bubble_mesh if is_water_bubble else drop_mesh
		mi.material_override = _red_cloud_mat if is_water_bubble else _red_mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_red_fx_root.add_child(mi)
		var jitter := Vector3(rng.randf_range(-0.18, 0.18), rng.randf_range(-0.10, 0.18), rng.randf_range(-0.18, 0.18))
		mi.global_position = origin + jitter
		var ang := rng.randf_range(0.0, TAU)
		var spd := rng.randf_range(0.5, spread * (0.55 if is_water_bubble else 1.0))
		var vel := Vector3(
			cos(ang) * spd,
			rng.randf_range(-0.4, spread * 0.45) if is_water_bubble else rng.randf_range(1.2, spread * 1.15),
			sin(ang) * spd
		)
		var base_sc := rng.randf_range(0.65, 1.35)
		mi.scale = Vector3.ONE * base_sc
		_red_particles.append({
			"node": mi,
			"puddle_mesh": puddle_mesh,
			"vel": vel,
			"is_water_bubble": is_water_bubble,
			"stuck": false,
			"stick_age": 0.0,
			"age": 0.0,
			"max_age": rng.randf_range(2.6, 4.4) if is_water_bubble else rng.randf_range(5.5, 9.0),
			"base_scale": base_sc,
			"splat_radius": rng.randf_range(0.75, 1.85),
		})


func _ensure_red_fx_nodes() -> void:
	if _red_mat == null:
		_red_mat = StandardMaterial3D.new()
		_red_mat.albedo_color = Color(0.58, 0.015, 0.025, 0.94)
		_red_mat.roughness = 0.08
		_red_mat.metallic = 0.05
		_red_mat.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
		_red_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if _red_cloud_mat == null:
		_red_cloud_mat = StandardMaterial3D.new()
		_red_cloud_mat.albedo_color = Color(0.72, 0.02, 0.035, 0.62)
		_red_cloud_mat.emission_enabled = true
		_red_cloud_mat.emission = Color(0.55, 0.01, 0.025, 1.0)
		_red_cloud_mat.emission_energy_multiplier = 1.05
		_red_cloud_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_red_cloud_mat.roughness = 0.65
	if not is_instance_valid(_red_fx_root):
		_red_fx_root = Node3D.new()
		_red_fx_root.name = "RedFxRoot"
		add_child(_red_fx_root)


func _update_red_fx(delta: float) -> void:
	if _is_dismembered:
		_red_drip_timer += delta
		if _red_drip_timer >= 0.14:
			_red_drip_timer = 0.0
			for body in _all_bodies():
				if is_instance_valid(body) and body.global_position.is_finite():
					spawn_red_burst(body.global_position, 3, 2.4)

	if _red_particles.is_empty():
		return

	var space_state: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state if get_world_3d() != null else null
	var in_water := _player_state == PlayerState.WATER_GRABBED

	var i := _red_particles.size() - 1
	while i >= 0:
		var rec := _red_particles[i]
		var node: MeshInstance3D = rec.get("node") as MeshInstance3D
		var age: float = float(rec["age"]) + delta
		var max_age: float = float(rec["max_age"])
		if not is_instance_valid(node) or age >= max_age:
			if is_instance_valid(node):
				node.queue_free()
			_red_particles.remove_at(i)
			i -= 1
			continue

		rec["age"] = age

		if bool(rec.get("is_water_bubble", false)):
			# Billowing crimson bubbles/clouds dispersing in the underwater current.
			var bvel: Vector3 = rec["vel"]
			bvel *= maxf(0.0, 1.0 - delta * 2.1)
			bvel.y += 0.22 * delta
			rec["vel"] = bvel
			var bpos := node.global_position + bvel * delta
			if bpos.is_finite():
				node.global_position = bpos
			var bt := age / max_age
			var bsc := float(rec["base_scale"]) * (0.65 + bt * 2.2)
			node.scale = Vector3.ONE * bsc
			i -= 1
			continue

		if bool(rec["stuck"]):
			# Gently spread the liquid puddle on the surface over the first 0.35s, then stay stuck.
			var stick_age: float = float(rec["stick_age"]) + delta
			rec["stick_age"] = stick_age
			var spread_t := clampf(stick_age / 0.35, 0.0, 1.0)
			var r := float(rec["splat_radius"]) * lerpf(0.45, 1.0, 1.0 - pow(1.0 - spread_t, 2.0))
			node.scale = Vector3(r, 1.0, r)
			i -= 1
			continue

		var vel: Vector3 = rec["vel"]
		if in_water:
			vel.y -= 5.2 * delta
			vel *= maxf(0.0, 1.0 - delta * 2.2)
		else:
			vel.y -= 18.0 * delta
			vel.x *= maxf(0.0, 1.0 - delta * 0.25)
			vel.z *= maxf(0.0, 1.0 - delta * 0.25)

		var prev_pos := node.global_position
		var next_pos := prev_pos + vel * delta

		# Raycast to stick liquid droplets onto ground, rocks, boat deck, or riverbed!
		var hit_surface := false
		if space_state != null and prev_pos.is_finite() and next_pos.is_finite() and prev_pos.distance_squared_to(next_pos) > 0.0001:
			var query := PhysicsRayQueryParameters3D.create(prev_pos, next_pos, 1)
			var hit := space_state.intersect_ray(query)
			if not hit.is_empty():
				hit_surface = true
				var hit_pos: Vector3 = hit["position"]
				var hit_norm: Vector3 = (hit["normal"] as Vector3).normalized()
				if hit_pos.is_finite() and hit_norm.is_finite() and hit_norm.length_squared() > 0.5:
					node.mesh = rec["puddle_mesh"]
					node.global_position = hit_pos + hit_norm * 0.012
					# Align puddle cylinder's Y-axis with the surface normal.
					var up := Vector3.UP
					if absf(hit_norm.dot(up)) > 0.99:
						node.global_transform.basis = Basis.IDENTITY if hit_norm.y > 0.0 else Basis(Vector3.RIGHT, PI)
					else:
						var right := hit_norm.cross(up).normalized()
						var fwd := right.cross(hit_norm).normalized()
						node.global_transform.basis = Basis(right, hit_norm, fwd)
					var r0 := float(rec["splat_radius"]) * 0.45
					node.scale = Vector3(r0, 1.0, r0)
					rec["stuck"] = true
					rec["vel"] = Vector3.ZERO

		if not hit_surface:
			rec["vel"] = vel
			if next_pos.is_finite():
				node.global_position = next_pos
			# Stretch flying liquid droplet slightly along its velocity vector for realistic splash look.
			var spd := vel.length()
			var bs := float(rec["base_scale"])
			if spd > 0.6:
				var stretch := clampf(1.0 + spd * 0.18, 1.0, 2.8)
				var vdir := vel / spd
				var ref_up := Vector3.RIGHT if absf(vdir.y) > 0.92 else Vector3.UP
				var x_ax := ref_up.cross(vdir).normalized()
				var z_ax := vdir.cross(x_ax).normalized()
				node.global_transform.basis = Basis(x_ax * bs * 0.75, vdir * bs * stretch, z_ax * bs * 0.75)

		i -= 1


func _clear_red_fx() -> void:
	_red_drip_timer = 0.0
	for rec in _red_particles:
		var node: Node = rec.get("node") as Node
		if is_instance_valid(node):
			node.queue_free()
	_red_particles.clear()
	for gib in _physics_gibs:
		if is_instance_valid(gib):
			gib.queue_free()
	_physics_gibs.clear()
	if is_instance_valid(_red_fx_root):
		for child in _red_fx_root.get_children():
			child.queue_free()


func _cache_rig_joints() -> void:
	_joint_cache.clear()
	_leg_body_offsets.clear()

	var base_torso_xform: Transform3D = _spawn_transforms.get(torso, torso.global_transform)
	var base_torso_inv: Transform3D = base_torso_xform.inverse()
	var hip_joint := get_node_or_null("HipJoint") as Joint3D
	if is_instance_valid(hip_joint):
		_hip_local_pos = base_torso_inv * hip_joint.global_position
	else:
		_hip_local_pos = Vector3(0.0, -0.30, 0.16)

	for joint_name in ["HipJoint", "BrokenKneeJoint", "AnkleJoint"]:
		var joint := get_node_or_null(joint_name) as Joint3D
		if is_instance_valid(joint):
			var j_local: Transform3D = base_torso_inv * joint.global_transform
			_joint_cache.append({
				"joint": joint,
				"node_a": joint.node_a,
				"node_b": joint.node_b,
				"spawn_xform": joint.global_transform,
				"hip_to_joint_offset": j_local.origin - _hip_local_pos,
				"local_basis": j_local.basis.orthonormalized(),
			})

	for lb in [giant_thigh, broken_shin, giant_foot]:
		if is_instance_valid(lb):
			var lb_spawn: Transform3D = _spawn_transforms.get(lb, lb.global_transform)
			var lb_local: Transform3D = base_torso_inv * lb_spawn
			_leg_body_offsets[lb] = {
				"hip_to_body_offset": lb_local.origin - _hip_local_pos,
				"local_basis": lb_local.basis.orthonormalized(),
			}


func _snap_third_leg_chain_to_torso(torso_xform: Transform3D, leg_scale: float, linear_vel: Vector3) -> void:
	if not torso_xform.is_finite():
		return
	var s := clampf(leg_scale, 0.35, 2.2)
	var t_basis := torso_xform.basis.orthonormalized()
	var safe_torso := Transform3D(t_basis, torso_xform.origin)
	var hip_world: Vector3 = safe_torso * _hip_local_pos
	var safe_vel: Vector3 = linear_vel if linear_vel.is_finite() else Vector3.ZERO

	for entry in _joint_cache:
		var joint: Joint3D = entry.get("joint") as Joint3D
		if is_instance_valid(joint):
			var j_offset: Vector3 = entry.get("hip_to_joint_offset", Vector3.ZERO)
			var j_local_basis: Basis = entry.get("local_basis", Basis.IDENTITY)
			var j_xform := Transform3D(t_basis * j_local_basis, hip_world + t_basis * (j_offset * s))
			if j_xform.is_finite():
				joint.global_transform = j_xform

	for lb in [giant_thigh, broken_shin, giant_foot]:
		if not is_instance_valid(lb):
			continue
		var info: Dictionary = _leg_body_offsets.get(lb, {})
		if info.is_empty():
			continue
		var b_offset: Vector3 = info["hip_to_body_offset"]
		var b_local_basis: Basis = info["local_basis"]
		var new_xform := Transform3D(t_basis * b_local_basis, hip_world + t_basis * (b_offset * s))
		if new_xform.is_finite():
			lb.global_transform = new_xform
			PhysicsServer3D.body_set_state(lb.get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, new_xform)
		lb.linear_velocity = safe_vel
		lb.angular_velocity = Vector3.ZERO
		lb.sleeping = false
		PhysicsServer3D.body_set_state(lb.get_rid(), PhysicsServer3D.BODY_STATE_LINEAR_VELOCITY, safe_vel)
		PhysicsServer3D.body_set_state(lb.get_rid(), PhysicsServer3D.BODY_STATE_ANGULAR_VELOCITY, Vector3.ZERO)
		PhysicsServer3D.body_set_state(lb.get_rid(), PhysicsServer3D.BODY_STATE_SLEEPING, false)


func _finish_scale_reattach() -> void:
	_pending_scale_reattach = false
	if _is_dismembered or _age_stage == AgeStage.YOUNG or not is_instance_valid(torso):
		return
	var preserved_vel: Vector3 = torso.linear_velocity if torso.linear_velocity.is_finite() else Vector3.ZERO
	_snap_third_leg_chain_to_torso(torso.global_transform, get_third_leg_scale(), preserved_vel)
	for entry in _joint_cache:
		var joint: Joint3D = entry.get("joint") as Joint3D
		if is_instance_valid(joint):
			joint.node_a = entry["node_a"]
			joint.node_b = entry["node_b"]


func _restore_dismembered_parts() -> void:
	_clear_red_fx()
	if not _is_dismembered:
		return
	_is_dismembered = false
	if _age_stage == AgeStage.YOUNG:
		var vs := torso.get_node_or_null("VisualSkin") as Node3D
		if is_instance_valid(vs):
			vs.visible = true
		return
	for part_name in ["Head", "LeftArm", "RightArm", "NormalStubbyLeftLeg", "NormalStubbyRightLeg"]:
		var part_node := torso.get_node_or_null(part_name) as Node3D
		if is_instance_valid(part_node):
			part_node.visible = true
	# Defer joint re-attachment by 1 physics frame so Jolt commits teleported transforms first.
	_pending_joint_reattach = true


func _finish_joint_reattach() -> void:
	_pending_joint_reattach = false
	_pending_scale_reattach = false
	if _is_dismembered or _age_stage == AgeStage.YOUNG:
		if is_instance_valid(torso):
			torso.freeze = false
		return
	# Bind all 3 joints while all 4 bodies are frozen so Jolt commits the exact
	# scaled constraint frames cleanly without generating a 500 m/s depenetration spike!
	for entry in _joint_cache:
		var joint: Joint3D = entry.get("joint") as Joint3D
		if is_instance_valid(joint):
			joint.node_a = entry["node_a"]
			joint.node_b = entry["node_b"]
	_pending_unfreeze_frames = 1


func respawn_to_hill_start() -> void:
	var start_xform: Transform3D = _spawn_transforms.get(torso, torso.global_transform)
	respawn_to_position(start_xform.origin)


func respawn_to_position(target_origin: Vector3) -> void:
	_player_state = PlayerState.CLIMBING
	_sky_launch_timer = 0.0
	_sky_launch_completed_emitted = false
	if camera_rig != null and camera_rig.has_method("set_sky_launch_mode"):
		camera_rig.set_sky_launch_mode(false)

	if is_inside_tree():
		get_tree().call_group("bite_coordinators", "release_all_hazards")
		get_tree().call_group("resettable_tools", "reset_tool")

	hide_tether()
	if _active_wheelbarrow != null and is_instance_valid(_active_wheelbarrow):
		_active_wheelbarrow.undock_player("")
	_active_wheelbarrow = null
	_alert_text = ""
	_alert_timer = 0.0
	_won = false
	_peak_since_tumble = 0.0

	if _active_scheme != null:
		_active_scheme.deactivate(self)
		_active_scheme.activate(self)

	if _elixir_timer > 0.0:
		_elixir_timer = 0.0
		if _age_stage != AgeStage.YOUNG and not is_equal_approx(_applied_third_leg_scale, _base_third_leg_scale):
			print("[LegScale] Changed %.2f -> %.2f reason=respawn_clear_elixir" % [_applied_third_leg_scale, _base_third_leg_scale])
			_apply_third_leg_scale_visuals(_base_third_leg_scale)

	var target_xform: Transform3D = _spawn_transforms.get(torso, torso.global_transform)
	if target_origin.is_finite():
		target_xform.origin = target_origin

	if _age_stage != AgeStage.YOUNG:
		# Lift spawn height proportionally for larger 3rd-leg scales (e.g., Adult 1.35x) so the
		# giant shin/foot never spawn embedded inside the floor and explode skyward!
		var leg_s := get_third_leg_scale()
		if leg_s > 1.0:
			target_xform.origin.y += (leg_s - 1.0) * 1.35
		# Detach all 3 joints cleanly and freeze all 4 bodies for 1 physics tick before binding
		# so Jolt commits the exact target transforms with zero 500 m/s launch impulse!
		for entry in _joint_cache:
			var joint: Joint3D = entry.get("joint") as Joint3D
			if is_instance_valid(joint):
				joint.node_a = NodePath("")
				joint.node_b = NodePath("")
		_pending_scale_reattach = false
		_pending_unfreeze_frames = 0
		_teleport_rig_to(target_xform, Vector3.ZERO)
		for rb in [torso, giant_thigh, broken_shin, giant_foot]:
			if is_instance_valid(rb):
				rb.freeze = true
		_pending_joint_reattach = true
	else:
		_pending_joint_reattach = false
		_pending_scale_reattach = false
		_pending_unfreeze_frames = 0
		if is_instance_valid(torso):
			torso.freeze = false
		_teleport_rig_to(target_xform, Vector3.ZERO)
	_restore_dismembered_parts()
	_reset_young_health()
	_clear_young_melee_weapon()
	_sync_young_hud(false)


func _teleport_rig_to(target_torso_xform: Transform3D, initial_vel: Vector3) -> void:
	var base_torso_xform: Transform3D = _spawn_transforms.get(torso, torso.global_transform)
	var safe_target: Transform3D = target_torso_xform if target_torso_xform.is_finite() else base_torso_xform
	_last_teleport_xform = safe_target
	_prev_torso_world_pos = Vector3.INF
	var safe_vel: Vector3 = initial_vel if initial_vel.is_finite() else Vector3.ZERO

	if _torso_mat != null:
		_torso_mat.friction = 0.75

	if is_instance_valid(torso):
		torso.global_transform = safe_target
		PhysicsServer3D.body_set_state(torso.get_rid(), PhysicsServer3D.BODY_STATE_TRANSFORM, safe_target)
		torso.linear_velocity = safe_vel
		torso.angular_velocity = Vector3.ZERO
		torso.sleeping = false
		PhysicsServer3D.body_set_state(torso.get_rid(), PhysicsServer3D.BODY_STATE_LINEAR_VELOCITY, safe_vel)
		PhysicsServer3D.body_set_state(torso.get_rid(), PhysicsServer3D.BODY_STATE_ANGULAR_VELOCITY, Vector3.ZERO)
		PhysicsServer3D.body_set_state(torso.get_rid(), PhysicsServer3D.BODY_STATE_SLEEPING, false)
		var torso_damp: Dictionary = _baseline_damping.get(torso, {})
		if not torso_damp.is_empty():
			torso.linear_damp = float(torso_damp["linear"])
			torso.angular_damp = float(torso_damp["angular"])

	if _age_stage != AgeStage.YOUNG:
		# Snap all 3 leg segments & 3 Joint3D nodes using the active 3rd-leg scale so respawns never revert to unscaled spacing.
		_snap_third_leg_chain_to_torso(safe_target, get_third_leg_scale(), safe_vel)
		for lb in [giant_thigh, broken_shin, giant_foot]:
			if not is_instance_valid(lb):
				continue
			var damp: Dictionary = _baseline_damping.get(lb, {})
			if not damp.is_empty():
				lb.linear_damp = float(damp["linear"])
				lb.angular_damp = float(damp["angular"])

	if camera_rig != null and camera_rig.has_method("snap_to_target"):
		camera_rig.snap_to_target()


func respawn() -> void:
	respawn_to_hill_start()
	var am := get_node_or_null("/root/AudioManager")
	if am != null and am.has_method("play_heal"):
		am.play_heal()


func notify_summit_reached() -> void:
	if not _won:
		_won = true
		summit_reached.emit()


func get_focus_point() -> Vector3:
	if _age_stage == AgeStage.YOUNG:
		return torso.global_position + Vector3(0.0, 0.42, 0.0)
	return torso.global_position.lerp(broken_shin.global_position, 0.25) + Vector3(0.0, 0.65, 0.0)


# --- Unified Health (All 3 Ages) & Young On-Map Melee Weapon ---

func _reset_young_health() -> void:
	_max_hp = maxi(1, max_hp)
	_hp = _max_hp
	_damage_invuln_timer = 0.0


func refill_health() -> void:
	_max_hp = maxi(1, max_hp)
	_hp = _max_hp
	_damage_invuln_timer = 0.0
	_sync_young_hud(false, true)
	var am := get_node_or_null("/root/AudioManager")
	if am != null and am.has_method("play_heal"):
		am.play_heal()


func get_hp() -> int:
	return _hp


func get_max_hp() -> int:
	return _max_hp


func _sync_young_hud(damaged: bool = false, healed: bool = false) -> void:
	if _young_health_hud == null or not is_instance_valid(_young_health_hud):
		return
	var show_hud := (_player_state == PlayerState.CLIMBING or _player_state == PlayerState.SKY_LAUNCH_DEATH)
	if _young_health_hud.has_method("set_young_visible"):
		_young_health_hud.set_young_visible(show_hud)
	if _young_health_hud.has_method("set_age_stage"):
		_young_health_hud.set_age_stage(_age_stage)
	if _young_health_hud.has_method("update_health"):
		_young_health_hud.update_health(_hp, _max_hp, damaged, healed)
	if _young_health_hud.has_method("update_weapon"):
		_young_health_hud.update_weapon(_young_melee_weapon_name)


func take_hazard_damage(source: String, custom_amount: int = -1) -> void:
	if _player_state != PlayerState.CLIMBING:
		return
	if _damage_invuln_timer > 0.0:
		return

	var dmg: int = 25
	if custom_amount >= 0:
		if custom_amount == 0:
			return
		dmg = custom_amount
	elif source == "biter":
		match _age_stage:
			AgeStage.YOUNG:
				dmg = 34
			AgeStage.MIDDLE_AGE:
				dmg = 6
			AgeStage.OLD:
				dmg = 20
			_:
				dmg = 25
	elif source == "moving_obstacle":
		match _age_stage:
			AgeStage.YOUNG:
				dmg = 34
			AgeStage.MIDDLE_AGE:
				dmg = 34
			AgeStage.OLD:
				dmg = 50
			_:
				dmg = 34

	_hp = maxi(0, _hp - dmg)
	_damage_invuln_timer = maxf(0.25, damage_invuln_duration)
	_sync_young_hud(true, false)
	if is_instance_valid(torso):
		trigger_impact_crunch(torso.global_position, 0.55)
	if _hp <= 0:
		var reason := "DEVOURED BY BITERS!" if source == "biter" else "KNOCKED OUT!"
		trigger_trick_callout(reason, 2.2)
		trigger_sky_launch_death(reason)
	else:
		var am := get_node_or_null("/root/AudioManager")
		if am != null and am.has_method("play_hurt"):
			am.play_hurt()
		trigger_trick_callout("OUCH! -%d HP (%d/%d)" % [dmg, _hp, _max_hp], 1.6)


func take_young_bite_damage(_amount: int = 1) -> void:
	take_hazard_damage("biter")


func has_young_melee_weapon() -> bool:
	return _age_stage == AgeStage.YOUNG and not _young_melee_weapon_id.is_empty()


func equip_young_melee_weapon(weapon_id_or_name: String = "slap_stick") -> void:
	if _age_stage != AgeStage.YOUNG:
		return
	var spec: Dictionary = YoungMeleePickup.get_weapon_spec(weapon_id_or_name)
	_young_melee_spec = spec
	_young_melee_weapon_id = str(spec.get("id", "slap_stick"))
	_young_melee_weapon_name = str(spec.get("name", "SLAP STICK"))
	_melee_swing_timer = 0.0
	_melee_swing_cooldown_timer = 0.0
	_build_young_melee_bat_visual(_young_melee_weapon_id)
	var tag := str(spec.get("tag", "[LMB] TO SWING!"))
	trigger_trick_callout("EQUIPPED %s! %s" % [_young_melee_weapon_name, tag], 2.4)
	_sync_young_hud(false)


func _clear_young_melee_weapon() -> void:
	_young_melee_weapon_id = ""
	_young_melee_weapon_name = ""
	_young_melee_spec = {}
	_melee_swing_timer = 0.0
	_melee_swing_cooldown_timer = 0.0
	if is_instance_valid(_melee_weapon_pivot):
		_melee_weapon_pivot.queue_free()
	_melee_weapon_pivot = null


func _build_young_melee_bat_visual(weapon_id: String = "slap_stick") -> void:
	if not is_instance_valid(torso):
		return
	if is_instance_valid(_melee_weapon_pivot):
		_melee_weapon_pivot.queue_free()

	_melee_weapon_pivot = Node3D.new()
	_melee_weapon_pivot.name = "YoungMeleeWeaponPivot"
	_melee_weapon_pivot.position = Vector3(0.46, 0.06, -0.26)
	_melee_weapon_pivot.rotation = Vector3(-0.25, -0.20, -0.35)
	torso.add_child(_melee_weapon_pivot)

	var weapon_mesh: Node3D = YoungMeleePickup.build_weapon_mesh(weapon_id)
	_melee_weapon_pivot.add_child(weapon_mesh)


func swing_young_melee_weapon() -> bool:
	if _age_stage != AgeStage.YOUNG or _player_state != PlayerState.CLIMBING:
		return false
	if _young_melee_weapon_id.is_empty():
		return false
	if _melee_swing_cooldown_timer > 0.0:
		return true

	var swing_dur := maxf(0.14, float(_young_melee_spec.get("swing_duration", young_melee_swing_duration)))
	var swing_cd := maxf(swing_dur, float(_young_melee_spec.get("cooldown", young_melee_swing_cooldown)))
	_melee_swing_timer = swing_dur
	_melee_swing_cooldown_timer = swing_cd
	var am := get_node_or_null("/root/AudioManager")
	if am != null and am.has_method("play_melee_swing"):
		am.play_melee_swing(false)
	_perform_young_melee_hit_check()
	return true


func _perform_young_melee_hit_check() -> void:
	if not is_inside_tree() or not is_instance_valid(torso):
		return
	var origin := torso.global_position
	var fwd := -torso.global_transform.basis.z
	fwd.y = 0.0
	if fwd.length_squared() < 0.01:
		fwd = Vector3.FORWARD
	else:
		fwd = fwd.normalized()

	var weapon_dmg := maxi(1, int(_young_melee_spec.get("damage", 1)))
	var weapon_kb := maxf(10.0, float(_young_melee_spec.get("knockback", 24.0)))
	var weapon_reach := maxf(2.0, float(_young_melee_spec.get("reach", young_melee_glancing_range)))

	var kills := 0
	var any_hit := false
	var knocked_off := false
	var enraged_patrol := false

	for node in get_tree().get_nodes_in_group("themed_monsters"):
		if not (node is Node3D) or not is_instance_valid(node):
			continue
		var m := node as Node3D
		if not m.has_method("take_melee_hit"):
			continue
		var is_latched := m.has_method("is_latched_to_player") and bool(m.is_latched_to_player())
		var dist := origin.distance_to(m.global_position)
		if not is_latched and dist > weapon_reach:
			continue

		var hit_dir := m.global_position - origin
		hit_dir.y = 0.0
		if hit_dir.length_squared() < 0.04:
			hit_dir = fwd
		else:
			hit_dir = hit_dir.normalized()

		var res_var: Variant = m.take_melee_hit(hit_dir, weapon_dmg, weapon_kb)
		if res_var is Dictionary:
			var res := res_var as Dictionary
			if bool(res.get("hit", false)):
				any_hit = true
				if bool(res.get("was_latched", false)):
					knocked_off = true
				if bool(res.get("killed", false)):
					kills += 1
				if bool(res.get("enraged", false)):
					enraged_patrol = true

	if kills > 0:
		var am_kill := get_node_or_null("/root/AudioManager")
		if am_kill != null and am_kill.has_method("play_melee_hit"):
			am_kill.play_melee_hit(_young_melee_weapon_id, true)
		trigger_impact_crunch(origin + fwd * 1.1, 0.82)
		trigger_trick_callout("BITER SMASHED!" if kills == 1 else "%d BITERS SMASHED!" % kills, 1.8)
	elif enraged_patrol:
		var am_enr := get_node_or_null("/root/AudioManager")
		if am_enr != null and am_enr.has_method("play_melee_hit"):
			am_enr.play_melee_hit(_young_melee_weapon_id, false)
		trigger_impact_crunch(origin + fwd * 1.1, 0.65)
	elif any_hit:
		var am_hit := get_node_or_null("/root/AudioManager")
		if am_hit != null and am_hit.has_method("play_melee_hit"):
			am_hit.play_melee_hit(_young_melee_weapon_id, false)
		trigger_impact_crunch(origin + fwd * 1.1, 0.55)
		trigger_trick_callout("SWATTED OFF! WHACK AGAIN!" if knocked_off else "WHACK! HUGE KNOCKBACK!", 1.4)


func _update_young_combat(delta: float) -> void:
	if _damage_invuln_timer > 0.0:
		_damage_invuln_timer = maxf(0.0, _damage_invuln_timer - delta)
	if _melee_swing_cooldown_timer > 0.0:
		_melee_swing_cooldown_timer = maxf(0.0, _melee_swing_cooldown_timer - delta)

	if is_instance_valid(_melee_weapon_pivot):
		_melee_weapon_pivot.visible = (_age_stage == AgeStage.YOUNG) and not _is_dismembered and not _young_melee_weapon_id.is_empty()
		_melee_weapon_pivot.position = Vector3(0.46, 0.06, -0.26)
		var idle_rot := Vector3(-0.25, -0.20, -0.35)
		if _melee_swing_timer > 0.0:
			_melee_swing_timer = maxf(0.0, _melee_swing_timer - delta)
			var dur := maxf(0.14, float(_young_melee_spec.get("swing_duration", young_melee_swing_duration)))
			var progress := clampf(1.0 - (_melee_swing_timer / dur), 0.0, 1.0)
			# Smooth continuous swing arc (windup -> sweep -> follow-through -> return) with zero snaps or jitter.
			var target_rot: Vector3
			if progress < 0.65:
				var s := smoothstep(0.0, 0.65, progress)
				target_rot = Vector3(
					lerpf(-0.25, -1.30, sin(s * PI * 0.85)),
					lerpf(-0.95, 1.45, s),
					lerpf(-0.35, -0.82, sin(s * PI))
				)
			else:
				var r := smoothstep(0.65, 1.0, progress)
				var peak_rot := Vector3(
					lerpf(-0.25, -1.30, sin(0.85 * PI)),
					1.45,
					-0.35
				)
				target_rot = peak_rot.lerp(idle_rot, r)
			_melee_weapon_pivot.rotation = _melee_weapon_pivot.rotation.lerp(target_rot, clampf(delta * 26.0, 0.0, 1.0))
		else:
			_melee_weapon_pivot.rotation = _melee_weapon_pivot.rotation.lerp(idle_rot, clampf(delta * 12.0, 0.0, 1.0))


func _setup_drop_shadow_ring() -> void:
	if is_instance_valid(_drop_shadow_root):
		return
	_drop_shadow_root = Node3D.new()
	_drop_shadow_root.name = "DropShadowLandingRing"
	_drop_shadow_root.top_level = true
	_drop_shadow_root.visible = false

	var disc_mesh := CylinderMesh.new()
	disc_mesh.top_radius = 0.58
	disc_mesh.bottom_radius = 0.58
	disc_mesh.height = 0.012
	disc_mesh.radial_segments = 24
	var disc_mat := StandardMaterial3D.new()
	disc_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	disc_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	disc_mat.albedo_color = Color(0.02, 0.02, 0.04, 0.52)
	var disc := MeshInstance3D.new()
	disc.name = "ShadowDisc"
	disc.mesh = disc_mesh
	disc.material_override = disc_mat
	disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_drop_shadow_root.add_child(disc)

	var ring_mesh := TorusMesh.new()
	ring_mesh.inner_radius = 0.52
	ring_mesh.outer_radius = 0.60
	ring_mesh.rings = 24
	ring_mesh.ring_segments = 8
	var ring_mat := StandardMaterial3D.new()
	ring_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ring_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ring_mat.albedo_color = Color(1.0, 0.92, 0.55, 0.42)
	var ring := MeshInstance3D.new()
	ring.name = "LandingRing"
	ring.mesh = ring_mesh
	ring.material_override = ring_mat
	ring.position = Vector3(0.0, 0.004, 0.0)
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_drop_shadow_root.add_child(ring)

	add_child(_drop_shadow_root)


func _update_drop_shadow_ring() -> void:
	if not is_instance_valid(_drop_shadow_root):
		return
	if not visible or not is_visible_in_tree() or _player_state != PlayerState.CLIMBING or not is_instance_valid(torso):
		_drop_shadow_root.visible = false
		return

	var world := get_world_3d()
	if world == null:
		_drop_shadow_root.visible = false
		return

	var origin := torso.global_position
	var query := PhysicsRayQueryParameters3D.create(origin, origin + Vector3.DOWN * 26.0, 1)
	var hit: Dictionary = world.direct_space_state.intersect_ray(query)
	if hit.is_empty():
		_drop_shadow_root.visible = false
		return

	var hit_pos: Vector3 = hit["position"] as Vector3
	var hit_normal: Vector3 = hit.get("normal", Vector3.UP) as Vector3
	if not hit_normal.is_finite() or hit_normal.length_squared() < 0.01:
		hit_normal = Vector3.UP
	else:
		hit_normal = hit_normal.normalized()

	var up_dir := Vector3.UP.lerp(hit_normal, 0.65).normalized()
	if up_dir.y < 0.2:
		up_dir = Vector3.UP
	var ref_x := Vector3.RIGHT if absf(up_dir.dot(Vector3.RIGHT)) < 0.95 else Vector3.FORWARD
	var z_axis := ref_x.cross(up_dir).normalized()
	var x_axis := up_dir.cross(z_axis).normalized()

	var height_above := maxf(0.0, origin.y - hit_pos.y)
	var scale_t := clampf((height_above - 0.5) / 14.0, 0.0, 1.0)
	var ring_scale := lerpf(1.0, 0.62, scale_t)

	_drop_shadow_root.visible = true
	_drop_shadow_root.global_position = hit_pos + Vector3(0.0, 0.035, 0.0)
	_drop_shadow_root.global_basis = Basis(x_axis, up_dir, z_axis).scaled(Vector3(ring_scale, 1.0, ring_scale))
