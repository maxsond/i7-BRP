Version 1 of BRP Chapter 0 Preamble by Daniel Maxson begins here.

Chapter 0 - Preamble

Section 1 - Acknowledgements

[ Thanks to Chaosium for the BRP SRD that allows this project to exist ]
[ Thanks to Andrew Plotkin for helping work around a bug in table traversal ]

Section 2 - Utilities

To say subject (P - a person):
	if P is the player, say "You";
	otherwise say "[The P]".

Section 3 - Core Types

A result is a kind of value. The results are special, success, failure, and fumble.

A skill roll difficulty is a kind of value. The skill roll difficulties are easy, normal, difficult, very difficult, and impossible.

BRP Verbosity is initially true. [ Controls whether BRP rolls are printed during play ]

Section 4 - Testing

[ Seeds the random-number generator with a fixed value for deterministic test runs.
  Inform 7 provides the phrase but no built-in player command. ]
Seeding rng is an action applying to one number.
Understand "brp seed [number]" as seeding rng.
Carry out seeding rng:
	seed the random-number generator with the number understood;
	say "(Seed set to [the number understood].)".

BRP Chapter 0 Preamble ends here.
