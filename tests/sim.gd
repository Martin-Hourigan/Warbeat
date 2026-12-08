extends SceneTree
## Headless checks: the shop, and fights that end.
## Run: godot --headless --path . --script res://tests/sim.gd

var fails := 0


func check(ok: bool, what: String, got := "") -> void:
	if not ok:
		fails += 1
		print("FAIL: ", what, ("  (got %s)" % got) if got != "" else "")


func _initialize() -> void:
	var run := Run.new(1)
	var g := run.gold
	check(run.buy(0) and run.army.size() == 1 and run.gold < g, "buying a squad", str(run.army))
	check(not run.buy(0), "the same card twice")
	Run.add(run.army, "bow")
	run.swap(0, 1)
	check(run.army[0]["kind"] == "bow", "swapping", str(run.army))
	g = run.gold
	run.sell(0)
	check(run.army.size() == 1 and run.gold == g + 2, "selling a bow", str(run.gold))
	check(not run.enemy.is_empty() and run.enemy[0]["kind"] in Units.KINDS, "an enemy to fight", str(run.enemy))
	# Three of a kind combine into a level 2, two level 2s into a level 3.
	var sq: Array = []
	for k in ["bow", "spear", "bow", "bow"]:
		Run.add(sq, k)
	check(sq.size() == 2 and sq[0] == {"kind": "bow", "level": 2}, "three bows make a level 2, in the first bow's place", str(sq))
	for k in ["bow", "bow", "bow"]:
		Run.add(sq, k)
	check(sq.size() == 2 and sq[0] == {"kind": "bow", "level": 3}, "two level-2 bows make a level 3", str(sq))
	var full: Array = []
	for k in ["bow", "bow", "spear", "spear", "shield"]:
		Run.add(full, k)
	check(Run.fits(full, "bow") and not Run.fits(full, "horse"), "five slots full: only a third of a kind still fits")
	# Fights end, both ways.
	var big := Battle.new([_sq(["shield", "shield", "spear", "bow", "bow"]), _sq(["spear"])], 3)
	check(big.play_out() == 0, "five squads beat one", str(big.winner))
	var small := Battle.new([_sq(["bow"]), _sq(["shield", "horse", "spear"])], 3)
	check(small.play_out() == 1, "one squad loses to three", str(small.winner))
	for i in 5:
		var r := Run.new(i)
		var b := Battle.new([r.wave(4), r.wave(4)], i)
		check(b.play_out() >= 0, "stage-4 armies finish within the time limit", str(b.t))
	# A run ends when the lives are gone.
	for i in Run.LIVES:
		run.result(false)
	check(run.over(), "three losses end the run")
	print("DONE fails=%d" % fails)
	quit()


func _sq(kinds: Array) -> Array:
	var out := []
	for k in kinds:
		out.append({"kind": k, "level": 1})
	return out
