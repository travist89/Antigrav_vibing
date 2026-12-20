extends RefCounted

## Catalog of 18 Persistent Age-Specific Death River Powerups (6 per Age).
## Each time you enter the Death River, 3 random powerups from your current Age's
## pool appear on the 3 monumental white portals! Your chosen powerup persists
## for that Age until you advance Ages or die to sail into a different portal.

const YOUNG_POWERUPS: Array[Dictionary] = [
	{
		"id": "spring_ankles",
		"age": 0,
		"name": "SPRING ANKLES",
		"short_desc": "+32% Charged Leap Height",
		"color": Color(0.32, 0.96, 0.56),
	},
	{
		"id": "gecko_grip",
		"age": 0,
		"name": "GECKO GRIP",
		"short_desc": "+42% Slope Crawl Traction",
		"color": Color(1.0, 0.84, 0.24),
	},
	{
		"id": "feather_draft",
		"age": 0,
		"name": "FEATHER DRAFT",
		"short_desc": "+55% Air Control & Tailwind",
		"color": Color(0.34, 0.84, 1.0),
	},
	{
		"id": "turbo_sprint",
		"age": 0,
		"name": "TURBO SPRINT",
		"short_desc": "+28% Walk & Crawl Speed",
		"color": Color(1.0, 0.54, 0.24),
	},
	{
		"id": "rubber_knees",
		"age": 0,
		"name": "RUBBER KNEES",
		"short_desc": "Fast Leap Charge & Bounce",
		"color": Color(0.84, 0.42, 1.0),
	},
	{
		"id": "lucky_breeze",
		"age": 0,
		"name": "LUCKY BREEZE",
		"short_desc": "+40% Geyser Sky-Vaults",
		"color": Color(0.45, 1.0, 0.85),
	},
]

const ADULT_POWERUPS: Array[Dictionary] = [
	{
		"id": "iron_plaster",
		"age": 1,
		"name": "IRON PLASTER",
		"short_desc": "+45% Cast-Punt & Wind Anchor",
		"color": Color(1.0, 0.48, 0.22),
	},
	{
		"id": "elastic_tendon",
		"age": 1,
		"name": "ELASTIC TENDON",
		"short_desc": "+28% Pole-Vault & Hook Reach",
		"color": Color(0.34, 0.96, 0.62),
	},
	{
		"id": "iron_foot_grip",
		"age": 1,
		"name": "Iron Foot-Grip",
		"short_desc": "RMB 3rd-leg grab holds onto any ledge with unbreakable grip & stronger slingshot!",
		"color": Color(1.0, 0.82, 0.22),
	},
	{
		"id": "titan_swing",
		"age": 1,
		"name": "TITAN SWING",
		"short_desc": "+45% Leg Whip & Biter Smash",
		"color": Color(1.0, 0.32, 0.44),
	},
	{
		"id": "anchor_boots",
		"age": 1,
		"name": "ANCHOR BOOTS",
		"short_desc": "65% Wind & Knockback Resist",
		"color": Color(0.38, 0.78, 1.0),
	},
	{
		"id": "rocket_vault",
		"age": 1,
		"name": "ROCKET VAULT",
		"short_desc": "+35% Forward Vault Distance",
		"color": Color(0.82, 0.42, 1.0),
	},
]

const OLD_POWERUPS: Array[Dictionary] = [
	{
		"id": "extended_elixir",
		"age": 2,
		"name": "EXTENDED ELIXIR",
		"short_desc": "Size-Up Elixirs Last 2x Longer",
		"color": Color(0.76, 0.36, 1.0),
	},
	{
		"id": "golden_cane_vault",
		"age": 2,
		"name": "GOLDEN CANE VAULT",
		"short_desc": "+42% Vault Even When Small",
		"color": Color(1.0, 0.84, 0.24),
	},
	{
		"id": "stubborn_bones",
		"age": 2,
		"name": "STUBBORN BONES",
		"short_desc": "60% Wind & Knockback Resist",
		"color": Color(0.32, 0.88, 1.0),
	},
	{
		"id": "silver_sprint",
		"age": 2,
		"name": "SILVER SPRINT",
		"short_desc": "+30% Nimble Movement Speed",
		"color": Color(0.36, 0.96, 0.62),
	},
	{
		"id": "wise_hook",
		"age": 2,
		"name": "WISE HOOK",
		"short_desc": "+50% Ledge-Slingshot Power",
		"color": Color(1.0, 0.56, 0.26),
	},
	{
		"id": "elixir_colossus",
		"age": 2,
		"name": "ELIXIR COLOSSUS",
		"short_desc": "Elixirs Boost to 2.0x Colossal",
		"color": Color(1.0, 0.34, 0.64),
	},
]


static func get_powerups_for_age(age_stage: int) -> Array[Dictionary]:
	match age_stage:
		0:
			return YOUNG_POWERUPS
		2:
			return OLD_POWERUPS
		_:
			return ADULT_POWERUPS


static func get_random_three_for_age(age_stage: int) -> Array[Dictionary]:
	var pool: Array[Dictionary] = []
	for p in get_powerups_for_age(age_stage):
		pool.append(p.duplicate(true))
	pool.shuffle()
	return pool.slice(0, mini(3, pool.size()))


static func get_default_for_age(age_stage: int) -> Dictionary:
	var list := get_powerups_for_age(age_stage)
	return list[1].duplicate(true) if list.size() > 1 else {}
