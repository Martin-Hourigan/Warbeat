# Warbeat (placeholder name) - plan

Martin's brief (2026-12-09): "a patapon style auto battler, an auto battler with
larger armies than the usual auto battler ... you can just make a simple patapon
auto battler simulation to see how well it works". Built without his input, so
everything below is my default until he says otherwise.

## v0.1: the simple simulation (built)
- Side-on, one line of battle, flat black soldiers on a warm sky (the look of
  the genre, not any game's characters).
- Armies are SQUADS of soldiers (6 shields, 6 spears, 8 bows, 3 horses), up to
  10 squads: 20-60+ soldiers a side. (v0.2b: 5 slots with levels.)
- Soldiers stand three deep and keep their places in their rows; each walks
  until an enemy is in reach, then strikes on the beat (every 2 beats, 0.5 s a
  beat). The drum at the top pulses on the beat.
- Run: 10 gold to start, shop of 4, reroll 1, sell for cost - 1, win +10 gold
  and the next stage, lose +8 gold and a life, 3 lives.
- Enemy: random squads bought with 6 + 4 x stage gold, shields in front, bows
  behind. You see what they bring before you march.

## v0.2 (Martin, 2026-12-09)
"crisp up the shapes ... make the spears look like spears and the arrows look
like arrows, don't be scared for making them thinner, really look at the patapon
proportions ... let the friendlies walk past their allies, slow down the ranged
attacks speed to go every other beat"
- No soft edges (no antialiasing): round bodies on thin legs, thin arms, long
  thin spears with leaf heads, arrows with heads and feathers.
- Soldiers walk past their own side.
- Spears and arrows all go up together on every other beat.
- My defaults: shields carry a sword; three rows stand only 3 px apart so
  every foot is on the ground line; eyes kept smaller than the genre's.

## v0.2b (Martin, 2026-12-09): slots, combining, vector look
"I want it all as vector graphics as we can get it ... we'll leave them as the
light balls for now ... let's start with 5 slots to fill with units, and each
base unit will have an amount of units that they have by standard ... if you
upgrade a unit ... they both do more damage and have more units ... once you
get 3 of a kind, that will combine ... 2 level 2s ... combines to a level 3"
- Smooth edges on every shape, nothing pixelated. (v0.3: the phone ignored
  multisampling, so every shape now draws its own soft edge, one screen pixel
  wide.)
- 5 slots. Buying a third level-1 of a kind combines the three into a level 2
  (in the foremost one's slot); two level 2s combine into a level 3. With all
  5 slots full you can still buy the third of a kind, as it combines.
- My defaults: level 2 = 2x the soldiers, 1.5x damage; level 3 = 3x the
  soldiers, 2.25x damage. A squad sells for what went into it, less one.
  The enemy is built the same way (5 slots, combining).
- Later (Martin): how long fights last; what the soldiers look like instead of
  balls.

## My defaults to check
- 4 kinds of squad and all their numbers (units.gd).
- Squad sizes, the 10-squad cap, the gold numbers, 3 lives.
- Shields halve spears and arrows; horses hit x3 after 60 px of running.
- No merging / levelling squads, no items, no sound yet.
- Placeholder name.

## Open questions for Martin
- How big should armies get (100s?), and is a squad the thing you buy?
- Do squads level up (buy the same kind to grow it)?
- Any player input during the fight (drum commands), or fully automatic?
