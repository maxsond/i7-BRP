Version 1 of BRP Chapter 5 Combat by Daniel Maxson begins here.

Include BRP Chapter 0 Preamble by Daniel Maxson.
Include BRP Chapter 1 Introduction by Daniel Maxson.
Include BRP Chapter 2 Character Creation by Daniel Maxson.
Include BRP Chapter 3 System by Daniel Maxson.
Include BRP Chapter 4 Time by Daniel Maxson.

Chapter 5 - Combat

Using basic combat is initially true. [ This toggles whether to enable the actions in this chapter, so games or other extensions can provide their own combat actions that hook into this system. ]

Section 1 - The Combat Round

[ A combat round takes 12 seconds as implemented in section 4.3. ]
[ It consists of the following steps:
	1. Statement of Intent
	2. Movement
	3. Actions
	4. Resolution
These steps are implemented in the following sections. ]

Section 2 - Statement of Intent

[ All actors act within a boxed combat round in the following order:
	1. The actor with the highest DEX
	2. Ranged -> long weapons -> medium weapons -> short weapons / unarmed
	3. The actor with the highest skill in the weapon they'll be using
	4. Any ties at this point are resolved simultaneously ]

The list of combatants is a list of people which varies.

To add (P - a person) to the combat order:
	let insertion point be 0;
	repeat with I running from 1 to the number of entries in the list of combatants:
		if insertion point is 0 and the dexterity value of P > the dexterity value of entry I of the list of combatants:
			now insertion point is I;
	if insertion point is 0:
		add P to the list of combatants;
	otherwise:
		add P at entry insertion point in the list of combatants.

The distance query source is a thing that varies.
The distance query target is a thing that varies.

The get combat distance rules is a rulebook producing a number.

Last get combat distance rule (this is the default combat distance rule):
	rule succeeds with result 3.

To decide which number is the combat distance between (A - a thing) and (B - a thing):
	now the distance query source is A;
	now the distance query target is B;
	decide on the number produced by the get combat distance rules.

[ Set by carry-out rules before resolving the combat round.
  nothing = the player is attacking unarmed this round. ]
The current round player weapon is an object that varies.

[ Set by the npc combat intent rulebook immediately before each NPC executes.
  nothing = no target in range; the NPC skips their action this round. ]
The npc action target is a thing that varies.
The npc action weapon is an object that varies.

Defensive stance is a kind of value. The defensive stances are parry stance, dodge stance, block stance, and undefended stance.
A person has a defensive stance. A person is usually parry stance.

[ Round-level flags tracking who is acting or reacting in the current resolution.
  at-React is used by the Chapter 8 ATTACK loop's reaction-prompt system. ]
Personal combat state is a kind of value. The personal combat states are at-Inactive, at-Act, and at-React.
A person has a personal combat state. The personal combat state of a person is usually at-Inactive.

[ Set immediately before execute an attack fires; available to game-author rules. ]
The global attacker is a person that varies. The global attacker is yourself.
The global attacker weapon is an object that varies. The global attacker weapon is nothing.
The main actor is a person that varies. The main actor is yourself.

Adopting parry stance is an action applying to nothing.
Understand "parry" or "pa" as adopting parry stance.

Carry out adopting parry stance:
	now the defensive stance of the player is parry stance;
	say "You ready yourself to parry incoming attacks."

Adopting dodge stance is an action applying to nothing.
Understand "dodge" or "do" as adopting dodge stance.

Carry out adopting dodge stance:
	now the defensive stance of the player is dodge stance;
	say "You ready yourself to dodge incoming attacks."

Adopting block stance is an action applying to nothing.
Understand "block" as adopting block stance.

Check adopting block stance (this is the block requires shield rule):
	unless a shield is worn by the player:
		say "You have nothing to block with." instead.

Carry out adopting block stance:
	now the defensive stance of the player is block stance;
	say "You raise your shield to block incoming attacks."

The npc combat intent rules is a person based rulebook.

Last npc combat intent rule for a person (called the NPC) when using basic combat is true
	(this is the default npc attack intent rule):
	let D be the combat distance between the NPC and the player;
	if D <= 3:
		let best melee be nothing;
		let best melee damage be 0;
		repeat with W running through things carried by the NPC:
			if W is a melee weapon (called MW):
				if the melee weapon type of MW is not nil melee weapon:
					let MWT be the melee weapon type of MW;
					choose the row with a melee weapon type of MWT in Table of Melee Weapon Types;
					let DMG be the maximum of the Damage Die entry + the Flat Bonus entry;
					if DMG > best melee damage:
						now best melee damage is DMG;
						now best melee is W;
		if best melee is not nothing:
			now the npc action target is the player;
			now the npc action weapon is best melee;
			rule succeeds;
		now the npc action target is the player;
		now the npc action weapon is nothing;
		rule succeeds;
	let best missile be nothing;
	let best missile damage be 0;
	repeat with W running through things carried by the NPC:
		if W is a missile weapon (called MSW):
			let MWT be the missile weapon type of MSW;
			if MWT is not nil missile weapon:
				let R be the range of MWT;
				if D <= 3 * R:
					choose the row with a missile weapon type of MWT in Table of Missile Weapon Types;
					let DMG be the maximum of the Damage Die entry + the Flat Bonus entry;
					if DMG > best missile damage:
						now best missile damage is DMG;
						now best missile is W;
	if best missile is not nothing:
		now the npc action target is the player;
		now the npc action weapon is best missile;
		rule succeeds;
	now the npc action target is nothing;
	now the npc action weapon is nothing.

To decide which number is the weapon priority of (P - a person):
	if P is the player:
		let PW be the current round player weapon;
		if PW is nothing:
			decide on 5;
		if PW is a missile weapon:
			decide on 1;
		if PW is a melee weapon (called MW):
			let WS be the weapon type specialty of MW;
			if WS is polearm specialty or WS is spear specialty:
				decide on 2;
			if WS is dagger specialty:
				decide on 4;
			decide on 3;
		decide on 5;
	let D be the combat distance between P and the player;
	if D <= 3:
		repeat with W running through things carried by P:
			if W is a melee weapon (called MW):
				if the melee weapon type of MW is not nil melee weapon:
					let WS be the weapon type specialty of MW;
					if WS is polearm specialty or WS is spear specialty:
						decide on 2;
					if WS is dagger specialty:
						decide on 4;
					decide on 3;
	repeat with W running through things carried by P:
		if W is a missile weapon (called MSW):
			if the missile weapon type of MSW is not nil missile weapon:
				let MWT be the missile weapon type of MSW;
				let R be the range of MWT;
				if D <= 3 * R:
					decide on 1;
	decide on 5.

[ Key = weapon priority * 1000 - skill%. Lower acts first. The 1000-gap ensures weapon type always dominates ]
[ Equal keys are left in list order (simultaneous, per BRP SRD §5.2). ]
To decide which number is the combat sort key of (P - a person):
	if P is the player:
		let PW be the current round player weapon;
		if PW is nothing:
			decide on 5000 - (the Brawl rating of P);
		if PW is a missile weapon (called MSW):
			let WS be the weapon type specialty of MSW;
			decide on 1000 - (the WS weapon specialty rating of P);
		if PW is a melee weapon (called MW):
			let WS be the weapon type specialty of MW;
			if WS is polearm specialty or WS is spear specialty:
				decide on 2000 - (the WS weapon specialty rating of P);
			if WS is dagger specialty:
				decide on 4000 - (the WS weapon specialty rating of P);
			decide on 3000 - (the WS weapon specialty rating of P);
		decide on 5000;
	let D be the combat distance between P and the player;
	if D <= 3:
		repeat with W running through things carried by P:
			if W is a melee weapon (called MW):
				if the melee weapon type of MW is not nil melee weapon:
					let WS be the weapon type specialty of MW;
					if WS is polearm specialty or WS is spear specialty:
						decide on 2000 - (the WS weapon specialty rating of P);
					if WS is dagger specialty:
						decide on 4000 - (the WS weapon specialty rating of P);
					decide on 3000 - (the WS weapon specialty rating of P);
	repeat with W running through things carried by P:
		if W is a missile weapon (called MSW):
			if the missile weapon type of MSW is not nil missile weapon:
				let MWT be the missile weapon type of MSW;
				let R be the range of MWT;
				if D <= 3 * R:
					let WS be the weapon type specialty of MSW;
					decide on 1000 - (the WS weapon specialty rating of P);
	decide on 5000 - (the Brawl rating of P).

To sort the combat order by weapon priority:
	let N be the number of entries in the list of combatants;
	repeat with I running from 2 to N:
		let C be entry I of the list of combatants;
		let J be I;
		while J > 1 and the dexterity value of entry (J - 1) of the list of combatants is the dexterity value of C and the combat sort key of entry (J - 1) of the list of combatants > the combat sort key of C:
			now entry J of the list of combatants is entry (J - 1) of the list of combatants;
			now J is J - 1;
		now entry J of the list of combatants is C.

To decide whether (defender - a person) attempts to defend against the attack by (attacker - a person)
	with (W - an object):
	if defender is the player:
		if the defensive stance of the player is undefended stance:
			decide no;
		if the defensive stance of the player is dodge stance:
			decide on whether or not the player successfully dodges the attack by the attacker;
		[ Parry stance: try parry if eligible weapon/shield exists, else fall back to dodge ]
		if the player has a parry option against W:
			decide on whether or not the player successfully parries the attack by the attacker with W;
		decide on whether or not the player successfully dodges the attack by the attacker;
	[ NPC: choose by comparing best available defense rating ]
	let dodge rating be the effective Dodge rating of the defender;
	if W is a missile weapon:
		if the missile parry chance of the defender >= dodge rating:
			decide on whether or not the defender successfully parries the attack by the attacker with W;
		otherwise:
			decide on whether or not the defender successfully dodges the attack by the attacker;
	otherwise:
		let best parry rating be 0;
		repeat with PW running through things carried by the defender:
			if PW is a melee weapon:
				if the melee weapon type of PW is not nil melee weapon:
					let WS be the weapon type specialty of PW;
					let rating be the WS weapon specialty rating of the defender;
					if rating > best parry rating:
						now best parry rating is rating;
		if best parry rating >= dodge rating and best parry rating > 0:
			decide on whether or not the defender successfully parries the attack by the attacker with W;
		otherwise:
			decide on whether or not the defender successfully dodges the attack by the attacker.

Instead of attacking someone when using basic combat is true:
	say "Specify a weapon: try 'attack [the noun] with [italic type]weapon[roman type]' or 'attack [the noun] unarmed'."


Section 3 - Movement

[ This is enough of a headache to model in a universally useful way that I'll defer this to individual games]

Section 4 - Actions

[ TODO: performing actions while in combat still causes NPC to continue attacking you, and the action may not complete in one combat round ]

Section 5 - Attacking

Attacking it with is an action applying to one visible thing and one carried thing.
Understand "attack [someone] with [something]" as attacking it with.

Check attacking it with (this is the weapon type check rule):
	if the second noun is not a melee weapon and the second noun is not a missile weapon:
		say "[The second noun] is not a weapon." instead;
	if the second noun is a melee weapon and the melee weapon type of the second noun is nil melee weapon:
		say "[The second noun] has no weapon type assigned." instead;
	if the second noun is a missile weapon and the missile weapon type of the second noun is nil missile weapon:
		say "[The second noun] has no weapon type assigned." instead.

Check attacking it with (this is the melee range check rule):
	if the second noun is a melee weapon:
		if the combat distance between the player and the noun > 3:
			say "[The noun] is too far away to reach with [the second noun]." instead.

Reporting an attack result is an activity.
The attack report attacker is a person that varies.
The attack report target is a thing that varies.
The attack report weapon is an object that varies.
The attack report result is a result that varies.
The attack report raw damage is a number that varies.

Last for reporting an attack result:
	let A be the attack report attacker;
	if A is the player:
		if the attack report result is special:
			say "You strike [the attack report target] with an exceptional blow! ";
		otherwise if the attack report result is success:
			say "You hit [the attack report target]. ";
		otherwise if the attack report result is failure:
			say "Your attack misses [the attack report target].";
		otherwise:
			say "You fumble your attack!";
	otherwise:
		if the attack report result is special:
			say "[The A] strikes [subject the attack report target] with an exceptional blow! ";
		otherwise if the attack report result is success:
			say "[The A] hits [subject the attack report target]. ";
		otherwise if the attack report result is failure:
			say "[The A] misses [subject the attack report target].";
		otherwise:
			say "[The A] fumbles [their] attack!".

To execute an attack by (A - a person) against (T - a thing) with (W - an object):
	let R be failure;
	if W is a melee weapon (called MW):
		let WS be the weapon type specialty of MW;
		now R is the WS weapon specialty result for A;
	otherwise if W is a missile weapon (called MSW):
		let WS be the weapon type specialty of MSW;
		now R is the WS weapon specialty result for A;
	otherwise:
		now R is the Brawl result for A;
	now the attack report attacker is A;
	now the attack report target is T;
	now the attack report weapon is W;
	now the attack report result is R;
	if R is special or R is success:
		let attack negated be false;
		if T is a person (called the defender):
			if the defender attempts to defend against the attack by A with W:
				now attack negated is true;
		if attack negated is false:
			let damage be 0;
			if W is nothing:
				if R is special:
					now damage is the special unarmed damage of A;
				otherwise:
					now damage is the unarmed damage of A;
			otherwise if W is a melee weapon (called MT):
				if R is special:
					now damage is the special attack damage of MT by A;
				otherwise:
					now damage is the attack damage of MT by A;
			otherwise if W is a missile weapon (called MS):
				if R is special:
					now damage is the special attack damage of MS by A;
				otherwise:
					now damage is the attack damage of MS by A;
			now the attack report raw damage is damage;
			carry out the reporting an attack result activity;
			apply damage points of damage to T;
	otherwise if R is failure:
		now the attack report raw damage is 0;
		carry out the reporting an attack result activity;
	otherwise:
		now the attack report raw damage is 0;
		carry out the reporting an attack result activity;
		now the fumble context weapon is W;
		now the fumble context attacker is A;
		follow the attacking fumble rules.

Carry out attacking it with (this is the weapon attack rule):
	if the player is not listed in the list of combatants:
		if the noun is a person (called the target):
			add the target to the combat order;
		add the player to the combat order;
		enable combat mode;
	now the current round player weapon is the second noun;
	now the global attacker is the player;
	now the global attacker weapon is the second noun;
	now the main actor is the player;
	now the personal combat state of the player is at-Act;
	execute an attack by the player against the noun with the second noun;
	now the personal combat state of the player is at-Inactive;
	run the combat round after the player attacks the noun with the second noun.

Unarmed attacking is an action applying to one visible thing.
Understand "attack [someone] unarmed" as unarmed attacking.

Carry out unarmed attacking (this is the unarmed attack rule):
	if the player is not listed in the list of combatants:
		if the noun is a person (called the target):
			add the target to the combat order;
		add the player to the combat order;
		enable combat mode;
	now the current round player weapon is nothing;
	now the global attacker is the player;
	now the global attacker weapon is nothing;
	now the main actor is the player;
	now the personal combat state of the player is at-Act;
	execute an attack by the player against the noun with nothing;
	now the personal combat state of the player is at-Inactive;
	run the combat round after the player attacks the noun with nothing.

[ Fumble hook: set fumble context weapon and fumble context attacker before the rules fire. ]
The attacking fumble rules is a rulebook.
The fumble context weapon is an object that varies.
The fumble context attacker is a person that varies.

[ The after-player-attacks rulebook runs once the player's attack (and any fumble) resolves.
  The default last rule gives every NPC an immediate turn with no reaction prompts.
  Chapter 8 overrides this by adding a first rule that queues NPC attacks for the player
  to react to one at a time, then calls rule succeeds to stop the default from firing. ]
The after player attacks rules is a rulebook.

[ Set before the rulebook fires; game-author rules may read these. ]
The after player attacks target is a thing that varies.
The after player attacks weapon is an object that varies.

To run the combat round after the player attacks (T - a thing) with (W - an object):
	now the after player attacks target is T;
	now the after player attacks weapon is W;
	follow the after player attacks rules.

Last after player attacks rule (this is the simple NPC turns rule):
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
		execute an attack by C against NPC target with the npc action weapon;
	[ Remove dead combatants from the round list ]
	let dead combatants be a list of people;
	repeat with I running from 1 to the number of entries in the list of combatants:
		let C be entry I of the list of combatants;
		if C is dead:
			add C to dead combatants;
	repeat with C running through dead combatants:
		if C is listed in the list of combatants:
			remove C from the list of combatants;
	[ End combat once no living non-player person remains in the player's location ]
	let any enemy left be false;
	repeat with C running through people in the location of the player:
		if C is not the player and C is alive:
			now any enemy left is true;
	if any enemy left is false:
		disable combat mode;
		now the list of combatants is {}.

To decide which weapon specialty is the weapon type specialty of (W - a melee weapon):
	choose the row with a melee weapon type of (melee weapon type of W) in Table of Melee Weapon Types;
	decide on the Specialty entry.

To decide which weapon specialty is the weapon type specialty of (W - a missile weapon):
	choose the row with a missile weapon type of (missile weapon type of W) in Table of Missile Weapon Types;
	decide on the Specialty entry.

To decide whether (defender - a person) has a parry option against (W - an object):
	if W is a missile weapon:
		decide on whether or not the missile parry chance of the defender > 0;
	repeat with PW running through things carried by the defender:
		if PW is a melee weapon:
			if the melee weapon type of PW is not nil melee weapon:
				decide yes;
	decide no.

Section 6 - Parrying

Reporting a parry result is an activity.
The parry report defender is a person that varies.
The parry report attacker is a person that varies.
The parry report result is a result that varies.

Last for reporting a parry result:
	if the parry report result is special or the parry report result is success:
		if the parry report defender is the player:
			say "You parry [the parry report attacker]'s attack!";
		otherwise:
			say "[The parry report defender] parries your attack!";
	otherwise:
		if the parry report defender is the player:
			say "You fail to parry [the parry report attacker]'s attack!";
		otherwise:
			say "[The parry report defender] fails to parry your attack!".

To decide whether (defender - a person) successfully parries the attack by (attacker - a person)
	with (W - an object):
	let R be failure;
	if W is a missile weapon:
		if the missile parry chance of the defender is 0:
			decide no;
		now R is a BRP roll of (the missile parry chance of the defender)
			labeled "missile parry" for the defender - normal;
	otherwise:
		let best weapon be nothing;
		let best rating be 0;
		repeat with PW running through things carried by the defender:
			if PW is a melee weapon:
				if the melee weapon type of PW is not nil melee weapon:
					let WS be the weapon type specialty of PW;
					let rating be the WS weapon specialty rating of the defender;
					if rating > best rating:
						now best rating is rating;
						now best weapon is PW;
		if best weapon is nothing:
			decide no;
		if best weapon is a melee weapon (called MW):
			let WS be the weapon type specialty of MW;
			now R is the WS weapon specialty result for the defender;
	now the parry report defender is the defender;
	now the parry report attacker is the attacker;
	now the parry report result is R;
	carry out the reporting a parry result activity;
	if R is success or R is special:
		decide yes;
	decide no.

Section 7 - Dodging

Reporting a dodge result is an activity.
The dodge report defender is a person that varies.
The dodge report attacker is a person that varies.
The dodge report result is a result that varies.

Last for reporting a dodge result:
	if the dodge report result is special or the dodge report result is success:
		if the dodge report defender is the player:
			say "You dodge [the dodge report attacker]'s attack!";
		otherwise:
			say "[The dodge report defender] dodges your attack!";
	otherwise:
		if the dodge report defender is the player:
			say "You fail to dodge [the dodge report attacker]'s attack!";
		otherwise:
			say "[The dodge report defender] fails to dodge your attack!".

To decide whether (defender - a person) successfully dodges the attack by (attacker - a person):
	let R be the Dodge result for the defender;
	now the dodge report defender is the defender;
	now the dodge report attacker is the attacker;
	now the dodge report result is R;
	carry out the reporting a dodge result activity;
	if R is success or R is special:
		decide yes;
	decide no.

Section 8 - Combat Summary

[ See all the other sections in this chapter ]

Section 9 - Weapons and Damage

A weapon specialty is a kind of value. The weapon specialties are defined by the Table of Weapon Specialties.

Table of Weapon Specialties
Weapon Specialty	Base Chance
nil specialty	0
axe specialty	15
club specialty	25
dagger specialty	25
hammer specialty	25
mace specialty	25
polearm specialty	15
spear specialty	15
staff specialty	25
sword specialty	15
bow specialty	5
crossbow specialty	25
sling specialty	5
throwing axe specialty	10
throwing dagger specialty	15
pistol specialty	20
rifle specialty	25
laser pistol specialty	20
laser rifle specialty	15

A weapon bonus type is a kind of value. The weapon bonus types are no weapon bonus, half weapon bonus, and full weapon bonus.

A melee weapon type is a kind of value. The melee weapon types are defined by the Table of Melee Weapon Types.

Table of Melee Weapon Types
Melee Weapon Type	Specialty	Damage Die	Flat Bonus	Hands	HP
nil melee weapon	nil specialty	0d6	0	1	0
battle axe	axe specialty	1d8	2	1	15
great axe	axe specialty	2d6	2	2	15
hand axe	axe specialty	1d6	1	1	12
heavy club	club specialty	1d8	0	2	22
light club	club specialty	1d6	0	1	15
dagger	dagger specialty	1d4	0	1	15
halberd	polearm specialty	3d6	0	2	25
hammer	hammer specialty	1d6	0	1	15
great hammer	hammer specialty	1d10	3	2	15
knife	dagger specialty	1d3	1	1	15
heavy mace	mace specialty	1d8	2	2	10
light mace	mace specialty	1d6	2	1	6
pike	polearm specialty	1d10	2	2	12
quarter staff	staff specialty	1d8	0	2	8
long spear	spear specialty	1d10	0	2	10
broad sword	sword specialty	1d8	1	1	12
great sword	sword specialty	2d8	0	2	12
short sword	sword specialty	1d6	1	1	12

A missile weapon type is a kind of value. The missile weapon types are defined by the Table of Missile Weapon Types.

Table of Missile Weapon Types
Missile Weapon Type	Specialty	Damage Die	Flat Bonus	Bonus Type	Hands	HP	Range
nil missile weapon	nil specialty	0d6	0	no weapon bonus	1	0	0
thrown hand axe	throwing axe specialty	1d6	0	half weapon bonus	1	12	20
long bow	bow specialty	1d8	1	half weapon bonus	2	10	90
heavy crossbow	crossbow specialty	2d6	2	no weapon bonus	2	18	55
light crossbow	crossbow specialty	1d6	2	no weapon bonus	2	10	40
thrown dagger	throwing dagger specialty	1d4	0	half weapon bonus	1	15	10
thrown knife	throwing dagger specialty	1d3	1	half weapon bonus	1	10	10
pistol	pistol specialty	1d8	0	no weapon bonus	1	8	20
laser pistol	laser pistol specialty	1d8	0	no weapon bonus	1	14	20
rifle	rifle specialty	2d6	0	no weapon bonus	2	12	80
laser rifle	laser rifle specialty	2d8	0	no weapon bonus	2	20	100
sling	sling specialty	1d8	0	half weapon bonus	2	2	80
thrown rock	nil specialty	1d2	0	half weapon bonus	1	0	20

A melee weapon is a kind of thing.
A melee weapon has a melee weapon type. The melee weapon type of a melee weapon is usually nil melee weapon.
A melee weapon has a number called current hit points.
A melee weapon has a number called maximum hit points.
A melee weapon can be readied. A melee weapon is usually not readied.
A melee weapon has a number called hands required. The hands required of a melee weapon is usually 1.

A missile weapon is a kind of thing.
A missile weapon has a missile weapon type. The missile weapon type of a missile weapon is usually nil missile weapon.
A missile weapon can be readied. A missile weapon is usually not readied.
A missile weapon has a number called hands required. The hands required of a missile weapon is usually 1.

[ Natural weapons represent unarmed combat; every person has one automatically. ]
A natural weapon is a kind of melee weapon.
A natural weapon is part of every person.
A natural weapon is usually privately-named.
The printed name of a natural weapon is usually "fists".
The melee weapon type of a natural weapon is usually nil melee weapon.
Definition: a melee weapon is artificial rather than natural if it is not a natural weapon.

[ Character weapon specialties duplicate a lot of skill logic to enable game authors
to extend the table and have their new weapon specialties "just work" ]
Table of Character Weapon Specialties
CharacterWeapon (text)	Points (number)
--	--

To decide which number is the (WS - weapon specialty) weapon specialty rating of (P - a person):
	let LP be "[P]-[WS]";
	if LP is a CharacterWeapon listed in Table of Character Weapon Specialties:
		choose the row with a CharacterWeapon of LP in Table of Character Weapon Specialties;
		decide on the Points entry;
	otherwise:
		choose the row with a weapon specialty of WS in Table of Weapon Specialties;
		decide on the Base Chance entry.

To set the (WS - weapon specialty) weapon specialty rating of (P - a person) to (N - number):
	let LP be "[P]-[WS]";
	if LP is a CharacterWeapon listed in Table of Character Weapon Specialties:
		choose the row with a CharacterWeapon of LP in Table of Character Weapon Specialties;
		now the Points entry is N;
	otherwise:
		say "Oh dear, something tried to set the [WS] of [P] to [N], but that character and weapon specialty pairing was not authored. Please contact your friendly local game developer and notify them of this bug."

To give (P - a person) experience in (WS - weapon specialty) weapon specialty:
	let gain be a BRP experience roll for P at (the WS weapon specialty rating of P) labeled "[WS]";
	if gain > 0:
		set the WS weapon specialty rating of P to the WS weapon specialty rating of P + gain.

To decide which result is the (WS - weapon specialty) weapon specialty result for (P - person) - (D - skill roll difficulty):
	decide on a BRP roll of (the WS weapon specialty rating of P) labeled "[WS]" for P - D.

To decide which result is the (WS - weapon specialty) weapon specialty result for (P - person):
	decide on the WS weapon specialty result for P - normal.

To decide which number is the melee damage of (MWT - melee weapon type) for (P - a person):
	choose the row with a melee weapon type of MWT in Table of Melee Weapon Types;
	let base be the result of the Damage Die entry;
	let total be base + the Flat Bonus entry + the damage bonus of P;
	if total < 0:
		decide on 0;
	decide on total.

To decide which number is the missile damage of (MWT - missile weapon type) for (P - a person):
	choose the row with a missile weapon type of MWT in Table of Missile Weapon Types;
	let base be the result of the Damage Die entry;
	let total be base + the Flat Bonus entry;
	if the Bonus Type entry is half weapon bonus:
		now total is total + the damage bonus of P / 2;
	otherwise if the Bonus Type entry is full weapon bonus:
		now total is total + the damage bonus of P;
	if total < 0:
		decide on 0;
	decide on total.

To decide which skill roll difficulty is the range difficulty for (MWT - missile weapon type) at (D - number) meters:
	choose the row with a missile weapon type of MWT in Table of Missile Weapon Types;
	let R be the Range entry;
	if D > R * 3:
		decide on impossible;
	if D > R * 2:
		decide on very difficult;
	if D > R:
		decide on difficult;
	decide on normal.

To decide which number is the range of (MWT - missile weapon type):
	choose the row with a missile weapon type of MWT in Table of Missile Weapon Types;
	decide on the Range entry.

To decide which number is the special success melee damage of (MWT - melee weapon type) for (A - a person):
	choose the row with a melee weapon type of MWT in Table of Melee Weapon Types;
	let DD be the Damage Die entry;
	let total be the maximum of DD + the Flat Bonus entry + the damage bonus of A;
	if total < 0:
		decide on 0;
	decide on total.

To decide which number is the special success missile damage of (MWT - missile weapon type) for (A - a person):
	choose the row with a missile weapon type of MWT in Table of Missile Weapon Types;
	let DD be the Damage Die entry;
	let bonus be 0;
	if the Bonus Type entry is half weapon bonus:
		now bonus is the damage bonus of A / 2;
	otherwise if the Bonus Type entry is full weapon bonus:
		now bonus is the damage bonus of A;
	let total be the maximum of DD + the Flat Bonus entry + bonus;
	if total < 0:
		decide on 0;
	decide on total.

To decide which number is the attack damage of (W - a thing) by (A - a person):
	if W is a melee weapon (called MW):
		decide on the melee damage of (melee weapon type of MW) for A;
	if W is a missile weapon (called MSW):
		decide on the missile damage of (missile weapon type of MSW) for A;
	decide on 0.

To decide which number is the special attack damage of (W - a thing) by (A - a person):
	if W is a melee weapon (called MW):
		decide on the special success melee damage of (melee weapon type of MW) for A;
	if W is a missile weapon (called MSW):
		decide on the special success missile damage of (missile weapon type of MSW) for A;
	decide on 0.

To decide which number is the unarmed damage of (A - a person):
	let total be the result of 1d3 + the damage bonus of A;
	if total < 0:
		decide on 0;
	decide on total.

To decide which number is the special unarmed damage of (A - a person):
	let total be 3 + the damage bonus of A;
	if total < 0:
		decide on 0;
	decide on total.

[ Prevent the player from accidentally trying to attack with their natural weapon explicitly. ]
Does the player mean attacking something with a natural weapon: it is very unlikely.

When play begins (this is the initialise weapon and shield HP rule):
	repeat with W running through melee weapons:
		if W is not a natural weapon:
			let MWT be the melee weapon type of W;
			if MWT is not nil melee weapon:
				choose the row with a melee weapon type of MWT in Table of Melee Weapon Types;
				now the maximum hit points of W is the HP entry;
				now the current hit points of W is the HP entry;
	repeat with S running through shields:
		let ST be the shield type of S;
		if ST is not no shield:
			choose the row with a shield type of ST in Table of Shield Types;
			now the maximum hit points of S is the HP entry;
			now the current hit points of S is the HP entry;
			now the base armor points of S is 0. [ Shields protect via the Block parry roll, not worn AP ]

Reporting damage applied is an activity.
The damage report target is a thing that varies.
The damage report raw damage is a number that varies.
The damage report net damage is a number that varies.

A person can be conscious, unconscious, or dead. A person is usually conscious.
Definition: a person (called the subject) is alive rather than dead if the subject is conscious or the subject is unconscious.

Last for reporting damage applied:
	let N be the damage report raw damage;
	let net be the damage report net damage;
	let T be the damage report target;
	if net is 0 and N > 0:
		say "[N] damage, fully absorbed by armor. ";
	otherwise if net < N:
		say "[N] damage, reduced to [net] after armor. ";
	otherwise:
		say "[N] damage. ";
	if T is a person (called P):
		if the current hit points of P <= 0:
		[ technically if a character can get their HP > 0 before the round ends they can survive ]
		[ according to the BRP. But since we're crunching the round here, there isn't a way for that to happen ]
			now P is dead;
			say "[The P] [are] dead.";
			if the player is dead:
				end the story;
		otherwise if the current hit points of P <= 2:
			now p is unconscious;
			say "[The P] falls unconscious."

To apply (N - number) points of damage to (T - a thing):
	if T is a person (called the target):
		let absorbed be the effective armor points of target;
		let net be N - absorbed;
		if net < 0:
			now net is 0;
		now the current hit points of target is the current hit points of target - net;
		now the damage report target is T;
		now the damage report raw damage is N;
		now the damage report net damage is net;
		carry out the reporting damage applied activity.
	[ TODO: handle applying damage to shields and weapons ]

Section 10 - Armor

An armor type is a kind of value. The armor types are defined by the Table of Armor Types.

Table of Armor Types
Armor Type	AP	Physical Penalty	Perception Penalty
no armor	0	0	0
bulletproof vest	8	-5	0
chain	7	-20	0
flak jacket	4	-10	0
heavy clothing	1	0	0
heavy helmet	2	0	-50
light helmet	1	0	-15
hoplite panoply	6	-20	0
soft leather	1	0	0
hard leather	2	-10	0
full plate	8	-25	0
quilted	2	-5	0
riot gear	12	-10	0	[ SRD lists armor points as 12/6; 12 used here ]

An armor piece is a kind of thing. An armor piece is wearable.
An armor piece has an armor type. The armor type of an armor piece is usually no armor.

To decide which number is the effective armor points of (P - a person):
	let total be 0;
	repeat with A running through armor pieces worn by P:
		let T be the armor type of A;
		choose the row with an armor type of T in the Table of Armor Types;
		now total is total + the AP entry;
	decide on total.

To decide which number is the effective (S - skill) rating of (P - a person):
	let base be the S rating of P;
	let modifier be 0;
	let cat be the skill category of S;
	repeat with A running through armor pieces worn by P:
		let T be the armor type of A;
		choose the row with an armor type of T in the Table of Armor Types;
		if cat is physical:
			now modifier is modifier + the physical penalty entry;
		otherwise if cat is perception:
			now modifier is modifier + the perception penalty entry;
	let total be base + modifier;
	if total < 0:
		decide on 0;
	decide on total.

A characteristic roll penalty rule (this is the agility armor penalty rule):
	if the characteristic roll context roll is agility:
		let total be 0;
		repeat with A running through armor pieces worn by the characteristic roll context person:
			let T be the armor type of A;
			choose the row with an armor type of T in the Table of Armor Types;
			now total is total + the physical penalty entry;
		rule succeeds with result total.

A skill roll effective rating rule (this is the armor skill rating rule):
	let S be the skill roll context skill;
	let P be the skill roll context person;
	let base be the S rating of P;
	let modifier be 0;
	let cat be the skill category of S;
	repeat with A running through armor pieces worn by P:
		let T be the armor type of A;
		choose the row with an armor type of T in the Table of Armor Types;
		if cat is physical:
			now modifier is modifier + the physical penalty entry;
		otherwise if cat is perception:
			now modifier is modifier + the perception penalty entry;
	let total be base + modifier;
	if total < 0:
		rule succeeds with result 0;
	rule succeeds with result total.

Section 11 - Shields

A shield type is a kind of value. The shield types are defined by the Table of Shield Types.

Table of Shield Types
Shield Type	HP	Shield Die	Missile Parry Chance	Base Rating
no shield	0	0d6	0	0
heater	12	1d3	30	15
hoplite	16	1d4	60	15
kite	16	1d4	30	15
riot	16	1d3	60	15
round	12	1d3	30	15
target	12	1d2	15	15

A shield is a kind of thing. A shield is wearable.
A shield has a shield type. The shield type of a shield is usually no shield.
A shield has a number called current hit points.
A shield has a number called maximum hit points.
A shield has a number called base armor points.
A shield can be readied. A shield is usually not readied.
A shield has a number called hands required. The hands required of a shield is usually 1.

Check wearing when the noun is a shield:
	if a shield (called current shield) is worn by the actor:
		say "[The actor] is already using [the current shield] as a shield.";
		stop the action.

[ Character shield specialties duplicate a lot of skill logic to enable game authors
to extend the table and have their new shield types "just work" ]
Table of Character Shield Specialties
CharacterShield (text)	Points (number)
--	--

To decide which number is the (ST - shield type) shield specialty rating of (P - a person):
	let LP be "[P]-[ST]";
	if LP is a CharacterShield listed in Table of Character Shield Specialties:
		choose the row with a CharacterShield of LP in the Table of Character Shield Specialties;
		decide on the Points entry;
	otherwise:
		choose the row with a shield type of ST in the Table of Shield Types;
		decide on the base rating entry.

To set the (ST - shield type) shield specialty rating of (P - a person) to (N - number):
	let LP be "[P]-[ST]";
	if LP is a CharacterShield listed in Table of Character Shield Specialties:
		choose the row with a CharacterShield of LP in the Table of Character Shield Specialties;
		now the Points entry is N;
	otherwise:
		say "Oh dear, something tried to set the [ST] shield specialty of [P] to [N], but that character and shield specialty pairing was not authored. Please contact your friendly local game developer and notify them of this bug."

To give (P - a person) experience in (ST - shield type) shield specialty:
	let gain be a BRP experience roll for P at (the ST shield specialty rating of P) labeled "[ST] shield specialty";
	if gain > 0:
		set the ST shield specialty rating of P to the ST shield specialty rating of P + gain.

To decide which result is the (ST - shield type) shield specialty result for (P - person) - (D - skill roll difficulty):
	decide on a BRP roll of (the ST shield specialty rating of P) labeled "[ST] shield specialty" for P - D.

To decide which result is the (ST - shield type) shield specialty result for (P - person):
	decide on the ST shield specialty result for P - normal.

To decide which number is the missile parry chance of (P - a person):
	if a shield (called S) is worn by P:
		let ST be the shield type of S;
		choose the row with a shield type of ST in the Table of Shield Types;
		decide on the missile parry chance entry;
	decide on 0.

To decide which number is the shield damage of (P - a person):
	if a shield (called S) is worn by P:
		let ST be the shield type of S;
		choose the row with a shield type of ST in the Table of Shield Types;
		let base damage be the result of the shield die entry;
		decide on base damage + the damage bonus of P;
	decide on 0.

Section 12 - Damage and Injury

[ Already implemented above ]

Section 13 - Special Successes

[ Already implemented above ]

Section 14 - Healing

The current game day is a number that varies. The current game day is 1.
[ sub-day minutes is a carry accumulator (0-1439) so it never overflows I7's number type ]
The sub-day minutes is a number that varies. The sub-day minutes is 0.

[ We read VTC's internal variables directly rather than inferring elapsed time from the
  time-of-day clock. The clock is mod 1440, so any single-turn jump >= 24 hours would
  wrap and lose whole days. VTC's variables give us the exact seconds before wrapping occurs.

  This rule must fire before the variable advance time rule so VTC has not yet consumed
  and reset its state for this turn. ]
This is the track elapsed game time rule:
	[ time-reset means the current action called "take no time"; VTC will skip advancing
	  the clock entirely, so we also skip — zero minutes elapsed. ]
	if time-reset is false:
		let elapsed be 0;
		[ seconds_used means the action called "take N seconds", which set `seconds` to
		  carry + N. That is the full elapsed seconds for this turn. ]
		if seconds_used is true:
			now elapsed is seconds / 60;
		[ Otherwise it is a normal turn. `seconds` still holds last turn's sub-minute carry
		  (VTC sets previous_seconds = seconds at end of each turn and has not yet run this
		  turn), so the total seconds this turn is carry + seconds_per_turn. ]
		otherwise:
			now elapsed is (seconds + seconds_per_turn) / 60;
		increase the sub-day minutes by elapsed;
		[ Loop rather than `if` so a single action spanning multiple days increments the
		  counter correctly for each full 1440-minute day it contains. ]
		while the sub-day minutes >= 1440:
			increment the current game day;
			decrease the sub-day minutes by 1440.

The track elapsed game time rule is listed before the variable advance time rule in the turn sequence rules.

Reporting natural healing is an activity.
The natural healing patient is a person that varies.
The natural healing amount is a number that varies.
The natural healing full recovery is a truth state that varies.

For reporting natural healing (this is the default natural healing report rule):
	if BRP Verbosity is true:
		if natural healing full recovery is true:
			if the natural healing patient is the player:
				say "You have fully recovered.";
			otherwise:
				say "[The natural healing patient] has fully recovered.";
		otherwise:
			if the natural healing patient is the player:
				say "You recover [natural healing amount] hit point[s] naturally.";
			otherwise:
				say "[The natural healing patient] recovers [natural healing amount] hit point[s] naturally.".

Table of Healing Queue
patient (a person)	due day (a number)
with 10 blank rows

To schedule natural healing for (P - a person):
	repeat through Table of Healing Queue:
		if there is a patient entry and the patient entry is P:
			stop;
	choose a blank row in Table of Healing Queue;
	now the patient entry is P;
	now the due day entry is the current game day + 7.

To decide whether (P - a person) is already scheduled for natural healing:
	repeat through Table of Healing Queue:
		if there is a patient entry and the patient entry is P:
			decide yes;
	decide no.

After reporting damage applied:
	if the damage report target is a person (called P):
		if P is not dead:
			if the current hit points of P < the maximum hit points of P:
				unless P is already scheduled for natural healing:
					schedule natural healing for P.

Every turn (this is the natural healing rule):
	repeat through Table of Healing Queue:
		if there is a patient entry:
			let P be the patient entry;
			if P is dead:
				blank out the whole row;
			otherwise if the current hit points of P >= the maximum hit points of P:
				blank out the whole row;
			otherwise if the due day entry <= the current game day:
				let healed be the result of 1d3;
				let new HP be the current hit points of P + healed;
				if new HP >= the maximum hit points of P:
					now the natural healing patient is P;
					now the natural healing amount is the maximum hit points of P - the current hit points of P;
					now the natural healing full recovery is true;
					now the current hit points of P is the maximum hit points of P;
					carry out the reporting natural healing activity;
					blank out the whole row;
				otherwise:
					now the natural healing patient is P;
					now the natural healing amount is healed;
					now the natural healing full recovery is false;
					now the current hit points of P is new HP;
					carry out the reporting natural healing activity;
					now the due day entry is the current game day + 7.

Section 15 - Testing

[ Deal N damage to the player, bypassing armor. Fires the reporting-damage-applied
  activity so state thresholds (unconscious, dead) and healing scheduling work as normal. ]
Wounding is an action applying to one number.
Understand "brp wound [number]" as wounding.
Carry out wounding:
	let damage be the number understood;
	let new HP be the current hit points of the player - damage;
	if new HP < 0, now new HP is 0;
	now the current hit points of the player is new HP;
	now the damage report target is the player;
	now the damage report raw damage is damage;
	now the damage report net damage is damage;
	carry out the reporting damage applied activity.

[ Restore everyone in the player's location to full HP, clear the healing queue,
  and exit combat mode. Chapter 8, if present, also clears its pending-attack queues
  via an After rule so this works safely in any combat state. ]
Clearing scene is an action applying to nothing.
Understand "brp clear" as clearing scene.
Carry out clearing scene:
	now the current hit points of the player is the maximum hit points of the player;
	now the player is conscious;
	disable combat mode;
	now the list of combatants is {};
	repeat through Table of Healing Queue:
		if there is a patient entry:
			blank out the whole row;
	repeat with P running through people in the location of the player:
		if P is not the player:
			now the current hit points of P is the maximum hit points of P;
			now P is conscious;
	say "(Scene cleared.)".

BRP Chapter 5 Combat ends here.

---- DOCUMENTATION ----

This chapter implements all mechanics from BRP SRD Chapter 5: melee and unarmed attacks,
missile fire, parry / dodge / block defences, armor, shields, weapon specialties, special
successes, fumbles, damage thresholds, and natural healing. NPC combat intent is driven by
the `npc combat intent rules` rulebook (default: best-damage weapon selection). After the
player attacks, the `after player attacks rules` rulebook runs; the default last rule gives
every NPC an immediate unqueued turn. Chapter 8 replaces that default with the full
reaction-prompt loop.

Example: **** The Cellblock - A multi-enemy fight demonstrating all Chapter 5 combat features

Three guards stand between you and the exit. This example puts every Chapter 5 mechanic on
display in a single encounter: melee and unarmed attacks, missile fire at range, parry /
dodge / block stances, armor AP reduction, NPC default and custom AI, custom combat distance,
special successes, fumbles (weapon-drop rule), damage thresholds, and natural healing.

Because it uses only Chapter 5 (not the full BRP extension) the after-attack round uses the
simple default: each NPC takes its turn immediately after the player, with no reaction prompt.

	*: "The Cellblock"

	Include BRP Chapter 5 Combat by Daniel Maxson.

	The Cellblock is a room. "Damp stone walls, one heavy door to the south, and three
	guards who intend to keep you here. A short sword, a round shield, and a shortbow
	lie scattered on the floor. Rolf the Jailer stands between you and the door.
	Gunhild the Guard blocks the right alcove. Pell the Warden watches from the far end
	of the corridor."

	[=== Player-accessible weapons and shield ===]

	[Picking up the short sword enables 'attack [guard] with short sword'.]
	A short sword is here. It is a melee weapon.
	The melee weapon type of the short sword is short sword.

	[Wearing the round shield enables the 'block' stance.]
	A round shield is here. It is a shield.
	The shield type of the round shield is round.

	[The shortbow lets the player attack Pell at 15 m. Trying to melee Pell
	 triggers the 'too far away' range check from Section 5 of this chapter.]
	A shortbow is here. It is a missile weapon.
	The missile weapon type of the shortbow is long bow.

	[=== Rolf the Jailer: broad sword + chain mail ===]
	[Demonstrates: weapon attacks, armor AP reduction (chain = 7 AP), NPC default AI
	 (picks best-damage melee weapon), NPC parry with sword. A higher sword specialty
	 (40%) makes exceptional blows from Rolf more frequent, showing special-success
	 output and maximum-damage rolls.]

	Rolf the Jailer is here. He is a man.

	A jailer's sword is a melee weapon.
	The melee weapon type of the jailer's sword is broad sword.
	Rolf the Jailer carries the jailer's sword.

	A chain hauberk is an armor piece.
	The armor type of the chain hauberk is chain.
	Rolf the Jailer wears the chain hauberk.

	Table of Character Weapon Specialties (continued)
	CharacterWeapon (text)	Points (number)
	"Rolf the Jailer-sword specialty"	40

	[=== Gunhild the Guard: light mace + heater shield ===]
	[Demonstrates: NPC shield-block (heater shield has 30% missile parry chance),
	 player block stance once the round shield is worn.]

	Gunhild the Guard is here. She is a woman.

	A guard mace is a melee weapon.
	The melee weapon type of the guard mace is light mace.
	Gunhild the Guard carries the guard mace.

	A guard heater shield is a shield.
	The shield type of the guard heater shield is heater.
	Gunhild the Guard wears the guard heater shield.

	A guard vest is an armor piece.
	The armor type of the guard vest is soft leather.
	Gunhild the Guard wears the guard vest.

	[=== Pell the Warden: light crossbow, positioned 15 m away ===]
	[Demonstrates: missile-weapon NPC, custom combat-distance rule (15 m),
	 custom NPC AI override. The light crossbow has range 40 m; at 15 m the
	 range difficulty is normal. Trying to melee Pell fails with a 'too far
	 away' message, showing the Section 5 range check in action.]

	Pell the Warden is here. He is a man.

	A warden's crossbow is a missile weapon.
	The missile weapon type of the warden's crossbow is light crossbow.
	Pell the Warden carries the warden's crossbow.

	A warden's jacket is an armor piece.
	The armor type of the warden's jacket is soft leather.
	Pell the Warden wears the warden's jacket.

	[Place Pell 15 m away. Both directions must be covered so his attacks also
	 use the correct distance when the default AI consults the range.]
	A get combat distance rule when the distance query target is Pell the Warden:
		rule succeeds with result 15.
	A get combat distance rule when the distance query source is Pell the Warden:
		rule succeeds with result 15.

	[Custom AI: Pell always fires his crossbow, bypassing the default weapon-selection logic.]
	First npc combat intent rule for Pell the Warden:
		now the npc action target is the player;
		now the npc action weapon is the warden's crossbow;
		rule succeeds.

	[=== Fumble rule: attacker drops their weapon ===]
	[Demonstrates the attacking fumble rules hook from Section 5 of this chapter.]
	An attacking fumble rule (this is the drop weapon on fumble rule):
		if the fumble context weapon is not nothing:
			move the fumble context weapon to the location of the fumble context attacker;
			say "[The fumble context attacker] [drop] [the fumble context weapon]![line break]".

	[=== Opening message ===]
	When play begins:
		now BRP Verbosity is true;
		say "Three guards block the door. Fight your way out![paragraph break]Commands: ATTACK [italic type]target[roman type] UNARMED  |  ATTACK [italic type]target[roman type] WITH [italic type]weapon[roman type]  |  PARRY (PA)  |  DODGE (DO)  |  BLOCK (wear the round shield first)[paragraph break]Tip: try ATTACKing Pell with a melee weapon to see the range check, then pick up the shortbow to reach him.[paragraph break]"
