# BRP ATTACK Integration: Test Plan

Tests for guarantees made by `attack_adaptation_roadmap.md` and the decisions
recorded in `project_attack_roadmap_decisions.md` (Sessions 1–3).

## How to run

Transcript files live in `Tests/`. Each test is a command sequence piped to
the compiled story via `run-test.ps1`:

```powershell
.\Tests\run-test.ps1 Tests\<test-file>.txt
```

Each test file below assumes a story file compiled with the BRP extension and
a minimal combat scenario (see §World setup requirements). Where a test requires
a forced roll, the transcript uses `brp seed [N]` to select a deterministic
d100 outcome.

---

## World setup requirements

All tests require the story file to define a location, the player, and at least
one NPC with the following names and characteristic values. These values are
chosen to produce unambiguous roll outcomes at specific seeds.

| Name   | Role        | STR | CON | SIZ | INT | POW | DEX | APP | HP | Faction  | Brawl% | Sword% | Dodge% |
|--------|-------------|-----|-----|-----|-----|-----|-----|-----|----|----------|--------|--------|--------|
| Player | player      | 12  | 12  | 12  | 12  | 12  | 14  | 10  | 12 | friendly | 25     | 60     | 40     |
| Orc    | NPC (alive) | 14  | 13  | 14  | 8   | 10  | 10  | 6   | 14 | hostile  | 40     | 50     | 20     |
| Goblin | NPC (alive) | 8   | 9   | 8   | 9   | 8   | 16  | 6   | 9  | hostile  | 25     | 30     | 40     |
| Guard  | NPC (alive) | 12  | 12  | 12  | 10  | 10  | 12  | 10  | 12 | friendly | 25     | 55     | 35     |

Required items:
- `iron sword` — 1-handed melee weapon, sword type, 8 HP
- `battle axe` — 2-handed melee weapon, axe type, 10 HP
- `buckler` — 1-handed shield, 6 HP, base AP 3
- `short bow` — missile weapon, bow type, maximum shots 0
- `heavy crossbow` — missile weapon, crossbow type, maximum shots 1, maximum load time 1
- `laser pistol` — missile weapon, firearm type, maximum shots 20, maximum load time -1
- A supply of `arrow` objects and `bolt` objects carried by the player

---

## Part 1 — Core Infrastructure & Turn System

### T1.1 — `combat mode` boolean is gone; `combat status` is the only gate

**Guarantee:** The `combat mode` boolean is removed. Every `if combat mode is
true` site uses `if combat status is not peace`. No two sources of truth exist.

**How to test:** The story file must not define or reference `combat mode is
true` or `combat mode is false`. Compile the story and confirm it compiles
without the `combat mode` property. Attempting to use `combat mode is true` in
any rule should produce a compile-time error.

**Stimulus:** Compilation only. No transcript required.  
**Expected:** Zero compile errors or warnings about an undefined `combat mode`
property in any rule that previously used it.

---

### T1.2 — `enable combat mode` / `disable combat mode` are thin wrappers

**Guarantee:** `enable combat mode` sets `combat status` to `combat`.
`disable combat mode` sets it to `peace`. Neither sets a separate boolean.

**Transcript:** `Tests/t1-2-combat-mode-wrapper.txt`

```
[enter location with Orc]
attack orc
x orc
[should produce Act> prompt after first attack schedules]
```

**Expected:** After `attack orc`:
- Combat status becomes `combat` (visible if `BRP Verbosity` is on or via debug output).
- The prompt changes to `Act>`.

---

### T1.3 — DEX-based initiative; no cumulative accumulation

**Guarantee:** The participants list is sorted by DEX (descending) each round.
The player (DEX 14) acts before Orc (DEX 10). Goblin (DEX 16) acts before the
player.

**Transcript:** `Tests/t1-3-initiative.txt`

```
[location contains Player, Orc, Goblin]
attack orc
[observe round 1 action order in verbosity output]
z
[observe round 2 action order — must be same DEX order, not cumulative]
z
```

**Expected:**
- Round 1 action order: Goblin → Player → Orc.
- Round 2 action order: Goblin → Player → Orc (unchanged; no cumulative drift).
- Orc never acts before Player in any round (DEX 10 < 14).

---

### T1.4 — Death removes person from combatants list

**Guarantee:** When a combatant dies, the `remove dead combatants rule` fires
and removes them from the list of combatants.

**Transcript:** `Tests/t1-4-death-exit.txt`

```
brp seed [seed that gives player a special success]
attack orc
[repeat until Orc dies]
```

**Expected:**
- After Orc's HP reaches 0, Orc is absent from subsequent round prompts.
- If Orc was the last hostile, `combat status` becomes `peace` and prompt
  reverts to `>`.

---

### T1.5 — Fleeing removes person from combatants list

**Guarantee:** A person going during combat is removed from the combatants list.
If the player flees, `combat status` becomes `peace`.

**Transcript:** `Tests/t1-5-flee.txt`

```
[location has an exit north]
attack orc
[while in combat]
go north
[expect removal from combat; prompt changes to > if player fled]
```

**Expected:**
- After `go north`, the player's next prompt is `>` (peace).
- Re-entering the room does not automatically restart combat.

---

### T1.6 — Encounter end: no hostiles remain

**Guarantee:** When no person in the combatants list opposes the player,
`combat status` becomes `peace` and the combatants list is cleared.

**Transcript:** `Tests/t1-6-encounter-end.txt`

```
[room has only Goblin as hostile]
brp seed [seed that kills Goblin in one hit]
attack goblin
```

**Expected:**
- Goblin death triggers the `check encounter end rule`.
- `combat status` becomes `peace`; prompt reverts to `>`.
- No stale combatants list entries remain.

---

### T1.7 — React prompt appears once per incoming attack

**Guarantee:** When an NPC attacks the player, the player sees the `React>`
prompt exactly once per attack, before the dice are rolled for that attack.

**Transcript:** `Tests/t1-7-react-prompt.txt`

```
[room: Player and Orc; Orc has DEX higher than player so acts first]
z
[do nothing — let Orc act]
```

**Expected:** Output includes `React>` once when Orc's attack targets the
player. The player types a stance (`parry`/`dodge`) before dice resolution.
The player knows the attacker's name and weapon, but not the roll result.

---

### T1.8 — Multiple React prompts when multiple NPCs attack in one round

**Guarantee:** If two NPCs both target the player in a single round, two
separate `React>` prompts appear — one for each attack.

**Transcript:** `Tests/t1-8-multi-react.txt`

```
[room: Player, Orc (DEX 10), Goblin (DEX 16); both hostile; player DEX 14]
z
parry
dodge
```

**Expected:**
- Round order: Goblin → Player → Orc.
- First `React>` appears when Goblin attacks. Player types `parry`.
- After player's action slot, second `React>` appears when Orc attacks.
  Player types `dodge`.
- Two distinct defence rolls are made.

---

### T1.9 — Fast actions do not consume a combat round

**Guarantee:** Examining, looking, taking inventory, listening, smelling, and
thinking are fast actions that do not advance VTC or consume the player's
action slot.

**Transcript:** `Tests/t1-9-fast-actions.txt`

```
[BRP Verbosity on; record current game time before]
attack orc
[now in combat; record time]
x orc
[expect no time advance; Act> prompt returned]
i
[expect no time advance; Act> prompt returned]
look
[expect no time advance; Act> prompt returned]
attack orc
[one full round passes; VTC advances exactly 12 seconds]
```

**Expected:**
- `x orc`, `i`, `look` all return `Act>` without advancing VTC.
- A combat action (`attack orc`) advances VTC by exactly 12 seconds at
  round end, not per-action.

---

### T1.10 — VTC increments exactly 12 seconds per round

**Guarantee:** All actions within a combat round take no time individually. At
round end, VTC is incremented by exactly 12 seconds.

**Transcript:** `Tests/t1-10-vtc-timing.txt`

```
brp advance 0 days
[record current time: should be 0:00]
attack orc
[record time after round 1: should be 0:12]
attack orc
[record time after round 2: should be 0:24]
```

**Expected:** Game time advances by exactly 12 seconds per complete combat
round, regardless of how many NPC attacks or React prompts occurred within
that round.

---

## Part 2 — AI System

### T2.1 — `BRP AI Debug` is independent of `BRP Verbosity`

**Guarantee:** Setting `BRP AI Debug` to true prints AI weight traces.
Setting `BRP Verbosity` to false does not suppress AI weight output.

**Transcript:** `Tests/t2-1-ai-debug.txt`

```
brp verbosity off
brp ai debug on
z
[Orc's AI runs; weight trace should appear despite verbosity off]
brp ai debug off
z
[no weight trace]
```

**Expected:**
- With `BRP AI Debug on` and `BRP Verbosity off`: AI weight tables print.
- With `BRP AI Debug off`: no weight tables print.

---

### T2.2 — NPCs always defend; no skip-defence calculation

**Guarantee:** When the player lands a successful attack against an NPC, the
NPC always makes a defence roll. There is no threshold below which the NPC
skips defence.

**Transcript:** `Tests/t2-2-npc-always-defends.txt`

```
brp verbosity on
brp seed [seed that gives player a success or better]
attack orc
```

**Expected:** Output includes a parry or dodge roll result for the Orc
regardless of the attack outcome. No round where the Orc takes damage without
a defence roll being reported.

---

### T2.3 — Stage 1 considers all opposing persons (multi-combatant)

**Guarantee:** In a room with multiple hostile NPCs, the AI's Stage 1 target
selection considers all opposing persons, not just the player.

**Transcript:** `Tests/t2-3-multitarget.txt`

```
[room: Player, Guard (friendly), Orc, Goblin (both hostile)]
brp ai debug on
z
```

**Expected:** AI debug output for Orc shows weight entries for both Player and
Guard (opposing the hostile faction). Guard appears as a candidate target;
Orc does not target itself or Goblin.

---

### T2.4 — Stage 2 prefers the weapon the NPC is most skilled with

**Guarantee:** Given an NPC carrying two weapons, Stage 2 gives higher weight
to the weapon whose weapon-specialty rating is highest.

**Setup note:** Orc carries `iron sword` (sword specialty 50%) and an `axe`
(axe specialty 20%). Expected winner: iron sword.

**Transcript:** `Tests/t2-4-weapon-select.txt`

```
brp ai debug on
z
```

**Expected:** AI debug weight table for Orc weapon selection shows `iron sword`
with higher total weight than `axe`. Orc's chosen weapon is `iron sword`.

---

### T2.5 — At-React NPC chooses parry or dodge based on skill comparison

**Guarantee:** The `BRP defense select rule` picks parry when the NPC's best
parry weapon rating exceeds its Dodge rating, and dodge otherwise.

**Transcript:** `Tests/t2-5-npc-defense-select.txt`

```
[Orc: sword parry rating 50%, dodge 20% → should choose parry]
brp verbosity on
brp seed [seed that makes player hit Orc]
attack orc
```

**Expected:** Orc defends with a parry roll (not dodge). Output says something
equivalent to "Orc parries" or reports a sword-parry roll.

---

## Part 3 — Damage System

### T3.1 — AP subtraction happens inside the pipeline

**Guarantee:** Armor Points are subtracted by the `BRP armor point reduction
rule` inside the `remove general damage rules` rulebook. No other path
subtracts AP.

**How to verify:** Inspect the extension source: the `remove general damage
rules` rulebook must contain a rule that calls `remove AP points of general
damage with reason "armor"`. The `execute an attack by` phrase must not also
subtract AP separately.

**Stimulus:** Code review / compilation check only.

---

### T3.2 — `have X inflict damage on Y` is the exclusive attack damage entry point

**Guarantee:** The hitting action calls `have X inflict damage on Y` for all
combat damage. The `apply (N) points of damage to (T)` phrase is not called
on the attack path.

**Transcript:** `Tests/t3-2-damage-pipeline.txt`

```
brp verbosity on
brp seed [seed that gives player a success; Orc fails to parry]
attack orc with iron sword
```

**Expected:** Damage output includes the inline breakdown format
`[weapon dice] - [AP] (armor) = [net] damage` — confirming pipeline ran.
No raw HP deduction without the pipeline prefix.

---

### T3.3 — `apply` phrase still works for non-combat damage

**Guarantee:** `apply 5 points of damage to orc` reduces Orc's HP by 5 without
triggering the weapon-damage pipeline (no armor, no "armor" label in output).

**Transcript:** `Tests/t3-3-apply-phrase.txt`

```
brp verbosity on
apply 5 damage to orc
```

**Expected:** Orc's HP decreases by 5. No "(armor)" subtraction line printed.
Output is a direct HP reduction, not a pipeline report.

---

### T3.4 — Unarmed / Brawl attacks use `physical damage` type

**Guarantee:** When the player attacks without a weapon (natural weapon / Brawl),
the damage type is `physical damage`. No other type is used by default.

**Transcript:** `Tests/t3-4-brawl-damage-type.txt`

```
brp verbosity on
brp seed [seed for player success with no readied weapon]
[ensure player has no readied melee weapon]
attack orc
```

**Expected:** Verbose output confirms `physical damage` type. No fire or
special damage type reported.

---

### T3.5 — No automatic resistance roll for fire damage

**Guarantee:** When a `fire damage` source is applied, no automatic resistance
roll fires. Only game-specific `before damage rules` can add one.

**How to verify:** Confirm no rule in the extension fires a characteristic roll
for fire damage by default. This is a code review check; no transcript needed.

---

### T3.6 — No major wound threshold

**Guarantee:** No rulebook or rule fires at a "major wound" threshold (e.g.,
half HP). The only HP thresholds are: unconscious at 2 HP, dead at 0 HP.

**Transcript:** `Tests/t3-6-no-major-wound.txt`

```
[Orc starts at 14 HP]
brp verbosity on
apply 7 damage to orc
[Orc now at 7 HP — half; no major wound event should fire]
apply 5 damage to orc
[Orc at 2 HP — unconscious threshold]
apply 2 damage to orc
[Orc at 0 HP — death]
```

**Expected:**
- No special message at 7 HP (half HP).
- "unconscious" / incapacitation message at or below 2 HP.
- Death message at 0 HP.

---

## Part 4 — Weapons System & Combat Display

### T4.1 — `BRP Numbers Boolean` controls stat display on weapon examine

**Transcript:** `Tests/t4-1-numbers-toggle.txt`

```
brp numbers on
x iron sword
[expect stat block: weapon type, specialty, damage dice, hands, HP]
brp numbers off
x iron sword
[expect no stat block — just description]
```

**Expected:** Stats appear when on; absent when off.

---

### T4.2 — Readying a 1-handed weapon with free hands succeeds

**Transcript:** `Tests/t4-2-ready-1h.txt`

```
[player carries iron sword; nothing readied]
ready iron sword
```

**Expected:** `iron sword` becomes readied. Inventory shows `iron sword (readied)`.

---

### T4.3 — Readying a 2-handed weapon when one hand is occupied fails

**Transcript:** `Tests/t4-3-ready-2h-blocked.txt`

```
[player carries iron sword (1H) and battle axe (2H)]
ready iron sword
ready battle axe
```

**Expected:** After `ready iron sword`, `iron sword` is readied (1 hand used).
`ready battle axe` fails: "You cannot ready the battle axe — your hands are
full." (1H already readied + 2H required = 3 hands > 2).

---

### T4.4 — Readying two 1-handed weapons succeeds

**Transcript:** `Tests/t4-4-ready-two-1h.txt`

```
[player carries iron sword and buckler (both 1H)]
ready iron sword
ready buckler
```

**Expected:** Both become readied. Inventory shows both with `(readied)`.

---

### T4.5 — Readying a third item when both hands full fails

**Transcript:** `Tests/t4-5-ready-third-fails.txt`

```
[player carries iron sword, buckler, short bow — all 1H]
ready iron sword
ready buckler
ready short bow
```

**Expected:** `ready short bow` fails: hands are full (2 hands already used).

---

### T4.6 — Natural weapon exists on every person

**Guarantee:** Every person object has a `natural weapon` part (privately named,
printed as "fists"). The player and all NPCs have one.

**How to verify:** Check via `i` — fists do not appear in inventory (privately
named). Confirm via source that `A natural weapon is part of every person`.

---

### T4.7 — Natural weapon is not surfaced in inventory

**Transcript:** `Tests/t4-7-fists-private.txt`

```
[player carries nothing]
i
```

**Expected:** "You are carrying nothing." — fists do not appear in inventory
listing because natural weapons are privately named.

---

### T4.8 — Inventory shows `(readied)` for readied items

**Transcript:** `Tests/t4-8-inventory-readied.txt`

```
ready iron sword
i
```

**Expected:** `iron sword (readied)` appears in inventory.

---

### T4.9 — `wield` grammar works; refuses non-wieldable items

**Transcript:** `Tests/t4-9-wield-guard.txt`

```
wield iron sword
[expect same effect as "ready iron sword"]
wield torch
[expect refusal: "[The torch] cannot be wielded."]
```

**Expected:** Wield works for weapons and shields; refuses other objects.

---

### T4.10 — Block stance requires a readied shield

**Transcript:** `Tests/t4-10-block-requires-shield.txt`

```
[player has no readied shield]
block
[expect: "You have nothing to block with."]
ready buckler
block
[expect: defensive stance changes to block stance]
```

**Expected:** Block stance refused without a readied shield; accepted with one.

---

## Part 5 — Core Attack Action

### T5.1 — `attack [someone]` uses readied melee weapon implicitly

**Transcript:** `Tests/t5-1-implicit-weapon.txt`

```
ready iron sword
brp verbosity on
attack orc
[attack should use iron sword, not fists]
```

**Expected:** Verbose output shows `iron sword` skill (sword specialty 60%)
being rolled, not Brawl 25%.

---

### T5.2 — `attack [someone]` with no readied melee weapon falls back to natural weapon

**Transcript:** `Tests/t5-2-brawl-fallback.txt`

```
[unready all melee weapons]
brp verbosity on
attack orc
```

**Expected:** Verbose output shows Brawl 25% being rolled. Output narration
refers to unarmed attack (fists).

---

### T5.3 — `attack [someone] with [something]` is the explicit override

**Transcript:** `Tests/t5-3-explicit-weapon.txt`

```
ready buckler
brp verbosity on
attack orc with iron sword
```

**Expected:** `iron sword` is used even though buckler is readied. Verbose
output shows sword specialty roll.

---

### T5.4 — Global attack variables set correctly

**Guarantee:** At the start of the hitting action, `global attacker`,
`global defender`, and `global attacker weapon` are set correctly.

**How to verify:** Code review: the first rule in the hitting action must
assign these three variables. For NPC attackers, a separate rule must copy
`npc action weapon of (actor)` into `global attacker weapon` before any other
contact rule reads it.

---

### T5.5 — d100 roll classification: success / special / fumble thresholds

**Guarantee:**
- Roll ≤ skill% / 5 → special
- Roll ≤ skill% → success
- Fumble threshold based on skill level → fumble
- Otherwise → failure

**Transcript:** `Tests/t5-5-roll-classification.txt`

Use a series of `brp seed [N]` values that produce known d100 rolls for a
player with sword specialty 60%:

- Seed that yields roll = 12 → roll ≤ 60/5 = 12 → special success
- Seed that yields roll = 30 → roll ≤ 60 → success
- Seed that yields roll = 70 → roll > 60 → failure (assuming fumble threshold
  not reached)
- Seed that yields roll = 100 → fumble (threshold for 60% skill: roll ≥ 96)

```
brp verbosity on
brp seed [special-seed]
attack orc
brp seed [success-seed]
attack orc
brp seed [failure-seed]
attack orc
brp seed [fumble-seed]
attack orc
```

**Expected:** Each run prints the outcome label matching the classification.

---

### T5.6 — NPC attacker: `global attacker weapon` is set from `npc action weapon`

**Guarantee:** When an NPC attacks, the first rule in the hitting action copies
`npc action weapon of the actor` into `global attacker weapon` before the
contact rules run.

**Transcript:** `Tests/t5-6-npc-weapon-tracking.txt`

```
brp verbosity on
z
[let Orc attack; observe weapon name in verbose attack output]
```

**Expected:** The verbose output names the Orc's weapon (the one selected by
Stage 2 AI) as the attacking weapon. Not `nothing` or an incorrect weapon.

---

### T5.7 — Waiting in combat removes actor from combatants list

**Transcript:** `Tests/t5-7-wait-combat.txt`

```
attack orc
[enter combat]
wait
[player should be removed from combatants list]
```

**Expected:** After `wait`, the player is no longer listed as a combatant.
The round still resolves for remaining combatants. VTC advances by 12 seconds.

---

### T5.8 — Delayed action speed uses `combat sort key`, not flat 10

**Guarantee:** The `Action speed entry` in the Table of Delayed Actions is set
to `combat sort key of the player`, which encodes DEX rank and weapon priority.

**How to verify:** Code review: the `delayed action carry out attacking rule`
must use `combat sort key of the player`, not a literal number, when writing
the speed entry.

---

## Part 6 — Defensive Reactions (Attack / Defence Matrix)

### T6.1 — Special attack vs. Special defence: no damage

**Setup:** Player (sword specialty 60%) attacks Orc (sword parry 50%).
Seed chosen so player rolls a special (≤ 12) and Orc rolls a special (≤ 10).

**Transcript:** `Tests/t6-1-special-special.txt`

```
brp verbosity on
brp seed [seed: player special + orc special parry]
ready iron sword
parry
attack orc
```

**Expected:** No damage dealt. Output confirms special attack was fully
negated by special parry.

---

### T6.2 — Special attack vs. Success defence: attack downgraded; parrying item takes 2 HP

**Setup:** Seed: player rolls special (≤ 12); Orc rolls normal parry success
(≤ 50, > 10).

**Transcript:** `Tests/t6-2-special-success.txt`

```
brp verbosity on
brp seed [seed: player special + orc normal parry]
ready iron sword
attack orc
```

**Expected:**
- Attack outcome reported as downgraded to normal success.
- Damage rolled is normal (not max weapon dice + reroll).
- Armor still subtracts from damage.
- Orc's `iron sword` (or whichever weapon parried) loses 2 HP.
- Output includes something like "-2 HP to [weapon]" or equivalent.

---

### T6.3 — Special attack vs. Failed defence: full special-success damage

**Setup:** Seed: player rolls special (≤ 12); Orc fails defence (> 50 dodge,
> 50 sword parry).

**Transcript:** `Tests/t6-3-special-failure.txt`

```
brp verbosity on
brp seed [seed: player special + orc failed defence]
ready iron sword
attack orc
```

**Expected:**
- Full special-success damage (max weapon dice + reroll).
- Armor subtracts.
- No weapon HP penalty.

---

### T6.4 — Normal attack vs. Special defence: no damage; attacker's weapon takes 1 HP

**Setup:** Seed: player rolls normal success (≤ 60, > 12); Orc rolls special
parry (≤ 10).

**Transcript:** `Tests/t6-4-success-special.txt`

```
brp verbosity on
brp seed [seed: player success + orc special parry]
ready iron sword
attack orc
```

**Expected:**
- No damage to Orc.
- Player's `iron sword` loses 1 HP (a special parry breaks through to the
  attacker's weapon).

---

### T6.5 — Normal attack vs. Normal defence: no damage

**Setup:** Seed: player normal success (≤ 60, > 12); Orc normal parry (≤ 50, > 10).

**Transcript:** `Tests/t6-5-success-success.txt`

```
brp verbosity on
brp seed [seed: player success + orc success parry]
attack orc
```

**Expected:** Attack lands but is fully parried. No damage. No weapon HP
penalty. Output confirms "parried."

---

### T6.6 — Normal attack vs. Failed defence: normal damage with armor subtraction

**Setup:** Seed: player normal success; Orc fails defence.

**Transcript:** `Tests/t6-6-success-failure.txt`

```
brp verbosity on
brp seed [seed: player success + orc failed defence]
attack orc
```

**Expected:** Inline damage report: `[dice roll] - [AP] (armor) = [net]`.
Orc HP decreases by net amount.

---

### T6.7 — Weapon HP at 0: weapon not readied and moved to location

**Guarantee:** When a weapon or shield reaches 0 HP from parry damage, it
becomes not readied and is moved to the current location.

**Transcript:** `Tests/t6-7-weapon-break.txt`

```
[Orc's iron sword has 8 HP; scenario requires repeating special vs success]
[seed sequence that produces several "special attack vs orc normal parry"]
brp seed [A]
attack orc
brp seed [A]
attack orc
brp seed [A]
attack orc
brp seed [A]
attack orc
[after 4 × 2 HP = 8 HP damage, Orc's sword breaks]
```

**Expected:** After the parry that takes the weapon to 0 HP, the game
prints a destruction message. The weapon is no longer in Orc's inventory;
it is at the location. It is no longer readied.

---

### T6.8 — Shield AP degrades proportionally with HP

**Guarantee:** A buckler (base AP 3, max HP 6) at 3 HP should have AP 1 or 2
(proportional rounding). At 0 HP, AP becomes 0 and the shield is destroyed.

**Transcript:** `Tests/t6-8-shield-degrade.txt`

```
[Orc wields iron sword; player uses block stance with buckler]
brp verbosity on
block
brp seed [seed: player rolls success + orc special parry twice → buckler -2 HP each time]
attack orc
[buckler goes from 6 HP → 4 HP; AP should drop from 3 to 2]
brp seed [same]
attack orc
[buckler 4 HP → 2 HP; AP should drop to 1]
```

**Expected:** Each time the buckler takes 2 HP parry damage, its armor point
value decreases proportionally. The verbose or examine output reflects the
reduced AP.

---

### T6.9 — Block stance accepted with shield; refused without one

(Covered by T4.10 above — cross-reference only.)

---

### T6.10 — Dodge vs arrows/thrown: effective Dodge is halved

**Guarantee:** When dodging a missile weapon attack (bow, throw), the
`effective dodge rating` used is Dodge / 2 (Difficult).

**Transcript:** `Tests/t6-10-dodge-missile.txt`

```
[Goblin armed with short bow attacking player; player in dodge stance]
brp verbosity on
dodge
z
```

**Expected:** Verbose output shows the dodge roll made against half the
player's Dodge skill (40% / 2 = 20%), not the full 40%.

---

### T6.11 — Dodge vs firearms: effective Dodge is 0 (impossible to dodge)

**Guarantee:** When dodging a firearm attack, `effective dodge rating` is 0.
The dodge automatically fails; no roll is made.

**Transcript:** `Tests/t6-11-dodge-firearm.txt`

```
[NPC armed with laser pistol; player in dodge stance]
brp verbosity on
dodge
z
```

**Expected:** Verbose output reports dodge rating 0; no dice rolled. The
attack is not dodged (or a message confirms "cannot dodge firearms").

---

### T6.12 — Pre-round stance: React prompt precedes dice resolution

**Guarantee:** The `React>` prompt appears *before* any dice are rolled for
the incoming attack. The player sees the attacker and weapon, not the roll.

**Transcript:** Same as T1.7 — confirmed by the attack description appearing
at the React prompt, and dice appearing only after the player responds.

---

### T6.13 — One defence per attack enforced

**Guarantee:** The single-stance model permits only one defence per attack.
A player cannot both parry and dodge the same attack.

**How to verify:** Code review: `attempts to defend against` resolves to a
single roll based on the declared stance. No second-roll fallback exists.

---

## Part 8 — Reloadable Weapons & Ammunition

### T8.1 — Attacking with an empty crossbow is blocked

**Transcript:** `Tests/t8-1-empty-crossbow.txt`

```
[player carries heavy crossbow with current shots 0]
ready heavy crossbow
attack orc with heavy crossbow
```

**Expected:** "You need to reload the heavy crossbow first." Attack does not
proceed.

---

### T8.2 — Reload costs the entire action slot (no same-round attack)

**Guarantee:** After `reload [weapon]`, `player did something` is true and the
turn counter advances. The player cannot also attack in the same round.

**Transcript:** `Tests/t8-2-reload-full-action.txt`

```
[heavy crossbow current shots 0]
ready heavy crossbow
reload heavy crossbow
attack orc with heavy crossbow
```

**Expected:** After `reload heavy crossbow`, the round ends (action slot
consumed). `attack orc with heavy crossbow` starts the next round.

---

### T8.3 — Reload decrements load time; at 0 it restores shots and consumes ammo

**Transcript:** `Tests/t8-3-reload-ammo-consume.txt`

```
[heavy crossbow: max shots 1, max load time 1, current shots 0]
[player carries 3 bolts]
reload heavy crossbow
i
[expect: current shots = 1; bolt count = 2]
```

**Expected:** After one `reload` turn, `current shots` of the crossbow = 1.
One bolt object is removed from the player's inventory.

---

### T8.4 — Bow (maximum shots 0) can fire without reload

**Transcript:** `Tests/t8-4-bow-unlimited.txt`

```
[player carries short bow; no explicit ammo load needed for max shots 0 bows]
ready short bow
attack orc with short bow
```

**Expected:** Attack proceeds without a "need to reload" message. No ammo check
fires for a weapon with `maximum shots 0`.

---

### T8.5 — Laser (maximum load time −1) cannot be reloaded

**Transcript:** `Tests/t8-5-laser-noreload.txt`

```
ready laser pistol
reload laser pistol
```

**Expected:** "The laser pistol cannot be reloaded."

---

### T8.6 — Firing a missile weapon decrements `current shots`

**Transcript:** `Tests/t8-6-shots-decrement.txt`

```
[heavy crossbow: current shots 1, maximum shots 1]
ready heavy crossbow
brp verbosity on
attack orc with heavy crossbow
[regardless of hit/miss, current shots should drop to 0]
attack orc with heavy crossbow
[expect: "need to reload" message]
```

**Expected:** After firing once, `current shots` is 0. Second attack is
blocked by the out-of-ammo check.

---

### T8.7 — NPC with empty missile weapon considers reloading

**Guarantee:** The `consider reloading` rule in `npc combat intent rules`
fires when the NPC's chosen missile weapon has `current shots <= 0`. The NPC
selects the reload action rather than attempting to fire.

**Transcript:** `Tests/t8-7-npc-reload.txt`

```
[Goblin carries heavy crossbow with current shots 0 and also a short sword]
brp ai debug on
z
```

**Expected:** AI debug output shows Goblin either selecting a reload action or
switching to the short sword. Goblin does not attempt to fire the empty
crossbow.

---

### T8.8 — Dodge vs firearms (missiles) is always 0 — consistent with T6.11

Cross-reference T6.11. Confirm the same `effective dodge rating` phrase
that handles `short bow` (half Dodge) returns 0 for the `laser pistol`
(firearm skill).

---

## Appendix: Test Infrastructure Needs

Several tests above require deterministic roll outcomes. The existing `brp seed [N]`
command covers random seeding. The following **new test commands** may be
needed in the story file to make certain matrix tests reliable:

| Command                          | Purpose                                               |
|----------------------------------|-------------------------------------------------------|
| `brp force attack [outcome]`     | Force next attack roll to produce the named outcome   |
| `brp force defence [outcome]`    | Force next defence roll to produce the named outcome  |
| `brp show status`                | Print current `combat status` and combatants list     |
| `brp show hp [person]`           | Print HP of a named person                            |
| `brp show weapon hp [item]`      | Print current / maximum HP of a weapon or shield      |
| `brp show shots [weapon]`        | Print current shots and maximum shots of a weapon     |
| `brp show time`                  | Print current VTC game time                           |
| `brp ai debug on` / `off`        | Toggle the `BRP AI Debug` truth state                 |
| `brp verbosity on` / `off`       | Toggle `BRP Verbosity`                                |

Some of these (`brp show status`, `brp show hp`) may already exist; audit the
story file before adding duplicates.
