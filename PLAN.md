# Warbeat (placeholder name) - plan

Martin's brief (2026-12-09): "a patapon style auto battler, an auto battler with
larger armies than the usual auto battler ... you can just make a simple patapon
auto battler simulation to see how well it works". Built without his input, so
everything below is my default until he says otherwise.

## v0.1: the simple simulation (built)
- Side-on, one line of battle, flat black soldiers on a warm sky (the look of
  the genre, not any game's characters).
- Armies are SQUADS of soldiers (6 shields, 6 spears, 8 bows, 3 horses), up to
  10 squads: 20-60+ soldiers a side.
- Soldiers stand three deep and keep their places in their rows; each walks
  until an enemy is in reach, then strikes on the beat (every 2 beats, 0.5 s a
  beat). The drum at the top pulses on the beat.
- Run: 10 gold to start, shop of 4, reroll 1, sell for cost - 1, win +10 gold
  and the next stage, lose +8 gold and a life, 3 lives.
- Enemy: random squads bought with 6 + 4 x stage gold, shields in front, bows
  behind. You see what they bring before you march.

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
