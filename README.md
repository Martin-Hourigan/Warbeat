# Warbeat (working title)

A side-on marching-army auto battler for the phone (landscape). Godot 4.5.

CAMP: 5 slots. Buy squads from the shop (three of a kind combine into a level 2, two level 2s into a level 3) (REROLL for a new shop), tap two of your squads to swap them (the front is on the right), tap one and SELL. MARCH: the two armies walk at each other and fight by themselves, everyone striking on the drum's beat. Win: next stage. Lose: a life. Three lives.

Squads: SHIELDS (tough, take half from spears and arrows), SPEARS (thrown), BOWS (long range), HORSES (fast, a charge hits three times as hard).

Tests: `godot --headless --path . --script res://tests/sim.gd`.
Build: `build_apk.bat`. Release: `python tools/release.py 0.2 "what changed"`.
Dev (after `--`): `--march`, `--army=shield,spear,bow`, `--stage=N`, `--seed=N`, `--speed=N`.
Screenshots (before `--`): `--shot path.png@seconds`.
All numbers are placeholders (scripts/units.gd, scripts/run.gd).
