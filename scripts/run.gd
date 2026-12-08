class_name Run
extends RefCounted
## One run: gold, lives, the stage, your squads (front first) and the shop.
## All numbers are placeholders.

const START_GOLD := 10
const LIVES := 3
const MAX_SQUADS := 10
const SHOP_SIZE := 4
const REROLL := 1
const WIN_GOLD := 10
const LOSE_GOLD := 8

var gold := START_GOLD
var lives := LIVES
var stage := 1
var army: Array[String] = []  # squad kinds, front first
var shop: Array[String] = []  # "" = bought
var enemy: Array[String] = []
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


func buy(i: int) -> bool:
	if i < 0 or i >= shop.size() or shop[i] == "" or army.size() >= MAX_SQUADS:
		return false
	var cost: int = Units.KINDS[shop[i]]["cost"]
	if gold < cost:
		return false
	gold -= cost
	army.append(shop[i])
	shop[i] = ""
	return true


## Sold back for what it cost, less one.
func sell(i: int) -> void:
	if i < 0 or i >= army.size():
		return
	gold += maxi(0, int(Units.KINDS[army[i]]["cost"]) - 1)
	army.remove_at(i)


func swap(a: int, b: int) -> void:
	var k := army[a]
	army[a] = army[b]
	army[b] = k


func reroll() -> bool:
	if gold < REROLL:
		return false
	gold -= REROLL
	restock()
	return true


## The enemy for a stage: squads bought with a budget that grows each stage,
## lined up shields first, bows last.
func wave(n: int) -> Array[String]:
	var budget := 6 + n * 4
	var out: Array[String] = []
	var kinds := Units.KINDS.keys()
	while out.size() < MAX_SQUADS + n:
		var k: String = kinds[rng.randi() % kinds.size()]
		var cost: int = Units.KINDS[k]["cost"]
		if cost > budget:
			if budget < 3:
				break
			continue
		budget -= cost
		out.append(k)
	out.sort_custom(func(a, b): return Units.ORDER.find(a) < Units.ORDER.find(b))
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
