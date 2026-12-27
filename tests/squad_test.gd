extends SceneTree

const Duel = preload("res://combat/duel.gd")
const SQUADS := {
	"district/duel": 2,
	"clear_skies/duel": 3,
	"industrial_waterfront/waterfront": 5,
	"terminal/terminal": 7,
}
var failed := false


func _initialize() -> void:
	run.call_deferred()


func check(ok: bool, detail: String) -> void:
	if not ok:
		push_error(detail)
		failed = true


func run() -> void:
	for arena: String in SQUADS:
		var path := "res://arenas/%s.tscn" % arena
		if not ResourceLoader.exists(path):
			print("Not installed: ", arena)
			continue
		if change_scene_to_file(path) != OK:
			quit(1)
			return
		await scene_changed
		await physics_frame
		await physics_frame
		var duel := current_scene as Duel
		check(duel.drones.size() == SQUADS[arena] and duel.pads.size() == SQUADS[arena], arena)
		duel.set_physics_process(false)
		duel.craft.set_physics_process(false)
		var space := duel.get_world_3d().direct_space_state
		for enemy in duel.drones:
			var start := enemy.cell(enemy.position)
			var goal := enemy.cell(duel.craft.position)
			check(not enemy.grid.get_id_path(start, goal).is_empty(), arena + " route from " + enemy.name)
			var query := PhysicsShapeQueryParameters3D.new()
			query.shape = enemy.hit_shape.shape
			query.transform = enemy.hit_shape.global_transform
			query.collision_mask = 3
			query.exclude = [enemy.get_rid()]
			check(space.intersect_shape(query).is_empty(), arena + " spawn " + enemy.name)
		# Fire down the clear lane at spawn. Damage must come from the swept ray.
		duel.state = Duel.State.ACTIVE
		duel.drone.position = duel.craft.position + Vector3(0, 1.65, -12)
		var previous_kick := 0.0
		var forward := duel.drone.position.direction_to(duel.craft.position)
		for count in range(1, 21):
			var previous_velocity := duel.craft.velocity
			duel.launch_bolt()
			duel.step_bolts(.3)
			if count < 20:
				var kick := duel.craft.velocity - previous_velocity
				check(kick.length() > previous_kick, arena + " stronger push as shields fall")
				check(kick.normalized().dot(forward) > .9999, arena + " beam direction")
				previous_kick = kick.length()
			else:
				check(duel.craft.velocity.is_zero_approx(), arena + " stop at defeat")
			check(duel.shields == 100 - count * 5, arena + " hit %d" % count)
			check((duel.state == Duel.State.LOST) == (count == 20), "Defeat on hit 20")
		duel.restart()
		duel.craft.set_physics_process(false)
		for pad in duel.pads:
			for i in 9:
				# Probe the center and the inner ring where the chevrons sit.
				var direction := Vector3.RIGHT.rotated(Vector3.UP, (i + .5) * TAU / 8)
				var point := pad.position + direction * (pad.radius - 1 if i else 0.0)
				var ray := PhysicsRayQueryParameters3D.create(point + Vector3.UP * 5, point + Vector3.DOWN, 1)
				ray.hit_from_inside = true
				var hit := space.intersect_ray(ray)
				check(not hit.is_empty() and absf(hit.position.y - point.y) < .1, arena + " surface " + str(point))
			check(pad.remaining == 0, "Independent pickup")
			duel.damage_player(50)
			duel.craft.position = pad.position + Vector3.UP * 2.4
			duel.state = Duel.State.ACTIVE
			duel._physics_process(1.0 / 60)
			check(duel.shields == 100 and duel.last_pad == pad and pad.remaining > 0, arena + " recharge " + pad.name)
		for pad in duel.pads:
			check(pad.remaining > 0, "All pads cooling")
		duel.launch_bolt()
		for enemy in duel.drones:
			check(duel.state == Duel.State.ACTIVE, "Round active until final kill")
			duel.damage_drone(enemy, enemy.max_shield)
		check(duel.state == Duel.State.WON and duel.bolts.is_empty(), "Clear squad and projectiles")
		duel.restart()
		for pad in duel.pads:
			check(not pad.occupied and pad.remaining == 0, "Pad reset")
		for enemy in duel.drones:
			check(enemy.visible and enemy.shield == enemy.max_shield and enemy.cooldown == enemy.fire_interval, "Drone reset")
		check(duel.last_pad == null and duel.effects.get_child_count() == 0, "Clear effects and recharge notice")
		print(arena, " checked ", duel.drones.size(), " drones and ", duel.pads.size(), " pads")
	quit(int(failed))
