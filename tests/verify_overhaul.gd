extends SceneTree

## M15 Automated Headless Integration Suite for Broken Leg Sisyphus Hill & Afterlife Overhaul.
## Verifies R1 (Terrain & Details), R2 (7-Tier Escalating Biting Hazards),
## R3 (Off-Path Solid Scenery & Sky-Launch Death), and R4 (Osiris Ferry, Ghosts,
## Water-Grab Swarm Respawn & Boat-Completion Respawn).

const MAIN_SCENE_PATH := "res://scenes/main.tscn"

var _failures: Array[String] = []
var _main: Node3D = null


func _initialize() -> void:
	call_deferred("_run_suite")


func _run_suite() -> void:
	print("=== Broken Leg Sisyphus Overhaul Verification (M15) ===")

	var packed := ResourceLoader.load(MAIN_SCENE_PATH) as PackedScene
	if not _check(packed != null, "Failed to load res://scenes/main.tscn"):
		_finish_and_quit()
		return

	_main = packed.instantiate() as Node3D
	if not _check(_main != null, "Failed to instantiate Main scene"):
		_finish_and_quit()
		return

	root.add_child(_main)

	# Wait >= 4 frames so deferred EgyptBackdrop and ArtManager initialization complete.
	await _step_frames(5)

	var hill := _main.get_node_or_null("SisyphusHill") as Node3D
	var player := _main.get_node_or_null("BrokenLegPlayer") as Node3D
	var art_fx_root := _main.get_node_or_null("ArtFxRoot") as Node3D
	var afterlife_crossing := _main.get_node_or_null("AfterlifeCrossing") as Node3D
	var afterlife_overlay := _main.get_node_or_null("AfterlifeOverlay") as CanvasLayer

	if not _check(
		hill != null and player != null and art_fx_root != null and afterlife_crossing != null and afterlife_overlay != null,
		"Main scene missing required core nodes"
	):
		_cleanup_and_quit()
		return

	_verify_r1_hill_and_details(hill)
	await _verify_r2_biting_hazards(hill, player)
	await _verify_r3_offpath_and_sky_launch(hill, player)
	await _verify_r4_afterlife_and_respawns(hill, player, art_fx_root, afterlife_crossing, afterlife_overlay)

	_cleanup_and_quit()


func _verify_r1_hill_and_details(hill: Node3D) -> void:
	print("[R1] Checking HillTerrainData, ArrayMesh, ConcavePolygonShape3D, ShaderMaterial, MultiMesh, Props...")

	var terrain_data: RefCounted = hill.get_terrain_data() if hill.has_method("get_terrain_data") else null
	_check(terrain_data != null, "R1: SisyphusHill.get_terrain_data() returned null")
	if terrain_data == null:
		return

	var summit_height := float(terrain_data.get("summit_height"))
	_check(summit_height >= 60.0, "R1: summit_height %.2f < 60.0" % summit_height)

	var sculpted_root := hill.get_node_or_null("SculptedHillRoot") as Node3D
	_check(sculpted_root != null, "R1: Missing SculptedHillRoot")
	if sculpted_root == null:
		return

	var mesh_inst := sculpted_root.get_node_or_null("HillTerrainMesh") as MeshInstance3D
	_check(mesh_inst != null and mesh_inst.mesh is ArrayMesh, "R1: Missing SculptedHillRoot/HillTerrainMesh ArrayMesh")
	if mesh_inst != null and mesh_inst.mesh is ArrayMesh:
		var arr_mesh := mesh_inst.mesh as ArrayMesh
		var vert_count := 0
		for s in range(arr_mesh.get_surface_count()):
			var arrays := arr_mesh.surface_get_arrays(s)
			if arrays.size() > Mesh.ARRAY_VERTEX and arrays[Mesh.ARRAY_VERTEX] is PackedVector3Array:
				vert_count += (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
		_check(vert_count >= 8000, "R1: Hill ArrayMesh vertex count %d < 8000" % vert_count)

		var has_shader := (mesh_inst.material_override is ShaderMaterial)
		if not has_shader and arr_mesh.get_surface_count() > 0:
			has_shader = arr_mesh.surface_get_material(0) is ShaderMaterial
		_check(has_shader, "R1: HillTerrainMesh missing ShaderMaterial (must survive ArtManager)")

	var terrain_body := sculpted_root.get_node_or_null("HillTerrainBody") as StaticBody3D
	_check(terrain_body != null and (terrain_body.collision_layer & 1) != 0, "R1: Missing Layer-1 HillTerrainBody")
	if terrain_body != null:
		var col_shape_node := terrain_body.get_node_or_null("CollisionShape3D") as CollisionShape3D
		var concave := col_shape_node.shape as ConcavePolygonShape3D if col_shape_node != null else null
		_check(concave != null and concave.backface_collision, "R1: HillTerrainBody must use ConcavePolygonShape3D with backface_collision = true")

	var mm_instances := _find_nodes_by_type(sculpted_root, "MultiMeshInstance3D")
	var total_detail_instances := 0
	var all_aabbs_valid := true
	for node in mm_instances:
		var mmi := node as MultiMeshInstance3D
		if mmi.multimesh != null:
			var count := mmi.multimesh.instance_count
			total_detail_instances += count
			if count > 0 and mmi.custom_aabb.size.length_squared() < 1.0:
				all_aabbs_valid = false
	_check(total_detail_instances > 500, "R1: MultiMesh grass/pebble instances %d <= 500" % total_detail_instances)
	_check(all_aabbs_valid, "R1: One or more MultiMeshInstance3D nodes have zero custom_aabb")

	var procedural_root := hill.get_node_or_null("ProceduralPyramidRoot") as Node3D
	_check(procedural_root != null, "R1: Missing ProceduralPyramidRoot")
	if procedural_root != null:
		var static_bodies := _find_nodes_by_type(procedural_root, "StaticBody3D")
		var prop_count := 0
		for sb_node in static_bodies:
			var sb := sb_node as StaticBody3D
			if sb.name != "SummitPad" and (sb.collision_layer & 1) != 0:
				prop_count += 1
		_check(prop_count >= 1, "R1: Expected Layer-1 StaticBody3D ruin/boulder props under ProceduralPyramidRoot")


func _verify_r2_biting_hazards(hill: Node3D, player: Node3D) -> void:
	print("[R2] Checking 7-tier HazardSpawner, BiteCoordinator latch caps, tugs/knockback, and clean detach...")

	var terrain_data: RefCounted = hill.get_terrain_data()
	var spawner: Node = hill.get_hazard_spawner() if hill.has_method("get_hazard_spawner") else null
	_check(spawner != null, "R2: Missing HazardSpawner")
	if spawner == null:
		return

	var coordinator: Node = spawner.get_coordinator() if spawner.has_method("get_coordinator") else null
	_check(coordinator != null and coordinator.is_in_group("bite_coordinators"), "R2: Missing BiteCoordinator in group 'bite_coordinators'")

	var hazards: Array = spawner.get_spawned_hazards() if spawner.has_method("get_spawned_hazards") else []
	_check(hazards.size() >= 7, "R2: Expected >= 7 spawned hazards, got %d" % hazards.size())
	if coordinator == null or hazards.size() < 7:
		return

	var expected_keywords := {
		1: "crab",
		2: "shrimp",
		3: "mouth",
		4: "face",
		5: "ghost",
		6: "mummy",
		7: "unwrapped",
	}
	var tier_hazards: Dictionary = {}
	var tier_progress_sum: Dictionary = {}
	for t in range(1, 8):
		tier_hazards[t] = []
		tier_progress_sum[t] = 0.0

	for h_var in hazards:
		var h := h_var as Node3D
		if h == null:
			continue
		var t := int(h.get("tier"))
		if t >= 1 and t <= 7:
			(tier_hazards[t] as Array).append(h)
			var prog := float(terrain_data.get_progress_at_z(h.global_position.z))
			tier_progress_sum[t] = float(tier_progress_sum[t]) + prog

	var tier_avg_prog: Dictionary = {}
	for t in range(1, 8):
		var arr: Array = tier_hazards[t]
		_check(arr.size() >= 1, "R2: Missing spawned hazards for tier %d" % t)
		if arr.size() > 0:
			var sample_h: Node = arr[0]
			var h_name := String(sample_h.get("hazard_name")).to_lower()
			var kw := String(expected_keywords[t])
			_check(h_name.contains(kw), "R2: Tier %d hazard_name '%s' expected to contain '%s'" % [t, h_name, kw])
			tier_avg_prog[t] = float(tier_progress_sum[t]) / float(arr.size())

	if tier_avg_prog.size() == 7:
		for t in range(1, 7):
			_check(
				float(tier_avg_prog[t]) < float(tier_avg_prog[t + 1]),
				"R2: Tier %d avg progress (%.3f) should precede Tier %d (%.3f)" % [t, float(tier_avg_prog[t]), t + 1, float(tier_avg_prog[t + 1])]
			)

	var broken_shin := player.get_node_or_null("BrokenShin") as RigidBody3D
	var torso := player.get_node_or_null("Torso") as RigidBody3D
	_check(broken_shin != null and torso != null, "R2: Missing player BrokenShin or Torso")
	if broken_shin == null or torso == null:
		return

	# Pick 5 distinct hazards for cap + bite/tug/detach testing.
	var h_leg_1 := (tier_hazards[1] as Array)[0] as Node3D
	var h_leg_2 := (tier_hazards[3] as Array)[0] as Node3D
	var h_leg_extra := (tier_hazards[4] as Array)[0] as Node3D
	var h_torso_1 := (tier_hazards[7] as Array)[0] as Node3D
	var h_torso_extra := (tier_hazards[6] as Array)[0] as Node3D

	var shin_vel_before := broken_shin.linear_velocity
	var torso_vel_before := torso.linear_velocity

	_check(bool(h_leg_1.simulate_bite_on_body(broken_shin)), "R2: Leg hazard 1 failed to latch BrokenShin")
	_check(bool(h_leg_2.simulate_bite_on_body(broken_shin)), "R2: Leg hazard 2 failed to latch BrokenShin")
	_check(bool(h_torso_1.simulate_bite_on_body(torso)), "R2: Torso hazard 1 failed to latch Torso")

	_check(int(coordinator.get_leg_latch_count()) == 2, "R2: Expected 2 leg latches, got %d" % int(coordinator.get_leg_latch_count()))
	_check(int(coordinator.get_torso_latch_count()) == 1, "R2: Expected 1 torso latch, got %d" % int(coordinator.get_torso_latch_count()))
	_check(int(coordinator.get_active_latch_count()) == 3, "R2: Expected 3 total latches, got %d" % int(coordinator.get_active_latch_count()))

	# Cap enforcement checks.
	_check(not bool(h_leg_extra.simulate_bite_on_body(broken_shin)), "R2: Exceeded max_leg_latches cap (2)")
	_check(not bool(h_torso_extra.simulate_bite_on_body(torso)), "R2: Exceeded max_torso_latches cap (1)")

	await _step_frames(6)
	_check(_are_player_bodies_finite(player), "R2: Player physics became non-finite while bitten/tugged")
	_check(
		(broken_shin.linear_velocity - shin_vel_before).length() > 0.05,
		"R2: Expected measurable knockback/tug velocity change on BrokenShin"
	)
	_check(
		(torso.linear_velocity - torso_vel_before).length() > 0.05,
		"R2: Expected measurable knockback/tug velocity change on Torso"
	)

	# Shake-off detach check on BrokenShin.
	broken_shin.linear_velocity = Vector3(0.0, 0.0, 28.0)
	await _step_frames(2)
	_check(int(coordinator.get_leg_latch_count()) < 2, "R2: Shake-off did not detach leg hazards")

	# Group release_all_hazards() check.
	call_group("bite_coordinators", "release_all_hazards")
	await _step_frames(1)
	_check(int(coordinator.get_active_latch_count()) == 0, "R2: release_all_hazards() left %d active latches" % int(coordinator.get_active_latch_count()))

	coordinator.reset_all_hazards()
	if player.has_method("respawn_to_hill_start"):
		player.respawn_to_hill_start()
	await _step_frames(3)


func _verify_r3_offpath_and_sky_launch(hill: Node3D, player: Node3D) -> void:
	print("[R3] Checking solid EgyptBackdrop/OffPathLandmarks colliders & off-path sky-launch death...")

	var backdrop := hill.get_node_or_null("EgyptBackdrop") as Node3D
	_check(backdrop != null, "R3: Missing SisyphusHill/EgyptBackdrop")
	if backdrop != null:
		var floor_body := backdrop.get_node_or_null("DesertFloor/DesertFloorBody") as StaticBody3D
		_check(
			floor_body != null and (floor_body.collision_layer & 1) != 0 and _has_valid_collision_shape(floor_body),
			"R3: DesertFloor missing active Layer-1 StaticBody3D collider"
		)

		var cacti_checked := 0
		var cacti_clear := true
		var cacti_solid := true
		for child in backdrop.get_children():
			if child.name.begins_with("DesertCactus"):
				cacti_checked += 1
				var sb := child.get_node_or_null("CactusBody") as StaticBody3D
				if sb == null or (sb.collision_layer & 1) == 0 or not _has_valid_collision_shape(sb):
					cacti_solid = false
				var cpos := (child as Node3D).position
				var min_x := 22.0 + clampf((-cpos.z - 5.0) / 160.0, 0.0, 1.0) * 34.0
				if absf(cpos.x) < min_x - 0.01:
					cacti_clear = false
		_check(cacti_checked >= 10, "R3: Expected >= 10 DesertCactus instances, found %d" % cacti_checked)
		_check(cacti_solid, "R3: One or more DesertCactus instances missing Layer-1 CactusBody collider")
		_check(cacti_clear, "R3: One or more DesertCactus instances intrude into mountain footprint")

		var landmarks := backdrop.get_node_or_null("OffPathLandmarks") as Node3D
		_check(landmarks != null, "R3: Missing OffPathLandmarks")
		if landmarks != null:
			var lm_bodies := 0
			var lm_clear := true
			for child in landmarks.get_children():
				if child is StaticBody3D:
					var sb := child as StaticBody3D
					if (sb.collision_layer & 1) != 0 and _has_valid_collision_shape(sb):
						lm_bodies += 1
					if sb.position.z >= -190.0 and sb.position.z <= 12.0:
						var min_x := 22.0 + clampf((-sb.position.z - 5.0) / 160.0, 0.0, 1.0) * 34.0
						if absf(sb.position.x) < min_x - 0.01:
							lm_clear = false
			_check(lm_bodies >= 10, "R3: Expected >= 10 solid OffPathLandmarks StaticBody3D structures, got %d" % lm_bodies)
			_check(lm_clear, "R3: One or more OffPathLandmarks intrude into mountain footprint")

	var path_monitor: Node = hill.get_path_monitor() if hill.has_method("get_path_monitor") else null
	_check(path_monitor != null, "R3: Missing PathBoundaryMonitor")

	var state_flags := {
		"off_path_emitted": false,
		"sky_launch_started": false,
		"sky_launch_completed": false,
	}
	var on_off_path := func(_reason: String, _pos: Vector3) -> void:
		state_flags["off_path_emitted"] = true
	var on_launch_started := func(_reason: String) -> void:
		state_flags["sky_launch_started"] = true
	var on_launch_done := func() -> void:
		state_flags["sky_launch_completed"] = true

	if path_monitor != null and path_monitor.has_signal("off_path_detected"):
		path_monitor.off_path_detected.connect(on_off_path)
	if player.has_signal("death_sky_launch_started"):
		player.death_sky_launch_started.connect(on_launch_started)
	if player.has_signal("sky_launch_completed"):
		player.sky_launch_completed.connect(on_launch_done)

	# Teleport player off the main path (outside x_half_extent=42, above respawn_y_threshold=-12).
	var off_path_xform := Transform3D(Basis.IDENTITY, Vector3(46.0, 2.5, -30.0))
	player.call("_teleport_rig_to", off_path_xform, Vector3.ZERO)

	var max_launch_wait := 30
	for _i in range(max_launch_wait):
		await _step_frames(1)
		if bool(state_flags["sky_launch_started"]):
			break

	_check(bool(state_flags["off_path_emitted"]), "R3: PathBoundaryMonitor.off_path_detected did not fire when leaving main path")
	_check(bool(state_flags["sky_launch_started"]), "R3: BrokenLegPlayer.death_sky_launch_started did not fire")
	_check(int(player.get_player_state()) == 1, "R3: Expected SKY_LAUNCH_DEATH (1), got %d" % int(player.get_player_state()))

	var torso := player.get_node_or_null("Torso") as RigidBody3D
	_check(torso != null and torso.linear_velocity.y > 20.0, "R3: Expected upward sky-launch velocity > 20.0 m/s, got %.2f" % (torso.linear_velocity.y if torso != null else 0.0))
	_check(_are_player_bodies_finite(player), "R3: Player bodies became non-finite on sky-launch")

	# Wait for sky_launch_completed (~2.1s -> ~130-160 physics frames).
	for _i in range(180):
		if bool(state_flags["sky_launch_completed"]):
			break
		await _step_frames(1)

	_check(bool(state_flags["sky_launch_completed"]), "R3: BrokenLegPlayer.sky_launch_completed did not emit within timeout")

	if path_monitor != null and path_monitor.off_path_detected.is_connected(on_off_path):
		path_monitor.off_path_detected.disconnect(on_off_path)
	if player.death_sky_launch_started.is_connected(on_launch_started):
		player.death_sky_launch_started.disconnect(on_launch_started)
	if player.sky_launch_completed.is_connected(on_launch_done):
		player.sky_launch_completed.disconnect(on_launch_done)


func _verify_r4_afterlife_and_respawns(
	hill: Node3D,
	player: Node3D,
	art_fx_root: Node3D,
	afterlife_crossing: Node3D,
	afterlife_overlay: CanvasLayer
) -> void:
	print("[R4] Checking AfterlifeCrossing, Osiris, Ghosts, Overlay, Path A (Water Grab) & Path B (Boat Completion)...")

	await _step_frames(3)

	_check(int(player.get_player_state()) == 2, "R4: Expected AFTERLIFE_FERRY (2), got %d" % int(player.get_player_state()))
	_check(afterlife_crossing.visible and afterlife_crossing.process_mode != Node.PROCESS_MODE_DISABLED, "R4: AfterlifeCrossing not active/visible")
	_check(not hill.visible and hill.process_mode == Node.PROCESS_MODE_DISABLED, "R4: SisyphusHill should be hidden & disabled during Afterlife")
	_check(not art_fx_root.visible, "R4: ArtFxRoot should be hidden during Afterlife")

	_check(afterlife_overlay.visible, "R4: AfterlifeOverlay not visible")
	var banner_text := String(afterlife_overlay.get_death_title_text()) if afterlife_overlay.has_method("get_death_title_text") else ""
	_check(banner_text.contains("YOU'RE DEAD"), "R4: AfterlifeOverlay expected 'YOU'RE DEAD', got '%s'" % banner_text)

	var osiris := afterlife_crossing.get_node_or_null("OsirisFerryman") as Node3D
	var ghosts := afterlife_crossing.get_node_or_null("AfterlifeGhosts") as Node3D
	var boat := afterlife_crossing.get_node_or_null("AfterlifeBoat") as AnimatableBody3D
	_check(osiris != null and osiris.visible, "R4: Missing visible OsirisFerryman")
	_check(ghosts != null and ghosts.has_method("get_ghost_count") and int(ghosts.get_ghost_count()) >= 1, "R4: AfterlifeGhosts did not spawn ghosts")
	_check(boat != null, "R4: Missing AfterlifeBoat")

	var torso := player.get_node_or_null("Torso") as RigidBody3D
	if boat != null and torso != null:
		await _step_frames(10)
		var boat_pos := boat.global_position
		_check(absf(boat_pos.x) < 0.02 and absf(boat_pos.z) < 0.02, "R4: AfterlifeBoat drifted in XZ: %s" % str(boat_pos))
		_check(absf(boat_pos.y - (-450.0)) < 0.25, "R4: AfterlifeBoat unexpected Y: %.3f" % boat_pos.y)
		_check(bool(boat.is_point_over_deck(torso.global_position)), "R4: Player Torso not positioned over AfterlifeBoat deck: %s" % str(torso.global_position))
		_check(torso.global_position.y > -449.1 and torso.global_position.y < -446.5, "R4: Player Torso Y unexpected on deck: %.3f" % torso.global_position.y)

	# --- Path A: Fall into water -> WaterMummySwarm -> WATER_GRABBED -> Respawn to StartPad ---
	print("[R4 - Path A] Testing WaterHazardArea -> WaterMummySwarm -> StartPad respawn...")
	var water_xform := Transform3D(Basis.IDENTITY, Vector3(10.5, -450.35, 0.0))
	player.call("_teleport_rig_to", water_xform, Vector3.ZERO)

	for _i in range(30):
		await _step_frames(1)
		if int(player.get_player_state()) == 3:
			break

	_check(int(player.get_player_state()) == 3, "R4 Path A: Expected WATER_GRABBED (3), got %d" % int(player.get_player_state()))
	var swarm: Node = afterlife_crossing.get_water_swarm() if afterlife_crossing.has_method("get_water_swarm") else null
	var mouth_count := int(swarm.get_spawned_mouth_count()) if (swarm != null and swarm.has_method("get_spawned_mouth_count")) else 0
	_check(mouth_count >= 12, "R4 Path A: Expected >= 12 WaterMummySwarm mouths, got %d" % mouth_count)

	# Wait for swarm drag_duration (~1.8s -> ~115-160 physics frames) and automatic respawn.
	for _i in range(180):
		await _step_frames(1)
		if int(player.get_player_state()) == 0:
			break

	_assert_clean_hill_respawn("R4 Path A", hill, player, art_fx_root, afterlife_crossing, afterlife_overlay)

	# --- Path B: Second death -> Boat crossing completion -> Respawn to StartPad ---
	print("[R4 - Path B] Testing AfterlifeCrossing completion -> StartPad respawn...")
	var launch_done := {"value": false}
	var on_launch_done_b := func() -> void:
		launch_done["value"] = true
	player.sky_launch_completed.connect(on_launch_done_b)

	player.trigger_sky_launch_death("TEST_BOAT_COMPLETION")
	_check(int(player.get_player_state()) == 1, "R4 Path B: Expected SKY_LAUNCH_DEATH (1)")

	for _i in range(180):
		if bool(launch_done["value"]):
			break
		await _step_frames(1)
	if player.sky_launch_completed.is_connected(on_launch_done_b):
		player.sky_launch_completed.disconnect(on_launch_done_b)

	await _step_frames(3)
	_check(int(player.get_player_state()) == 2, "R4 Path B: Expected AFTERLIFE_FERRY (2), got %d" % int(player.get_player_state()))

	# Step through the full boat crossing_duration (12s @ 60Hz = 720 frames, allow up to 840).
	for _i in range(840):
		await _step_frames(1)
		if int(player.get_player_state()) == 0:
			break

	_assert_clean_hill_respawn("R4 Path B", hill, player, art_fx_root, afterlife_crossing, afterlife_overlay)


func _assert_clean_hill_respawn(
	tag: String,
	hill: Node3D,
	player: Node3D,
	art_fx_root: Node3D,
	afterlife_crossing: Node3D,
	afterlife_overlay: CanvasLayer
) -> void:
	_check(int(player.get_player_state()) == 0, "%s: Expected CLIMBING (0) after respawn, got %d" % [tag, int(player.get_player_state())])
	var torso := player.get_node_or_null("Torso") as RigidBody3D
	if torso != null:
		var pos := torso.global_position
		_check(
			pos.is_finite() and absf(pos.x) < 1.5 and absf(pos.z) < 1.5 and pos.y >= 0.4 and pos.y <= 2.2,
			"%s: Torso respawn pos unexpected: %s" % [tag, str(pos)]
		)
		_check(
			torso.linear_velocity.is_finite() and torso.linear_velocity.length() < 1.5,
			"%s: Torso residual velocity too high on respawn: %s" % [tag, str(torso.linear_velocity)]
		)
	_check(not afterlife_crossing.visible and afterlife_crossing.process_mode == Node.PROCESS_MODE_DISABLED, "%s: AfterlifeCrossing not deactivated" % tag)
	_check(not afterlife_overlay.visible, "%s: AfterlifeOverlay still visible after respawn" % tag)
	_check(hill.visible and hill.process_mode == Node.PROCESS_MODE_INHERIT, "%s: SisyphusHill not restored after respawn" % tag)
	_check(art_fx_root.visible, "%s: ArtFxRoot not restored after respawn" % tag)


func _are_player_bodies_finite(player: Node3D) -> bool:
	for bname in ["Torso", "GiantThigh", "BrokenShin", "GiantFoot"]:
		var rb := player.get_node_or_null(bname) as RigidBody3D
		if rb == null:
			return false
		if not rb.global_position.is_finite() or not rb.linear_velocity.is_finite() or not rb.angular_velocity.is_finite():
			return false
	return true


func _has_valid_collision_shape(sb: StaticBody3D) -> bool:
	for child in sb.get_children():
		if child is CollisionShape3D and (child as CollisionShape3D).shape != null:
			return true
	return false


func _find_nodes_by_type(node: Node, type_name: String) -> Array[Node]:
	var out: Array[Node] = []
	for child in node.get_children():
		if child.is_class(type_name):
			out.append(child)
		out.append_array(_find_nodes_by_type(child, type_name))
	return out


func _step_frames(count: int) -> void:
	for _i in range(count):
		await physics_frame


func _check(cond: bool, msg: String) -> bool:
	if not cond:
		_failures.append(msg)
		push_error("VERIFY_FAIL: %s" % msg)
		printerr("VERIFY_FAIL: %s" % msg)
	return cond


func _cleanup_and_quit() -> void:
	if _main != null and is_instance_valid(_main):
		if _main.get_parent() != null:
			_main.get_parent().remove_child(_main)
		_main.queue_free()
		_main = null
	await _step_frames(2)
	_finish_and_quit()


func _finish_and_quit() -> void:
	if _failures.is_empty():
		print("ALL_TESTS_PASSED")
		quit(0)
	else:
		printerr("TESTS_FAILED (%d failures):" % _failures.size())
		for f in _failures:
			printerr("  - %s" % f)
		quit(1)
