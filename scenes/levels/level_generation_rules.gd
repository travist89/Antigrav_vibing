extends RefCounted

## Extensible Strategic Level Generation & Solvability Rules Engine.
## Guarantees every procedurally generated Sisyphus level is 100% solvable/beatable
## while scaling difficulty smoothly across campaign progression (Level 1 Young -> Level 11 Old)
## and climb altitude (t in 0.0..1.0). Zero external scene dependencies beyond PersonaCatalog.

const PersonaCatalog := preload("res://scenes/personas/persona_catalog.gd")

enum SectionArchetype {
	YOUNG_PLAYGROUND,
	SQUEEZE_GAUNTLET,
	VAULT_CHASM_RUN,
	ELIXIR_TRIAL,
	FINAL_CLIMAX,
}

const START_SAFE_T: float = 0.05
const SUMMIT_SAFE_T: float = 0.94
const MILESTONE_SAFE_RADIUS_M: float = 9.5

const Z_START: float = -5.0
const CHASM_APPROACH_PAD_M: float = 3.5
const CHASM_RECOVERY_PAD_M: float = 8.0
const MAX_CHASM_ENVELOPE_RATIO: float = 0.78
const DEFAULT_CATWALK_WIDTH_M: float = 2.6
const WALL_CLEARANCE_RADIUS_M: float = 6.0

var level_id: String = ""
var age_stage: int = 1
var level_tier: int = 2
var total_length: float = 540.0
var base_half_width: float = 6.2
var milestone_ts: PackedFloat32Array = PackedFloat32Array()
var z_start: float = Z_START

var _sections: Array[Dictionary] = []
var _reserved_chasms: Array[Dictionary] = []
var _reserved_walls: Array[Dictionary] = []
var _reserved_catwalks: Array[Dictionary] = []
var _reserved_placements: Array[Dictionary] = []
var _chasm_exclusion_intervals: Array[Vector2] = []
var _wall_exclusion_intervals: Array[Vector2] = []


## Returns the guaranteed physical reach, step height, clear corridor width,
## wall-smash capability, and wind vulnerability for a player state.
static func get_capability_envelope(age_stage_val: int, persona_scale: float, has_elixir: bool = false) -> Dictionary:
	if age_stage_val == 0:
		return {
			"max_gap_m": 6.2,
			"max_step_m": 2.0,
			"min_corridor_m": 2.6,
			"can_smash_wall": false,
			"wind_vulnerability": 1.3,
			"effective_scale": 1.0,
		}

	var eff_scale: float = maxf(persona_scale, 1.80) if has_elixir else clampf(persona_scale, 0.35, 2.20)

	var max_gap_m: float
	var max_step_m: float
	if eff_scale <= 0.45:
		max_gap_m = 5.0
		max_step_m = 1.6
	elif eff_scale <= 1.35:
		var u: float = (eff_scale - 0.45) / 0.90
		max_gap_m = lerpf(5.0, 9.5, u)
		max_step_m = lerpf(1.6, 3.8, u)
	elif eff_scale < 1.70:
		var u: float = (eff_scale - 1.35) / 0.35
		max_gap_m = lerpf(9.5, 12.5, u)
		max_step_m = lerpf(3.8, 4.8, u)
	else:
		max_gap_m = 12.5
		max_step_m = 4.8

	var min_corridor_m: float
	if eff_scale <= 0.65:
		min_corridor_m = 2.6
	elif eff_scale < 1.70:
		min_corridor_m = 3.4
	else:
		min_corridor_m = 4.0

	var wind_vuln: float
	if eff_scale <= 0.65:
		wind_vuln = 1.3
	elif eff_scale < 1.25:
		wind_vuln = lerpf(1.3, 0.7, (eff_scale - 0.65) / 0.60)
	else:
		wind_vuln = 0.7

	var can_smash: bool = age_stage_val != 0 and (persona_scale >= 1.25 or has_elixir)

	return {
		"max_gap_m": max_gap_m,
		"max_step_m": max_step_m,
		"min_corridor_m": min_corridor_m,
		"can_smash_wall": can_smash,
		"wind_vulnerability": wind_vuln,
		"effective_scale": eff_scale,
	}


## Smoothly combines campaign tier (0..10) and climb progress t (0.0..1.0)
## into a 0.10..1.00 difficulty rating.
static func compute_difficulty(p_level_tier: int, t: float) -> float:
	var tier_norm: float = float(clampi(p_level_tier, 0, 10)) / 10.0
	var t_norm: float = clampf(t, 0.0, 1.0)
	var raw: float = 0.10 + tier_norm * 0.56 + pow(t_norm, 1.12) * 0.34
	return clampf(raw, 0.10, 1.00)


static func archetype_to_string(archetype: int) -> String:
	match archetype:
		SectionArchetype.YOUNG_PLAYGROUND:
			return "YOUNG_PLAYGROUND"
		SectionArchetype.SQUEEZE_GAUNTLET:
			return "SQUEEZE_GAUNTLET"
		SectionArchetype.VAULT_CHASM_RUN:
			return "VAULT_CHASM_RUN"
		SectionArchetype.ELIXIR_TRIAL:
			return "ELIXIR_TRIAL"
		SectionArchetype.FINAL_CLIMAX:
			return "FINAL_CLIMAX"
		_:
			return "UNKNOWN"


func t_to_z(t: float) -> float:
	return z_start - clampf(t, 0.0, 1.0) * total_length


func z_to_t(z: float) -> float:
	return clampf((z_start - z) / maxf(total_length, 1.0), 0.0, 1.0)


## Initializes the level blueprint, slicing the hill into milestone-bounded sections
## with exact Persona awareness, SectionArchetypes, target widths, and capability envelopes.
func configure(
	p_level_id: String,
	p_age_stage: int,
	p_level_tier: int,
	p_total_length: float,
	p_base_half_width: float,
	p_milestone_ts: PackedFloat32Array
) -> void:
	level_id = p_level_id
	age_stage = clampi(p_age_stage, 0, 2)
	level_tier = clampi(p_level_tier, 0, 10)
	total_length = maxf(p_total_length, 40.0)
	base_half_width = maxf(p_base_half_width, 3.2)

	_sections.clear()
	_reserved_chasms.clear()
	_reserved_walls.clear()
	_reserved_catwalks.clear()
	_reserved_placements.clear()
	_chasm_exclusion_intervals.clear()
	_wall_exclusion_intervals.clear()

	# Normalize and sort milestone t boundaries.
	var raw_ms: Array[float] = []
	if p_milestone_ts.is_empty():
		raw_ms = [0.14, 0.30, 0.48, 0.66, 0.83, 1.0]
	else:
		for mt in p_milestone_ts:
			raw_ms.append(clampf(mt, 0.0, 1.0))
	raw_ms.sort()

	milestone_ts = PackedFloat32Array()
	var bounds: Array[float] = [0.0]
	for mt in raw_ms:
		if mt > 0.02 and mt < 0.99:
			if bounds.is_empty() or absf(mt - bounds[bounds.size() - 1]) > 0.02:
				bounds.append(mt)
				milestone_ts.append(mt)
		elif mt >= 0.99:
			milestone_ts.append(1.0)
	if bounds[bounds.size() - 1] < 0.999:
		bounds.append(1.0)

	var is_young: bool = (age_stage == 0) or PersonaCatalog.is_young_tutorial_level(level_id)
	var num_sections: int = bounds.size() - 1

	for i in range(num_sections):
		var t0: float = bounds[i]
		var t1: float = bounds[i + 1]
		var t_mid: float = (t0 + t1) * 0.5

		var persona: Dictionary = {}
		var persona_effect: String = ""
		var persona_scale: float = 1.0

		if i == 0:
			# Opening stretch before Checkpoint 1.
			if is_young:
				persona_scale = 1.0
				persona_effect = PersonaCatalog.EFFECT_YOUNG_MECHANIC
			elif age_stage == 2:
				persona_scale = 0.72
			else:
				persona_scale = 1.0
		else:
			# Checkpoint index matches sisyphus_level_base.gd (1-based milestone_idx).
			persona = PersonaCatalog.get_persona_for_checkpoint(level_id, i, is_young)
			persona_effect = str(persona.get("effect", ""))
			persona_scale = float(persona.get("target_scale", 1.0))

		var archetype: int
		var section_has_elixir: bool = false
		var target_hw: float = base_half_width

		if is_young:
			if i == num_sections - 1:
				archetype = SectionArchetype.FINAL_CLIMAX
				target_hw = base_half_width * 1.06
			else:
				archetype = SectionArchetype.YOUNG_PLAYGROUND
				target_hw = base_half_width * 1.05
		else:
			if i == num_sections - 1:
				archetype = SectionArchetype.FINAL_CLIMAX
				target_hw = base_half_width * 1.08
				section_has_elixir = (age_stage == 2) or (persona_scale < 1.25)
			elif persona_effect == PersonaCatalog.EFFECT_DECREASE or persona_scale <= 0.65:
				archetype = SectionArchetype.SQUEEZE_GAUNTLET
				target_hw = maxf(3.8, base_half_width * 0.64)
			elif age_stage == 2 and (i == 0 or i == num_sections - 2):
				archetype = SectionArchetype.ELIXIR_TRIAL
				target_hw = base_half_width * 0.96
				section_has_elixir = true
			elif persona_effect == PersonaCatalog.EFFECT_INCREASE or persona_scale >= 1.25:
				archetype = SectionArchetype.VAULT_CHASM_RUN
				target_hw = base_half_width * 1.18
			else:
				if level_tier >= 4:
					archetype = SectionArchetype.ELIXIR_TRIAL
					target_hw = base_half_width * 0.96
					section_has_elixir = true
				else:
					archetype = SectionArchetype.VAULT_CHASM_RUN
					target_hw = base_half_width * 1.06

		var envelope: Dictionary = get_capability_envelope(age_stage, persona_scale, section_has_elixir)
		# Guarantee road width always exceeds the player's minimum walkable corridor + edge margin.
		var min_safe_hw: float = float(envelope["min_corridor_m"]) * 0.5 + 1.25
		target_hw = maxf(target_hw, min_safe_hw)

		_sections.append({
			"index": i,
			"t_start": t0,
			"t_end": t1,
			"z_start": t_to_z(t0),
			"z_end": t_to_z(t1),
			"archetype": archetype,
			"archetype_name": archetype_to_string(archetype),
			"persona": persona,
			"persona_id": str(persona.get("id", "")),
			"persona_effect": persona_effect,
			"persona_scale": persona_scale,
			"has_elixir": section_has_elixir,
			"target_half_width": target_hw,
			"difficulty_mid": compute_difficulty(level_tier, t_mid),
			"capability_envelope": envelope,
		})


func get_sections() -> Array[Dictionary]:
	return _sections


func get_reserved_chasms() -> Array[Dictionary]:
	return _reserved_chasms


func get_reserved_walls() -> Array[Dictionary]:
	return _reserved_walls


func get_reserved_catwalks() -> Array[Dictionary]:
	return _reserved_catwalks


## Returns the section dictionary active at normalized climb progress t (0.0..1.0).
func get_section_at_t(t: float) -> Dictionary:
	if _sections.is_empty():
		return {
			"index": 0,
			"t_start": 0.0,
			"t_end": 1.0,
			"z_start": z_start,
			"z_end": z_start - total_length,
			"archetype": SectionArchetype.YOUNG_PLAYGROUND if age_stage == 0 else SectionArchetype.VAULT_CHASM_RUN,
			"archetype_name": archetype_to_string(SectionArchetype.YOUNG_PLAYGROUND if age_stage == 0 else SectionArchetype.VAULT_CHASM_RUN),
			"persona": {},
			"persona_id": "",
			"persona_effect": "",
			"persona_scale": 1.0,
			"has_elixir": false,
			"target_half_width": base_half_width,
			"difficulty_mid": compute_difficulty(level_tier, t),
			"capability_envelope": get_capability_envelope(age_stage, 1.0, false),
		}

	var tc: float = clampf(t, 0.0, 1.0)
	for sec in _sections:
		if tc >= float(sec["t_start"]) and tc <= float(sec["t_end"]):
			return sec
	return _sections[_sections.size() - 1]


## Smoothly evaluates road half-width at t (0.0..1.0), blending across section boundaries
## with smoothstep and smoothly returning to base_half_width at StartPad, Milestones, and SummitPad.
func eval_half_width(t: float) -> float:
	if _sections.is_empty():
		return base_half_width

	var tc: float = clampf(t, 0.0, 1.0)
	var idx: int = _find_section_index(tc)
	var sec: Dictionary = _sections[idx]
	var t0: float = float(sec["t_start"])
	var t1: float = float(sec["t_end"])
	var cur_w: float = float(sec["target_half_width"])
	var blend_dt: float = minf(0.035, (t1 - t0) * 0.30)

	var sec_w: float = cur_w
	if idx > 0 and (tc - t0) < blend_dt and blend_dt > 0.0001:
		var prev_w: float = float(_sections[idx - 1]["target_half_width"])
		var mid_w: float = 0.5 * (prev_w + cur_w)
		var u: float = smoothstep(0.0, blend_dt, tc - t0)
		sec_w = lerpf(mid_w, cur_w, u)
	elif idx < _sections.size() - 1 and (t1 - tc) < blend_dt and blend_dt > 0.0001:
		var next_w: float = float(_sections[idx + 1]["target_half_width"])
		var mid_w: float = 0.5 * (cur_w + next_w)
		var u: float = smoothstep(0.0, blend_dt, t1 - tc)
		sec_w = lerpf(mid_w, cur_w, u)

	# Smoothly widen/return to base_half_width at StartPad, Milestones, and SummitPad.
	var safe_blend: float = 0.0
	safe_blend = maxf(safe_blend, 1.0 - smoothstep(START_SAFE_T, START_SAFE_T + 0.035, tc))
	safe_blend = maxf(safe_blend, smoothstep(SUMMIT_SAFE_T - 0.035, SUMMIT_SAFE_T, tc))

	var z_here: float = t_to_z(tc)
	for mt in milestone_ts:
		if mt <= 0.02 or mt >= 0.99:
			continue
		var dist_m: float = absf(z_here - t_to_z(mt))
		var m_blend: float = 1.0 - smoothstep(MILESTONE_SAFE_RADIUS_M, MILESTONE_SAFE_RADIUS_M + 10.0, dist_m)
		safe_blend = maxf(safe_blend, m_blend)

	return lerpf(sec_w, base_half_width, clampf(safe_blend, 0.0, 1.0))


## Returns true if world Z lies inside the StartPad, SummitPad, or any Milestone safe terrace
## (±MILESTONE_SAFE_RADIUS_M).
func is_in_safe_zone(z: float) -> bool:
	if z >= t_to_z(START_SAFE_T):
		return true
	if z <= t_to_z(SUMMIT_SAFE_T):
		return true
	for mt in milestone_ts:
		if mt <= 0.02 or mt >= 0.99:
			continue
		if absf(z - t_to_z(mt)) <= MILESTONE_SAFE_RADIUS_M:
			return true
	return false


## Returns true if world Z overlaps any planned chasm, approach runway, or 8.0m recovery landing pad.
func is_in_chasm_or_landing(z: float) -> bool:
	for iv in _chasm_exclusion_intervals:
		if z >= iv.x and z <= iv.y:
			return true
	return false


## Plans 1..max_chasms strategic chasm locations strictly outside safe zones,
## sized strictly <= envelope.max_gap_m * 0.78 (guaranteed clearable), and reserves
## each chasm plus an 8.0m recovery landing pad after it so no obstacle/monster ever
## spawns on the landing lip.
func plan_strategic_chasms(max_chasms: int = 3) -> Array[Dictionary]:
	_reserved_chasms.clear()
	_chasm_exclusion_intervals.clear()

	var target_count: int = clampi(max_chasms, 0, 6)
	if target_count == 0 or _sections.is_empty():
		return []

	# Rank candidate sections: prefer VAULT_CHASM_RUN, ELIXIR_TRIAL, FINAL_CLIMAX, then others.
	var candidates: Array[Dictionary] = []
	var hash_seed: int = _hash_level_id()
	for sec in _sections:
		var arch: int = int(sec["archetype"])
		var priority: int = 0
		match arch:
			SectionArchetype.VAULT_CHASM_RUN:
				priority = 40
			SectionArchetype.ELIXIR_TRIAL:
				priority = 35
			SectionArchetype.FINAL_CLIMAX:
				priority = 30
			SectionArchetype.YOUNG_PLAYGROUND:
				priority = 20
			SectionArchetype.SQUEEZE_GAUNTLET:
				priority = 10
		# Deterministic slight tie-breaker per level_id so maps don't put chasms at identical sections.
		var tie: int = (hash_seed + int(sec["index"]) * 17) % 7
		candidates.append({"sec": sec, "score": priority * 10 + tie})

	candidates.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a["score"]) > int(b["score"])
	)

	var planned: Array[Dictionary] = []
	for item in candidates:
		if planned.size() >= target_count:
			break
		var sec: Dictionary = item["sec"]
		var arch: int = int(sec["archetype"])
		var env: Dictionary = sec["capability_envelope"]
		var max_gap: float = float(env["max_gap_m"])
		var diff: float = float(sec["difficulty_mid"])

		# Guaranteed clearable length: strictly <= envelope.max_gap_m * 0.78 and tuned for uphill leaps.
		var ratio: float = lerpf(0.48, 0.70, diff)
		var length_m: float = clampf(max_gap * ratio, 3.2, minf(max_gap * MAX_CHASM_ENVELOPE_RATIO, 6.8))
		if age_stage == 0:
			length_m = minf(length_m, 4.2)

		var t0: float = float(sec["t_start"])
		var t1: float = float(sec["t_end"])
		var t_span: float = t1 - t0
		if t_span * total_length < length_m + MILESTONE_SAFE_RADIUS_M * 2.0 + CHASM_RECOVERY_PAD_M + CHASM_APPROACH_PAD_M:
			continue

		# Try a few deterministic t offsets inside the section's safe interior.
		var frac_offsets: Array[float] = [0.50, 0.42, 0.58, 0.36, 0.64]
		var placed := false
		for frac in frac_offsets:
			var t_center: float = lerpf(t0, t1, frac)
			var half_dt: float = (length_m * 0.5) / total_length
			var ct_start: float = t_center - half_dt
			var ct_end: float = t_center + half_dt
			var cz_start: float = t_to_z(ct_start)
			var cz_end: float = t_to_z(ct_end)

			# Full span including downhill takeoff runway and uphill 8.0m recovery landing pad.
			var excl_z_min: float = cz_end - CHASM_RECOVERY_PAD_M
			var excl_z_max: float = cz_start + CHASM_APPROACH_PAD_M

			if _interval_hits_safe_zone(excl_z_min, excl_z_max):
				continue
			if _interval_overlaps_any(excl_z_min, excl_z_max, _chasm_exclusion_intervals):
				continue

			var persona_scale: float = float(sec["persona_scale"])
			var base_env_no_elixir: Dictionary = get_capability_envelope(age_stage, persona_scale, false)
			var needs_elixir: bool = (age_stage != 0) and (
				bool(sec["has_elixir"])
				or (length_m > float(base_env_no_elixir["max_gap_m"]) * MAX_CHASM_ENVELOPE_RATIO)
			)
			var needs_geyser: bool = (age_stage == 0 and length_m >= 3.6) or (persona_scale <= 0.65 and not needs_elixir)

			var entry: Dictionary = {
				"t_start": ct_start,
				"t_end": ct_end,
				"z_start": cz_start,
				"z_end": cz_end,
				"length_m": cz_start - cz_end,
				"needs_elixir": needs_elixir,
				"needs_geyser": needs_geyser,
				"section_archetype": arch,
			}
			planned.append(entry)
			_reserved_chasms.append(entry)
			_chasm_exclusion_intervals.append(Vector2(excl_z_min, excl_z_max))
			placed = true
			break

		if not placed:
			continue

	planned.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return float(a["t_start"]) < float(b["t_start"])
	)
	_reserved_chasms = planned.duplicate(true)
	return planned


## Plans 1..max_walls strategic breakable wall locations strictly in VAULT_CHASM_RUN,
## ELIXIR_TRIAL, or FINAL_CLIMAX sections. Guarantees either can_smash_wall OR needs_elixir = true,
## and never blocks 100% of the path on Young levels.
func plan_breakable_walls(max_walls: int = 2) -> Array[Dictionary]:
	_reserved_walls.clear()
	_wall_exclusion_intervals.clear()

	var target_count: int = clampi(max_walls, 0, 5)
	if target_count == 0 or _sections.is_empty():
		return []

	var planned: Array[Dictionary] = []
	var hash_seed: int = _hash_level_id()

	for sec in _sections:
		if planned.size() >= target_count:
			break
		var arch: int = int(sec["archetype"])
		if arch != SectionArchetype.VAULT_CHASM_RUN and arch != SectionArchetype.ELIXIR_TRIAL and arch != SectionArchetype.FINAL_CLIMAX:
			continue

		var t0: float = float(sec["t_start"])
		var t1: float = float(sec["t_end"])
		var env: Dictionary = sec["capability_envelope"]
		var can_smash: bool = bool(env["can_smash_wall"])
		var is_young: bool = (age_stage == 0)

		# Probe candidate t positions inside this section that avoid safe zones and chasms.
		var probes: Array[float] = [0.62, 0.38, 0.72, 0.28, 0.50]
		for frac in probes:
			var wt: float = lerpf(t0, t1, frac)
			var wz: float = t_to_z(wt)
			var excl_min: float = wz - WALL_CLEARANCE_RADIUS_M
			var excl_max: float = wz + WALL_CLEARANCE_RADIUS_M

			if _interval_hits_safe_zone(excl_min, excl_max):
				continue
			if _interval_overlaps_any(excl_min, excl_max, _chasm_exclusion_intervals):
				continue
			if _interval_overlaps_any(excl_min, excl_max, _wall_exclusion_intervals):
				continue

			var hw: float = eval_half_width(wt)
			var can_smash_base: bool = (not is_young) and (float(sec["persona_scale"]) >= 1.25)
			var needs_elixir: bool = (not is_young) and (not can_smash_base)
			var blocks_full: bool = not is_young
			var bypass_side: float = 1.0 if ((hash_seed + planned.size()) % 2 == 0) else -1.0
			var bypass_width: float = 0.0 if blocks_full else (float(env["min_corridor_m"]) + 0.8)

			var entry: Dictionary = {
				"t": wt,
				"z": wz,
				"half_width": hw,
				"section_archetype": arch,
				"can_smash": can_smash,
				"needs_elixir": needs_elixir,
				"elixir_z": wz + 11.0 if needs_elixir else 0.0,
				"blocks_full_width": blocks_full,
				"bypass_side": bypass_side,
				"bypass_width_m": bypass_width,
			}
			planned.append(entry)
			_reserved_walls.append(entry)
			_wall_exclusion_intervals.append(Vector2(excl_min, excl_max))
			break

	planned.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return float(a["t"]) < float(b["t"])
	)
	_reserved_walls = planned.duplicate(true)
	return planned


## Plans 1..max_catwalks elevated parallel narrow side catwalks (width: 2.6m)
## as optional high-risk/high-reward speedrun skips.
func plan_shortcut_catwalks(max_catwalks: int = 2) -> Array[Dictionary]:
	_reserved_catwalks.clear()

	var target_count: int = clampi(max_catwalks, 0, 4)
	if target_count == 0 or _sections.is_empty():
		return []

	var planned: Array[Dictionary] = []
	var hash_seed: int = _hash_level_id()

	# Prefer middle-to-upper sections (avoiding very start and very summit pads).
	var candidate_indices: Array[int] = []
	for i in range(_sections.size()):
		var sec: Dictionary = _sections[i]
		var span_m: float = (float(sec["t_end"]) - float(sec["t_start"])) * total_length
		if span_m >= 36.0:
			candidate_indices.append(i)

	if candidate_indices.is_empty():
		return []

	# Pick well-spaced sections deterministically.
	var chosen_indices: Array[int] = []
	if candidate_indices.size() <= target_count:
		chosen_indices = candidate_indices
	else:
		var step: float = float(candidate_indices.size()) / float(target_count)
		for k in range(target_count):
			var pick_slot: int = clampi(int(floor(float(k) * step + 0.5 * step)), 0, candidate_indices.size() - 1)
			var sec_idx: int = candidate_indices[pick_slot]
			if not chosen_indices.has(sec_idx):
				chosen_indices.append(sec_idx)

	for k in range(chosen_indices.size()):
		var sec: Dictionary = _sections[chosen_indices[k]]
		var t0: float = maxf(float(sec["t_start"]) + 0.025, START_SAFE_T + 0.02)
		var t1: float = minf(float(sec["t_end"]) - 0.025, SUMMIT_SAFE_T - 0.02)
		if t1 - t0 < 0.05:
			continue

		var ct_start: float = lerpf(t0, t1, 0.14)
		var ct_end: float = lerpf(t0, t1, 0.86)
		var cz_start: float = t_to_z(ct_start)
		var cz_end: float = t_to_z(ct_end)
		var side: float = 1.0 if ((hash_seed + k) % 2 == 0) else -1.0

		var entry: Dictionary = {
			"side": side,
			"t_start": ct_start,
			"t_end": ct_end,
			"z_start": cz_start,
			"z_end": cz_end,
			"length_m": cz_start - cz_end,
			"width": DEFAULT_CATWALK_WIDTH_M,
			"elevation_m": 1.35,
			"section_archetype": int(sec["archetype"]),
		}
		planned.append(entry)
		_reserved_catwalks.append(entry)

	return planned


## Generic, extensible placement validator for any obstacle, monster, biter, NPC,
## or future entity. Enforces safe zones, chasm/landing pad clearance, difficulty-scaled
## longitudinal spacing, and guaranteed walkable corridor width >= envelope.min_corridor_m.
## Gently shifts x_offset or z to guarantee solvability before rejecting.
func try_reserve_placement(
	z: float,
	x_offset: float,
	radius: float,
	kind: String,
	half_width_here: float
) -> Dictionary:
	var r: float = maxf(radius, 0.25)
	var category: String = _classify_kind(kind)

	# First check the requested spot directly.
	var direct_err: String = _validate_candidate(z, x_offset, r, category, half_width_here)
	if direct_err == "":
		var clamped_x: float = _clamp_x_to_road(x_offset, r, z, half_width_here)
		_reserved_placements.append({
			"z": z,
			"x_offset": clamped_x,
			"radius": r,
			"kind": kind,
			"category": category,
		})
		return {"allowed": true, "z": z, "x_offset": clamped_x, "reason": "ok"}

	# Try gentle lateral shifts at the same Z first, then gentle Z + lateral shifts.
	var z_shifts: Array[float] = [0.0, -3.2, 3.2, -6.0, 6.0]
	var last_reason: String = direct_err

	for dz in z_shifts:
		var cand_z: float = z + dz
		var hw: float = _resolve_half_width(cand_z, half_width_here if absf(dz) < 0.01 else -1.0)
		var max_x: float = maxf(hw - r * 0.55, 0.0)
		var x_candidates: Array[float] = [
			clampf(x_offset, -max_x, max_x),
			clampf(-x_offset, -max_x, max_x),
			clampf(max_x * 0.72, -max_x, max_x),
			clampf(-max_x * 0.72, -max_x, max_x),
			0.0,
		]
		for cx in x_candidates:
			var err: String = _validate_candidate(cand_z, cx, r, category, hw)
			if err == "":
				_reserved_placements.append({
					"z": cand_z,
					"x_offset": cx,
					"radius": r,
					"kind": kind,
					"category": category,
				})
				return {"allowed": true, "z": cand_z, "x_offset": cx, "reason": "shifted"}
			last_reason = err

	return {"allowed": false, "z": z, "x_offset": x_offset, "reason": last_reason}


# ------------------------------------------------------------------------------
# Internal Solvability Helpers
# ------------------------------------------------------------------------------

func _validate_candidate(cand_z: float, cand_x: float, r: float, category: String, half_width_here: float) -> String:
	if is_in_safe_zone(cand_z):
		return "safe_zone"
	if is_in_chasm_or_landing(cand_z):
		return "chasm_or_landing_pad"
	if _z_in_any_interval(cand_z, _wall_exclusion_intervals) and category != "helper":
		return "breakable_wall_zone"

	var t: float = z_to_t(cand_z)
	var sec: Dictionary = get_section_at_t(t)
	var env: Dictionary = sec["capability_envelope"]
	var min_corridor: float = float(env["min_corridor_m"])
	var diff: float = compute_difficulty(level_tier, t)
	var hw: float = _resolve_half_width(cand_z, half_width_here)

	# Road must be wide enough for this entity + guaranteed clear corridor (except non-blocking helpers).
	if category != "helper" and (hw * 2.0 - r * 2.0) < min_corridor:
		return "corridor_too_narrow"

	var min_z_spacing: float = _get_min_z_spacing(category, diff)
	var clamped_x: float = _clamp_x_to_road(cand_x, r, cand_z, hw)

	# Check longitudinal spacing against existing placements.
	for p in _reserved_placements:
		var pz: float = float(p["z"])
		var dz: float = absf(cand_z - pz)
		var p_cat: String = str(p["category"])
		var req_spacing: float
		if category == p_cat:
			req_spacing = min_z_spacing
		elif category == "helper" or p_cat == "helper":
			req_spacing = r + float(p["radius"]) + 1.2
		else:
			# Cross-category (e.g. obstacle vs monster): keep readable separation.
			req_spacing = minf(5.5, min_z_spacing * 0.75)

		if dz < req_spacing:
			# Allow side-by-side placement only if both are well separated laterally AND leave full corridor,
			# except for same-category obstacles/monsters which must respect longitudinal pacing.
			if category == p_cat:
				return "z_spacing"
			var dx: float = absf(clamped_x - float(p["x_offset"]))
			if dx < (r + float(p["radius"]) + 1.5):
				return "cross_entity_overlap"

	# Check guaranteed passable lateral corridor across all nearby entities at similar Z.
	if category != "helper":
		var blocked: Array[Vector2] = [Vector2(clamped_x - r, clamped_x + r)]
		var z_band: float = maxf(r + 3.2, 4.5)
		for p in _reserved_placements:
			if str(p["category"]) == "helper":
				continue
			if absf(cand_z - float(p["z"])) <= z_band:
				var px: float = float(p["x_offset"])
				var pr: float = float(p["radius"])
				blocked.append(Vector2(px - pr, px + pr))

		var widest_lane: float = _compute_widest_clear_lane(-hw, hw, blocked)
		if widest_lane < min_corridor:
			return "corridor_blocked"

	return ""


func _compute_widest_clear_lane(road_min_x: float, road_max_x: float, blocked: Array[Vector2]) -> float:
	if blocked.is_empty():
		return maxf(road_max_x - road_min_x, 0.0)

	var clipped: Array[Vector2] = []
	for iv in blocked:
		var a: float = clampf(iv.x, road_min_x, road_max_x)
		var b: float = clampf(iv.y, road_min_x, road_max_x)
		if b > a:
			clipped.append(Vector2(a, b))

	if clipped.is_empty():
		return maxf(road_max_x - road_min_x, 0.0)

	clipped.sort_custom(func(a: Vector2, b: Vector2) -> bool:
		return a.x < b.x
	)

	var merged: Array[Vector2] = [clipped[0]]
	for i in range(1, clipped.size()):
		var prev: Vector2 = merged[merged.size() - 1]
		var cur: Vector2 = clipped[i]
		if cur.x <= prev.y:
			merged[merged.size() - 1] = Vector2(prev.x, maxf(prev.y, cur.y))
		else:
			merged.append(cur)

	var best_gap: float = 0.0
	var cursor: float = road_min_x
	for iv in merged:
		best_gap = maxf(best_gap, iv.x - cursor)
		cursor = maxf(cursor, iv.y)
	best_gap = maxf(best_gap, road_max_x - cursor)
	return best_gap


func _classify_kind(kind: String) -> String:
	var low: String = kind.to_lower()
	if low.contains("monster") or low.contains("biter") or low.contains("npc") or low.contains("enemy"):
		return "monster"
	if low.contains("elixir") or low.contains("pickup") or low.contains("geyser") or low.contains("boost") or low.contains("chariot") or low.contains("wheelbarrow"):
		return "helper"
	return "obstacle"


func _get_min_z_spacing(category: String, diff: float) -> float:
	match category:
		"monster":
			return lerpf(7.5, 5.5, diff)
		"helper":
			return 4.0
		_:
			return lerpf(10.5, 6.0, diff)


func _resolve_half_width(z: float, half_width_here: float) -> float:
	if half_width_here > 0.5:
		return half_width_here
	return eval_half_width(z_to_t(z))


func _clamp_x_to_road(x_offset: float, r: float, z: float, half_width_here: float) -> float:
	var hw: float = _resolve_half_width(z, half_width_here)
	var max_x: float = maxf(hw - r * 0.55, 0.0)
	return clampf(x_offset, -max_x, max_x)


func _find_section_index(tc: float) -> int:
	for i in range(_sections.size()):
		var sec: Dictionary = _sections[i]
		if tc >= float(sec["t_start"]) and tc <= float(sec["t_end"]):
			return i
	return _sections.size() - 1


func _interval_hits_safe_zone(z_min: float, z_max: float) -> bool:
	var start_safe_z: float = t_to_z(START_SAFE_T)
	var summit_safe_z: float = t_to_z(SUMMIT_SAFE_T)
	if z_max >= start_safe_z or z_min <= summit_safe_z:
		return true
	for mt in milestone_ts:
		if mt <= 0.02 or mt >= 0.99:
			continue
		var mz: float = t_to_z(mt)
		var ms_min: float = mz - MILESTONE_SAFE_RADIUS_M
		var ms_max: float = mz + MILESTONE_SAFE_RADIUS_M
		if z_min <= ms_max and z_max >= ms_min:
			return true
	return false


func _interval_overlaps_any(z_min: float, z_max: float, intervals: Array[Vector2]) -> bool:
	for iv in intervals:
		if z_min <= iv.y and z_max >= iv.x:
			return true
	return false


func _z_in_any_interval(z: float, intervals: Array[Vector2]) -> bool:
	for iv in intervals:
		if z >= iv.x and z <= iv.y:
			return true
	return false


func _hash_level_id() -> int:
	var h: int = 17
	for i in range(level_id.length()):
		h = (h * 31 + level_id.unicode_at(i)) % 997
	return h
