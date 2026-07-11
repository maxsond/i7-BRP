Version 1 of BRP Chapter 8 ATTACK Implementation by Daniel Maxson begins here.

Include BRP Chapter 5 Combat by Daniel Maxson.

Chapter 8 - ATTACK Implementation

[ This chapter implements the Kerkerkruip ATTACK-derived combat loop adapted to BRP rules.
  It is structured in the same numbered parts as the attack_adaptation_roadmap.md document. ]

Section 1 - Factions

[ Factions govern who fights whom. Friendly hates Hostile; passive persons are bystanders. ]
Faction is a kind of value. The factions are friendly, passive, and hostile.

Hating relates various factions to various factions.
The verb to hate (he hates, they hate, he hated, it is hated, he is hating) implies the hating relation.

Opposing relates a person (called X) to a person (called Y) when the faction of X hates the faction of Y.
The verb to oppose (he opposes, they oppose, he opposed, it is opposed, he is opposing) implies the opposing relation.

Friendly hates hostile. Hostile hates friendly.

A person has a faction. A person is usually passive.
The player is friendly.

[ The hate rules decide whether enemies are present. The standard rule optimises for the
  common case of player-vs-hostile, but authors can add rules to handle alliances etc. ]
The hate rules is a rulebook producing a truth state.

A hate rule (this is the standard enemies present rule):
	if a hostile person is in the location of the player:
		rule succeeds with result true;
	rule succeeds with result false.

To decide whether enemies are present:
	decide on the truth state produced by the hate rules.

Section 3 - Combat Round Execution

[ NPC attacks on the player are queued here during round execution so the player can
  react to each one in turn. Each entry is consumed by one React input from the player. ]
The list of pending attackers is a list of people that varies.
The list of pending attack weapons is a list of objects that varies.

[ Game authors add rules here for end-of-round effects. ]
The combat round cleanup rules is a rulebook.

[ Run all NPC actions after the player has acted.
  Attacks targeting the player are queued; attacks on other targets resolve immediately.
  This first rule overrides the simple default defined in Chapter 5. ]
First after player attacks rule (this is the ATTACK loop combat round rule):
	sort the combat order by weapon priority;
	repeat with I running from 1 to the number of entries in the list of combatants:
		let C be entry I of the list of combatants;
		if C is the player, next;
		if C is not alive or C is unconscious, next;
		follow the npc combat intent rules for C;
		let NPC target be the npc action target;
		if NPC target is nothing, next;
		if NPC target is a person (called NPC person target):
			if NPC person target is not alive or NPC person target is unconscious, next;
		if NPC target is the player:
			add C to the list of pending attackers;
			add the npc action weapon to the list of pending attack weapons;
		otherwise:
			execute an attack by C against NPC target with the npc action weapon;
	if the number of entries in the list of pending attackers > 0:
		now the combat status is reactions;
		now the personal combat state of the player is at-React;
		print incoming attack from entry 1 of the list of pending attackers
			with entry 1 of the list of pending attack weapons;
		[ This turn takes no time; the last reaction turn will advance 12 seconds. ]
		now time-reset is true;
	otherwise:
		conclude the combat round;
	rule succeeds.

[ Print the "X attacks you! React> " announcement for one queued attacker. ]
To print incoming attack from (A - a person) with (W - an object):
	say "[line break][The A] attacks you";
	if W is a melee weapon (called MW):
		if MW is artificial:
			say " with [the W]";
	say "![line break](React: [bold type]parry[roman type]/pa  [bold type]dodge[roman type]/do  [bold type]block[roman type]/b)[line break][bold type]React>[roman type] [run paragraph on]".

[ Conclude the combat round: run cleanup rules and advance VTC by exactly 12 seconds. ]
To conclude the combat round:
	now the combat status is combat;
	follow the combat round cleanup rules;
	if the combat status is not peace:
		now seconds_used is true;
		now seconds is seconds + 12.

[ Consume the first queued attack and resolve it against the player's chosen stance. ]
To resolve the next pending attack:
	let A be entry 1 of the list of pending attackers;
	let W be entry 1 of the list of pending attack weapons;
	remove entry 1 from the list of pending attackers;
	remove entry 1 from the list of pending attack weapons;
	now the global attacker is A;
	now the global attacker weapon is W;
	now the main actor is A;
	now the personal combat state of A is at-Act;
	execute an attack by A against the player with W;
	now the personal combat state of A is at-Inactive;
	now the personal combat state of the player is at-Inactive;
	if the number of entries in the list of pending attackers > 0:
		now the combat status is reactions;
		now the personal combat state of the player is at-React;
		print incoming attack from entry 1 of the list of pending attackers
			with entry 1 of the list of pending attack weapons;
		now time-reset is true;
	otherwise:
		conclude the combat round.

[ During the reaction phase, stance-adoption actions resolve the pending attack instead
  of just updating the player's standing defensive stance. ]
Instead of adopting parry stance when the combat status is reactions
	(this is the parry reaction resolution rule):
	now the defensive stance of the player is parry stance;
	resolve the next pending attack.

Instead of adopting dodge stance when the combat status is reactions
	(this is the dodge reaction resolution rule):
	now the defensive stance of the player is dodge stance;
	resolve the next pending attack.

Instead of adopting block stance when the combat status is reactions
	(this is the block reaction resolution rule):
	if a shield is worn by the player:
		now the defensive stance of the player is block stance;
	otherwise:
		say "(Nothing to block with; parrying instead.)[line break]";
		now the defensive stance of the player is parry stance;
	resolve the next pending attack.

[ Force unrecognised input during reactions to parry so stray commands do not consume
  a full 12-second turn. ]
After reading a command when the combat status is reactions:
	unless the player's command matches the regular expression "parry|pa|dodge|do|block|b|brp ":
		say "(Defaulting to parry.)[line break]";
		change the text of the player's command to "parry".

Section 4 - Fast Actions

[ These actions consume no time when taken mid-combat. ]
Before examining something when the combat status is not peace: now time-reset is true.
Before looking when the combat status is not peace: now time-reset is true.
Before taking inventory when the combat status is not peace: now time-reset is true.
Before listening when the combat status is not peace: now time-reset is true.
Before going nowhere when the combat status is not peace: now time-reset is true.

[ Make 'd' unlikely to mean 'drop' during combat so players can type 'do' for dodge. ]
Does the player mean dropping something when the combat status is not peace: it is very unlikely.

Section 5 - Combatant Exit Conditions

[ Remove dead combatants from the list when they die mid-round. ]
After reporting damage applied (this is the remove dead combatants rule):
	if the damage report target is a person (called P):
		if P is dead:
			if P is listed in the list of combatants:
				remove P from the list of combatants.

[ Fleeing: going during combat clears the player from the encounter. ]
Carry out going when the combat status is not peace (this is the fleeing combat rule):
	if the player is listed in the list of combatants:
		remove the player from the list of combatants;
	now the list of pending attackers is {};
	now the list of pending attack weapons is {};
	disable combat mode.

[ End the encounter when no combatants remain that oppose the player. ]
A combat round cleanup rule (this is the check encounter end rule):
	let still fighting be false;
	repeat with combatant running through the list of combatants:
		if combatant opposes the player:
			now still fighting is true;
	if still fighting is false:
		disable combat mode;
		now the list of combatants is {}.

[ When brp clear fires during the ATTACK reaction phase, also drain the pending-attack
  queues so the game exits the reactions state cleanly. ]
After clearing scene:
	now the list of pending attackers is {};
	now the list of pending attack weapons is {}.

BRP Chapter 8 ATTACK Implementation ends here.
