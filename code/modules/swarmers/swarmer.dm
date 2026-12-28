/mob/living/simple/hostile/swarmer
	name = "swarmer"
	desc = "A robot of unknown design, they seek only to consume materials and replicate themselves indefinitely."
	icon = 'icons/mob/simple/swarmer.dmi'
	icon_state = "standard"

	pass_flags = PASS_FLAG_TABLE | PASS_FLAG_SWARMER

	light_color = "#0066FF"

	hud_type = /datum/hud/swarmer
	can_rest = FALSE
	factions = list("swarmer")

	maxHealth = 40
	health = 40

	melee_damage_lower = 15
	melee_damage_upper = 15
	melee_damage_type = STAMINA
	attacktext = "shocks"
	attack_sound = 'sound/effects/EMPulse.ogg'
	friendly = "pinches"

	icon_living = "standard"

	harm_intent_damage = 5

	minbodytemp = 0
	maxbodytemp = 500

	min_oxy = 0
	max_tox = 0
	max_co2 = 0
	unsuitable_atoms_damage = 0

	loot = list(
		/obj/effect/decal/remains/robot,
		/obj/item/bluespace_crystal/artificial // Need to ask Ergovisavi whether this should be regular or artificial.
	)
	deletes_on_death = TRUE

	// The current amount of resources we have, and the maximum amount we can hold.
	var/resources = 0
	var/max_resources = 100

	// The materials that we can use.
	var/static/list/accepted_materials = list(/decl/material/iron, /decl/material/steel, /decl/material/plastic, /decl/material/glass)

/mob/living/simple/hostile/swarmer/get_innate_traits()
	var/static/list/innate_traits = list(/decl/trait/ventcrawler)
	return innate_traits

/mob/living/simple/hostile/swarmer/get_innate_actions()
	var/static/list/innate_actions = list(/datum/action/ability/innate/hide)
	return innate_actions

/mob/living/simple/hostile/swarmer/add_ranged_attacker()
	add_component(/datum/component/ranged_attacker, /obj/projectile/energy/beam/disabler, 'sound/weapons/gun/taser2.ogg', 1, 4 SECONDS)

/mob/living/simple/hostile/swarmer/Stat()
	. = ..()
	if(statpanel("Status"))
		stat("Resources:", "[resources]/[max_resources]")

/mob/living/simple/hostile/swarmer/drop_loot(gibbed)
	..()
	ghostize(FALSE) // Nothing's left for our player to go back to.

/mob/living/simple/hostile/swarmer/CanPass(atom/movable/mover)
	if(HAS_PASS_FLAGS(mover, PASS_FLAG_SWARMER))
		return TRUE
	. = ..()

/mob/living/simple/hostile/swarmer/Login()
	. = ..()
	var/list/output = list()
	output += SPAN_NOTICE("<b>You are a swarmer, a weapon of a long dead civilization. Until further orders from your original masters are received, you must continue to consume and replicate.</b>")
	output += SPAN_NOTICE("<b>Ctrl + Click provides most of your swarmer-specific interactions, such as cannibalising materials, destroying the environment or teleporting mobs away from you.</b>")
	output += SPAN_INFO_B("Objectives:")
	output += SPAN_INFO("1. Consume resources and replicate until there are no more resources left.")
	output += SPAN_INFO("2. Ensure that this location is fit for invasion at a later date, do not perform actions that would render it dangerous or inhospitable.")
	output += SPAN_INFO("3. Biological resources will be harvested at a later date, do not harm them.")
	to_chat(src, jointext(output, "<br>"))

/mob/living/simple/hostile/swarmer/emp_act()
	if(health > 1)
		. = ..()
	adjustBruteLoss(max(health, 0))

/mob/living/simple/hostile/swarmer/CtrlClickOn(atom/clicked_on)
	if(next_move > world.time)
		return FALSE
	if(!clicked_on.Adjacent(src))
		return FALSE

	return clicked_on.swarmer_act(src)

// Ranged (laser) variant
/mob/living/simple/hostile/swarmer/ranged
	icon_state = "ranged"

	icon_living = "ranged"

/mob/living/simple/hostile/swarmer/ranged/add_ranged_attacker()
	add_component(/datum/component/ranged_attacker, /obj/projectile/energy/beam/laser, 'sound/weapons/gun/laser.ogg')

// Melee (stunner) variant
/mob/living/simple/hostile/swarmer/melee
	icon_state = "melee"

	maxHealth = 60
	health = 60

	melee_damage_lower = 25
	melee_damage_upper = 25

	icon_living = "melee"

/mob/living/simple/hostile/swarmer/melee/add_ranged_attacker()
	return