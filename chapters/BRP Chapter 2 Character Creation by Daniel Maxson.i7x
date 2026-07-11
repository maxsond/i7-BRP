Version 1 of BRP Chapter 2 Character Creation by Daniel Maxson begins here.

Include BRP Chapter 0 Preamble by Daniel Maxson.
Include BRP Chapter 1 Introduction by Daniel Maxson.

Chapter 2 - Character Creation

Section 1 - The Character Sheet

Section 2 - Identity

A person has a text called name. The name of a person is usually "Unnamed".
A person has a text called race. The race of a person is usually "Unidentifiable". [This could be more formally implemented, e.g. with a table, if it was relevant for a particular game]
[Gender is natively implemented by Inform]
A person can be right-handed or left-handed. A person is usually right-handed.
Height is a kind of value. 1 cm specifies a height. 1cm specifies a height. 
A person has a height. The height of a person is usually 171cm. [ Average human height - override as needed for your game ]
Weight is a kind of value. 1 kg specifies a weight. 1kg specifies a weight. 
A person has a weight. The weight of a person is usually 62kg. [ Average human weight - overide as needed for your game ]
[Descriptions are natively implemented by Inform]
A person has a number called age. The age of a person is usually 35. [ Approximate median age in some parts of the UK - override as needed for your game ]
[Distinctive features are varied enough to warrant implementation in individual games]
[TODO: Implement professions]

Section 3 - Characteristics

Section 4 - Characteristic Rolls

[The reason to have a table of characteristics instead of tracking them as raw numbers is so we can roll against Characteristics as a specific type which is more ergonomic]
Characteristic is a kind of value. The characteristics are defined by the Table of Characteristics.

Table of Characteristics
Characteristic	Abbreviation	Default
strength	"STR"	10
constitution	"CON"	10
size	"SIZ"	10
intelligence	"INT"	10
power	"POW"	10
dexterity	"DEX"	10
appearance	"APP"	10

Table of Character Characteristics
CharacterCharacteristic (text)	Points (number)
--	--

A characteristic roll is a kind of value. The characteristic rolls are defined by the Table of Characteristic Rolls.

Table of Characteristic Rolls
Roll		Characteristic (characteristic)
effort		strength
stamina		constitution
idea		intelligence
luck		power
agility		dexterity
charisma		appearance

To decide which number is the (C - characteristic) value of (P - a person):
	Let LP be "[P]-[C]";
	Let T be the Table of Character Characteristics;
	If LP is a CharacterCharacteristic listed in T:
		choose the row with a CharacterCharacteristic of LP in the Table of Character Characteristics;
		decide on the Points entry;
	otherwise:
		decide on the Default of C.
		
To set the (C - characteristic) value of (P - a person) to (N - number):
	Let LP be "[P]-[C]";
	If LP is a CharacterCharacteristic listed in Table of Character Characteristics:
		choose the row with a CharacterCharacteristic of LP in the Table of Character Characteristics;
		Now the Points entry is N;
	Otherwise:
		say "Oh dear, something tried to set the [C] characteristic of [P] to [N], but that character and characteristic pairing was not authored. Please contact your friendly local game developer and notify them of this bug."
		
To set (P - a person)'s (C - characteristic) value to (N - number): [ A natural alias of the above command ]
	set the C value of P to N.

[ Context variables set before the penalty rulebook fires, so Ch 5 can read them. ]
The characteristic roll context roll is a characteristic roll that varies.
The characteristic roll context person is a person that varies.

[ Rulebook hook: rules add modifiers to the effective value. Default is zero. ]
The characteristic roll penalty rules is a rulebook producing a number.
Last characteristic roll penalty rule: rule succeeds with result 0.

To decide which result is the (R - characteristic roll) roll for (P - a person) - (D - skill roll difficulty) :
	now the characteristic roll context roll is R;
	now the characteristic roll context person is P;
	let rolled val be a random number from 1 to 100;
	let C be the Characteristic of R;
	let effective value be the C value of P * 5;
	let modifier be the number produced by the characteristic roll penalty rules;
	now effective value is effective value + modifier;
	if effective value < 0:
		now effective value is 0;
	if D is impossible:
		decide on failure;
	if D is easy:
		let effective value be effective value times 2;
	otherwise if D is very difficult:
		let effective value be effective value divided by 4;
	otherwise if D is difficult:
		let effective value be effective value divided by 2;
	if BRP Verbosity is true:
		say "[subject P] rolled [rolled val] against an effective [R] value of [effective value] (Difficulty: [D]).[paragraph break]" in sentence case;
	if rolled val <= 0.2 times effective value:
		decide on special;
	otherwise if rolled val <= effective value:
		decide on success;
	otherwise if effective value <= 10 and rolled val >= 96:
		decide on fumble;
	otherwise if effective value <= 30 and rolled val >= 97:
		decide on fumble;
	otherwise if effective value <= 50 and rolled val >= 98:
		decide on fumble;
	otherwise if effective value <= 70 and rolled val >= 99:
		decide on fumble;
	otherwise if rolled val is 100:
		decide on fumble;
	otherwise:
		decide on failure.
		
To decide which result is the (R - characteristic roll) roll for (P - a person):
	decide on the R roll for P - normal.

Section 5 - Derived Characteristics

A person has a number called move. The move of a person is usually 10. [The default for humans]
A person has a number called maximum hit points.
To decide what number is the maximum power points of (P - person):
	decide on the power value of P.
To decide what number is the damage bonus of (P - person):
	let i be the strength value of P + the size value of P;
	decide on the result of the damage modifier corresponding to a STRSIZ of i in Table 2.5.1.

A person has a number called current hit points.

When play begins:
	repeat with P running through people:
		now the maximum hit points of P is the size value of P + the constitution value of P / 2;
		now the current hit points of P is the maximum hit points of P.

Table 2.5.1 - Damage Bonus
STRSIZ	Damage Modifier
2	-1d6
3	-1d6
4	-1d6
5	-1d6
6	-1d6
7	-1d6
8	-1d6
9	-1d6
10	-1d6
11	-1d6
12	-1d6
13	-1d4
14	-1d4
15	-1d4
16	-1d4
17	0d6
18	0d6
19	0d6
20	0d6
21	0d6
22	0d6
23	0d6
24	0d6
25	1d4
26	1d4
27	1d4
28	1d4
29	1d4
30	1d4
31	1d4
32	1d4
33	1d6
34	1d6
35	1d6
36	1d6
37	1d6
38	1d6
39	1d6
40	1d6
41	2d6
42	2d6
43	2d6
44	2d6
45	2d6
46	2d6
47	2d6
48	2d6
49	2d6
50	2d6
51	2d6
52	2d6
53	2d6
54	2d6
55	2d6
56	2d6

Section 6 - Skills

Skill is a kind of value. The skills are defined by the Table of Skills.
A skillcategory is a kind of value. The skillcategories are physical, perception, and general.

[The reason for the table rather than making skill a number is that we want to perform many operations involving skills (making skill rolls, contests, and so on), and we need to be able to reference skills by name, especially to enable games to extend the skill list and have all the skill mechanics work seamlessly with their new skills]
Table of Skills
Skill	Skill Base Chance	Skill Category
Appraise	15	general
Art	5	general
Bargain	5	general
Brawl	25	general
Climb	40	physical
Command	5	general
Craft	5	general
Demolition	1	general
Disguise	1	general
Dodge	0	physical
Drive	20	general
Etiquette	5	general
Fast Talk	5	general
Fine Manipulation	5	physical
First Aid	30	general
Fly	0	general
Gaming	0	general
Grapple	25	general
Heavy Machine	1	general
Hide	10	physical
Insight	5	general
Jump	25	physical
Knowledge	5	general
Language Own	0	general
Language Other	0	general
Listen	25	perception
Literacy	0	general
Martial Arts	1	general
Medicine	5	general
Navigate	10	general
Perform	5	general
Persuade	15	general
Pilot	1	general
Projection	0	general
Psychotherapy	1	general
Repair	15	general
Research	25	general
Ride	5	general
Science	1	general
Sense	10	general
Sleight of Hand	5	physical
Spot	25	perception
Status	15	general
Stealth	10	physical
Strategy	1	general
Swim	25	physical
Teach	10	general
Technical Skill	0	general
Throw	25	physical
Track	10	general


Table of Character Skills
CharacterSkill (text)	Points (number)
--	--


To set the (S - skill) rating of (P - a person) to (N - number):
	Let LP be "[P]-[S]";
	If LP is a CharacterSkill listed in Table of Character Skills:
		choose the row with a CharacterSkill of LP in the Table of Character Skills;
		Now the Points entry is N;
	Otherwise:
		say "Oh dear, something tried to set the skill points of [P] in [S] to [N], but that character and skill pairing was not authored. Please contact your friendly local game developer and notify them of this bug."

To decide which number is the (S - skill) level of (T - a thing):
	say "<ERROR: You cannot get the skill level of a non-person.>";
	decide on 0.

A person can be naturally flying or technologically flying. A person is usually technologically flying.

To decide which number is the base chance of (S - skill) for (P - a person):
	if S is dodge: 
		decide on the dexterity value of P * 2;
	if S is gaming: 
		decide on (the intelligence value of P) + (the power value of P);
	if S is language own: 
		decide on the intelligence value of P * 5;
	if S is language other: 
		decide on 0;
	if S is literacy: 
		decide on the intelligence value of P * 5;
	if S is projection: 
		decide on the dexterity value of P * 2;
	if S is fly:
		if P is naturally flying: 
			decide on the dexterity value of P * 4;
		decide on the dexterity value of P / 2;
	decide on the skill base chance of S.

To decide which number is the (S - skill) rating of (P - a person):
	Let LP be "[P]-[S]";
	Let T be the Table of Character Skills;
	If LP is a CharacterSkill listed in T:
		choose the row with a CharacterSkill of LP in the Table of Character Skills;
		decide on the Points entry;
	otherwise:
		decide on the base chance of S for P. [If the skill's not authored for the person, it's untrained]

To increment the (S - skill) rating of (P - a person):
	set the S rating of P to the S level of P + 1.

Section 7 - Professions and Professional Skills

[TODO: This is basically character creation stuff - first, pick a profession, then assign 300 skill points to its professional skills]

Section 8 - Personal Skills

To decide which number is the maximum personal skill points of (P - person):
	decide on the intelligence value of P * 10.
	
[TODO: Assign personal skill points during character creation]

Section 9 - Equipment

[Everything in this section is game-specific, so not implemented here]

Section 10 - Final Touches

[Also game-specific, but consider mechanics involving origin, family, education, religion, past actions, or goals]

BRP Chapter 2 Character Creation ends here.
