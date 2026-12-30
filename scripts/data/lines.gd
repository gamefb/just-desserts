extends RefCounted
## All the outcome text: narration, reviews, tips and end-of-week ranks.
## "{dish}", "{name}" and "{ingredient}" are filled in by the game.

const NARRATION := {
	"rejected": [
		"\"I'm not eating that.\" The plate comes back untouched.",
		"One look, one sniff, one wrinkled nose. Sent back.",
		"They poke it with a fork like it owes them money. Sent back.",
	],
	"rejected_dodgy": [
		"They lift the {ingredient} with a fork and stare at it. Then at you.",
		"\"Is that... {ingredient}?\" The plate comes back. So do some questions.",
	],
	"revenge_1": [
		"They clean the plate. Halfway to the door, their stomach starts composing whale song.",
		"Delicious, they say. Then comes a long, thoughtful gurgle.",
	],
	"revenge_2": [
		"They finish every bite, stand up, go pale green, and discover what running is.",
		"Mid-compliment, their eyes go wide. The bathroom door slams.",
	],
	"revenge_3": [
		"They ask for seconds. Their stomach vetoes the motion. See you next week, maybe.",
		"A standing ovation, a gurgle like a draining bathtub, and a very fast taxi home.",
	],
	"escaped": [
		"They enjoy it and leave feeling GREAT. Disgusting.",
		"Not even a hiccup. Their stomach is stronger than your spite.",
		"They burp, smile and leave. Revenge denied.",
	],
	"karma": [
		"They clean the plate and thank you twice. Your cold heart flickers.",
		"A good meal for a good person. Balance is restored.",
		"They leave a tip AND stack their dishes. Unreal.",
	],
	"guilt": [
		"They turn green and apologize to YOU about it. You monster.",
		"They were NICE. And now they're in the bathroom. You monster.",
	],
	"passed": [
		"Off comes the disguise. \"Health Department. ...Spotless. Carry on, chef.\"",
		"A badge appears. \"Surprise inspection. Annoyingly, everything's fine.\"",
	],
	"written_up": [
		"A badge appears. \"Health Department. I KNEW that {ingredient} looked off.\"",
		"Off comes the disguise. \"Health Department. We need to talk about the {ingredient}.\"",
	],
	"written_up_clean": [
		"A badge appears. \"Health Department. Food doesn't make inspectors sick. Usually.\"",
	],
}

const REVIEWS := {
	"revenge": [
		"Best {dish} of my life. Unrelated: I have lived in my bathroom since Tuesday.",
		"Incredible flavors! Then a mysterious 24-hour bug. Must be going around.",
		"Five stars. Would have posted sooner but I was... indisposed.",
		"Gorgeous plating. My stomach made a sound like a haunted accordion, but that's probably stress.",
		"So good I wanted seconds. My body had other plans. Not the chef's fault!",
		"Stunning {dish}. I blame the gas station coffee I had afterwards.",
		"A triumph! Writing this from my bathroom floor. Total coincidence.",
		"Delicious. My doctor says it was 'something I ate', but he's never been here.",
	],
	"escaped": [
		"Honestly? Great {dish}. I feel fantastic.",
		"Pretty good. I'll be back. Often.",
		"Tasty. The chef kept staring at me while I ate, though.",
	],
	"karma": [
		"The kindest little diner in town. That {dish} fixed my whole week.",
		"Lovely food, lovely chef. Somebody give this place an award.",
		"Best lunch I've had in ages. I left feeling wonderful.",
	],
	"guilt": [
		"The {dish} was wonderful. I'm sure being sick all night was my own fault. Sorry!",
		"Great food! I got terribly ill, but I don't want to make a fuss.",
	],
	"rejected": [
		"I didn't even eat it. One star, because zero isn't an option.",
		"Sent it back. The chef watched me leave. Unsettling.",
	],
	"passed": [
		"Official inspection result: clean. Suspiciously clean. I'll be back.",
	],
	"written_up": [
		"Official inspection result: several violations and one new nightmare.",
	],
}

const TIER_NAMES := ["", "TUMMY RUMBLES", "BATHROOM SPRINT", "FULL SICK DAY"]

const OUTCOME_TITLES := {
	"rejected": "SENT BACK",
	"revenge": "REVENGE SERVED",
	"escaped": "THEY GOT AWAY",
	"karma": "GOOD KARMA",
	"guilt": "YOU MONSTER",
	"passed": "INSPECTION PASSED",
	"written_up": "WRITTEN UP!",
}

const DAY_TIPS := [
	"Rude customers get the special. Nice ones get the good stuff. Listen to what they say: it tells you what they love and what their stomach can't handle.",
	"Dodgy toppings raise suspicion. A weak spot does the job quietly: even clean toppings turn on a stomach that can't handle them.",
	"Too much heat? Serve a few honest meals. Every clean plate cools the health department down.",
	"Standards go up as word gets around. The better it tastes and looks, the less anyone blames the food.",
	"Last day. Somebody out there is still wearing a fake mustache. Check for clipboards.",
]

const RANKS := [
	[0, "Dishwasher of Mild Inconvenience", "Your enemies remain largely unbothered."],
	[600, "Line Cook of Low-Grade Spite", "A few stomachs remember your name."],
	[1100, "Sous-Chef of Sweet Revenge", "Rudeness now carries a real risk in this town."],
	[1600, "Head Chef of Petty Cuisine", "They rave about the food. They never suspect the food."],
	[2100, "Five-Star Menace", "Every plate a masterpiece. Every grudge settled."],
]

const BUSTED_LINES := [
	"The health department finally connected the dots. And the dots were all in your diner.",
	"It turns out forty-one cases of 'something I ate' do add up.",
]


static func rank_for(score: int) -> Array:
	var best: Array = RANKS[0]
	for rank: Array in RANKS:
		if score >= rank[0]:
			best = rank
	return best
