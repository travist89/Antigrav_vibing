extends RefCounted

## Data-driven Checkpoint Persona Catalog for Broken Leg Sisyphus.
## Contains all 29 Adult & Old Personas (15 Increase, 14 Decrease) from the squad sheet
## plus 5 Young Tutorial Mechanic Personas, with visual recipes for 3D greeter models
## and optional local portrait paths (`res://assets/personas/<id>.jpg`).

const EFFECT_INCREASE := "increase"
const EFFECT_DECREASE := "decrease"
const EFFECT_YOUNG_MECHANIC := "young_mechanic"

const ADULT_INCREASE_PERSONAS: Array[Dictionary] = [
	{
		"id": "kleo_patra", "name": "Kleo Patra", "effect": EFFECT_INCREASE, "target_scale": 1.85,
		"narration": "Come closer, darling... one glance from the Queen of the Nile and your monument rises!",
		"ability": "COLOSSAL VAULT & MONSTER SMASH",
		"skin": Color(0.76, 0.56, 0.42), "hair": Color(0.06, 0.05, 0.08), "hair_style": "egyptian_bob",
		"outfit": Color(0.96, 0.92, 0.80), "outfit_accent": Color(0.95, 0.78, 0.22), "outfit_style": "royal_gown",
		"accessory": "gold_crown", "lip": Color(0.75, 0.14, 0.18), "body_w": 1.04,
	},
	{
		"id": "marilyn_monrow", "name": "Marilyn Monrow", "effect": EFFECT_INCREASE, "target_scale": 1.75,
		"narration": "Ooh, is that a subway breeze or are you just REALLY happy to see me, sugar?",
		"ability": "HIGH-ARC POLE-VAULT BOOST",
		"skin": Color(0.96, 0.83, 0.75), "hair": Color(0.98, 0.92, 0.62), "hair_style": "wavy_bob",
		"outfit": Color(0.98, 0.96, 0.94), "outfit_accent": Color(0.95, 0.82, 0.32), "outfit_style": "halter_gown",
		"accessory": "beauty_mark", "lip": Color(0.90, 0.08, 0.16), "body_w": 1.12,
	},
	{
		"id": "audrie_hepburne", "name": "Audrie Hepburne", "effect": EFFECT_INCREASE, "target_scale": 1.55,
		"narration": "Breakfast at Tiffany's? Darling, you're making my pearls blush...",
		"ability": "GRACEFUL LEDGE-HOOK & VAULT",
		"skin": Color(0.95, 0.82, 0.74), "hair": Color(0.14, 0.10, 0.08), "hair_style": "updo",
		"outfit": Color(0.08, 0.08, 0.10), "outfit_accent": Color(0.94, 0.94, 0.96), "outfit_style": "cocktail_dress",
		"accessory": "pearls_tiara", "lip": Color(0.78, 0.22, 0.28), "body_w": 0.92,
	},
	{
		"id": "margo_robby", "name": "Margo Robby", "effect": EFFECT_INCREASE, "target_scale": 1.70,
		"narration": "Hey handsome! Show me how high you can vault when you're trying to impress me!",
		"ability": "SUPER-CHARGED VAULT & PUNT",
		"skin": Color(0.95, 0.81, 0.72), "hair": Color(0.95, 0.84, 0.48), "hair_style": "long_waves",
		"outfit": Color(0.98, 0.34, 0.66), "outfit_accent": Color(1.0, 0.84, 0.92), "outfit_style": "glam_gown",
		"accessory": "glam_earrings", "lip": Color(0.92, 0.25, 0.45), "body_w": 1.02,
	},
	{
		"id": "scarlet_johanssen", "name": "Scarlet Johanssen", "effect": EFFECT_INCREASE, "target_scale": 1.72,
		"narration": "Eyes up here, hero... actually, never mind, you're gonna need all that extra firepower.",
		"ability": "HEAVY BITER-SMASH & VAULT",
		"skin": Color(0.95, 0.82, 0.74), "hair": Color(0.88, 0.72, 0.38), "hair_style": "sleek_mid",
		"outfit": Color(0.12, 0.12, 0.15), "outfit_accent": Color(0.85, 0.14, 0.16), "outfit_style": "catsuit",
		"accessory": "belt", "lip": Color(0.84, 0.14, 0.20), "body_w": 1.06,
	},
	{
		"id": "meghan_foxx", "name": "Meghan Foxx", "effect": EFFECT_INCREASE, "target_scale": 1.68,
		"narration": "Careful, babe — I've been known to rev engines just by leaning over the hood.",
		"ability": "HIGH-SPEED CAST-PUNT",
		"skin": Color(0.92, 0.76, 0.66), "hair": Color(0.06, 0.06, 0.08), "hair_style": "long_sleek",
		"outfit": Color(0.68, 0.06, 0.14), "outfit_accent": Color(0.12, 0.12, 0.14), "outfit_style": "glam_gown",
		"accessory": "choker", "lip": Color(0.82, 0.12, 0.18), "body_w": 1.02,
	},
	{
		"id": "anjelina_jolee", "name": "Anjelina Jolee", "effect": EFFECT_INCREASE, "target_scale": 1.78,
		"narration": "Danger looks delicious on you... now hook that high ledge and pull yourself to me.",
		"ability": "LONG-REACH LEDGE SLINGSHOT",
		"skin": Color(0.92, 0.78, 0.68), "hair": Color(0.14, 0.10, 0.08), "hair_style": "long_sleek",
		"outfit": Color(0.10, 0.10, 0.12), "outfit_accent": Color(0.86, 0.74, 0.32), "outfit_style": "glam_gown",
		"accessory": "glam_earrings", "lip": Color(0.80, 0.16, 0.22), "body_w": 1.00,
	},
	{
		"id": "pammie_anders", "name": "Pammie Anders", "effect": EFFECT_INCREASE, "target_scale": 1.92,
		"narration": "Cue the slow-motion baywatch run, baby! Looks like somebody needs mouth-to-mouth!",
		"ability": "COLOSSAL BEACH-VAULT",
		"skin": Color(0.90, 0.68, 0.50), "hair": Color(0.98, 0.90, 0.52), "hair_style": "voluminous_waves",
		"outfit": Color(0.92, 0.10, 0.14), "outfit_accent": Color(0.98, 0.85, 0.20), "outfit_style": "lifeguard",
		"accessory": "rescue_buoy", "lip": Color(0.88, 0.32, 0.38), "body_w": 1.15,
	},
	{
		"id": "beyonsay", "name": "Beyonsay", "effect": EFFECT_INCREASE, "target_scale": 1.88,
		"narration": "Step into the spotlight, king — I'm about to upgrade you to a whole new level!",
		"ability": "DIVA POWER-VAULT & ANCHOR",
		"skin": Color(0.68, 0.46, 0.30), "hair": Color(0.76, 0.58, 0.28), "hair_style": "voluminous_waves",
		"outfit": Color(0.96, 0.78, 0.18), "outfit_accent": Color(1.0, 0.94, 0.72), "outfit_style": "glam_gown",
		"accessory": "gold_crown", "lip": Color(0.70, 0.24, 0.24), "body_w": 1.12,
	},
	{
		"id": "kimmie_kardashion", "name": "Kimmie Kardashion", "effect": EFFECT_INCREASE, "target_scale": 1.95,
		"narration": "OMG, wait till the paparazzi see THIS — we're totally breaking the internet tonight!",
		"ability": "MAXIMUM MASS & WIND ANCHOR",
		"skin": Color(0.80, 0.58, 0.44), "hair": Color(0.05, 0.05, 0.07), "hair_style": "long_sleek",
		"outfit": Color(0.76, 0.56, 0.28), "outfit_accent": Color(0.18, 0.12, 0.08), "outfit_style": "glam_gown",
		"accessory": "sunglasses", "lip": Color(0.72, 0.40, 0.38), "body_w": 1.24,
	},
	{
		"id": "sidney_sweeny", "name": "Sidney Sweeny", "effect": EFFECT_INCREASE, "target_scale": 1.90,
		"narration": "Oh my gosh, you climbed all this way just for me? Let's turn up the heat!",
		"ability": "SS-TIER MEGA POLE-VAULT",
		"skin": Color(0.96, 0.83, 0.75), "hair": Color(0.95, 0.85, 0.52), "hair_style": "long_waves",
		"outfit": Color(0.94, 0.92, 0.96), "outfit_accent": Color(0.76, 0.86, 1.0), "outfit_style": "glam_gown",
		"accessory": "pearls_tiara", "lip": Color(0.88, 0.34, 0.42), "body_w": 1.14,
	},
	{
		"id": "jenny_anniston", "name": "Jenny Anniston", "effect": EFFECT_INCREASE, "target_scale": 1.52,
		"narration": "Is it chilly up here, or is it just me? Come on, gorgeous, climb my way!",
		"ability": "BALANCED LARGE VAULT",
		"skin": Color(0.92, 0.76, 0.64), "hair": Color(0.78, 0.62, 0.38), "hair_style": "sleek_mid",
		"outfit": Color(0.16, 0.18, 0.22), "outfit_accent": Color(0.88, 0.80, 0.68), "outfit_style": "cocktail_dress",
		"accessory": "glam_earrings", "lip": Color(0.78, 0.38, 0.40), "body_w": 1.00,
	},
	{
		"id": "hallie_berrie", "name": "Hallie Berrie", "effect": EFFECT_INCREASE, "target_scale": 1.66,
		"narration": "Purr-fect timing, handsome... show me what that giant cast can really do!",
		"ability": "AGILE LARGE POLE-VAULT",
		"skin": Color(0.62, 0.42, 0.28), "hair": Color(0.10, 0.08, 0.07), "hair_style": "pixie",
		"outfit": Color(0.56, 0.10, 0.22), "outfit_accent": Color(0.92, 0.78, 0.34), "outfit_style": "glam_gown",
		"accessory": "glam_earrings", "lip": Color(0.68, 0.18, 0.24), "body_w": 1.02,
	},
	{
		"id": "selma_hayeck", "name": "Selma Hayeck", "effect": EFFECT_INCREASE, "target_scale": 1.82,
		"narration": "Ay mi amor! One little dance from me and you'll launch straight into orbit!",
		"ability": "FIERY CAST-PUNT & VAULT",
		"skin": Color(0.82, 0.62, 0.48), "hair": Color(0.10, 0.07, 0.06), "hair_style": "long_waves",
		"outfit": Color(0.78, 0.12, 0.20), "outfit_accent": Color(0.96, 0.80, 0.28), "outfit_style": "glam_gown",
		"accessory": "pearls_tiara", "lip": Color(0.84, 0.14, 0.20), "body_w": 1.12,
	},
	{
		"id": "anna_de_armaz", "name": "Anna de Armaz", "effect": EFFECT_INCREASE, "target_scale": 1.76,
		"narration": "Care for a martini, shaken not stirred? You're looking VERY impressive up close...",
		"ability": "PRECISION SLINGSHOT & VAULT",
		"skin": Color(0.92, 0.78, 0.68), "hair": Color(0.22, 0.14, 0.10), "hair_style": "sleek_mid",
		"outfit": Color(0.10, 0.22, 0.34), "outfit_accent": Color(0.90, 0.88, 0.94), "outfit_style": "glam_gown",
		"accessory": "glam_earrings", "lip": Color(0.84, 0.18, 0.24), "body_w": 1.02,
	},
]

const ADULT_DECREASE_PERSONAS: Array[Dictionary] = [
	{
		"id": "sara_jessika_parkor", "name": "Sara Jessika Parkor", "effect": EFFECT_DECREASE, "target_scale": 0.52,
		"narration": "Nay—I mean NEIGH! Let's spend four hours discussing orthopedic shoe bunions!",
		"ability": "NIMBLE SPRINT & TIGHT FIT",
		"skin": Color(0.93, 0.79, 0.68), "hair": Color(0.80, 0.66, 0.40), "hair_style": "long_waves",
		"outfit": Color(0.88, 0.86, 0.90), "outfit_accent": Color(0.76, 0.56, 0.78), "outfit_style": "glam_gown",
		"accessory": "glam_earrings", "lip": Color(0.78, 0.42, 0.44), "body_w": 0.90, "face_h": 1.18,
	},
	{
		"id": "susanne_boile", "name": "Susanne Boile", "effect": EFFECT_DECREASE, "target_scale": 0.46,
		"narration": "Fancy a lukewarm cuppa boiled cabbage water and a chat about my cat's hairballs?",
		"ability": "FEATHERWEIGHT AGILITY",
		"skin": Color(0.94, 0.80, 0.74), "hair": Color(0.42, 0.34, 0.30), "hair_style": "short_curls",
		"outfit": Color(0.44, 0.38, 0.48), "outfit_accent": Color(0.72, 0.68, 0.76), "outfit_style": "cardigan",
		"accessory": "scarf", "lip": Color(0.72, 0.40, 0.42), "body_w": 1.14,
	},
	{
		"id": "donatela_versachi", "name": "Donatela Versachi", "effect": EFFECT_DECREASE, "target_scale": 0.48,
		"narration": "Darling, I can't blink because of my 47th facelift — pass the industrial spray-tan!",
		"ability": "SLEEK NARROW-PATH SPEED",
		"skin": Color(0.80, 0.52, 0.30), "hair": Color(0.98, 0.95, 0.78), "hair_style": "long_sleek",
		"outfit": Color(0.14, 0.14, 0.16), "outfit_accent": Color(0.96, 0.80, 0.22), "outfit_style": "glam_gown",
		"accessory": "sunglasses", "lip": Color(0.80, 0.46, 0.42), "body_w": 0.92,
	},
	{
		"id": "rozie_odonnel", "name": "Rozie O'Donnel", "effect": EFFECT_DECREASE, "target_scale": 0.45,
		"narration": "WHOA THERE! Let me yell at you about my cholesterol and throw a Koosh ball at your face!",
		"ability": "FAST FOOTWORK & LOW DRAG",
		"skin": Color(0.93, 0.78, 0.72), "hair": Color(0.32, 0.24, 0.18), "hair_style": "pixie",
		"outfit": Color(0.18, 0.22, 0.30), "outfit_accent": Color(0.78, 0.78, 0.82), "outfit_style": "blazer",
		"accessory": "glasses", "lip": Color(0.74, 0.42, 0.44), "body_w": 1.18,
	},
	{
		"id": "barbara_strysand", "name": "Barbara Strysand", "effect": EFFECT_DECREASE, "target_scale": 0.50,
		"narration": "Stop breathing my air! Let me lecture you for three hours about my basement shopping mall!",
		"ability": "COMPACT SQUEEZE RUNNER",
		"skin": Color(0.94, 0.80, 0.72), "hair": Color(0.68, 0.54, 0.34), "hair_style": "wavy_bob",
		"outfit": Color(0.24, 0.18, 0.32), "outfit_accent": Color(0.86, 0.76, 0.48), "outfit_style": "cardigan",
		"accessory": "scarf", "lip": Color(0.76, 0.32, 0.36), "body_w": 0.98,
	},
	{
		"id": "momma_joon", "name": "Momma Joon", "effect": EFFECT_DECREASE, "target_scale": 0.40,
		"narration": "Grab a fork, honey! I just microwaved butter and ketchup for my famous sketti!",
		"ability": "TINY-LEG TURBO SCRAMBLE",
		"skin": Color(0.94, 0.78, 0.72), "hair": Color(0.94, 0.84, 0.48), "hair_style": "short_curls",
		"outfit": Color(0.86, 0.26, 0.52), "outfit_accent": Color(0.96, 0.86, 0.32), "outfit_style": "cardigan",
		"accessory": "glasses", "lip": Color(0.84, 0.30, 0.46), "body_w": 1.28,
	},
	{
		"id": "rebbel_willson", "name": "Rebbel Willson", "effect": EFFECT_DECREASE, "target_scale": 0.54,
		"narration": "Oops, I just snorted mayonnaise out my nose and tripped into a dumpster!",
		"ability": "LIGHTWEIGHT DODGE & SPRINT",
		"skin": Color(0.96, 0.84, 0.78), "hair": Color(0.94, 0.84, 0.50), "hair_style": "long_waves",
		"outfit": Color(0.22, 0.46, 0.72), "outfit_accent": Color(0.92, 0.88, 0.94), "outfit_style": "cocktail_dress",
		"accessory": "glam_earrings", "lip": Color(0.86, 0.24, 0.32), "body_w": 1.18,
	},
	{
		"id": "mellisa_maccarthy", "name": "Mellisa MacCarthy", "effect": EFFECT_DECREASE, "target_scale": 0.52,
		"narration": "Hold on, I've got meatball sub grease in my hair and nine feral puppies in my minivan!",
		"ability": "NIMBLE SLAPSTICK RECOVERY",
		"skin": Color(0.94, 0.80, 0.74), "hair": Color(0.36, 0.24, 0.16), "hair_style": "wavy_bob",
		"outfit": Color(0.18, 0.34, 0.30), "outfit_accent": Color(0.86, 0.74, 0.34), "outfit_style": "blazer",
		"accessory": "scarf", "lip": Color(0.80, 0.30, 0.36), "body_w": 1.20,
	},
	{
		"id": "aimee_shumer", "name": "Aimee Shumer", "effect": EFFECT_DECREASE, "target_scale": 0.50,
		"narration": "Wanna hear a 20-minute stand-up bit about my expired mayonnaise and sweaty sweatpants?",
		"ability": "TRAVEL-SIZE AGILITY",
		"skin": Color(0.96, 0.83, 0.76), "hair": Color(0.92, 0.82, 0.48), "hair_style": "sleek_mid",
		"outfit": Color(0.20, 0.20, 0.24), "outfit_accent": Color(0.86, 0.86, 0.90), "outfit_style": "cocktail_dress",
		"accessory": "glam_earrings", "lip": Color(0.82, 0.34, 0.40), "body_w": 1.12,
	},
	{
		"id": "kathie_griffen", "name": "Kathie Griffen", "effect": EFFECT_DECREASE, "target_scale": 0.46,
		"narration": "SCREECH!! Let me loudly gossip about my colonoscopy while clipping my toenails!",
		"ability": "ULTRA-LIGHT SPRINT",
		"skin": Color(0.96, 0.84, 0.78), "hair": Color(0.86, 0.26, 0.10), "hair_style": "voluminous_waves",
		"outfit": Color(0.16, 0.16, 0.20), "outfit_accent": Color(0.86, 0.22, 0.24), "outfit_style": "cocktail_dress",
		"accessory": "glam_earrings", "lip": Color(0.82, 0.24, 0.28), "body_w": 0.94,
	},
	{
		"id": "kathie_baits", "name": "Kathie Baits", "effect": EFFECT_DECREASE, "target_scale": 0.48,
		"narration": "Now hold still, you dirty birdie — I brought my sledgehammer for your ankles!",
		"ability": "GRITTY COMPACT CLIMB",
		"skin": Color(0.93, 0.80, 0.74), "hair": Color(0.68, 0.64, 0.60), "hair_style": "short_curls",
		"outfit": Color(0.24, 0.20, 0.26), "outfit_accent": Color(0.76, 0.72, 0.70), "outfit_style": "blazer",
		"accessory": "glasses", "lip": Color(0.72, 0.34, 0.36), "body_w": 1.16,
	},
	{
		"id": "queen_viktoria", "name": "Queen Viktoria", "effect": EFFECT_DECREASE, "target_scale": 0.42,
		"narration": "Cover those scandalous ankles at once! Nothing kills joy faster than 40 years of mourning starch!",
		"ability": "TINY-LEG ROYAL COMPOSURE",
		"skin": Color(0.92, 0.82, 0.78), "hair": Color(0.72, 0.70, 0.70), "hair_style": "updo",
		"outfit": Color(0.08, 0.08, 0.10), "outfit_accent": Color(0.86, 0.86, 0.90), "outfit_style": "mourning_gown",
		"accessory": "mourning_veil", "lip": Color(0.66, 0.38, 0.40), "body_w": 1.22,
	},
	{
		"id": "elenor_rosevelt", "name": "Elenor Rosevelt", "effect": EFFECT_DECREASE, "target_scale": 0.46,
		"narration": "Sit up straight! Tonight's menu is boiled turnips, unbuttered toast, and committee minutes!",
		"ability": "STEADY NIMBLE STRIDE",
		"skin": Color(0.92, 0.80, 0.74), "hair": Color(0.62, 0.58, 0.54), "hair_style": "short_curls",
		"outfit": Color(0.26, 0.32, 0.44), "outfit_accent": Color(0.88, 0.86, 0.82), "outfit_style": "blazer",
		"accessory": "pearls_tiara", "lip": Color(0.70, 0.36, 0.38), "body_w": 0.96, "face_h": 1.14,
	},
	{
		"id": "margarit_thatchur", "name": "Margarit Thatchur", "effect": EFFECT_DECREASE, "target_scale": 0.38,
		"narration": "Austerity is non-negotiable! No fun, cold porridge, and immediate tax audits!",
		"ability": "MT MINIMUM-SIZE SQUEEZE",
		"skin": Color(0.93, 0.81, 0.75), "hair": Color(0.82, 0.74, 0.54), "hair_style": "structured_helmet",
		"outfit": Color(0.14, 0.28, 0.58), "outfit_accent": Color(0.94, 0.94, 0.96), "outfit_style": "blazer",
		"accessory": "pearls_tiara", "lip": Color(0.76, 0.28, 0.32), "body_w": 1.00,
	},
]

const YOUNG_MECHANIC_PERSONAS: Array[Dictionary] = [
	{
		"id": "young_leap_coach", "name": "Coach Blossom", "effect": EFFECT_YOUNG_MECHANIC, "mechanic": "charged_leap",
		"narration": "Hold SPACE to coil your leap — release to soar over the meadow!",
		"ability": "BOOSTED CHARGED LEAP (+25%)",
		"skin": Color(0.95, 0.82, 0.74), "hair": Color(0.96, 0.76, 0.32), "hair_style": "long_waves",
		"outfit": Color(0.24, 0.78, 0.46), "outfit_accent": Color(1.0, 0.90, 0.38), "outfit_style": "cocktail_dress",
		"accessory": "pearls_tiara", "lip": Color(0.88, 0.32, 0.42), "body_w": 0.98,
	},
	{
		"id": "young_crawl_coach", "name": "Flora the Climber", "effect": EFFECT_YOUNG_MECHANIC, "mechanic": "gecko_crawl",
		"narration": "Hold SHIFT or LMB to Gecko-Crawl straight up steep hills!",
		"ability": "SUPER GECKO CRAWL TRACTION",
		"skin": Color(0.88, 0.68, 0.54), "hair": Color(0.32, 0.18, 0.10), "hair_style": "updo",
		"outfit": Color(0.18, 0.56, 0.40), "outfit_accent": Color(0.74, 0.96, 0.58), "outfit_style": "cardigan",
		"accessory": "scarf", "lip": Color(0.80, 0.30, 0.36), "body_w": 0.96,
	},
	{
		"id": "young_wind_coach", "name": "Zephyr Belle", "effect": EFFECT_YOUNG_MECHANIC, "mechanic": "wind_rider",
		"narration": "Hit geysers from downhill and ride the outer edge of wind zones!",
		"ability": "AIR-CONTROL & TAILWIND BOOST",
		"skin": Color(0.94, 0.82, 0.76), "hair": Color(0.62, 0.82, 0.98), "hair_style": "voluminous_waves",
		"outfit": Color(0.32, 0.64, 0.94), "outfit_accent": Color(0.96, 0.98, 1.0), "outfit_style": "glam_gown",
		"accessory": "gold_crown", "lip": Color(0.84, 0.34, 0.48), "body_w": 0.96,
	},
	{
		"id": "young_momentum_coach", "name": "Sunny Spright", "effect": EFFECT_YOUNG_MECHANIC, "mechanic": "sprint_flow",
		"narration": "Keep your momentum flowing — chain leaps off every bounce pad!",
		"ability": "SPRINT SPEED & FLOW (+20%)",
		"skin": Color(0.76, 0.54, 0.38), "hair": Color(0.16, 0.10, 0.08), "hair_style": "wavy_bob",
		"outfit": Color(0.98, 0.72, 0.18), "outfit_accent": Color(1.0, 0.94, 0.72), "outfit_style": "cocktail_dress",
		"accessory": "sunglasses", "lip": Color(0.82, 0.24, 0.30), "body_w": 1.00,
	},
	{
		"id": "young_summit_coach", "name": "Lady Clover", "effect": EFFECT_YOUNG_MECHANIC, "mechanic": "all_rounder",
		"narration": "Final push to the summit! Combine crawl, charged leap, and wind!",
		"ability": "ALL YOUNG SKILLS BOOSTED!",
		"skin": Color(0.95, 0.83, 0.75), "hair": Color(0.84, 0.30, 0.14), "hair_style": "long_waves",
		"outfit": Color(0.46, 0.26, 0.78), "outfit_accent": Color(0.98, 0.84, 0.26), "outfit_style": "royal_gown",
		"accessory": "gold_crown", "lip": Color(0.86, 0.22, 0.32), "body_w": 1.00,
	},
]


## Deterministically selects a Persona for a given level + checkpoint index so every
## map has memorable, varied personas alternating Increase / Decrease (or Young tutorials).
static func get_persona_for_checkpoint(level_id: String, checkpoint_idx: int, is_young_level: bool = false) -> Dictionary:
	if is_young_level:
		return YOUNG_MECHANIC_PERSONAS[checkpoint_idx % YOUNG_MECHANIC_PERSONAS.size()].duplicate(true)

	# Hash level_id deterministically so each map showcases different personas from the full 29-persona roster!
	var h := 0
	for i in range(level_id.length()):
		h = (h * 31 + level_id.unicode_at(i)) % 997

	# Alternate Decrease -> Increase -> Decrease -> Increase -> Increase (so summit push is always hyped!)
	var want_increase := (checkpoint_idx % 2 == 1) or (checkpoint_idx >= 5)
	if want_increase:
		var idx := (h + checkpoint_idx * 3) % ADULT_INCREASE_PERSONAS.size()
		return ADULT_INCREASE_PERSONAS[idx].duplicate(true)
	else:
		var idx := (h + checkpoint_idx * 3) % ADULT_DECREASE_PERSONAS.size()
		return ADULT_DECREASE_PERSONAS[idx].duplicate(true)


static func is_young_tutorial_level(level_id: String) -> bool:
	var low := level_id.to_lower()
	return low.contains("beanstalk") or low.contains("grassy") or low.contains("knoll")
