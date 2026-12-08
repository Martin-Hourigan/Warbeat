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
	run.army.append("bow")
	run.swap(0, 1)
	check(run.army[0] == "bow", "swapping", str(run.army))
	g = run.gold
	run.sell(0)
	check(run.army.size() == 1 and run.gold == g + 2, "selling a bow", str(run.gold))
	check(not run.enemy.is_empty() and run.enemy[0] in Units.KINDS, "an enemy to fight", str(run.enemy))
	# Fights end, both ways.
	var big := Battle.new([["shield", "shield", "spear", "bow", "bow"], ["spear"]], 3)
	check(big.play_out() == 0, "five squads beat one", str(big.winner))
	var small := Battle.new([["bow"], ["shield", "horse", "spear"]], 3)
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
