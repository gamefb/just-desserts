extends RefCounted
## The regulars.
##
## kind          : "rude" (deserves it), "nice" (feed them properly) or
##                 "inspector" (a health inspector pretending to be rude).
## grudge        : why the chef does or doesn't like them.
## taste / looks : how good the dish must be before they'll eat it.
## tough         : how much Queasy their stomach shrugs off.
## weak_options  : possible weak spots as [tag, clue]. One is picked per game,
##                 and the clue is all the player gets.
## crave_options : possible cravings as [tag, clue], picked the same way.
## dishes        : what they might order (empty = anything on the menu).
##
## Portraits live in res://assets/customers/<id>_<idle|yum|sick|angry>.png.

const ALL := {
	# ------------------------------------------------------------------ rude
	"chad": {
		"name": "Chad", "title": "Crypto Bro", "kind": "rude",
		"grudge": "Snapped his fingers at you. Twice.",
		"greeting": "Yo, kitchen guy! Chop chop. I've got a call with my blockchain.",
		"thought": "He snapped. His. Fingers. At ME.",
		"taste": 6, "looks": 5, "tough": 6,
		"weak_options": [
			["dairy", "No milk stuff, bro. Dairy and I had a falling out at the protein shake bar."],
			["spicy", "And keep it mild. My gut can't handle spice. Mild is a power move."],
		],
		"crave_options": [
			["greasy", "Make it extra greasy. I'm bulking."],
			["sugary", "Throw something sweet on there. Every day is cheat day."],
		],
		"dishes": ["burger", "taco"],
	},
	"whitlock": {
		"name": "Mrs. Whitlock", "title": "Wants the Manager", "kind": "rude",
		"grudge": "Asked for your manager before she sat down.",
		"greeting": "I'd like to speak to whoever is responsible for... all of this.",
		"thought": "I AM the manager, Mrs. Whitlock. And the chef. And your problem.",
		"taste": 7, "looks": 6, "tough": 6,
		"weak_options": [
			["seafood", "No fish. Seafood disagrees with me. Most things do."],
			["greasy", "Nothing greasy. My stomach files complaints faster than I do."],
		],
		"crave_options": [
			["dairy", "Extra cheese or cream. I've earned it."],
			["spicy", "And make it spicy. I enjoy conflict."],
		],
		"dishes": ["pasta", "chowder"],
	},
	"pemberton": {
		"name": "Mr. Pemberton", "title": "Self-Appointed Critic", "kind": "rude",
		"grudge": "Called your menu 'brave'. Did air quotes.",
		"greeting": "I have reviewed nearly nine restaurants. Astonish me.",
		"thought": "Oh, you'll be astonished.",
		"taste": 8, "looks": 7, "tough": 5,
		"weak_options": [
			["sugary", "Nothing sugary. Sweetness is a crutch, and it wrecks my delicate system."],
			["dairy", "Go easy on the dairy. My constitution is as refined as my palate."],
		],
		"crave_options": [
			["seafood", "A touch of seafood shows ambition."],
			["spicy", "I expect some heat. Bland food is for cowards."],
		],
		"dishes": [],
	},
	"dex": {
		"name": "Dex", "title": "Speakerphone Guy", "kind": "rude",
		"grudge": "Took a speakerphone call at the counter. Ordered by pointing.",
		"greeting": "No, YOU hang up. Hang on. (points at menu) That. No, THAT.",
		"thought": "The whole diner now knows about Dex's rash.",
		"taste": 5, "looks": 4, "tough": 7,
		"weak_options": [
			["greasy", "Not too greasy, it wrecks me. (No, Mom, I'm talking to the food guy.)"],
			["seafood", "And no fish. Fish made me hurl at Kyle's wedding. (Yes, Mom, THAT wedding.)"],
		],
		"crave_options": [
			["spicy", "Make it hot. Like, stupid hot."],
			["sugary", "Put something sweet on it, whatever."],
		],
		"dishes": ["burger", "taco"],
	},
	"tiffany": {
		"name": "Tiffany", "title": "Influencer", "kind": "rude",
		"grudge": "Asked for a free meal in exchange for 'exposure'.",
		"greeting": "Hiii! So I have eleven thousand followers? So this is basically a collab.",
		"thought": "She stood on a chair to photograph the salt shaker.",
		"taste": 5, "looks": 8, "tough": 5,
		"weak_options": [
			["greasy", "Nothing greasy! Grease makes me break out AND throw up."],
			["spicy", "No spice! One jalapeno and I'm on the floor. It's, like, a medical thing."],
		],
		"crave_options": [
			["sugary", "It has to be sweet and cute. For the content."],
			["dairy", "Ooh, something creamy! Creamy is trending."],
		],
		"dishes": ["sundae", "taco", "pasta"],
	},
	"rick": {
		"name": "Coach Rick", "title": "Youth Soccer Dad", "kind": "rude",
		"grudge": "Called you 'chief' and clapped at you to hustle.",
		"greeting": "Let's GO, chief! Hustle! Champions don't wait for lunch!",
		"thought": "He clapped. Like I'm a nine-year-old goalie.",
		"taste": 6, "looks": 4, "tough": 8,
		"weak_options": [
			["dairy", "Skip the dairy. Coach's gut can't run the lactose play anymore."],
			["sugary", "No sugar! Sugar is how you lose State. Also it wrecks my stomach."],
		],
		"crave_options": [
			["greasy", "Give me the greasy stuff. Coach needs fuel."],
			["seafood", "Got any seafood? Fish is brain food, chief."],
		],
		"dishes": ["burger", "chowder", "taco"],
	},
	"bart": {
		"name": "Bartholomew", "title": "Line Cutter", "kind": "rude",
		"grudge": "Cut in front of a nun. Winked about it.",
		"greeting": "I was basically already in line. Spiritually.",
		"thought": "Sister Agnes is STILL waiting.",
		"taste": 6, "looks": 5, "tough": 6,
		"weak_options": [
			["spicy", "Nothing spicy. I once cried at a mild salsa, and then it got worse."],
			["seafood", "Hold the seafood. Shellfish and I are not on speaking terms."],
		],
		"crave_options": [
			["dairy", "Smother it in cheese. I deserve to go first AND have cheese."],
			["greasy", "The greasier the better. Life's short, lines are long."],
		],
		"dishes": [],
	},
	"gwen": {
		"name": "Gwen", "title": "Tips in Advice", "kind": "rude",
		"grudge": "Last time, her tip was a note that said 'smile more'.",
		"greeting": "Oh, it's you again. Have you considered smiling? It's free.",
		"thought": "I'm smiling now, Gwen.",
		"taste": 7, "looks": 6, "tough": 5,
		"weak_options": [
			["sugary", "Nothing sugary. Sweets go right through me. Unlike my feedback."],
			["greasy", "And not greasy. Grease upsets my stomach AND my aura."],
		],
		"crave_options": [
			["seafood", "I'd like something from the sea. Classy, unlike this place."],
			["dairy", "Plenty of cheese. Cheese never judges me."],
		],
		"dishes": ["pasta", "chowder", "sundae"],
	},
	"trent": {
		"name": "Trent", "title": "Explains Things", "kind": "rude",
		"grudge": "Explained to you how a stove works.",
		"greeting": "Quick tip: the key to cooking is heat. Write that down.",
		"thought": "Twenty years in kitchens. Thanks, Trent.",
		"taste": 6, "looks": 5, "tough": 7,
		"weak_options": [
			["seafood", "No seafood. Fun fact: my stomach rejects it. Most people don't know that about me."],
			["dairy", "Actually, hold the dairy. It ruins my whole afternoon. That's just science."],
		],
		"crave_options": [
			["spicy", "Make it properly spicy. I'll explain the Scoville scale while you work."],
			["greasy", "Actually, grease is where the flavor lives. Use lots."],
		],
		"dishes": ["burger", "taco", "pasta"],
	},
	"vandersloot": {
		"name": "Ms. Vandersloot", "title": "HOA President", "kind": "rude",
		"grudge": "Measured your sign and issued you a 'citation'.",
		"greeting": "Your awning is four inches too cheerful. I'll eat here while I document it.",
		"thought": "She fined a kid's lemonade stand. I saw it.",
		"taste": 7, "looks": 7, "tough": 6,
		"weak_options": [
			["spicy", "Nothing spicy. Spice is not permitted under my bylaws. Or my stomach."],
			["sugary", "No sugar. It gives me the jitters and then... regrets."],
		],
		"crave_options": [
			["seafood", "Seafood, please. It is the only orderly protein."],
			["dairy", "A proper cream or cheese. Uniform. Beige. Compliant."],
		],
		"dishes": ["chowder", "pasta"],
	},
	"prescott": {
		"name": "Prescott", "title": "Trust Fund Kid", "kind": "rude",
		"grudge": "Said 'keep the change', then said 'just kidding'.",
		"greeting": "Daddy owns the building next door. And soon this one. Feed me.",
		"thought": "He asked for his change back in 'nicer bills'.",
		"taste": 7, "looks": 7, "tough": 4,
		"weak_options": [
			["greasy", "Nothing greasy. My private doctor says my tummy is 'heirloom quality'."],
			["dairy", "No dairy, unless it's from our family cow. It isn't? Then no."],
		],
		"crave_options": [
			["sugary", "Something sweet. Nanny always gave me sweets."],
			["seafood", "Seafood. I summer near the ocean, so I have opinions."],
		],
		"dishes": ["sundae", "pasta", "chowder"],
	},
	"gary": {
		"name": "Gary", "title": "Your Old Landlord", "kind": "rude",
		"grudge": "Kept your deposit for 'emotional damage to the carpet'.",
		"greeting": "Hey, I know you! Apartment 4B. You still owe me for that lightbulb.",
		"thought": "FOUR HUNDRED DOLLARS, GARY.",
		"taste": 5, "looks": 4, "tough": 7,
		"weak_options": [
			["seafood", "No fish. Reminds me of the smell in 4B. Also it destroys me."],
			["spicy", "Easy on the spice. I've got a landlord's ulcer."],
		],
		"crave_options": [
			["greasy", "Extra greasy. Like my lease agreements."],
			["sugary", "Something sweet. It's the only joy that doesn't need maintenance."],
		],
		"dishes": ["burger", "taco", "chowder"],
	},
	# ------------------------------------------------------------------ nice
	"opal": {
		"name": "Grandma Opal", "title": "Sweet Old Lady", "kind": "nice",
		"grudge": "Called you 'dear' and complimented your hat.",
		"greeting": "Take your time, dear. Whatever you make will be lovely.",
		"thought": "Protect her at all costs.",
		"taste": 5, "looks": 4, "tough": 3,
		"weak_options": [
			["dairy", "Just no dairy, sweetheart. Doctor's orders."],
			["spicy", "Nothing spicy, dear. My poor tummy can't take the heat."],
		],
		"crave_options": [
			["sugary", "I do have a sweet tooth. Don't tell my doctor."],
			["seafood", "A little seafood would be a treat. My Harold loved fishing."],
		],
		"dishes": ["sundae", "chowder", "pasta"],
	},
	"miguel": {
		"name": "Miguel", "title": "Delivery Driver", "kind": "nice",
		"grudge": "Held the door for three people. Said please.",
		"greeting": "Hey chef! Smells amazing in here. No rush, I'm on break.",
		"thought": "A polite customer? In MY diner?",
		"taste": 5, "looks": 4, "tough": 4,
		"weak_options": [
			["seafood", "Heads up, fish and shellfish mess me up bad. Thanks for asking!"],
			["greasy", "Could you go light on the grease? Long drive ahead, sensitive stomach."],
		],
		"crave_options": [
			["spicy", "If you can make it spicy, you're my hero."],
			["dairy", "Extra cheese, if it's not too much trouble!"],
		],
		"dishes": ["taco", "burger"],
	},
	"sam": {
		"name": "Sam", "title": "Very Tired Dad", "kind": "nice",
		"grudge": "Apologized for his toddler. The toddler was asleep.",
		"greeting": "Sorry. Sorry about the stroller. Is this seat okay? Sorry.",
		"thought": "This man needs a meal and a nap.",
		"taste": 4, "looks": 3, "tough": 4,
		"weak_options": [
			["sugary", "Nothing sugary, please, it makes me ill. And if I crash, the baby wins."],
			["spicy", "Not spicy, sorry. My stomach's been a mess since the baby came."],
		],
		"crave_options": [
			["greasy", "Anything greasy. I haven't had a hot meal since March."],
			["dairy", "Something cheesy? Sorry. If that's okay."],
		],
		"dishes": ["burger", "pasta"],
	},
	"priya": {
		"name": "Priya", "title": "Nurse on a Double", "kind": "nice",
		"grudge": "Tipped in advance. Thanked the dishwasher by name.",
		"greeting": "Hi! Long shift. You're a lifesaver, and I know lifesavers.",
		"thought": "She has seen enough sick people today.",
		"taste": 5, "looks": 5, "tough": 4,
		"weak_options": [
			["greasy", "Nothing greasy, please? It sits badly, and I've got twelve more hours on my feet."],
			["dairy", "No dairy for me, thanks. It never ends well."],
		],
		"crave_options": [
			["spicy", "Spicy would be perfect. It keeps me awake."],
			["seafood", "Ooh, do you have seafood? That would make my day."],
		],
		"dishes": ["chowder", "taco", "pasta"],
	},
	"walt": {
		"name": "Walt", "title": "Retired Mailman", "kind": "nice",
		"grudge": "Told you a joke. It was actually good.",
		"greeting": "Forty years of delivering mail, and nobody delivers like this place!",
		"thought": "Walt gets the good stuff. Walt always gets the good stuff.",
		"taste": 5, "looks": 4, "tough": 4,
		"weak_options": [
			["spicy", "No spice, though. The ol' stomach can't take it."],
			["seafood", "Skip the seafood. Had a bad clam in '82. Never forgave it."],
		],
		"crave_options": [
			["sugary", "Something sweet, if you've got it. Life's short!"],
			["greasy", "A little grease never hurt a mailman."],
		],
		"dishes": ["burger", "sundae", "chowder"],
	},
	# ------------------------------------------------------------ inspectors
	"norm": {
		"name": "Norm L. Guy", "title": "Regular Customer", "kind": "inspector",
		"grudge": "Sniffed your counter. Wrote something down.",
		"greeting": "Greetings, fellow food eater. Your floors are sticky and so is your attitude.",
		"thought": "Rude. But why is he carrying a thermometer?",
		"tell": "Unrelated: at what temperature do you store your poultry? Asking for a friend.",
		"taste": 5, "looks": 5, "tough": 5,
		"weak_options": [],
		"crave_options": [
			["dairy", "I enjoy cheese, like a normal person."],
			["greasy", "I will have something greasy, as civilians do."],
		],
		"dishes": [],
	},
	"dot": {
		"name": "Dot Ordinary", "title": "Just Hungry, Honest", "kind": "inspector",
		"grudge": "Called your kitchen 'a situation'.",
		"greeting": "This place is filthy and I, a random citizen, am hungry. Ignore the clipboard.",
		"thought": "So rude! ...Is that a badge under her scarf?",
		"tell": "I'll just be noting down everything you do. And where is your hand-washing sink?",
		"taste": 6, "looks": 5, "tough": 5,
		"weak_options": [],
		"crave_options": [
			["seafood", "Seafood, please. Kept below forty degrees, I trust."],
			["sugary", "Something sweet. I'll be checking the expiry date, for fun."],
		],
		"dishes": [],
	},
}


static func ids_of_kind(kind: String) -> Array:
	return ALL.keys().filter(func(id: String) -> bool: return ALL[id]["kind"] == kind)


static func portrait_path(id: String, expression: String) -> String:
	return "res://assets/customers/%s_%s.png" % [id, expression]
