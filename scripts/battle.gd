class_name Battle
extends RefCounted
## The fight, side-on along one line. Side 0 marches right, side 1 left. Every
## soldier walks until the nearest enemy is in reach, then strikes on the beat
## (every few beats, by kind; spears and arrows all together, every other
## beat). Soldiers walk past their own side. Spears and arrows fly in an arc
## and hit whoever is standing where they land.

const BEAT := 0.5  # seconds
const WIDTH := 640.0
const COL := 9.0  # gap between ranks in a squad
const SQUAD_GAP := 8.0
const ROWS := 3  # soldiers stand three deep
const VOLLEY := 2  # spears and arrows are thrown every this many beats

var units: Array = []
var shots: Array = []
var t := 0.0
var beat_t := 0.0
var beats := 0
var winner := -1
var rng := RandomNumberGenerator.new()


func _init(armies: Array, seed_value := -1) -> void:
	if seed_value >= 0:
		rng.seed = seed_value
	else:
		rng.randomize()
	for side in 2:
		var dir := 1.0 if side == 0 else -1.0
		var x := 230.0 if side == 0 else WIDTH - 230.0
		for squad: Dictionary in armies[side]:
			var kind: String = squad["kind"]
			var k: Dictionary = Units.KINDS[kind]
			var n: int = k["size"] * Units.LEVEL_SIZE[squad["level"]]
			for j in n:
				units.append({
					"side": side, "kind": kind, "dir": dir, "mul": Units.LEVEL_DMG[squad["level"]],
					"x": x - dir * float(j / ROWS) * COL + rng.randf_range(-1.5, 1.5),
					"row": float(j % ROWS) + rng.randf_range(-0.3, 0.3),
					"hp": float(k["hp"]), "cd": 1 + j % int(k["every"]),
					"reach": float(k["range"]) + rng.randf_range(0.0, 6.0),
					"walk": rng.randf() * 4.0, "moving": false, "run": 0.0,
					"flash": 0.0, "dead": -1.0, "struck": 99.0,
				})
			x -= dir * (ceilf(float(n) / ROWS) * COL + SQUAD_GAP)


func alive(side: int) -> int:
	var n := 0
	for u in units:
		if u["side"] == side and u["hp"] > 0.0:
			n += 1
	return n


func step(dt: float) -> void:
	t += dt
	for u in units:
		u["flash"] = maxf(0.0, u["flash"] - dt)
		u["struck"] += dt
		if u["hp"] <= 0.0:
			u["dead"] += dt
	_fly(dt)
	if winner >= 0:
		return
	var lines := [[], []]
	for u in units:
		if u["hp"] > 0.0:
			lines[u["side"]].append(u)
	if lines[0].is_empty() or lines[1].is_empty():
		winner = 1 if lines[0].is_empty() else 0
		return
	# The foremost soldier of each side.
	var front := [-INF, INF]
	for u in lines[0]:
		front[0] = maxf(front[0], u["x"])
	for u in lines[1]:
		front[1] = minf(front[1], u["x"])
	beat_t += dt
	var on_beat := beat_t >= BEAT
	if on_beat:
		beat_t -= BEAT
		beats += 1
	for side in 2:
		for u in lines[side]:
			var gap: float = (front[1 - side] - u["x"]) * u["dir"]
			_act(u, Units.KINDS[u["kind"]], gap, dt, on_beat, lines[1 - side])


func _act(u: Dictionary, k: Dictionary, gap: float, dt: float, on_beat: bool, foes: Array) -> void:
	u["moving"] = gap > u["reach"]
	if u["moving"]:
		var d := minf(float(k["speed"]) * dt, gap - u["reach"])
		u["x"] += u["dir"] * d
		u["run"] += d
		u["walk"] += dt
	if on_beat:
		u["cd"] -= 1
		# Spears and arrows go up together, on every other beat.
		var ready: bool = beats % VOLLEY == 0 if k["shot"] != "" else u["cd"] <= 0
		if ready and gap <= float(k["range"]) + 6.0:
			var target := _pick(u, foes, float(k["range"]) + 6.0)
			if not target.is_empty():
				_strike(u, k, target)
				u["cd"] = k["every"]


## One of the few nearest enemies within reach.
func _pick(u: Dictionary, foes: Array, reach: float) -> Dictionary:
	var near := []
	for f in foes:
		var d: float = (f["x"] - u["x"]) * u["dir"]
		if d >= -4.0 and d <= reach:
			near.append([d, f])
	if near.is_empty():
		return {}
	near.sort_custom(func(a, b): return a[0] < b[0])
	return near[rng.randi() % mini(4, near.size())][1]


func _strike(u: Dictionary, k: Dictionary, target: Dictionary) -> void:
	u["struck"] = 0.0
	var dmg: float = k["dmg"] * u["mul"]
	if k["shot"] == "":
		if k.has("charge") and u["run"] > 60.0:
			dmg *= k["charge"]
		u["run"] = 0.0
		hurt(target, dmg)
		return
	var dist: float = absf(target["x"] - u["x"])
	shots.append({"kind": k["shot"], "side": u["side"], "x0": u["x"], "x1": target["x"],
		"row": target["row"], "t": 0.0, "dur": 0.45 + dist / 300.0, "h": 10.0 + dist * 0.35, "dmg": dmg})


func hurt(f: Dictionary, dmg: float) -> void:
	if f["hp"] <= 0.0:
		return
	f["hp"] -= dmg
	f["flash"] = 0.15
	if f["hp"] <= 0.0:
		f["dead"] = 0.0


func _fly(dt: float) -> void:
	for s in shots.duplicate():
		s["t"] += dt
		if s["t"] < s["dur"]:
			continue
		shots.erase(s)
		var best := {}
		var bd := 10.0
		for f in units:
			if f["side"] != s["side"] and f["hp"] > 0.0:
				var d: float = absf(f["x"] - s["x1"]) + absf(f["row"] - s["row"]) * 2.0
				if d < bd:
					bd = d
					best = f
		if not best.is_empty():
			var dmg: float = s["dmg"]
			if Units.KINDS[best["kind"]].has("block"):
				dmg *= 1.0 - float(Units.KINDS[best["kind"]]["block"])
			hurt(best, dmg)


## Runs the fight to its end (or the time limit) without drawing; for tests.
func play_out(limit := 600.0) -> int:
	while winner < 0 and t < limit:
		step(1.0 / 30.0)
	return winner
