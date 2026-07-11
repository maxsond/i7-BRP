Version 1 of BRP Chapter 3 System by Daniel Maxson begins here.

Include BRP Chapter 0 Preamble by Daniel Maxson.
Include BRP Chapter 1 Introduction by Daniel Maxson.
Include BRP Chapter 2 Character Creation by Daniel Maxson.

Chapter 3 - System

Section 1 - Success or Failure?

To decide which result is a BRP roll of (N - number) labeled (L - text) for (P - person) - (D - skill roll difficulty):
	if D is impossible:
		decide on failure;
	let rating be N;
	if D is easy:
		let rating be rating * 2;
	otherwise if D is very difficult:
		let rating be rating / 4;
	otherwise if D is difficult:
		let rating be rating / 2;
	let rolled val be a random number from 1 to 100;
	if BRP Verbosity is true:
		say "[subject P] rolled [rolled val] against an effective [L] value of [rating] (Difficulty: [D]).[paragraph break]" in sentence case;
	if rolled val <= rating / 5:
		decide on special;
	otherwise if rolled val <= rating:
		decide on success;
	otherwise if rating <= 10 and rolled val >= 96:
		decide on fumble;
	otherwise if rating <= 30 and rolled val >= 97:
		decide on fumble;
	otherwise if rating <= 50 and rolled val >= 98:
		decide on fumble;
	otherwise if rating <= 70 and rolled val >= 99:
		decide on fumble;
	otherwise if rolled val is 100:
		decide on fumble;
	otherwise:
		decide on failure.

[ Context variables set before the effective rating rulebook fires, so Ch 5 can read them. ]
The skill roll context skill is a skill that varies.
The skill roll context person is a person that varies.

[ Rulebook hook: rules return the effective skill rating. Default is the base rating with no modifiers. ]
The skill roll effective rating rules is a rulebook producing a number.
Last skill roll effective rating rule:
	let S be the skill roll context skill;
	let P be the skill roll context person;
	rule succeeds with result (the S rating of P).

To decide which result is the (S - skill) result for (P - person) - (D - skill roll difficulty):
	now the skill roll context skill is S;
	now the skill roll context person is P;
	let effective be the number produced by the skill roll effective rating rules;
	decide on a BRP roll of effective labeled "[S] skill" for P - D.

To decide which result is the (S - skill) result for (P - person):
	decide on the S result for P - normal.

Section 2 - Skill Rolls

Section 3 - Skill vs Skill

[A stalemate is when both parties fail. A tie is when both parties achieve an equal degree of success.]
[In the event of a tie, the person with the highest rating in the skill wins.]
[Defeat is when A loses to B, or in other words is a victory for B.]
A contest result is a kind of value. The contest results are contest stalemate, contest tied, contest won, and contest lost.

To decide which contest result is the result of a contest between (A - person) using (SA - skill) and (B - person) using (SB - skill):
	let AR be the SA result for A;
	let BR be the SB result for B;
	if AR is special:
		if BR is special:
			if the SA rating of A is greater than the SB rating of B:
				decide on contest won;
			else if the SB rating of B is greater than the SA rating of A:
				decide on contest lost;
			else:
				decide on contest tied;
		else:
			if BRP Verbosity is true:
				say "[no-time][The printed name of A] won the contest using [SA] against [the printed name of B] using [SB].";
			decide on contest won;
	if AR is success:
		if BR is special:
			say "[no-time][The printed name of A] lost the contest using [SA] against [the printed name of B] using [SB].";
			decide on contest lost;
		else if BR is failure or BR is fumble:
			say "[no-time][The printed name of A] won the contest using [SA] against [the printed name of B] using [SB].";
			decide on contest won;
		else:
			if the SA rating of A is greater than the SB rating of B:
				say "[no-time][The printed name of A] won the contest using [SA] against [the printed name of B] using [SB].";
				decide on contest won;
			else if the SB rating of B is greater than the SA rating of A:
				say "[no-time][The printed name of A] lost the contest using [SA] against [the printed name of B] using [SB].";
				decide on contest lost;
			else:
				say "[no-time][The printed name of A] tied in the contest using [SA] against [the printed name of B] using [SB].";
				decide on contest tied;
	if AR is failure or AR is fumble:
		if BR is failure or BR is fumble:
			say "[no-time][The printed name of A] stalemated in the contest using [SA] against [the printed name of B] using [SB].";
			decide on contest stalemate;
		else:
			say "[no-time][The printed name of A] lost the contest using [SA] against [the printed name of B] using [SB].";
			decide on contest lost.
			

Section 4 - The Resistance Table

A resistance result is a kind of value. The resistance results are resistance overcome, resistance held, and impossible resistance.

To decide which resistance result is the resistance result for (attacker - a number) against (defender - a number):
	let D be defender - attacker;
	let target be 50;
	if D >= 10:
		if BRP Verbosity is true:
			say "[no-time]Resistance check is impossible. Defender: [defender] >= 10 + Attacker: [attacker].";
		decide on impossible resistance;
	else:
		if attacker > defender:
			now target is 50 + (attacker - defender) times 5;
		else if defender > attacker:
			now target is 50 - (defender - attacker) times 5;
	let DR be the result of 1d100;
	if DR <= target:
		if BRP Verbosity is true:
			say "[no-time]Resistance overcome by Attacker: [attacker] vs Defender: [defender] - Roll of [DR] against [target].";
		decide on resistance overcome;
	else:
		if BRP Verbosity is true:
			say "[no-time]Resistance held by Defender: [defender] vs Attacker: [attacker] - Roll of [DR] against [target].";
		decide on resistance held.

Section 5 - Experience

[Because in the TTRPG implementation this is given at the end of an adventure rather than every time the skill is used, this is left for the game designer to trigger at the time they deem appropriate for their game.]

To decide which number is a BRP experience roll for (P - person) at (current - number) labeled (L - text):
	if BRP verbosity is true:
		say "[line break]Rolling for [the printed name of P] to gain experience in [L]." in sentence case;
	let DR be the result of 1d100;
	if DR > current:
		let points be the result of 1d6;
		if BRP verbosity is true:
			say "[line break][subject P] gained [points] in [L], which is now [current + points].[line break]";
		decide on points;
	if BRP verbosity is true:
		say "[line break][subject P] failed the d100 roll to increase experience in [L]: [DR] <= [current].[line break]";
	decide on 0.

To give (P - a person) experience in (S - a skill):
	let gain be a BRP experience roll for P at (the S rating of P) labeled "[S] skill";
	if gain > 0:
		set the S rating of P to the S rating of P + gain.

BRP Chapter 3 System ends here.
