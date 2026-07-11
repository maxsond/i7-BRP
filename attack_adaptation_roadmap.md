# BRP Extension: Kerkerkruip ATTACK Adaptation Roadmap

This document proposes how each major section of *Kerkerkruip ATTACK* (Victor Gijsbers's combat extension for Kerkerkruip) should be adapted into the BRP Inform 7 extension. Each section was analysed independently against the current `extension.i7x` and the BRP SRD 1.0.2.

**Ground rules:**
- BRP mechanics (d100 rolls, skill percentages, AP, DB, hit points, fumbles/specials) are always preserved.
- Player-facing vocabulary and prose stay as close to the Kerkerkruip standard as possible; departures are noted and justified.
- The existing BRP extension code is extended, not replaced, wherever possible.

---

## Part 1: Core Infrastructure & Turn System

### What this section does in Kerkerkruip ATTACK

Lines 1–494 of Kerkerkruip ATTACK establish the foundational infrastructure that the entire combat system runs on. Specifically:

**Prompts and I6 plumbing.** Three text variables (`peaceful prompt`, `action prompt`, `reaction prompt`) govern what the command prompt reads at each phase. An I6-level `meta` flag distinguishes out-of-world actions. The protagonist printing rule is replaced so the player is referred to as "you" rather than "yourself" during combat narration.

**Life and death.** Every person has an integer `health` property; a person is `alive` if health > 0 and `dead` otherwise. Name-printing helpers suppress "(dead)" parenthetical text mid-sentence. Grammar tokens (`body`, `dead`, `alive`) allow the player to refer to corpses.

**Factions.** A `faction` kind (friendly, passive, hostile) governs who fights whom. The `hating` relation between factions drives the `opposing` relation between persons. A `hate rules` rulebook decides whether enemies are present in the current location; its standard rule is optimized for the common case of player vs. hostile.

**Personal combat state.** Every person has a `combat state` property: `at-Inactive`, `at-Act`, or `at-React`. This is a momentary round-level flag, reset after each round.

**Combat status.** A global `combat round state` variable (`combat status`) tracks where the overall round is in its lifecycle: `peace`, `combat`, `player choosing`, `reactions`, `concluding`.

**Turn sequence replacement.** The standard `parse command rule` is replaced by `abide by the combat round rules`, redirecting all Inform turns through the combat round rulebook. A guard rule decrements the turn counter only when the player actually took an action.

**Combat round rules.** The `combat round rules` rulebook drives the round. Sequentially: update combat status, determine main actor by initiative, let main actor choose (player via prompt, NPC via AI rules), collect reactions from at-React persons, run delayed actions from the Table of Delayed Actions, reset everyone to at-Inactive.

**Initiative.** A running numeric `initiative` property on each person is updated each round: a floor rule prevents negative runaway, an accumulation rule adds 2 per round to everyone, a random rule adds 0–2 more. The main actor's initiative is reset to 0 after acting. The `participants list` is built by sorting all alive non-passive persons in reverse initiative order (with a random shuffle to break ties).

**Fast actions.** A `take no time boolean` stops the turn from advancing if the player examined, looked, took inventory, listened, thought, etc. A separate guard fixes the case where going through a room triggers an automatic look. "Vague going" (no direction) and "going nowhere" (blocked exit) are also made fast so failed movement doesn't consume a round.

---

### Proposed BRP Adaptation

#### 1. Prompts

Adopt Kerkerkruip's three-prompt model verbatim. The values are appropriate for BRP and the pattern is well-understood by players.

```
The peaceful prompt is a text variable. The peaceful prompt is ">".
The action prompt is a text variable. The action prompt is "Act>".
The reaction prompt is a text variable. The reaction prompt is "React>".
```

Keep the `meta flag` I6 bridge for out-of-world actions. Keep the `print protagonist internal rule` override so combat narration uses "you/us/our" rather than "yourself".

#### 2. Life and Death

The existing BRP extension already tracks hit points via `current hit points` (number property on person) and a `conscious/unconscious/dead` enumeration. This is richer than Kerkerkruip's single `health` integer and should be preserved as-is.

Map the Kerkerkruip `alive` definition to BRP's existing state:

```
Definition: a person is alive rather than dead if the person is not dead.
```

The name-printing helpers (`say the name of`, `say The name of`, `say the names of`) that suppress the "(dead)" parenthetical should be ported as-is; they are presentation utilities independent of the underlying HP system.

The grammar tokens for `body`, `dead`, `alive`, `corpse` should be ported as-is.

#### 3. Factions

Port the Kerkerkruip faction system with minimal changes. BRP has no faction rules of its own, but the concept of opposed combatants is a natural fit.

```
Faction is a kind of value. The factions are friendly, passive, and hostile.

Hating relates various factions to various factions.
The verb to hate (he hates, they hate, he hated, it is hated, he is hating) implies the hating relation.

Opposing relates a person (called X) to a person (called Y) when the faction of X hates the faction of Y.
The verb to oppose (he opposes, they oppose, he opposed, it is opposed, he is opposing) implies the opposing relation.

Friendly hates hostile. Hostile hates friendly.

A person has a faction. A person is usually passive.
The player is friendly.
```

The `hate rules` rulebook and its standard rule port unchanged. The optimized fast path (player friendly + hostiles present) is worth keeping for performance.

#### 4. Personal Combat State

Port unchanged:

```
Combat state is a kind of value. The combat states are at-Inactive, at-Act, and at-React.

A person has a combat state. The combat state of a person is usually at-Inactive.
```

#### 5. Combat Status

Port the `combat round state` kind and `combat status` global variable unchanged. The existing BRP extension `combat mode` boolean is removed; all existing `if combat mode is true` tests are refactored to `if combat status is not peace`. The `enable/disable combat mode` phrases become thin wrappers around setting `combat status`.

```
A combat round state is a kind of value.
The combat round states are peace, combat, player choosing, reactions, concluding.

The combat status is a combat round state variable. The combat status is peace.
```

#### 6. Turn Sequence Replacement

Port the turn sequence takeover from Kerkerkruip:

```
This is the abide by the combat round rules rule:
    abide by the combat round rules.
The abide by the combat round rules rule is listed instead of the parse command rule
    in the turn sequence rules.
The generate action rule is not listed in the turn sequence rules.

A turn sequence rule when the combat status is combat
    (this is the inactive players don't increment the turn count rule):
    if the player did something is true:
        now the player did something is false;
    otherwise:
        decrement the turn count.
```

Note: The existing `track elapsed game time rule` (for natural healing day tracking) is already listed before `variable advance time rule`. This ordering must be preserved after the turn sequence changes.

#### 7. Main Actor and Participants List

Port the main actor and participants list infrastructure verbatim. The Table of Delayed Actions is ported unchanged (10 blank rows, same column structure).

#### 8. BRP Initiative

This is the most significant mechanical departure from Kerkerkruip.

**Kerkerkruip** uses a running cumulative initiative score (incremented each round, randomized, reset to 0 when you act) that produces a roughly round-robin order with occasional double-turns.

**BRP SRD** uses DEX rank order, with ties broken by weapon type (ranged > long > medium > short/unarmed) and then by skill rating.

The existing BRP extension already has a `sort the combat order by weapon priority` phrase that implements this ordering. The adaptation should replace the Kerkerkruip initiative accumulation with DEX-based ranking that calls the existing BRP sorting logic:

```
To rank participants by initiative:
    now the participants list is the list of alive not passive persons
        enclosed by the location;
    sort the participants list in random order;    [randomize ties first]
    sort the participants list in reverse DEX initiative order.
```

The `reset the initiative of the main actor` rule is **omitted**. In BRP, acting does not reduce your DEX — you go in DEX order every round, and everyone gets one action per round.

#### 9. Fast Actions

Port the full fast-action system unchanged. The `take no time boolean`, `acting fast` adjective, and all fast-action sections (examining, looking, inventory, smelling, listening, thinking) are orthogonal to BRP rules.

#### 10. Combatant Exit Conditions

Three conditions remove a person from the list of combatants:

**Death:**
```
After reporting damage applied (this is the remove dead combatants rule):
    if the damage report target is a person (called P):
        if P is dead:
            if P is listed in the list of combatants:
                remove P from the list of combatants.
```

**Fleeing (going action during combat):**
```
Carry out a person (called P) going during combat
    (this is the fleeing combat rule):
    if P is listed in the list of combatants:
        remove P from the list of combatants;
    if P is the player:
        now the combat status is peace.
```

**Encounter end (no hostiles remain):**
```
Every turn during combat (this is the check encounter end rule):
    if no person in the list of combatants opposes the player:
        now the combat status is peace;
        now the list of combatants is empty.
```

---

### Key Design Decisions

- **DEX replaces running initiative score.** BRP explicitly specifies DEX rank order each round; the round-robin property is inherent (one action per combatant per round). The existing BRP weapon-priority sorting is preserved and reused.
- **`combat mode` boolean removed entirely.** `combat mode is true` when `combat status is not peace`. `enable/disable combat mode` phrases become thin wrappers. No two sources of truth.
- **List of combatants vs. participants list.** `list of combatants` tracks who is in the encounter; `participants list` is a transient per-round working copy.
- **All three exit conditions built in.** Death, fleeing, and encounter-end cleanup are handled by extension rules; game authors do not need to wire these manually.

### BRP Fidelity Notes

- DEX-based initiative is faithful to BRP SRD §5.2.
- One action per combatant per round matches BRP's standard.
- Attack → Defense sequence maps naturally to Act → React.
- HP and death use BRP's existing CON+SIZ/2 formula, which is preserved.

### Open Questions

1. ~~**Combat mode boolean vs. combat status variable.**~~ **RESOLVED:** Remove boolean entirely. Refactor all `if combat mode is true` to `if combat status is not peace`.
2. ~~**Participants list exit conditions.**~~ **RESOLVED:** Death + fleeing + encounter end — all three built in (see §10 above).
3. **AI rules rulebook naming.** Kerkerkruip references `run the AI rules for (person)`; BRP has `npc combat intent rules`. Decide whether to rename or wrap.
4. **Reaction eligibility.** Does `at-React` state need to be set explicitly by attack actions, or does the defense roll itself constitute the "reaction"?
5. **Multiple attackers.** Clarify whether the reaction prompt appears when the player is the target of a pending attack mid-round.
6. **Turn counter and VTC coordination.** Verify that `take no time` suppresses VTC time advancement in all fast-action branches.

---

## Part 2: AI System

### What this section does in Kerkerkruip ATTACK

Kerkerkruip ATTACK's AI system is a three-stage weighted random decision loop. It runs once per NPC per combat turn, structured as follows:

**Stage 1 – Target selection.** A `Table of AI Target Options` is populated with weighted entries for each eligible enemy. Rules adjust weights based on: whether the AI was already pressing that target, whether the target was pressing the AI, whether the target is the player, whether the target is passive, how wounded the target is, how concentrated the target is, how dangerous the target's weapon is, and how hard the target is to hit. The highest-weighted candidate becomes `the chosen target`.

**Stage 2 – Weapon selection.** A `Table of AI Weapon Options` is populated for each weapon carried by the NPC. Weights reflect raw damage output, attack bonus, parry-with bonus, and how hard the weapon is to dodge or parry against. The best-weighted weapon becomes `the chosen weapon`.

**Stage 3 – Action selection.** A `Table of AI Action Options` is populated with candidate actions, each seeded with a base weight. A "chance to win" rulebook (scale roughly 0–10+) is calculated using `melee` and `defence` ratings, then used to modulate action weights.

The **pressing relation** remembers who an NPC was last fighting, giving that target a bonus weight of +3 in Stage 1.

---

### Proposed BRP Adaptation

#### Infrastructure preserved from Kerkerkruip

Keep the three-stage structure and all table-driven weighted-random machinery: `Table of AI Target Options`, `Table of AI Weapon Options`, `Table of AI Action Options`. Keep the pressing relation. Keep the `BRP AI Debug` truth state (see §Debug Verbosity below). Keep the `at-Act / at-React` distinction for action selection rules.

Replace the Kerkerkruip `AI rules` person-based rulebook with a hook into the existing BRP `npc combat intent rules` person-based rulebook.

#### Stage 1 – Target Selection (adapted)

Target selection uses the full multi-combatant model, iterating over all opposing persons in the location. Preserve all Kerkerkruip target-weight rules that do not rely on concentration:

- **Prefer targets you press** (+3): unchanged.
- **Prefer those who press you** (+1): unchanged.
- **Prefer the player** (+1): unchanged.
- **Do not prefer passive targets** (−5): unchanged.
- **Prefer the severely wounded** (+2 / +5): replace `health` and `permanent health` with `current hit points of target` and `maximum hit points of target`.
- **Prefer targets with dangerous weapons**: replace `damage die of item` with a BRP weapon damage estimate from the weapon type tables.
- **Drop** the `prefer concentrated people` rule: BRP has no concentration mechanic.

New BRP target-weight rule:

```
An AI target selection rule for a person (called target)
  (this is the do not prefer well-defended targets rule):
  let best attack be the best attack rating of the running AI;
  let best defence be the best defence rating of target;
  let net be best defence - best attack;
  if net > 0:
    decrease the Weight by net / 10;
```

Where `best attack rating of P` = the highest weapon-specialty rating P has for any weapon currently carried (or Brawl if unarmed), and `best defence rating of P` = the higher of `effective Dodge rating of P` and the highest weapon-specialty rating P has (used for parrying).

#### Stage 2 – Weapon Selection (adapted)

- **Prefer high damage**: look up `maximum of Damage Die entry + Flat Bonus entry` from the weapon type tables.
- **Prefer weapons the NPC is skilled with** (+weight by skill level): `(WS weapon specialty rating of the running AI) / 10`. This is the most important new rule — in BRP, an NPC should prefer the weapon they are best trained in.
- **Prefer readied weapon when near death**: translate directly using `current hit points`.
- **Drop** `prefer low dodgability and passive parry`, `prefer good active parry`, `prefer good attack bonus` (no direct BRP weapon-property equivalents).

#### Stage 3 – Action Selection (adapted)

**At-Act actions considered:** attack the chosen target (base 5). No concentration analog.

**At-React actions considered:** dodge (base 5), parry (base 5). No blocking action separate from parrying. Drop `consider blocking rule`.

**Chance-to-win calculation (BRP replacement):**

```
First chance to win rule (this is the CTW default rule):
  now the chance-to-win is 5.

Chance to win rule (this is the CTW attack skill rule):
  let attack skill be the best attack rating of the running AI;
  increase the chance-to-win by attack skill / 10.

Chance to win rule (this is the CTW target defence rule):
  let defence skill be the best defence rating of the chosen target;
  decrease the chance-to-win by defence skill / 10.
```

NPCs always attempt their defence roll regardless of CTW. There is no "is it worth defending?" skip — the chance-to-win value modulates action weights but never suppresses defence entirely.

**At-React: parry vs. dodge decision (adapted):**

```
An AI action selection rule for an at-React person (called P)
  (this is the BRP defense select rule):
  let dodge rating be the effective Dodge rating of P;
  let parry rating be 0;
  repeat with PW running through things carried by P:
    if PW is a melee weapon (called MW):
      if the melee weapon type of MW is not nil melee weapon:
        let WS be the weapon type specialty of MW;
        let R be the WS weapon specialty rating of P;
        if R > parry rating:
          now parry rating is R;
  if parry rating > dodge rating and parry rating > 0:
    [boost parry weight, suppress dodge weight]
  otherwise if dodge rating > parry rating:
    [boost dodge weight, suppress parry weight].
```

#### Debug Verbosity

```
BRP AI Debug is a truth state that varies. BRP AI Debug is false.
```

AI weight tracing fires when `BRP AI Debug is true`, independently of `BRP Verbosity`. This allows game authors to inspect AI decisions without enabling all verbose combat output.

#### Integration with existing BRP NPC infrastructure

The new AI system sets `npc action target` and `npc action weapon` at the end of Stage 3, so `resolve the combat round` can execute the attack without modification. The AI is added as an early rule in `npc combat intent rules`.

---

### Key Design Decisions

- **Keep the table-based weighted random structure.** It produces varied, defensible behaviour without hard-coded if-else logic, and game authors can plug in new rules simply by adding to the rulebooks.
- **Replace melee/defence integers with skill percentages divided by 10.** BRP skills are percentages (0–100+); Kerkerkruip's chance-to-win scale runs 0–10. Dividing by 10 gives a compatible magnitude.
- **Prefer-skilled-weapons is the most important new weapon selection rule.**
- **Drop concentration, blocking, and readying from all AI rules.**
- **Keep the pressing relation unchanged.** It is a pure memory mechanism with no system dependency.
- **NPCs always defend.** No skip-defence check.
- **Full multi-combatant targeting.** Stage 1 iterates all opposing persons via the faction/hating system.
- **Separate `BRP AI Debug` flag.** Independent of `BRP Verbosity`.

### BRP Fidelity Notes

- Attack vs. parry/dodge as separate percentages is respected.
- No single "defence" stat — `best defence rating of P` aggregates Dodge and best parry-weapon specialty, consistent with how the extension already resolves NPC defense.
- Skill percentages on a 0–100 scale are correctly mapped to the 0–10 CTW scale.
- `effective Dodge rating of P` already applies armor penalties (extension lines 1314–1328).

### Open Questions

1. ~~**Multi-enemy targeting scope.**~~ **RESOLVED:** Full multi-combatant via faction/hating system; Stage 1 iterates all opposing persons in the location.
2. **Best attack rating helper phrase.** Whether it considers only melee weapons, or also missile weapons at appropriate range, needs specifying.
3. **At-React trigger.** If a declared-intent phase is added later, the `at-React` rule preambles will need wiring.
4. ~~**Chance-to-lose calculation.**~~ **RESOLVED:** No skip-defence check. NPCs always attempt their defence roll.
5. ~~**Debug verbosity integration.**~~ **RESOLVED:** Separate `BRP AI Debug` truth state, independent of `BRP Verbosity`.

---

## Part 3: Damage System

### What this section does in Kerkerkruip ATTACK

The Kerkerkruip ATTACK damage system is a multi-stage pipeline:

1. Defines **materials** (iron, silver, radiance, etc.) as a kind of value with a Table of Materials storing heat-behaviour and corrosion-resistance properties.
2. Defines **damage types** (physical, heat, acid, necromantic, divine) as Inform kinds with a `harm` number each.
3. Runs damage through a **six-stage rulebook pipeline**: before damage → add specific damage → remove specific damage → specific damage multiplier → remove general damage → general damage multiplier → inflict.
4. Produces **inline damage comments** of the form `7 + 2 (fire vulnerability) - 1 (resistance) = 8 damage`.
5. Exposes `have X inflict damage on Y` as the canonical entry point.

---

### Proposed BRP Adaptation

#### Damage Types

```
Damage type is a kind.
Physical damage is a damage type.
Fire damage is a damage type.
Special damage is a damage type.
[Special covers acid, poison, magic, electricity — games can add further damage types.]
```

No material kind is needed. Flavor differences between materials can be handled by game-specific `before damage rules`.

#### Rulebook Pipeline

Six rulebooks, same as Kerkerkruip:

```
The before damage rules are a rulebook.
The add specific damage rules are a rulebook.
The remove specific damage rules are a rulebook.
The specific damage multiplier rules are a rulebook.
The remove general damage rules are a rulebook.
The general damage multiplier rules are a rulebook.
The after damage rules are a rulebook.
```

**Key BRP-specific rule added to `remove general damage rules`:**

```
A remove general damage rule (this is the BRP armor point reduction rule):
    let AP be the effective armor points of the victim;
    if AP > 0:
        remove AP points of general damage with reason "armor".
```

This prints inline as `9 - 6 (armor) = 3 damage`.

#### Inflicting Damage

The `have X inflict damage on Y` phrase is ported with one change: `decrease health of the victim by total damage` becomes `decrease the current hit points of the victim by total damage`. The existing `apply (N) points of damage to (T)` phrase is preserved for direct, non-pipeline use.

#### Damage Types and Resistance Rolls

No automatic resistance roll fires for any damage type. Game authors wire their own `before damage rules` if fire, poison, or other types should trigger a resistance check. The extension provides the damage type as a readable variable so rules can branch on it.

---

### Key Design Decisions

- **Materials removed.** Entirely Kerkerkruip-specific, no BRP analog.
- **Damage types reduced to three.** Physical, Fire, Special.
- **AP subtraction is a `remove general damage` rule**, not a pre-subtraction, preserving pipeline composability.
- **Rounding-error tracking retained.** Cost is trivial; prevents subtle bugs when chaining percentage multipliers.
- **`damage-by-hitting` flag retained.** Preserved for rulebook authors to branch on.
- **No automatic resistance rolls for any damage type.** Left entirely to game-specific `before damage rules`.
- **Major wound rulebook not included.** "Major wound" is not defined in the BRP SRD. The SRD defines: unconscious at 2 HP, dead at 0 HP. Game authors who want a major wound hook can add one.
- **`apply` phrase preserved** for non-combat damage.

### BRP Fidelity Notes

- **Damage Bonus** is already applied by weapon damage phrases before the pipeline is called. No change needed.
- **Armor Points** subtracted once per blow via the pipeline rule.
- **Hit Points = (CON + SIZ) / 2** already implemented.
- **Impaling (special success):** existing special-attack-damage phrases double the die roll before the pipeline is invoked.

### Open Questions

1. ~~**Two AP-subtraction paths.**~~ **RESOLVED (Session 1):** The attack path calls only `have X inflict damage on Y`. AP subtraction happens inside the pipeline. The `apply` phrase is preserved for non-combat use.
2. **Damage type for unarmed/Brawl attacks.** Should the extension hard-code physical, or leave it to a default `deal` call the author can override?
3. ~~**Fire damage and resistance rolls.**~~ **RESOLVED:** Left entirely to game-specific `before damage rules`. No automatic roll.
4. ~~**Major wound threshold.**~~ **RESOLVED:** Dropped. Not in the BRP SRD. No major wound rulebook added.
5. **Consciousness threshold.** Ensure the `after damage` rule in the pipeline does not double-fire with the existing `reporting damage applied` activity.
6. **`damage-source` typing.** Keep the Kerkerkruip name for convention, or rename to reflect BRP role?

---

## Part 4: Weapons System & Combat Display

### What this section does in Kerkerkruip ATTACK

Kerkerkruip ATTACK establishes:

1. **Combat display toggle** (`numbers boolean`): controls whether numerical combat stats are printed inline.
2. **After reporting rulebook**: a secondary reporting hook for in-world actions.
3. **New verbs**: declarations covering all verbs used in combat narration.
4. **Person class additions**: `permanent health`, `melee` (flat attack modifier), and `defence` (flat defence modifier).
5. **Weapon kind**: a `weapon` kind with `readied` state, weapon-readying relation, `current weapon of` phrase, and stats: `damage die`, `weapon damage bonus`, `dodge bonus`, `parry-against bonus`, `parry-with bonus`, `weapon attack bonus`.
6. **Natural weapons**: a `natural weapon` sub-kind, automatically part of every person.
7. **Readying/unreadying lifecycle**: auto-readies weapons at play start; manages readied state through actions.
8. **Inherent damage modifier**: per-person flat damage bonus.
9. **Weapon descriptions**: appends combat stat block when examining a weapon.

---

### Proposed BRP Adaptation

The BRP extension already has a mature weapons system. What Kerkerkruip ATTACK contributes that is missing: the `numbers boolean` display toggle, new verbs for combat narration, the `readied` weapon state with lifecycle management, and a natural weapon system.

#### 4.1 — Combat Display Toggle

```
BRP Numbers Boolean is a truth state that varies. BRP Numbers Boolean is true.
```

Three out-of-world actions (`numbers`, `numbers off`, `numbers on`) are preserved. Named `BRP Numbers Boolean` to follow existing `BRP Verbosity` naming convention.

#### 4.2 — After Reporting Rulebook

Preserve the `after reporting rules` rulebook and `after reporting stage rule` exactly as in Kerkerkruip.

#### 4.3 — New Verbs

Preserve verb declarations relevant to BRP combat. Drop Kerkerkruip-specific verbs (`counterattack`, `fool`, `concentrate`, `relax`).

Retained: `lunge`, `miss`, `beat`, `deal`, `hit`, `kill`, `ready`, `attempt`, `fail`, `lose`, `parry`, `strike`, `dodge`, `roll`, `block`, `stand`, `reload`, `use`, `finish`, `start`, `continue`, `remain`.

Dropped: `expose` (stance removed).

#### 4.4 — Readied Weapon State and Handedness

Items carry a `hands required` property (1 or 2). A character may have at most 2 hands worth of readied items simultaneously — meaning up to two one-handed items, or exactly one two-handed item. This covers melee weapons, missile weapons, and shields uniformly.

```
A melee weapon has a number called hands required. The hands required of a melee weapon is usually 1.
A missile weapon has a number called hands required. The hands required of a missile weapon is usually 1.
A shield has a number called hands required. The hands required of a shield is usually 1.

A melee weapon can be readied. A melee weapon is usually not readied.
A missile weapon can be readied. A missile weapon is usually not readied.
A shield can be readied. A shield is usually not readied.
```

Two-handed weapons and shields are given `hands required 2` in their definitions.

Inventory display appends " (readied)" for each readied item.

The `wield` relation covers melee weapons, missile weapons, and shields via a thing-with-guard:

```
Wielding relates one person to one thing.
The verb to wield (he wields, they wield, he wielded, it is wielded, he is wielding) implies the wielding relation.

Check wielding:
    unless the noun is a melee weapon or the noun is a missile weapon or the noun is a shield:
        say "[The noun] cannot be wielded." instead.
```

Check readying enforces the hand limit:

```
Check readying (this is the handedness check rule):
    let hands used be 0;
    repeat with item running through things carried by the actor:
        if item is readied:
            increase hands used by the hands required of item;
    if hands used + the hands required of the noun > 2:
        say "You cannot ready [the noun] — your hands are full." instead.
```

#### 4.5 — Natural Weapons (Unarmed Combat)

The BRP extension already implements unarmed damage via `unarmed damage of (A - a person)` (1d3 + DB) and `special unarmed damage of (A - a person)`. Add a `natural weapon` melee weapon kind (part of every person, privately named) so the readying lifecycle works identically with and without artificial weapons.

```
A natural weapon is a kind of melee weapon.
A natural weapon is part of every person.
A natural weapon is usually privately-named.
The printed name of a natural weapon is usually "fists".
The melee weapon type of a natural weapon is nil melee weapon.
    [Damage handled by existing unarmed damage phrases]

Does the player mean readying a natural weapon: it is very unlikely.
Definition: a melee weapon is artificial if it is not a natural weapon.
```

#### 4.6 — Readying Lifecycle

Preserve Kerkerkruip's lifecycle logic, adapted to BRP's two weapon kinds and the new handedness check. The natural weapon re-readying step integrates into `resolve the combat round`.

#### 4.7 — Readying/Unreadying Actions

```
Readying is an action applying to one carried thing.
Understand "ready [something]" or "wield [something]" or "use [something]" as readying.

Unreadying is an action applying to one carried thing.
Understand "unready [something]" or "unwield [something]" as unreadying.
```

#### 4.8 — Damage Bonus (replaces Inherent Damage Modifier)

The BRP extension already computes `damage bonus of (P - a person)` from the DB table. The Kerkerkruip `inherent damage modifier` is already implemented by the BRP DB system. No new property needed.

#### 4.9 — Weapon Descriptions

```
Last report examining a melee weapon (this is the BRP melee weapon info rule):
    if BRP Numbers Boolean is true:
        [show weapon type, specialty, damage dice, hands, HP from Table of Melee Weapon Types]

Last report examining a missile weapon (this is the BRP missile weapon info rule):
    if BRP Numbers Boolean is true:
        [show weapon type, specialty, damage dice, bonus type, range, hands, HP from Table of Missile Weapon Types]
```

No parry/dodge modifier annotations — BRP does not have weapon-level parry/dodge bonuses.

---

### Key Design Decisions

- **No `weapon` supertype added.** `readied` is added to both existing weapon kinds and to shields separately; the `wield` relation uses a thing-with-guard rather than a shared supertype.
- **Shields included in the `wield` relation.** Block stance requires a readied shield; the wield grammar covers all three wieldable item types (melee weapon, missile weapon, shield).
- **Handedness property governs the readied-item limit.** Up to two hands' worth of readied items simultaneously. Two-handed items cost both hands.
- **`nil melee weapon` type for natural weapons.** Falls through to the existing unarmed damage path.
- **`BRP Numbers Boolean` naming.** Follows `BRP Verbosity` convention; avoids name collision.
- **Damage Bonus is not a per-person override property.** Deterministically derived from STR+SIZ.
- **`weapon attack bonus`, `parry-against bonus`, `parry-with bonus`, `dodge bonus` are not ported.** BRP parry and dodge are determined entirely by the defender's skill percentage.

### BRP Fidelity Notes

- DB applied correctly per weapon category (melee full, missile half or none, unarmed full) matching SRD §5.3.
- Parry is per-wielder skill, not per-weapon modifier.
- Natural weapons use Brawl skill (base 25), matching SRD.

### Open Questions

1. ~~**Single `readied` property vs. two separate ones.**~~ **RESOLVED:** Two separate adjectives (one per kind, plus one for shields) with a unified hand-budget check.
2. ~~**`wield` relation coverage.**~~ **RESOLVED:** Thing-with-guard covering melee weapon, missile weapon, and shield. No weapon supertype added.
3. **Interaction with `current round player weapon`.** Confirm natural weapon is never passed as second noun in `attack X with` grammar.
4. **Combat round integration for natural weapon re-readying.** Must run before `sort the combat order`.
5. ~~**Multiple readied weapons.**~~ **RESOLVED:** Governed by handedness property; up to 2 hands total. Two-handed items cost both hands.
6. **Inventory display disambiguation.** Confirm Inform 7 resolves the correct `after printing the name` rule unambiguously.

---

## Part 5: Core Attack Action

### What this section does in Kerkerkruip ATTACK

Kerkerkruip ATTACK implements combat as a multi-phase, multi-actor round stored in a Table of Delayed Actions. Key structural pieces:

1. **Waiting action**: drops the waiting actor's initiative, letting another character act first.
2. **Hitting action**: real mechanical resolution, called via a stored action. Global variables are set at the start. Flow: check bail-out guards → follow `attack modifier rules` (builds `attack strength` from a biased 1d7+1d4-1 roll plus melee bonus) → `contact rules` (compare `attack strength` to `defence` property) → `dealing attack damage` activity → aftereffects.
3. **Readying / Unreadying**: standard `ready [weapon]` / `unready [weapon]` grammar.
4. **Attacking action**: the player-facing `a [target]` command. Stores a `hitting` action in Table of Delayed Actions at speed 10 and sets the target to `at-React`.

---

### Proposed BRP Adaptation

#### 5a. Global combat-state variables

```
The global attacker is a person that varies.
The global defender is a person that varies.
The global attacker weapon is an object that varies.    [nothing = unarmed]
The attack roll result is a number that varies.         [raw d100 roll, 1-100]
The attack roll rating is a number that varies.         [effective skill% used]
The attack roll outcome is a result that varies.        [special, success, failure, fumble]
The defense was negated is a truth state that varies.
```

`attack strength` is replaced by `attack roll result` + `attack roll outcome`. The BRP "hit" determination is `attack roll result <= attack roll rating`.

#### 5b. The hitting action

**Carry out: attack modifier rulebook (BRP version)**

```
First attack modifier rule (this is the BRP attack roll rule):
    let W be the global attacker weapon;
    let rating be [weapon specialty rating, or Brawl if unarmed];
    now the attack roll rating is rating;
    now the attack roll result is a random number from 1 to 100;
    if attack roll result <= attack roll rating / 5:
        now the attack roll outcome is special;
    otherwise if attack roll result <= attack roll rating:
        now the attack roll outcome is success;
    otherwise if [fumble thresholds]:
        now the attack roll outcome is fumble;
    otherwise:
        now the attack roll outcome is failure;
    if BRP Verbosity is true:
        say "[italic type]Rolling [attack roll result] against [weapon label] [attack roll rating]% -- [run paragraph on]";
```

**Carry out: contact rules (BRP version)**

```
First contact rule (this is the BRP attack outcome rule):
    if attack roll outcome is failure or fumble:
        [report miss/fumble, trigger fumble rules if fumble]
        rule fails;
    [Attack succeeded: defender may react]
    if the global defender attempts to defend against the attack by global attacker
        with the global attacker weapon:
        now the defense was negated is true;
        rule fails;
    [Attack lands]
```

**Carry out: dealing attack damage**

Reuse the existing BRP `execute an attack by` damage logic factored into the activity, calling `special attack damage of W by A` on special success and `attack damage of W by A` on normal success.

**Aftereffects rules**

```
An aftereffects rule when the global defender is dead
    (this is the unready weapons of dead person rule):
    now all readied weapons enclosed by the global defender are not readied.
```

#### 5c. Readying and Unreadying

Almost verbatim from Kerkerkruip, with two BRP changes: remove the natural-weapons fallback (BRP uses Brawl as default unarmed); preserve `wield [weapon]` and `use [weapon]` synonyms.

#### 5d. The attacking action (player-facing)

Two grammar forms are provided:

```
Attacking is an action applying to one visible thing.
Understand "attack [someone]" as attacking.

Attacking it with is an action applying to one visible thing and one carried thing.
Understand "attack [someone] with [something]" as attacking it with.
```

`attack [someone]` implicitly uses the readied melee weapon:

```
Carry out attacking (this is the implicit weapon attacking rule):
    let readied weapon be a random readied melee weapon carried by the player;
    if the readied weapon is not nothing:
        try attacking the noun with the readied weapon;
    otherwise:
        try attacking the noun with the natural weapon of the player.
```

`attack [someone] with [something]` is the explicit override and is the form stored in the Table of Delayed Actions. Both forms:

```
Carry out attacking it with (this is the delayed action carry out attacking rule):
    [enroll combatants in list if not already present]
    now the current round player weapon is the second noun;
    choose a blank row in Table of Delayed Actions;
    now the Action speed entry is the combat sort key of the player;
    now the Action to take entry is the action of the player hitting the noun.
```

#### 5e. Waiting action

```
Carry out an actor waiting when combat mode is true
    (this is the BRP waiting in combat rule):
    remove the actor from the list of combatants.
```

---

### Key Design Decisions

- **No `defence` property.** Replaced by per-person parry/dodge rolls.
- **`attack strength` replaced by `attack roll result` + `attack roll outcome`.** Stores both the raw roll (for display) and the classified outcome (for branching).
- **Delayed action speed** uses `combat sort key of (person)` rather than Kerkerkruip's flat speed 10, so the flush order matches BRP's initiative sequence.
- **`attack [someone]` uses readied weapon implicitly.** The `with [something]` form is the explicit override. No `"a [target]"` Kerkerkruip-style shorthand added.

### BRP Fidelity Notes

- `d100 <= skill%` implemented in the first attack modifier rule.
- Special success damage (`roll <= skill/5`) triggers `special attack damage` which already implements "max weapon dice + roll again."
- Defense sequence (parry OR dodge, not both) already correctly implemented in `attempts to defend against`.
- Damage Bonus for melee already implemented via `damage bonus of (P)`.
- Initiative / DEX ordering already implemented.

### Open Questions

1. ~~**Critical success as a separate result tier.**~~ **RESOLVED (Session 1):** Deferred. Keep existing four-value result kind. Add `critical` tier later if needed.
2. ~~**Partial parry** (weapons absorb damage dice only).~~ **RESOLVED:** SRD downgrade model used (see Part 6). No separate absorption phrase needed.
3. ~~**Multiple attacks per round** for skill >= 100%.~~ **RESOLVED:** Dropped. Not in the BRP SRD (§4.3: one attack per round). Table of Delayed Actions has 10 rows; space available if needed in future.
4. ~~**Reaction window for player.**~~ **RESOLVED (Session 1):** Pre-declared stance model. Player declares parry/dodge/block before the round resolves.
5. ~~**`"a [target]"` shorthand.**~~ **RESOLVED:** No shorthand. `attack [someone]` uses readied weapon implicitly; `attack [someone] with [something]` is the explicit override. Both built into the extension grammar.
6. **NPC weapon tracking.** `global attacker weapon` needs a parallel mechanism for NPC attackers via `npc action weapon`.

---

## Part 6: Defensive Reactions (Parry, Dodge, Block)

### What this section does in Kerkerkruip ATTACK

Kerkerkruip ATTACK provides four defensive reactions during the `at-React` phase: parry, dodge, block (shield required), and expose. All four work by modifying a single shared integer `attack_strength` before the hit-or-miss threshold is checked. A successful defense (total damage = 0) triggers flow conversion between offensive and defensive pools.

---

### Proposed BRP Adaptation

#### Overview of structural change

In BRP, defensive reactions are not modifiers to a shared attack variable. They are independent d100 rolls made after a successful attack roll, each checked against the defender's own skill percentage. The outcome pair is resolved against the Attack and Defence Matrix (SRD §5.8).

The current BRP extension already implements most of this correctly. What is missing or incomplete:

1. Block as a separate player action does not exist.
2. The full Attack/Defence Matrix cross-referencing is not implemented — a successful defence currently always fully negates the attack.
3. The SRD downgrade model for special attacks is not implemented.
4. Shield parry (full absorption, shield takes 2 HP) is not distinguished from weapon parry.
5. Weapon damage to equipment from special-success interactions is not implemented.

Expose is not ported. It has no BRP SRD basis and without flow mechanics there is no mechanical benefit to it.

#### Player input model — pre-round stance declaration

Three defensive stances are offered. The player declares before the round resolves, without knowing what the attacker rolled.

```
The defensive stances are parry stance, dodge stance, block stance, and undefended stance.
```

Actions and grammar:
- `"parry"`, `"p"`, `"pa"` → parry stance
- `"dodge"`, `"do"` → dodge stance
- `"block"` → block stance (requires a readied shield)

Block stance check:

```
Check choosing block stance (this is the block requires shield rule):
    unless the player carries a readied shield:
        say "You have nothing to block with." instead.
```

#### The attack/defence matrix — SRD downgrade model

The SRD (§5.8 Attack and Defence Matrix) defines the outcome of each attack/defence combination. The key rules:

| Attack | Parry / Dodge | Result |
|--------|---------------|--------|
| Special | Special | Fully negated. No damage. |
| Special | Success | **Attack downgraded to normal success.** Normal damage rolled. Parrying weapon or shield −2 HP. Armor still subtracts. |
| Special | Failure | Full special-success damage. Armor subtracts. |
| Success | Special | Fully negated. Attacker's weapon −1 HP. |
| Success | Success | Fully negated. No damage. |
| Success | Failure | Normal damage. Armor subtracts. |

Implement two globals to preserve both rolls for matrix lookup:

```
The current attack result is a result that varies.
The current defence result is a result that varies.
```

Resolution logic:

```
To resolve the attack/defence matrix:
    if the current attack result is special:
        if the current defence result is special:
            [no damage; say defender parried]
            stop;
        if the current defence result is success:
            [attack downgraded: roll normal damage, not special-success dice]
            now the attack roll outcome is success;
            apply weapon HP damage to parrying weapon or shield: 2 points;
            [proceed to normal damage resolution];
            stop;
        [defence failure: full special-success damage; proceed]
    if the current attack result is success:
        if the current defence result is special or the current defence result is success:
            [no damage]
            if the current defence result is special:
                apply weapon HP damage to attacker's weapon: 1 point;
            stop;
        [defence failure: normal damage; proceed]
```

The critical design point: when a special attack is partially parried (defence = success), the attack is downgraded and **normal damage dice are rolled**, not the special-success formula. This is the SRD's definition of "partially parried or dodged."

#### Weapon and shield HP damage

Per SRD §5.6 and §5.8:
- **Special defence against a normal attack** (Success/Special row): attacker's weapon takes 1 HP.
- **Special attack against a normal defence** (Special/Success row): parrying weapon or shield takes 2 HP.

Add `current hit points` and `maximum hit points` properties to melee weapons and shields, initialized from their weapon type table entries (the "Hit Points" column already exists in the SRD weapon tables).

When a weapon or shield reaches 0 HP from parry damage, it is broken:

```
An aftereffects rule (this is the weapon destruction rule):
    if the parrying weapon is not nothing:
        if the current hit points of the parrying weapon <= 0:
            say "[The parrying weapon] [is] destroyed!";
            now the parrying weapon is not readied;
            move the parrying weapon to the location of the global defender.
```

For shields: as HP decreases, reduce armor points proportionally (per SRD §5.11: "reduce its hit points and armor points to represent the damage it has taken and its inability to protect as efficiently").

```
To update shield armor for (S - a shield):
    let max HP be the maximum hit points of S;
    let cur HP be the current hit points of S;
    let base AP be the base armor points of S;
    now the armor points of S is (base AP * cur HP) / max HP.
```

#### "d might mean dodge" hint

Preserve exactly as in Kerkerkruip.

---

### Key Design Decisions

- **Pre-round stance declaration preserved.** BRP allows post-attack-roll declaration, but that is not practical in text IF without adding a mid-attack interrupt prompt.
- **Block is a distinct stance, not a synonym for parry.** SRD: shield uses Shield skill (separate specialty from Melee Weapon), so a distinct player command preserves the meaningful difference.
- **Expose is not ported.** No BRP SRD basis. Without flow mechanics there is no mechanical incentive.
- **SRD downgrade model for partial parry.** When a special attack is parried with a normal success, the attack is downgraded to a normal success. Normal damage dice are rolled; armor still subtracts. No weapon-dice-absorption layer.
- **Weapon/shield HP tracking required.** The existing TODO is resolved in the same implementation pass as the matrix.
- **Broken weapons drop to location.** At 0 HP, a weapon or shield is removed from the character's readied items and moved to the current location.
- **Shield armor degrades proportionally.** As shield HP decreases, its armor point value decreases proportionally.

### BRP Fidelity Notes

- SRD §5.6: Parry is a separate d100 roll against weapon skill% — preserved.
- SRD §5.7: Dodge is a separate d100 roll against Dodge skill% — preserved.
- SRD §5.11: Shield parry uses Shield skill%, not Melee Weapon skill% — distinguished by block stance.
- SRD §5.8 Attack and Defence Matrix: fully implemented by the downgrade model.
- SRD §5.6, weapon HP: "Weapons and shields occasionally take damage from being used to parry" — handled.
- SRD §5.6, only one defence per attack: enforced by the single-stance model.

### Open Questions

1. ~~**Should partial absorption use rolled weapon dice rather than the maximum?**~~ **RESOLVED:** SRD downgrade model used instead. The attack is downgraded to a normal success; normal damage dice rolled. No absorption phrase.
2. **Weapon and shield HP initialization.** Add HP as a property on `melee weapon` kind (initialized from table), or use a separate lookup table?
3. ~~**What happens to a weapon or shield that reaches 0 HP?**~~ **RESOLVED:** Breaks and drops to location. Shield armor points reduce proportionally as HP decreases.
4. ~~**Should the player be told the attack result before choosing their defence?**~~ **RESOLVED (Session 1):** Pre-declared stance model. No mid-attack interrupt.
5. ~~**Expose and counterattack.**~~ **RESOLVED:** Expose is not ported.
6. **"d might mean dodge" hint scope.** Gate on `using basic combat is true` or on being listed in the combatants list?

---

## Part 7: Special Mechanics (Concentration, Flow, Tension)

**NOT PORTED.**

Concentration, flow, and tension are Kerkerkruip-specific drama management mechanics with no basis in the BRP SRD. They are omitted from the BRP adaptation.

- **Concentration** (building a bonus over multiple uninterrupted turns) has no BRP SRD analog.
- **Flow** (offensive/defensive momentum pools) has no BRP SRD analog.
- **Tension** (global drama counter giving attack bonuses when no damage lands) has no BRP SRD analog.

Game authors who want any of these mechanics can implement them as game-specific rules layered on top of the BRP extension's attack/defence rulebooks. The extension's `attack modifier rules` and `before damage rules` hooks are available for this purpose.

---

## Part 8: Reloadable Weapons & Kerkerkruip Additions (Faculties, Misc)

### What this section does in Kerkerkruip ATTACK

**Reloadable Weapons:** Adds shot-tracking properties to all weapons, inventory display showing ammo remaining, an out-of-ammo check blocking attacking, a multi-round `reload` action counting down load time across successive rounds, and AI rules penalizing weapon selection based on the time cost ratio of a shoot-reload cycle.

**Faculties:** A three-attribute supplementary system (body, mind, spirit) layered on top of Kerkerkruip's own combat engine. Direct mechanical effects: body score gives a probabilistic defence bonus; mind score increases chance of remaining concentrated; spirit score probabilistically increases initiative; minimum of the three adds to critical-hit chance.

**Miscellaneous:** Guard rules (cannot wear/read/snort items not in inventory), question-prompt hook, delayed-action table cleanup, killing rule.

---

### Proposed BRP Adaptation

#### Reloadable Weapons and Physical Ammunition

Ammunition is modeled as physical carriable objects, not as a counter on the weapon.

```
Ammunition is a kind of thing. Ammunition is usually plural-named.
An arrow is a kind of ammunition.
A bullet is a kind of ammunition.
An energy cell is a kind of ammunition.
```

Each missile weapon has an ammo type that identifies which ammunition kind it uses, plus capacity and load-time properties:

```
A missile weapon has a number called the maximum shots.   [0 = unlimited; bows, slings]
A missile weapon has a number called the current shots.   [shots currently loaded]
A missile weapon has a number called the maximum load time. [-1 = unreloadable]
A missile weapon has a number called the current load time.
```

The `current shots` counter tracks how many rounds are currently loaded. Firing decrements it. Reloading consumes carried ammunition objects and increments `current shots` up to `maximum shots`.

Proposed defaults:

| Weapon type      | Maximum shots | Maximum load time |
|------------------|---------------|-------------------|
| heavy crossbow   | 1             | 1                 |
| light crossbow   | 1             | 1                 |
| pistol           | 6             | 1                 |
| rifle            | 6             | 1                 |
| laser pistol     | 20            | -1                |
| laser rifle      | 20            | -1                |
| long bow         | 0             | 0                 |
| sling / thrown   | 0             | 0                 |

**Out-of-ammo check:**

```
Check attacking it with a missile weapon
    (this is the out of ammo check rule):
    if maximum shots of the second noun > 0:
        if current shots of the second noun <= 0:
            say "You need to reload [the second noun] first." instead.
    otherwise if [weapon requires carried ammo]:
        unless the player carries an appropriate ammunition for the second noun:
            say "You have no ammunition for [the second noun]." instead.
```

**Reload action:**

Reloading consumes the character's entire combat-round action slot (the player cannot also attack in the same round). The reload action decrements `current load time`; when it reaches 0, carried ammunition objects are removed from inventory and `current shots` is restored.

```
Reloading is an action applying to one carried thing.
Understand "reload [something]" as reloading.

Check reloading a missile weapon:
    if the maximum load time of the noun is -1:
        say "[The noun] cannot be reloaded." instead;
    if the current shots of the noun >= the maximum shots of the noun:
        say "[The noun] is already fully loaded." instead.

Carry out reloading a missile weapon:
    decrease the current load time of the noun by 1;
    if current load time of the noun <= 0:
        [consume carried ammo objects; restore current shots]
        now the current shots of the noun is the maximum shots of the noun;
        now the current load time of the noun is the maximum load time of the noun;
    now the player did something is true.
```

**AI weapon-selection penalty for reload time:**

Port the Kerkerkruip formula, applied to `missile weapon` within `npc combat intent rules`.

#### Dodge Difficulty Against Missiles

Per SRD §5.7:

```
To decide on the effective dodge rating of (P - a person) against (W - a missile weapon):
    if W uses Firearm skill or W uses Energy Weapon skill:
        decide on 0;    [impossible to dodge]
    if W uses Missile Weapon skill or W uses Throw skill:
        decide on the Dodge rating of P / 2.    [Difficult]
```

This rule applies in the `at-React` defence resolution when the attacker used a missile weapon.

#### Faculties vs. BRP Characteristics

**Not ported.** Faculties (body, mind, spirit) are Kerkerkruip-specific. BRP already has seven characteristics (STR, CON, SIZ, INT, POW, DEX, APP) that serve the same narrative and mechanical roles. No parallel attribute layer is added.

Faculty-adjacent testing phrases (`test the physical endurance of`, etc.) are also not added — these originated from the faculty system and are no longer needed.

#### Miscellaneous

- **Wearing restriction guard rule:** Port as a small quality-of-life addition:

```
First check wearing (this is the cannot wear uncarried items rule):
    unless the player encloses the noun:
        say "You will have to pick [the noun] up first." instead.
```

- **Question prompts:** Kerkerkruip-specific UI infrastructure. Nothing to port.
- **Dead NPC removal from combat order list:** Handled by the `remove dead combatants rule` in Part 1 §10.

---

### Key Design Decisions

- **Physical ammunition objects.** Ammunition is a kind of thing; arrows and bullets are sub-kinds. Weapons consume physical ammo objects when reloaded.
- **`current shots` counter retained** alongside physical ammo. The counter tracks loaded capacity; reloading both restores the counter and removes ammo objects from inventory.
- **Maximum shots of 0 means unlimited.** Bows, slings, and thrown weapons need no special handling.
- **Maximum load time of -1 means unreloadable.** Laser weapons follow this.
- **Reloading costs the full action slot.** Matches crossbow SRD footnote (fired every other round). No attack possible in the same round as a reload.
- **Missile dodge implemented now** per SRD §5.7: Difficult for arrows/thrown (half Dodge), impossible for firearms.
- **Faculty system is not ported.** BRP characteristics serve the same roles.
- **Multiple shots per round (skill ≥ 100%) not implemented.** Not in the BRP SRD (§4.3: one attack per round).

### BRP Fidelity Notes

- **Crossbow reload time:** `maximum shots: 1`, `maximum load time: 1` exactly models SRD footnote (one full combat round to reload, fired every other round).
- **Firearms capacity:** `maximum shots` defaults match SRD footnotes (pistols and rifles hold 6 shots; laser weapons hold 20).
- **No damage bonus on firearms:** Already correct in the BRP extension (`no weapon bonus`).
- **Missile weapons cannot parry:** The BRP extension correctly restricts parrying to melee weapons. No change needed.
- **Action order (missile before melee):** Already implemented via `weapon priority` and `combat sort key`. Faithful to SRD §5.4.
- **Special success (critical) is 1/5 of skill%:** Already implemented.
- **Dodge vs. firearms impossible, vs. arrows Difficult:** Implemented per SRD §5.7.

### Open Questions

1. ~~**Reload action and combat round timing.**~~ **RESOLVED:** Reloading consumes the character's entire action slot. Player cannot attack in the same round.
2. ~~**Dodge difficulty against missiles.**~~ **RESOLVED:** Implemented now, per SRD §5.7. Difficult for arrows/thrown, impossible for firearms.
3. **NPC reload in combat.** Add a `consider reloading` rule to `npc combat intent rules` for when the chosen missile weapon is waiting to be reloaded.
4. **Multiple shots per round.** No multi-shot mechanic; Table of Delayed Actions has space if needed in future.
5. ~~**Characteristic roll phrases for dramatic tests.**~~ **RESOLVED:** Dropped. These originated from the Kerkerkruip faculty system, which is not ported.
6. ~~**Ammo as a physical object.**~~ **RESOLVED:** Physical ammo objects (arrow, bullet, energy cell kinds). Weapons consume ammo objects on reload; `current shots` counter tracks loaded capacity.

---

*End of roadmap. All open questions answered. Ready for implementation.*
