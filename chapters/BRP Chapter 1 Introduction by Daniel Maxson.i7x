Version 1 of BRP Chapter 1 Introduction by Daniel Maxson begins here.

Chapter 1 - Introduction

Section 1 - Legal Licensing Stuff

[
This product is licensed under the ORC License held in the License of Congress at TX-307-067 and available online at various locations including www.chaosium.com/orclicense, www.azoralaw.com/orclicense, www.gencon.com/orclicense and others. All warranties are disclaimed as set forth therein.

Attribution: 
	BRP: Universal Engine
	Chaosium
	With a very few exceptions (trademarked terms), the text of BASIC ROLEPLAYING: UNIVERSAL GAME ENGINE is available for personal and commercial use under the ORC license. The reproduction of artwork, illustrations, graphic design, and trade dress from this book for the purposes of personal or corporate profit, by photographic, optical, electronic, or other media or methods of storage and retrieval, is prohibited.
	
Reserved Material: No original content of this extension is reserved.

Expressly Designated Licensed Material: Any original content of this extension not licensed from Chaosium is expressly licensed under the ORC License.
]

[Figure of the BRP ORC Logo is the file "brplogo.png" ("The logo of Chaosium's Basic Roleplaying System Reference Document").
When play begins:
	display the Figure of the BRP ORC Logo.]

Section 2 - Dice

A die roll is a kind of value. -3d100 specifies a die roll with parts amount and sides.

To decide which number is the result of (the roll - a die roll):
	let dice rolled be 0;
	let sum be 0;
	let amount be the amount part of the roll;
	if amount >= 0:
		while dice rolled is less than amount:
			let rolled val be a random number from 1 to the sides part of the roll;
			let sum be sum + rolled val;
			let dice rolled be dice rolled + 1;
	otherwise:
		let n be 0 - amount;
		while dice rolled is less than n:
			let rolled val be a random number from 1 to the sides part of the roll;
			let sum be sum - rolled val;
			let dice rolled be dice rolled + 1;
	decide on sum.

To decide which number is the maximum of (DR - a die roll):
	let amount be the amount part of DR;
	if amount < 0:
		decide on amount;
	decide on amount * (the sides part of DR).

BRP Chapter 1 Introduction ends here.
