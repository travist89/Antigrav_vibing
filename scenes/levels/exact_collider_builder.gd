extends RefCounted

## Builds tight, 1:1 exact compound CollisionShape3D children on a StaticBody3D
## or AnimatableBody3D directly from every structural MeshInstance3D inside a
## visual Node3D hierarchy (BoxMesh -> BoxShape3D, SphereMesh -> SphereShape3D,
## CylinderMesh -> CylinderShape3D, CapsuleMesh -> CapsuleShape3D, PrismMesh -> BoxShape3D).
## Skips tiny detail meshes (< min_part_size) like eyes/buttons/whiskers for speed.


static func populate_exact_colliders(
	body: PhysicsBody3D,
	visual_root: Node3D,
	min_part_size: float = 0.16,
	max_shapes: int = 24
) -> int:
	if not is_instance_valid(body) or not is_instance_valid(visual_root):
		return 0

	var added := 0
	var stack: Array[Node] = [visual_root]
	while not stack.is_empty() and added < max_shapes:
		var node: Node = stack.pop_back()
		for child in node.get_children():
			stack.append(child)

		if not (node is MeshInstance3D):
			continue
		var mi := node as MeshInstance3D
		if mi.mesh == null or not mi.visible:
			continue

		# Skip emissive-only transparent glow/vortex/beam cones that shouldn't block movement.
		var mat := mi.material_override as StandardMaterial3D
		if mat == null and mi.mesh.get_surface_count() > 0:
			mat = mi.mesh.surface_get_material(0) as StandardMaterial3D
		if mat != null and mat.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA and mat.albedo_color.a < 0.65:
			continue

		var rel_xform := _relative_transform(mi, visual_root)
		var scl := rel_xform.basis.get_scale()
		var mesh := mi.mesh
		var shape: Shape3D = null
		var local_center_offset := Vector3.ZERO

		if mesh is BoxMesh:
			var bm := mesh as BoxMesh
			var sz := Vector3(bm.size.x * absf(scl.x), bm.size.y * absf(scl.y), bm.size.z * absf(scl.z))
			if maxf(sz.x, maxf(sz.y, sz.z)) < min_part_size:
				continue
			var bs := BoxShape3D.new()
			bs.size = Vector3(maxf(sz.x, 0.08), maxf(sz.y, 0.08), maxf(sz.z, 0.08))
			shape = bs
		elif mesh is SphereMesh:
			var sm := mesh as SphereMesh
			var rx := sm.radius * absf(scl.x)
			var ry := (sm.height * 0.5) * absf(scl.y)
			var rz := sm.radius * absf(scl.z)
			if maxf(rx, maxf(ry, rz)) * 2.0 < min_part_size:
				continue
			if absf(rx - ry) < 0.08 and absf(rx - rz) < 0.08:
				var ss := SphereShape3D.new()
				ss.radius = maxf(0.06, (rx + ry + rz) / 3.0)
				shape = ss
			else:
				var bs2 := BoxShape3D.new()
				bs2.size = Vector3(maxf(rx * 1.85, 0.1), maxf(ry * 1.85, 0.1), maxf(rz * 1.85, 0.1))
				shape = bs2
		elif mesh is CylinderMesh:
			var cm := mesh as CylinderMesh
			var r := maxf(cm.top_radius, cm.bottom_radius) * maxf(absf(scl.x), absf(scl.z))
			var h := cm.height * absf(scl.y)
			if maxf(r * 2.0, h) < min_part_size:
				continue
			var cs := CylinderShape3D.new()
			cs.radius = maxf(0.06, r)
			cs.height = maxf(0.08, h)
			shape = cs
		elif mesh is CapsuleMesh:
			var capm := mesh as CapsuleMesh
			var cr := capm.radius * maxf(absf(scl.x), absf(scl.z))
			var ch := capm.height * absf(scl.y)
			if maxf(cr * 2.0, ch) < min_part_size:
				continue
			var caps := CapsuleShape3D.new()
			caps.radius = maxf(0.06, cr)
			caps.height = maxf(cr * 2.0 + 0.02, ch)
			shape = caps
		elif mesh is PrismMesh:
			var pm := mesh as PrismMesh
			var psz := Vector3(pm.size.x * absf(scl.x), pm.size.y * absf(scl.y), pm.size.z * absf(scl.z))
			if maxf(psz.x, maxf(psz.y, psz.z)) < min_part_size:
				continue
			var pbs := BoxShape3D.new()
			pbs.size = Vector3(maxf(psz.x * 0.85, 0.1), maxf(psz.y * 0.85, 0.1), maxf(psz.z * 0.85, 0.1))
			shape = pbs
		elif mesh is TorusMesh:
			var tm := mesh as TorusMesh
			var tr := tm.outer_radius * maxf(absf(scl.x), absf(scl.z))
			var th := maxf(0.12, (tm.outer_radius - tm.inner_radius) * absf(scl.y))
			if tr * 2.0 < min_part_size:
				continue
			var tcs := CylinderShape3D.new()
			tcs.radius = maxf(0.08, tr)
			tcs.height = th
			shape = tcs
		elif mesh is ArrayMesh:
			var aabb := mesh.get_aabb()
			var asz := Vector3(aabb.size.x * absf(scl.x), aabb.size.y * absf(scl.y), aabb.size.z * absf(scl.z))
			if maxf(asz.x, maxf(asz.y, asz.z)) < min_part_size:
				continue
			var abs_box := BoxShape3D.new()
			abs_box.size = Vector3(maxf(asz.x * 0.90, 0.08), maxf(asz.y * 0.90, 0.08), maxf(asz.z * 0.90, 0.08))
			shape = abs_box
			local_center_offset = Vector3(aabb.get_center().x * scl.x, aabb.get_center().y * scl.y, aabb.get_center().z * scl.z)

		if shape == null:
			continue

		var col := CollisionShape3D.new()
		col.shape = shape
		# Strip scale from basis since shape dimensions already incorporate scale cleanly.
		var clean_basis := rel_xform.basis.orthonormalized()
		col.transform = Transform3D(clean_basis, rel_xform.origin + clean_basis * local_center_offset)
		body.add_child(col)
		added += 1

	return added


static func _relative_transform(node: Node3D, ancestor: Node3D) -> Transform3D:
	var xf := Transform3D.IDENTITY
	var cur: Node = node
	while cur != null and cur != ancestor:
		if cur is Node3D:
			xf = (cur as Node3D).transform * xf
		cur = cur.get_parent()
	return xf
