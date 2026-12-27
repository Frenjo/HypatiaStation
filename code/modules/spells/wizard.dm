/datum/action/spell/targeted/projectile/magic_missile
	name = "Magic Missile"
	desc = "This spell fires several, slow moving, magic projectiles at nearby targets."
	button_icon_state = "magic_missile"

	school = "evocation"
	cooldown_time = 15 SECONDS
	clothes_req = TRUE
	invocation = "FORTI GY AMA"
	invocation_type = "shout"
	max_targets = 0

	proj_icon_state = "magicm"
	proj_name = "a magic missile"
	proj_lingering = TRUE
	proj_type = /datum/action/spell/targeted/inflict_handler/magic_missile

	proj_lifespan = 20
	proj_step_delay = 5

	proj_trail = TRUE
	proj_trail_lifespan = 5
	proj_trail_icon_state = "magicmd"

/datum/action/spell/targeted/inflict_handler/magic_missile
	amt_weakened = 5
	amt_dam_fire = 10


/datum/action/spell/targeted/genetic/mutate
	name = "Mutate"
	desc = "This spell causes you to turn into a hulk and gain laser vision for a short while."
	button_icon_state = "mutate"

	school = "transmutation"
	cooldown_time = 40 SECONDS
	clothes_req = TRUE
	invocation = "BIRUZ BENNAR"
	invocation_type = "shout"
	message = "\blue You feel strong! You feel a pressure building behind your eyes!"
	range = -1
	include_user = TRUE

	mutations = list(LASER, MUTATION_HULK)
	duration = 300


/datum/action/spell/targeted/inflict_handler/disintegrate
	name = "Disintegrate"
	desc = "This spell instantly kills somebody adjacent to you with the vilest of magick."
	button_icon_state = "disintegrate"

	school = "evocation"
	cooldown_time = 60 SECONDS
	clothes_req = TRUE
	invocation = "EI NATH"
	invocation_type = "shout"
	range = 1

	destroys = "gib_brain"

	sparks_spread = TRUE
	sparks_amt = 4


/datum/action/spell/targeted/smoke
	name = "Smoke"
	desc = "This spell spawns a cloud of choking smoke at your location and does not require wizard garb."
	button_icon_state = "smoke"

	school = "conjuration"
	cooldown_time = 12 SECONDS
	clothes_req = FALSE
	range = -1
	include_user = TRUE

	smoke_spread = 2
	smoke_amt = 10


/datum/action/spell/targeted/emplosion/disable_tech
	name = "Disable Tech"
	desc = "This spell disables all weapons, cameras and most other technology in range."
	button_icon_state = "disable_tech"
	cooldown_time = 40 SECONDS
	clothes_req = TRUE
	invocation = "NEC CANTIO"
	invocation_type = "shout"
	range = -1
	include_user = TRUE

	emp_heavy = 6
	emp_light = 10


/datum/action/spell/targeted/turf_teleport/blink
	name = "Blink"
	desc = "This spell randomly teleports you a short distance."
	button_icon_state = "blink"

	school = "abjuration"
	cooldown_time = 2 SECONDS
	clothes_req = TRUE
	range = -1
	include_user = TRUE

	smoke_spread = 1
	smoke_amt = 10

	inner_tele_radius = 0
	outer_tele_radius = 6

	centcom_cancast = FALSE //prevent people from getting to centcom


/datum/action/spell/targeted/area_teleport/teleport
	name = "Teleport"
	desc = "This spell teleports you to a type of area of your selection."
	button_icon_state = "teleport"

	school = "abjuration"
	cooldown_time = 60 SECONDS
	clothes_req = TRUE
	invocation = "SCYAR NILA"
	invocation_type = "shout"
	range = -1
	include_user = TRUE

	smoke_spread = 1
	smoke_amt = 5


/datum/action/spell/aoe_turf/conjure/forcewall
	name = "Forcewall"
	desc = "This spell creates an unbreakable wall that lasts for 30 seconds and does not need wizard garb."
	button_icon_state = "forcewall"

	school = "transmutation"
	cooldown_time = 10 SECONDS
	clothes_req = FALSE
	invocation = "TARCOL MINTI ZHERI"
	invocation_type = "whisper"
	range = 0

	summon_type = list(/obj/effect/forcefield)
	summon_lifespan = 300


/datum/action/spell/aoe_turf/conjure/carp
	name = "Summon Carp"
	desc = "This spell conjures a simple carp."
	button_icon_state = "carp"

	school = "conjuration"
	cooldown_time = 120 SECONDS
	clothes_req = TRUE
	invocation = "NOUK FHUNMM SACP RISSKA"
	invocation_type = "shout"
	range = 1

	summon_type = list(/mob/living/simple/hostile/carp)


/datum/action/spell/aoe_turf/conjure/construct
	name = "Artificer"
	desc = "This spell conjures a construct which may be controlled by Shades"
	button_icon_state = "artificer"

	school = "conjuration"
	cooldown_time = 60 SECONDS
	clothes_req = FALSE
	range = 0

	summon_type = list(/obj/structure/constructshell)


/datum/action/spell/aoe_turf/conjure/creature
	name = "Summon Creature Swarm"
	desc = "This spell tears the fabric of reality, allowing horrific daemons to spill forth"
	button_icon_state = "creature"

	school = "conjuration"
	cooldown_time = 120 SECONDS
	clothes_req = FALSE
	invocation = "IA IA"
	invocation_type = "shout"
	summon_amt = 10
	range = 3

	summon_type = list(/mob/living/simple/hostile/creature)


/datum/action/spell/targeted/trigger/blind
	name = "Blind"
	desc = "This spell temporarily blinds a single person and does not require wizard garb."
	button_icon_state = "blind"

	school = "transmutation"
	cooldown_time = 30 SECONDS
	clothes_req = FALSE
	invocation = "STI KALY"
	invocation_type = "whisper"
	message = "\blue Your eyes cry out in pain!"

	starting_spells = list(/datum/action/spell/targeted/inflict_handler/blind, /datum/action/spell/targeted/genetic/blind)

/datum/action/spell/targeted/inflict_handler/blind
	amt_eye_blind = 10
	amt_eye_blurry = 20

/datum/action/spell/targeted/genetic/blind
	traits = list(/decl/trait/nearsighted)
	duration = 300


/datum/action/spell/targeted/projectile/dumbfire/fireball
	name = "Fireball"
	desc = "This spell fires a fireball at a target and does not require wizard garb."
	button_icon_state = "fireball"

	school = "evocation"
	cooldown_time = 10 SECONDS
	clothes_req = FALSE
	invocation = "ONI SOMA"
	invocation_type = "shout"
	range = 20

	proj_icon_state = "fireball"
	proj_name = "a fireball"
	proj_type = /datum/action/spell/turf/fireball

	proj_lifespan = 200

/datum/action/spell/turf/fireball/cast(list/targets, mob/living/user)
	for(var/turf/T in targets)
		explosion(T, -1, 1, 2, 3)

/datum/action/spell/targeted/inflict_handler/fireball
	amt_dam_brute = 20
	amt_dam_fire = 25

/datum/action/spell/targeted/explosion/fireball
	ex_severe = -1
	ex_heavy = -1
	ex_light = 2
	ex_flash = 5


//////////////////////////////Construct Spells/////////////////////////

/datum/action/spell/aoe_turf/conjure/construct/lesser
	button_icon_state = "construct_shell"
	theme = "construct"
	cooldown_time = 180 SECONDS

/datum/action/spell/aoe_turf/conjure/floor
	name = "Floor Construction"
	desc = "This spell constructs a cult floor"
	button_icon_state = "construct_floor"
	theme = "construct"

	school = "conjuration"
	cooldown_time = 2 SECONDS
	clothes_req = FALSE
	range = 0
	summon_type = list(/turf/open/floor/reinforced/cult)
	centcom_cancast = FALSE //Stop crashing the server by spawning turfs on transit tiles


/datum/action/spell/aoe_turf/conjure/wall
	name = "Lesser Construction"
	desc = "This spell constructs a cult wall"
	button_icon_state = "construct_wall"
	theme = "construct"

	school = "conjuration"
	cooldown_time = 10 SECONDS
	clothes_req = FALSE
	range = 0
	summon_type = list(/turf/closed/wall/cult)
	centcom_cancast = FALSE //Stop crashing the server by spawning turfs on transit tiles


/datum/action/spell/aoe_turf/conjure/wall/reinforced
	name = "Greater Construction"
	desc = "This spell constructs a reinforced metal wall"

	cooldown_time = 30 SECONDS
	delay = 50

	summon_type = list(/turf/closed/wall/reinforced)


/datum/action/spell/aoe_turf/conjure/soulstone
	name = "Summon Soulstone"
	desc = "This spell reaches into Nar-Sie's realm, summoning one of the legendary fragments across time and space"
	button_icon_state = "soulstone"
	theme = "construct"

	school = "conjuration"
	cooldown_time = 300 SECONDS
	clothes_req = FALSE
	range = 0

	summon_type = list(/obj/item/soulstone)


/datum/action/spell/aoe_turf/conjure/lesserforcewall
	name = "Shield"
	desc = "This spell creates a temporary forcefield to shield yourself and allies from incoming fire"
	button_icon_state = "construct_shield"
	theme = "construct"

	school = "transmutation"
	cooldown_time = 30 SECONDS
	clothes_req = FALSE
	range = 0
	summon_type = list(/obj/effect/forcefield)
	summon_lifespan = 50


/datum/action/spell/targeted/ethereal_jaunt/shift
	name = "Phase Shift"
	desc = "This spell allows you to pass through walls"
	button_icon_state = "phase_shift"
	theme = "construct"

	cooldown_time = 20 SECONDS
	clothes_req = FALSE
	phaseshift = TRUE