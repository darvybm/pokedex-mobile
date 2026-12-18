# Battle AI: mechanics, testing and results

This report covers how the battle AI (`lib/domain/battle/battle_ai.dart`) was taught the game's
mechanics in three groups of work, how each step was tested, and what the measurements show. For
how the AI decides a turn, see [The AI](../README.md#the-ai) in the README.

## Why the AI needs its own model of the mechanics

Pokémon Showdown runs the real battle, and it tells the AI which options are legal and how much
damage each move does right now. It does not say what happens next. To compare options, the AI
plays each pair of choices (its own and the foe's) out on its own model of a turn, and then
projects the rest of the battle. Any mechanic missing from that model is invisible to the AI.
For example, if the model doesn't know about Rough Skin, a contact move into it looks free.

## Finding what was missing

Before writing code, a script listed every move, ability and item in Generation 9 whose effect
the model did not cover. It found 386 moves, 190 abilities and 122 items. Each gap was ranked by
how often it appears in 9,000 Generation 9 random-battle sets, so the work started with what
shows up most in real teams.

## What the AI models now

| Group | Mechanics |
|---|---|
| 1 | Secondary effects of moves (stat drops, self boosts, flinch, confusion); Knock Off; Choice items, Encore and Taunt; Intimidate and the abilities that block or reverse it; Regenerator and Natural Cure; weather set on entry; Sitrus, Lum and Chesto Berries, White Herb, Weakness Policy, Toxic Orb and Flame Orb; Hyper Beam's recharge turn; Future Sight; Contrary, Simple, Clear Body, Defiant and Competitive |
| 2 | Contact damage (Rough Skin, Iron Barbs, Rocky Helmet) and contact status (Static, Flame Body, Poison Point, Effect Spore, Poison Touch, Toxic Chain); Gooey; multi-hit moves against Focus Sash, Sturdy and Substitute; per-move critical-hit chance; Unaware, Moxie, Beast Boost, Speed Boost, Justified, Stamina, Weak Armor; speed ties in the projection |
| 3 | Wish, Pain Split, Yawn, Ghost-type Curse, Trick and Switcheroo; weather moves and their effect on damage and defenses, with a five-turn count (eight with the matching rock); Outrage and similar moves; High Jump Kick's crash damage; two-turn moves, including Fly and Dig dodging hits on the charging turn |

After group 3, the projection learned priority. Until then, the duels it plays out went by Speed
alone, so a slow Pokémon with Aqua Jet or Sucker Punch counted as always moving last. Each side
now uses its strongest priority move when that move finishes the foe, or when the foe would
otherwise knock it out before it could move.

A code review then found three more gaps, now fixed:

- Reflect, Light Screen, Aurora Veil and Tailwind never ran out in the model. They now last
  their real number of turns: five for screens (eight with Light Clay) and four for Tailwind.
- Mirror Armor ignored stat drops; it now sends them back to the Pokémon that caused them.
- Priority moves kept their damage when the weather ended mid-projection.

## How it is tested

**Benchmark.** `test/battle/ai_benchmark_test.dart` plays the AI on the real Showdown engine
(through Node.js) against two baseline players:

- a **random** player, which picks any legal option;
- a **greedy** player, which always uses its strongest move and switches in its hardest hitter.

Teams are drawn at random from a pool, and each pairing is played twice with the teams swapped,
so no result comes from having the better team. A run plays 90 pairings per opponent: 360
battles. The test fails unless the AI:

- wins at least **95%** against the random player and **65%** against the greedy one;
- wastes fewer than **2%** of its moves (for example, on a target that is immune);
- switches right after switching on fewer than **3%** of its turns;
- never makes a choice the engine rejects.

**Unit tests.** `test/domain/battle_ai_mechanics_test.dart` builds small positions by hand and
checks the AI's choice in each, for example:

- a faster Fake Out beats a slightly stronger move when it stops a knockout;
- the AI avoids a contact move when Rough Skin or a Rocky Helmet would knock its own Pokémon out;
- it prefers a multi-hit move against a Focus Sash;
- it uses Pain Split when low and Curse against a foe it can't hurt;
- against a faster foe, it sends in the Pokémon whose priority move can finish it.

`test/battle/stall_loop_test.dart` replays a known loop, Spikes against Defog, on the real engine
and fails if it repeats for more than three turns.

## Results

![Wins against the greedy player](images/ai-win-rate.svg)

Against the random player the AI wins 98–100% in every version. Against the greedy player it
moved from 82% to 86%. The confidence intervals overlap, so no single step
is a proven gain on its own. What the runs do show is that the AI kept its strength while
learning far more of the game, and that no change made it worse.

![Back-to-back switches](images/ai-back-to-back.svg)

Switching twice in a row gives the foe a free turn, so the benchmark keeps it under 3%. The
rate dropped from 3.0% to 2.3% in group 1. It rose slightly afterwards because weather became
something worth switching for.

| Version | Wins vs random | Wins vs greedy | Back-to-back switches | Turns per battle vs greedy |
|---|---|---|---|---|
| Before (stall fix) | 99% | 84% (152/180) | 3.0% | — |
| Group 1 | 99% | 82% (147/180) | 2.3% | — |
| Group 2 | 99% (178/180) | 84% (152/180) | 2.5% | 18.6 |
| Group 3 | 98% (177/180) | 85% (153/180) | 2.6% | 18.7 |
| Priority in the projection | 100% (180/180) | 86% (155/180) | 2.4% | 18.5 |

## What the tests caught

Two problems showed up only because the benchmark and the loop test ran after each group:

- **A knockout put off indefinitely.** Once the model charged Rough Skin and Rocky Helmet damage
  for this turn's hit, the Spikes-against-Defog loop came back. The projection of later turns
  still treated the same knockout as free, so delaying it always looked better. The fix: the
  engine reports, for every pair of Pokémon, how much HP the attacker loses with its best hit
  (recoil, Life Orb, contact damage), and the projection charges it on every hit. The model now
  values a cost the same way in the current turn and in the projection.
- **Weather that never ended.** After weather started to change damage, the AI switched more. One
  game showed why: it was switching to play around a sandstorm that ended two turns later. The
  weather now runs out after five turns, as it does in the game.

Priority had a cost too. The AI now leans on Sucker Punch more often, and Sucker Punch fails
when the foe doesn't attack: 20 of its 8,106 decisions in the last run were a Sucker Punch that
failed. That is within the 2% limit for wasted moves.

The default sample also had to grow. At 120 battles, the back-to-back rate swung around the 3%
limit from noise alone, so the benchmark now plays 360 battles by default.

## Still not modeled

These mechanics remain from the original list:

- Counter, Mirror Coat, Destiny Bond, Perish Song and Baton Pass;
- trapping moves and Salt Cure;
- terrain set on entry and Booster Energy;
- Multiscale.

They are rarer than the ones covered so far.

## Running the tests

```bash
cd tool/showdown && npm install && npm test   # engine tests (once: npm install)
cd ../..
flutter test test/domain/battle_ai_mechanics_test.dart test/battle/stall_loop_test.dart
flutter test test/battle/ai_benchmark_test.dart            # 360 battles, about 3 minutes
BATTLE_BENCH=30 flutter test test/battle/ai_benchmark_test.dart   # quicker, noisier
```
