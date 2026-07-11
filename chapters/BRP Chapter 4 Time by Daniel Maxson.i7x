Version 1 of BRP Chapter 4 Time by Daniel Maxson begins here.

[ VTC enables us to simulate the time different skill uses and combat take per the BRP rules ]
Include Variable Time Control by Eric Eve.

Chapter 4 - Time

Section 1 - Narrative Time

[Narrative time is the time it takes a player to read and consider what the game has presented - this is 'implemented' in the real world, not in Inform.]

Section 2 - The Turn

[A turn in BRP is five minutes]
[Some actions, mostly combat-related, take less time (see 'The Combat Round')]
[Other actions may take longer (see 'Skill Time')]

Section 3 - The Combat Round

[ Tracks the current phase of the turn sequence. Replaces the old combat mode boolean. ]
A combat round state is a kind of value. The combat round states are peace, combat, player choosing, reactions, and concluding.

The combat status is a combat round state that varies. The combat status is peace.

To enable combat mode:
	now the combat status is combat;
	[ Combat rounds in BRP are 12 seconds long; the ATTACK system takes no time per action
	  and adds 12 s explicitly at round end, but keep this as a safe fallback. ]
	now seconds_per_turn is 12.

To disable combat mode:
	now the combat status is peace;
	[ Turns in BRP take 5 minutes by default ]
	now seconds_per_turn is 300.

Section 4 - Skill Time

[There is no uniform time that using a particular skill takes, necessarily (e.g. using the art skill can take anywhere from 5 minutes to many days depending on what exactly is happening in the narrative) - as a game author, use Variable Time Control extension to progress time an appropriate amount when performing skill checks]

Section 5 - Testing

[ Advance in-game time by N days by telling VTC to record N * 86400 seconds elapsed
  this turn. The track-elapsed-game-time rule in Chapter 5 translates that into
  day-counter increments; every-turn rules (e.g. natural healing) fire normally. ]
Advancing days is an action applying to one number.
Understand "brp advance [number] day" as advancing days.
Understand "brp advance [number] days" as advancing days.
Carry out advancing days:
	now seconds_used is true;
	now seconds is the number understood * 86400;
	say "(Advanced [the number understood] day[s].)".

BRP Chapter 4 Time ends here.
