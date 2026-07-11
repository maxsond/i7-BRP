Version 1.0.200001 of BRP by Daniel Maxson begins here.
"Implements the ORC-Licensed Basic Roleplaying SRD from Chaosium Games."
[The version numbering is a little strange because it's intended to follow the version numbering of the SRD that is implemented, with an additional level to allow for iteration of Inform implementation. But Inform versioning only allows for three levels of depth, so we pack the Inform implementation semantic version of the implementation into the "debug" level: 1 digit for major version, 2 digits for minor version, 2 digits for bugfix version. Ergo a 0.0.1 implementation of the 1.0.2 SRD is 1.0.2.0.0.1 -> 1.0.200001]


Include BRP Chapter 6 Spot Rules by Daniel Maxson.
Include BRP Chapter 7 Sample Foe by Daniel Maxson.
Include BRP Chapter 8 ATTACK Implementation by Daniel Maxson.

BRP ends here.

---- DOCUMENTATION ----

The structure of the extension deliberately follows the structure of the SRD so implementation of features should be easy to find, but here's a summary of what is currently supported:

Assigning skill ratings to a person:
	set the (skill) rating of (person) to (number)`
	(skill) must be a member of the Table of Skills. If you want custom skills in your game, just extend the table and your new skill will work automatically like every other skill.
	An entry must already exist in the Table of Character Skills of the form "[printed name of person]-[skill][tab][number]"

Armor:
	Armor is represented as wearable things of kind `armor piece`. Each piece has one property:
		`armor type` - a value of kind `armor type` (default: no armor)
	`armor type` is a kind of value defined by the Table of Armor Types, which lists all SRD armor
	along with their AP and skill penalties. Set the armor type like so:
		`The chain hauberk is an armor piece. The armor type of the chain hauberk is chain.`
	For custom armor, add a row to the Table of Armor Types. The SRD armor types are:
		no armor, bulletproof vest, chain, flak jacket, heavy clothing, heavy helmet, light helmet,
		hoplite panoply, soft leather, hard leather, full plate, quilted, riot gear
	To get a person's effective armor points (summed across all worn pieces, looked up from the table):
		`the effective armor points of (person)`
	Skill rolls automatically apply armor modifiers. Physical skills (Climb, Dodge, Hide, etc.)
	and the Agility characteristic roll are penalized by the physical penalty; perception skills
	(Listen, Spot) are penalized by the perception penalty. All lookups are done at roll time.
	To get the effective skill rating of a person (base rating plus worn armor modifiers, floored at 0):
		`the effective (skill) rating of (person)`

Shields:
	Shields are represented as wearable things of kind `shield`. Each shield has one property:
		`shield type` - a value of kind `shield type` (default: no shield)
	`shield type` is a kind of value defined by the Table of Shield Types, which lists all SRD
	shields along with their HP, damage die, missile parry chance, and base specialty rating.
	A person can wear at most one shield; attempting to wear a second will fail with a message.
	To create a shield:
		`The heater shield is a shield. The shield type of the heater shield is heater.`
	For custom shields, add a row to the Table of Shield Types. Shield specialty mechanics
	automatically apply to any shield type in the table.
	The SRD shield types are:
		no shield, heater, hoplite, kite, riot, round, target

	Each shield type has its own specialty rating, tracked in the Table of Character Shield
	Specialties (not in the Table of Skills). To author a character's specialty, add an entry:
		Table of Character Shield Specialties (continued)
		CharacterShield          Points
		"Brunhilde-heater"       15
	Shield specialty rolls use the same result kind (special, success, failure, fumble) and
	difficulty kind (easy, normal, difficult) as skill rolls.
	To set a specialty rating:
		`set the (shield type) shield specialty rating of (person) to (number)`
	To make a specialty roll:
		`the (shield type) shield specialty result for (person) - (difficulty)`
	To give specialty experience (same 1d6 advancement mechanic as skills):
		`give (person) experience in (shield type) shield specialty`
	To get a person's missile parry chance (0 if no shield is worn):
		`the missile parry chance of (person)`
	To get a person's shield damage (shield die from table plus damage bonus, 0 if no shield worn):
		`the shield damage of (person)`

Melee Weapons:
	Melee weapons are things of kind `melee weapon`. Each has one property:
		`melee weapon type` - a value of kind `melee weapon type` (default: nil melee weapon)
	`melee weapon type` is defined by the Table of Melee Weapon Types, which lists every SRD melee weapon
	along with its specialty, base chance, damage die, flat bonus, hands required, and HP. To create one:
		`A goblin spear is a melee weapon. The melee weapon type of the goblin spear is long spear.`
	Weapons with a nil type will print an error if the player tries to attack with them, so always set
	the weapon type when authoring a weapon. For custom melee weapon types, add a row to the table.
	The SRD melee weapon types are:
		battle axe, great axe, hand axe, heavy club, light club, dagger, halberd, hammer, great hammer,
		knife, heavy mace, light mace, pike, quarter staff, long spear, broad sword, great sword, short sword

Missile Weapons:
	Missile weapons are things of kind `missile weapon`. Each has one property:
		`missile weapon type` - a value of kind `missile weapon type` (default: nil missile weapon)
	`missile weapon type` is defined by the Table of Missile Weapon Types, which lists every SRD missile
	weapon along with its specialty, base chance, damage die, flat bonus, damage bonus type, hands
	required, HP, and range (in meters). To create one:
		`An old shortbow is a missile weapon. The missile weapon type of the old shortbow is long bow.`
	As with melee weapons, a nil type will produce an error on use. For custom missile weapon types,
	add a row to the table. The SRD missile weapon types are:
		thrown hand axe, long bow, heavy crossbow, light crossbow, thrown dagger, thrown knife, pistol,
		laser pistol, rifle, laser rifle, sling, thrown rock
	To get the range-based difficulty for a missile weapon at a given distance (in meters):
		`the range difficulty for (missile weapon type) at (number) meters`
		Returns easy/normal/difficult/very difficult/impossible per SRD range bands.

Weapon Specialties:
	Each weapon type belongs to a weapon specialty (e.g. long spear uses spear specialty, long bow uses
	bow specialty). Specialty ratings are tracked in the Table of Character Weapon Specialties. To author
	a character's specialty, add an entry:
		Table of Character Weapon Specialties (continued)
		CharacterWeapon          Points
		"Brunhilde-sword specialty"   30
	Weapon specialty mechanics work identically to shield specialties. The SRD weapon specialties are:
		nil specialty, axe specialty, club specialty, dagger specialty, hammer specialty, mace specialty,
		polearm specialty, spear specialty, staff specialty, sword specialty, bow specialty,
		crossbow specialty, sling specialty, throwing axe specialty, throwing dagger specialty,
		pistol specialty, rifle specialty, laser pistol specialty, laser rifle specialty
	To get a specialty rating:
		`the (weapon specialty) weapon specialty rating of (person)`
	To set a specialty rating:
		`set the (weapon specialty) weapon specialty rating of (person) to (number)`
	To make a specialty roll:
		`the (weapon specialty) weapon specialty result for (person) - (difficulty)`
	To give specialty experience (same 1d6 advancement mechanic as skills):
		`give (person) experience in (weapon specialty) weapon specialty`
	To get the normal or special-success damage dealt by a weapon:
		`the attack damage of (weapon) by (person)`
		`the special attack damage of (weapon) by (person)`

Attacking:
	When `using basic combat is true` (the default), the following player commands are available:
		`attack [someone] with [weapon]` - attack using a carried melee or missile weapon
		`attack [someone] unarmed` - attack bare-handed using the Brawl skill
	Set `using basic combat is false` to disable these and supply your own combat actions.

	Weapon attacks roll the weapon's specialty. Unarmed attacks roll Brawl. Results:
		special  - maximum damage dealt (weapon: max die roll + bonuses; unarmed: 3 + damage bonus)
		success  - normal damage dealt (weapon: rolled die + bonuses; unarmed: 1d3 + damage bonus)
		failure  - miss, no damage
		fumble   - fires the `attacking fumble rules` rulebook (see below)
	All damage is reduced by the target's worn armor before being applied to current hit points.

	Attack result messages are produced by the `reporting an attack result` activity. Before it
	fires, five variables are set:
		`attack report attacker` - the person attacking
		`attack report target` - the thing being attacked
		`attack report weapon` - the weapon used (or `nothing` for unarmed)
		`attack report result` - the result (special, success, failure, or fumble)
		`attack report raw damage` - the damage rolled (0 for failure/fumble)
	Override the default messages by adding a `for reporting an attack result` rule:
		For reporting an attack result:
			if the attack report result is failure:
				say "The blow misses [the attack report target] entirely.";
			otherwise if the attack report result is success:
				say "[The attack report attacker] strikes for [attack report raw damage] damage!";
			[etc.]

	The attacking fumble rules rulebook fires on any fumble. Before it fires, two variables are set:
		`fumble context weapon` - the weapon used (or `nothing` for unarmed)
		`fumble context attacker` - the person who fumbled
	Add rules to this rulebook in your game to implement fumble consequences:
		An attacking fumble rule (this is the drop weapon on fumble rule):
			if the fumble context weapon is not nothing:
				say "[The fumble context attacker] drops [the fumble context weapon]!";
				now the fumble context attacker does not have the fumble context weapon.

	To apply damage directly (e.g. from traps, spells, or custom combat actions):
		`apply (number) points of damage to (thing)`
		Armor is subtracted automatically; damage is floored at 0. Current HP is tracked in the
		`current hit points` property; maximum HP (SIZ+CON/2) is read via:
		`the maximum hit points of (person)`
	Damage messages are produced by the `reporting damage applied` activity. Before it fires,
	three variables are set:
		`damage report target` - the thing damaged
		`damage report raw damage` - damage before armor reduction
		`damage report net damage` - damage after armor reduction (0 if fully absorbed)
	Override the default messages by adding a `for reporting damage applied` rule:
		For reporting damage applied:
			say "[damage report net damage] point[s] of damage to [the damage report target]."

Combat Distance:
	The extension determines how far apart two combatants are via the `get combat distance rules` rulebook,
	which produces a number in meters. To query the distance between any two things:
		`the combat distance between (thing A) and (thing B)`

	By default the rulebook returns 3 meters, placing all combatants within melee range. This is the
	correct assumption for most text adventure encounters, where everyone is in the same room.

	To model real distances in your game, add an earlier rule to the rulebook. For example, to place
	one NPC at a fixed distance:
		A get combat distance rule when the distance query target is the distant archer:
			rule succeeds with result 50.

	The context variables `distance query source` and `distance query target` are set immediately
	before the rulebook fires, so your rules can read them to compute distance however suits your
	game: room adjacency, a coordinate table, a relation, or any other mechanism. Rules that do not
	fire fall through to the default 3-meter result.

NPC Combat Intent:
	Each round, before an NPC acts, the extension follows the `npc combat intent rules` rulebook for
	that NPC. Rules in this rulebook set two variables that control what the NPC does:
		`npc action target` - the thing the NPC will attack (set to `nothing` to skip the action)
		`npc action weapon` - the weapon used (`nothing` for an unarmed attack)

	The default last rule scans the NPC's inventory. If the target is within melee range (3 m) it
	picks the melee weapon with the highest base damage (max die roll + flat bonus), or falls back to
	unarmed. Beyond melee range it tries missile weapons within 3× their range, again selecting the
	highest base damage. If nothing reaches the target, the NPC skips their action.

	To give a character custom combat AI, add a rule earlier in the rulebook:
		First npc combat intent rule for the goblin chief:
			now the npc action target is the player;
			now the npc action weapon is the goblin chief's great axe;
			rule succeeds.

	The `rule succeeds` call stops the rulebook, so the default rule never fires for that NPC. Custom
	rules can read `the combat distance between (A) and (B)` to make range-aware decisions, and can
	set `npc action target` to any thing — including other NPCs or objects — not just the player.

Attribute-derived skill base chances:
	Several skills have base chances derived from character attributes rather than fixed values: Dodge (DEX×2), Gaming (INT+POW), Language Own (INT×5), Literacy (INT×5), Projection (DEX×2), Language Other (always 0). These are computed automatically from the character's attributes when no authored skill rating exists.
	The Fly skill base depends on whether the character has natural flight (wings, etc.) or technological flight (jet pack, etc.). Use `now (person) is naturally flying` or `now (person) is technologically flying` to set this. The default is technological (DEX÷2). Natural flight uses DEX×4.

Assigning characteristic values to a person:
	`set the (characteristic) value of (person) to (number)`
	(characteristic) must be a member of the Table of Characteristics. Theoretically you can also extend this table, but supporting that use case is out of scope for this extension, so do so at your own risk.
	An entry must already exist in the Table of Character Characteristics of the form "[printed name of person]-[characteristic][tab][number]"

Skill advancement:
	`give (person) experience in (skill)`
	(skill) must be a member of the Table of Skills.
	Unlike some d100 systems, advancement is not automatic. As the game designer, you must choose when to perform skill advancement for the player (or other characters!).

Skill rolls:
	(result): `the (skill) result for (person) - (difficulty)`
	(skill) must be a member of the Table of Skills.
	(difficulty) must be one of easy, normal, difficult.
	(result) will be one of fumble, failure, success, special.

Characteristic rolls:
	(result): `the (characteristic roll) roll for (person) - (difficulty)`
	(characteristic roll) must be a member of the Table of Characteristic Rolls.
	(difficulty) must be one of easy, normal, difficult.
	(result) will be one of fumble, failure, success, special.

Skill contests:
	(result): `the result of a contest between (person A) using (Skill A) and (person B) using (Skill B)`
	(skill X) must be a member of the Table of Skills.
	(result) will be one of contest stalemate, contest tied, contest won, and contest lost. These are from person A's perspective, so `contest won` for example means that person A won the contest.

Resistance rolls:
	(result): `the resistance result for (attacker) against (defender)`
	(attacker) and (defender) are both numbers. Typically you would use characteristic values, but you could also for example use skills, though you would probably want to divide by five in that case.
	(result) will be one of resistance overcome, resistance held, and impossible resistance.

Time tracking:
	Turns by default take five minutes per SRD specification.
	Actions can be given variable time requirements using Eric Eve's Variable Time Control which is imported by this extension.

Natural healing:
	Any time a person takes damage that leaves them below their maximum hit points, natural healing is
	automatically scheduled. One week of in-game time later, 1D3 hit points are restored (up to the
	maximum). If the character is still not fully healed, another week is scheduled, and so on until
	full HP is restored. Dead characters are removed from the healing schedule.

	In-game day tracking is handled internally. One day elapses each time 1440 minutes of in-game time
	accumulate (accounting for any per-action time overrides set via Variable Time Control). "One week"
	is always exactly seven of those days, regardless of how many turns that takes.

	Healing messages are produced by the `reporting natural healing` activity. Before it fires, three
	variables are set:
		`natural healing patient` - the person being healed
		`natural healing amount` - hit points actually restored this tick (capped at the maximum;
		                           in the full-recovery case this is the remainder to max, not the raw die roll)
		`natural healing full recovery` - true if the patient reached full HP this tick

	Override the default messages by adding a `for reporting natural healing` rule:
		For reporting natural healing:
			if natural healing full recovery is true:
				say "[The natural healing patient] [are] back to full strength.";
			otherwise:
				say "[The natural healing patient] [look] a little better ([natural healing amount] HP).".

	The default rule respects `BRP Verbosity`: if verbosity is false, no message is printed. Custom
	rules have full control and are not bound by the verbosity setting.

Dice:
	(number): `the result of (die roll)`
	(die roll) must be of the form XdY

Measurements:
	Characters have the following physical properties which are not leveraged in this extension but you could leverage in your game:
		Height: must be of the form Xkg
		Weight: must be of the form Xcm
		Age: it's just a number

A note on version control:
	This extension aims to follow the BRP SRD as faithfully as possible, and that extends to reflecting the version of the SRD in version control. The way this extension follows that goal while also tracking its own version is by embedding its own version in the debug level of the SRD version. For example, this is an implementation of SRD version 1.0.2 and it is version 0.0.1. So we start by adding some space on the end. One digit for major version, two digits for minor and debug versions. So 1.0.2.0.0.1 becomes 1.0.200001. Yes, that means a 0.0.1 implementation of 1.0.20 would be 1.0.2000001.

Acknowledgements:
	Thank you to Chaosium Games for permissively licensing the Basic Roleplaying SRD so we could have an open generic roleplay system.
	Thank you to Climbingstars and Andrew Plotkin for helping work around an I7 bug in table traversal: https://intfiction.org/t/internal-error-when-using-dynamic-tables/77760/5
	Thank you to the interactive fiction community past and present for providing the inspiration for this project.

Example: **** The Arena - Demonstrate basic combat

	*: "The Arena"

	Include BRP by Daniel Maxson

	The Arena is a room. "You enter the arena, facing down a variety of combatants. The audience waits with bated breath for you to choose your adversary."

	Bob the Goblin is here. He is a man.
	A goblin spear is a melee weapon.  The melee weapon type of a goblin spear is long spear.
	A goblin breastplate is an armor piece. The armor type of a goblin breastplate is hoplite panoply.
	Bob the Goblin is wearing a goblin breastplate.
	Bob the Goblin is holding a goblin spear.
	Archie the Archer is here. He is a man.
	An old shortbow is a missile weapon. The missile weapon type of an old shortbow is long bow.
	An archer's leather tunic is an armor piece. The armor type of an archer's leather tunic is soft leather.
	An archer's leather boots is an armor piece. The armor type of an archer's leather boots is soft leather.
	Archie the Archer is wearing a worn shortbow, an archer's leather tunic, and an archer's leather boots.
	Marge the Mage is here. She is a woman.
	A lumberjack axe is a melee weapon. The melee weapon type of a lumberjack axe is hand axe. A lumberjack axe is here.

	To say (relevant time - a time) as digital clock time:
		let hour be the hours part of relevant time;
		let minute be the minutes part of relevant time;
		say "[if hour is less than 10]0[end if][hour]:[if minute is less than 10]0[end if][minute]:[if seconds is less than 10]0[end if][seconds]".

	The digital clock is here. "A sleek digital clock mounted on the arena wall blinks the time: [time of day as digital clock time]." It is fixed in place.

Example: **** Train Station - Demonstrate use of skills and characteristic rolls in a demo scene.

This tiny demo game demonstrates the supported features of the SRD.

In packing all of these into a tiny demo, it also shows how even with just four options available, these mechanics naturally lend themselves to a replayable "immersive sim"-like experience for the player that plays out a bit differently every time rather than classic text adventures that can be "solved".

	*: "Train Station"

	Include BRP by Daniel Maxson

	When play begins:
		now the printed name of yourself is "You". [Makes the BRP Verbosity messages read more naturally, but I'm not sure this belongs in the extension]

	The Platform is a room. "You emerge on a crowded platform wherein a steam locomotive's conductor makes preparations to depart. You arrived an hour early, but all the ticket stations are closed. Where will you find a ticket to board?"

	The great train station clock is here. "The clock overlooking the train station shows it to be [time of day]." It is fixed in place.

	A train ticket is a kind of thing.
	The creased train ticket is a train ticket.
	The pristine train ticket is a train ticket.

	The dapper gentleman is here. He is a man. "A dapper gentleman stands out from the crowd wearing a tuxedo, a top hat, and a monocle. All in all, exceptionally dapper. He is being worn by an even more dapper mustache![if the dapper gentleman is holding the creased train ticket] A creased train ticket sticks temptingly out of the tuxedo's left breast pocket. Perhaps you could PERSUADE him to give it to you, try to STEAL it, or challenge him to a GAMBLE.[else if the dapper gentleman is bereft] He is frantically scouring the platform for his ticket.[else if the dapper gentleman is annoyed] He paces the platform agitatedly.[end if]". The dapper gentleman can be calm or bereft. The dapper gentleman is calm.
	Understand "man" as the dapper gentleman.
	The dapper gentleman is holding the creased train ticket.

	Instead of giving something (called t) to the dapper gentleman:
		if Chicanery is happening:
			say "[5 secs]He thanks you for the ticket and wishes you a good day.";
		if Dubious Charity is happening:
			if t is the creased train ticket:
				say "[5 secs]He is amazed that you had already 'found' his ticket and thanks you profusely for its return. You probably think you're a real good samaritan, don't you?";
			else:
				say "[5 secs]He thanks you profusely for the use of 'your' ticket. You probably think you're a real good samaritan, don't you?";
		else:
			say "[no-time]He looks like he can take care of himself."

	The conductor is here. He is a man. "A well-dressed conductor tends to the locomotive and collects train tickets from passengers as they board the locomotive."

	[The win condition]
	[Some fun conditional differences to the ending depending on how the player won]
	Instead of giving a train ticket to the conductor:
		say "[no-time]You hand the conductor your newly acquired ticket. [if the ticket vending machine is smashed]He mutters something about hooligans and vandals, but accepts it and waves you on board with unconcealed contempt. [otherwise]He smiles and welcomes you on board. [end if][if Dubious Charity is happening]The dapper gentleman offers you a seat at his booth. You take it, but you'll have to live with the theft on your conscience. [otherwise if the dapper gentleman is bereft]Out the window you spy the dapper gentleman sobbing with despair on the platform as the train pulls out and you settle into your comfortable seat. [otherwise if the dapper gentleman is persuaded and the ticket vending machine is broken]The dapper gentleman boards moments before the doors close, muttering something about infernal machines. [otherwise]The dapper gentleman tips his hat as you pass by to find your seat. [end if]You made it!";
		end the story.

	The ticket vending machine is here. "A ticket vending machine is set up nearby. They've been replacing human station attendants for years.[if the pristine train ticket is inside the ticket vending machine and the ticket vending machine is broken] You can see a single remaining ticket behind the glass display case. You could try to REPAIR the machine to get it to dispense the ticket, or with enough brute force you could SMASH the glass.[otherwise if the ticket vending machine is repaired] It seems out of tickets, so it's a good thing you got the last one![otherwise if the pristine train ticket is inside the vending machine] A ticket flutters in the light breeze within the shattered display case.[end if]". It is a container. It is closed. It is fixed in place. The ticket vending machine can be broken, repaired, or smashed. The ticket vending machine is broken.
	Instead of opening the ticket vending machine:
		say "Try as you might, you can't seem to pry it open. You'd probably need to REPAIR the machine or SMASH the glass."
	Instead of closing the ticket vending machine:
		say "[no-time]The damage you've inflicted on the poor defenseless machine is irreparable."
	The pristine train ticket is inside the ticket vending machine.

	Instead of attacking a ticket vending machine:
		if the ticket vending machine is smashed:
			say "[no-time]You've already gained access to the ticket. Leave the poor machine alone!";
		if the ticket vending machine is repaired:
			say "[no-time]Really now, you would undo all your hard work?";
		if the strength value of yourself is 10:
			say "[no-time]You would need superhuman strength to even attempt to SMASH the machine with your bare hands.";
		else:
			[ Instead of a skill check, attempting to brute-force the machine is a raw characteristic roll ]
			let r be the effort roll for yourself - difficult;
			if r is failure:
				say "[5 secs]You strike the glass, but to no effect. Maybe another hit will do it.";
			else if r is fumble:
				say "[5 secs]@%&$! That HURT! You accidentally punched a rivet.";
			else if r is special:
				say "[5 secs]Pop! The glass shatters with the greatest of ease, exposing the ticket within to your herculean grasp.";
				now the ticket vending machine is open;
				now the ticket vending machine is smashed;
			else:
				say "[5 secs]With a great crash, the glass face of the vending machine shatters, exposing the ticket to your muscly grasp.";
				now the ticket vending machine is smashed;
				now the ticket vending machine is open.

	Instead of repairing a ticket vending machine:
		if the ticket vending machine is smashed:
			say "[no-time]It's far too late for that.";
		if the ticket vending machine is repaired:
			say "[no-time]It's probably as fixed up as you're going to get it.";
		else:
			let r be the repair result for yourself - difficult;
			if r is success:
				say "[900 secs]With enough time and elbow grease, you manage to get the machine operational again. It's so grateful that it dispenses the ticket immediately and you retrieve it from the dispenser.";
				now the player is holding the pristine train ticket;
				now the ticket vending machine is repaired;
			else if r is special:
				say "[300 secs]You see exactly what's wrong and get the machine operational in just a few minutes. It's so grateful that it dispenses the ticket immediately and you retrieve it from the dispenser.";
				now the player is holding the pristine train ticket;
				now the ticket vending machine is repaired;
			else:
				say "[900 secs]You don't quite manage to repair the machine this time, but you think you're on the right track."

	[ Let's define a couple custom actions for the skill checks we want to make ]
	[ Repairing ]
	Repairing is an action applying to one visible thing.
	Understand "repair [something]" as repairing.
	Check repairing:
		If the thing is not the ticket vending machine:
			say "[no-time]You can't fix everything. Try to focus on the one thing you can fix: that ticket vending machine."
	[ Stealing ]
	Stealing it from is an action applying to two things.
	Understand "steal [something] from [someone]" as stealing it from.

	Check stealing something (called t) from someone (called s):
		If s is yourself:
			say "[no-time]They say all theft is theft from oneself, but there's no need to take that quite so literally.";
			rule fails;
		If s is not carrying t:
			say "[no-time][s] is not in possession of [t].";
			rule fails;
		If the telekenesis rating of the player is 0:
			say "[60 secs]He looks pretty alert. You wouldn't have a chance by conventional means. Maybe if you had a way of pilfering the ticket from afar, though...";
			rule fails;

	Does the player mean stealing the creased ticket from someone: it is very likely.
	Does the player mean stealing the creased ticket from the dapper gentleman: it is very likely.
	Does the player mean stealing the ticket vending machine from someone: it is very unlikely.

	Carry out stealing the creased ticket from the dapper gentleman:
		let r be the result of a contest between the player using telekenesis and the dapper gentleman using spot;
		if r is contest won:
			say "[300 secs]You summon your mental energy to clandestinely lift [the creased ticket] from [the dapper gentleman]'s pocket and slip it into yours. Smooth!";
			now the player is holding the creased train ticket;
			now the dapper gentleman is bereft;
		otherwise:
			say "[300 secs]You summon your mental energy to try to lift [the creased ticket] from [the dapper gentleman]'s pocket, but he notices what's happening and quickly grabs it, looking about with a startled expression.";
			repeat with i running from 1 to 2:
				give the dapper gentleman experience in Spot. [simulate heightened alertness]
	[ Persuading ]
	[ Usually in BRP persuasion would make use of the Persuasion skill, but for the purpose of illustrating resistance rolls, we're making this a POW v POW resistance roll ]
	Persuading is an action applying to one thing.
	Understand "persuade [someone]" as persuading.

	Carry out persuading the conductor:
		say "He's heard it all. You won't get past him without a ticket."

	The dapper gentleman can be unasked, asked, annoyed, or persuaded. The dapper gentleman is unasked.
	Carry out persuading the dapper gentleman:
		If the ticket vending machine is not broken:
			say "[300 secs]The dapper gentleman bemusedly points out you seem to already have a ticket.";
		Otherwise if the dapper gentleman is persuaded:
			say "[no-time]You have nothing else to persuade him of.";
		Otherwise if the dapper gentleman is annoyed:
			say "[600 secs]Despite your continued pleading, he turns his back on you and pointedly ignores your pestering.";
		Otherwise if the dapper gentleman is asked:
			Now the dapper gentleman is annoyed;
			Set the power value of the dapper gentleman to 11; [Simulates his annoyance with repeated asking]
			Let r be the resistance result for the power value of the player against the power value of the dapper gentleman;
			if r is resistance overcome:
				say "[600 secs]Your insistence and continued pleading finally wins him over. He reluctantly hands you his ticket before making his way to the machine for a replacement.";
				Now the dapper gentleman is persuaded;
				Now the player has the creased ticket;
			Otherwise if r is resistance held:
				say "[600 secs]He stands his ground, visibly frustrated with your consistent pestering, and tells you not to bother him again.";
		Otherwise:
			Now the dapper gentleman is asked;
			Let r be the resistance result for the power value of the player against the power value of the dapper gentleman;
			If r is resistance overcome:
				say "[600 secs]You explain the urgency of your trip and after some initial resistance he is finally persuaded that you need the ticket more than he does. He hands you his ticket and makes his way over to the machine to try to get a new one.";
				Now the dapper gentleman is persuaded;
				Now the player has the creased ticket;
			Otherwise if r is resistance held:
				say "[600 secs]You make your case as convincingly as you can, but he directs you over to the ticket vending machine. He doesn't seem willing to give his ticket up."


	[ Gambling ]
	Gambling with is an action applying to one thing.
	Understand "gamble with [someone]" as gambling with.
	Understand "play cards with [someone]" as gambling with.

	Check gambling with:
		if the noun is not the dapper gentleman:
			say "[no-time][The noun] has no interest in a wager.";
			rule fails;
		if the dapper gentleman is not carrying the creased train ticket:
			say "[no-time]The dapper gentleman has nothing left to wager.";
			rule fails.

	Carry out gambling with the dapper gentleman:
		let r be the result of a contest between the player using gaming and the dapper gentleman using gaming;
		if r is contest won:
			say "[300 secs]You propose a hand of cards and the dapper gentleman accepts with a sporting smile. After a tense exchange, fortune favors you and you win his train ticket fair and square!";
			now the player is carrying the creased train ticket;
			now the dapper gentleman is bereft;
		otherwise if r is contest lost:
			say "[300 secs]You propose a hand of cards. He accepts graciously, but outplays you with practiced ease, pocketing your ante with an apologetic tip of his hat.";
		otherwise if r is contest tied:
			say "[300 secs]After a long and tense hand, neither of you can claim victory. He returns your stake with a shrug. You could try again.";
		otherwise:
			say "[60 secs]You and the dapper gentleman cannot agree on which game to play. The proposal goes nowhere.".

	A pill is a kind of thing.

	A strawberry strength pill is here. It is a pill.
	Instead of eating a strength pill:
		Set the strength value of yourself to 18;
		[ Note the use of the Variable Time Control extension - eating a pill surely doesn't take 5 minutes!]
		say "[5 secs]You feel your muscles bulge. You're super-strong now!"
	A peridot personality pill is here. It is a pill.
	Instead of eating a personality pill:
		[ Setting skill ratings uses the following syntax: Set the <skill> rating of <person> to <number> ]
		Set the power value of yourself to 12;
		say "[5 secs]You feel incredibly suave and persuasive."
	A teal telekenesis pill is here. It is a pill.
	Instead of eating a telekenesis pill:
		[ You can use the skill syntax for your custom skills, too ]
		repeat with i running from 1 to 10:
			give yourself experience in telekenesis;
		Now the telekenesis pill is nowhere;
		say "[5 secs]Years of experience flash before your eyes and you feel you can now move objects with your mind."
	A red repair pill is here. It is a pill.
	Instead of eating a repair pill:
		repeat with i running from 1 to 10:
			give yourself experience in repair;
		Now the repair pill is nowhere;
		say "[5 secs]Years of experience flash before your eyes and you feel you understand the inner workings of every mechanical contraption."

	Instead of giving a pill to someone:
		say "[no-time]The rail authority takes a dim view of pill-pushing on company property."


	Chicanery is a scene. Chicanery begins when the gentleman is persuaded and the player is carrying the pristine train ticket. "The dapper gentleman blinks owlishly at you. He points out had he known you were capable of acquiring your own ticket in such a fashion, you needn't have asked him to part with his."
	 Dubious Charity is a scene. Dubious Charity begins when the gentleman is bereft and the player is carrying the pristine train ticket.
	When Dubious Charity begins:
		say "The dapper gentleman notices your success with the machine and approaches to ask your aid in locating his ticket."
	[The lose condition]
	At 10 AM:
		say "As the clock strikes 10, the conductor calls, 'All aboard!' Alas, you have run out of time to acquire a ticket and can only watch, defeated, as the train chugs slowly out of the station.";
		end the story.
	[Warnings of time passing]
	At 9:15 AM:
		say "The clock strikes 9:15."
	At 9:30 AM:
		say "The clock strikes 9:30."
	At 9:45 AM:
		say "The clock strikes 9:45. Only 15 minutes remain!"


	[ Note that you can define new skills to suit your game - this can also be used to simulate spells or powers where you want a percentile chance of success ]
	Table of Skills (continued)
	Skill	Skill Base Chance
	Telekenesis	0

	[ You must explicitly define the skills any character in your story has, including the player character ]
	[ You do this by extending the Table of Character Skills ]
	[ Failure to do this will display an error message when you attempt to reference a skill you have not given a character ]
	Table of Character Skills (continued)
	Characterskill				Points
	"yourself-Telekenesis"		0
	"yourself-Persuade"		15
	"yourself-Repair"			15
	"dapper gentleman-Spot" 	25
	"dapper gentleman-Gaming"	45

	[ Since this demo alters a character's strength from the default, we need to author that characteristic so we can manipulate it ]
	Table of Character Characteristics (continued)
	CharacterCharacteristic (text)	Points (number)
	"yourself-strength"			10
	"yourself-power"				10
	"dapper gentleman-power"	10

