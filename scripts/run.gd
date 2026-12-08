class_name Run
extends RefCounted
## One run: gold, lives, the stage, your squads (front first) and the shop.
## A squad is {kind, level}. Three level-1 squads of a kind combine into a
## level 2; two level 2s into a level 3. All numbers are placeholders.

const START_GOLD := 10
const LIVES := 3
const SLOTS := 5
const SHOP_SIZE := 4
const REROLL := 1
const WIN_GOLD := 10
const LOSE_GOLD := 8
const TOP := 3  # highest level
const NEEDED := {1: 3, 2: 2}  # how many of a level combine into the next
const COPIES := {1: 1, 2: 3, 3: 6}  # level-1 squads that went into a squad

var gold := START_GOLD
var lives := LIVES
var stage := 1
var army: Array = []  # [{kind, level}], front first
var shop: Array[String] = []  # "" = bought
var enemy: Array = []
var rng := RandomNumberGenerator.new()


func _init(seed_value := -1) -> void:
	if seed_value >= 0:
		rng.seed = seed_value
	else:
		rng.randomize()
	restock()
	enemy = wave(stage)


func restock() -> void:
	shop.clear()
	var kinds := Units.KINDS.keys()
	for i in SHOP_SIZE:
		shop.append(kinds[rng.randi() % kinds.size()])


## Whether one more level-1 squad of this kind has somewhere to go: a free
## slot, or it makes three and combines.
static func fits(squads: Array, kind: String) -> bool:
	if squads.size() < SLOTS:
		return true
	return _count(squads, kind, 1) + 1 >= NEEDED[1]


static func _count(squads: Array, kind: String, level: int) -> int:
	var n := 0
	for s in squads:
		if s["kind"] == kind and s["level"] == level:
			n += 1
	return n


## Adds a level-1 squad and combines whatever can combine. The combined squad
## takes the place of the foremost one that went into it.
static func add(squads: Array, kind: String) -> void:
	squads.append({"kind": kind, "level": 1})
	var level := 1
	while level < TOP:
		if _count(squads, kind, level) < NEEDED[level]:
			level += 1
			continue
		var at := -1
		var left: int = NEEDED[level]
		for i in range(squads.size() - 1, -1, -1):
			if left > 0 and squads[i]["kind"] == kind and squads[i]["level"] == level:
				at = i
				squads.remove_at(i)
				left -= 1
		squads.insert(at, {"kind": kind, "level": level + 1})


func buy(i: int) -> bool:
	if i < 0 or i >= shop.size() or shop[i] == "" or not fits(army, shop[i]):
		return false
	var cost: int = Units.KINDS[shop[i]]["cost"]
	if gold < cost:
		return false
	gold -= cost
	add(army, shop[i])
	shop[i] = ""
	return true


## What a squad sells for: what went into it, less one.
func price(i: int) -> int:
	var s: Dictionary = army[i]
	return maxi(0, int(Units.KINDS[s["kind"]]["cost"]) * COPIES[s["level"]] - 1)


func sell(i: int) -> void:
	if i < 0 or i >= army.size():
		return
	gold += price(i)
	army.remove_at(i)


func swap(a: int, b: int) -> void:
	var s: Dictionary = army[a]
	army[a] = army[b]
	army[b] = s


func reroll() -> bool:
	if gold < REROLL:
		return false
	gold -= REROLL
	restock()
	return true


## The enemy for a stage: squads bought the same way with a budget that grows
## each stage, lined up shields first, bows last.
func wave(n: int) -> Array:
	var budget := 6 + n * 4
	var out: Array = []
	var kinds := Units.KINDS.keys()
	for tries in 200:
		var k: String = kinds[rng.randi() % kinds.size()]
		var cost: int = Units.KINDS[k]["cost"]
		if cost > budget or not fits(out, k):
			continue
		budget -= cost
		add(out, k)
	out.sort_custom(func(a, b): return Units.ORDER.find(a["kind"]) < Units.ORDER.find(b["kind"]))
	return out


## After a fight: a win moves on a stage; a loss costs a life. Either way, gold
## and a fresh shop.
func result(won: bool) -> void:
	if won:
		stage += 1
		gold += WIN_GOLD
	else:
		lives -= 1
		gold += LOSE_GOLD
	restock()
	enemy = wave(stage)


func over() -> bool:
	return lives <= 0
