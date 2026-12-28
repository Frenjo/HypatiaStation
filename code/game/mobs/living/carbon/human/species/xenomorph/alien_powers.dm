/proc/alien_queen_exists(ignore_self, mob/living/carbon/human/self)
	for(var/mob/living/carbon/human/Q in GLOBL.living_mob_list)
		if(isnotnull(self) && ignore_self && self == Q)
			continue
		if(Q.species.type != /decl/species/xenos/queen)
			continue
		if(isnull(Q.key) || isnull(Q.client) || Q.stat)
			continue
		return TRUE
	return FALSE

/mob/living/carbon/human/proc/get_plasma_vessel()
	RETURN_TYPE(/obj/item/organ/internal/xenos/plasmavessel)

	return astype(internal_organs_by_name["plasma vessel"], /obj/item/organ/internal/xenos/plasmavessel)

/mob/living/carbon/human/proc/gain_plasma(amount)
	var/obj/item/organ/internal/xenos/plasmavessel/vessel = get_plasma_vessel()
	if(isnotnull(vessel))
		vessel.stored_plasma = clamp(vessel.stored_plasma + amount, 0, vessel.max_plasma)

/*
 * Xenomorph Abilities
 *
 * These use the plasma stored in our plasma vessel, and some also need another of our organs.
 */
/datum/action/ability/innate/xenomorph
	var/plasma_cost = 0
	var/obj/item/organ/internal/needs_organ = null // The type of organ that this uses, along with the plasma vessel.
	var/needs_foundation = FALSE // Whether we need to be standing on something.

/datum/action/ability/innate/xenomorph/get_cost()
	return plasma_cost

/datum/action/ability/innate/xenomorph/get_problem()
	. = ..()
	if(isnotnull(.))
		return
	var/mob/living/carbon/human/xenomorph = owner
	var/obj/item/organ/internal/xenos/plasmavessel/vessel = xenomorph.get_plasma_vessel()
	if(isnull(vessel))
		return "Your plasma vessel has been removed!"
	if(isnotnull(needs_organ))
		var/organ_name = initial(needs_organ.organ_tag)
		var/obj/item/organ/internal/organ = xenomorph.internal_organs_by_name[organ_name]
		if(isnull(organ))
			return "Your [organ_name] has been removed!"
		if(organ.is_broken())
			return "Your [organ_name] is too damaged to function!"
	if(vessel.stored_plasma < plasma_cost)
		return "You don't have enough plasma stored to do that."
	if(needs_foundation && isspace(GET_TURF(owner)))
		return "You need a solid foundation to do that on."
	return null

/datum/action/ability/innate/xenomorph/pay_costs(mob/living/carbon/human/user)
	user.gain_plasma(-plasma_cost)

// Gives some of our plasma to another alien.
/datum/action/ability/innate/xenomorph/transfer_plasma
	name = "Transfer Plasma"
	button_icon_state = "transfer_plasma"
	aimed = TRUE

	var/amount = 0

/datum/action/ability/innate/xenomorph/transfer_plasma/can_aim_at(mob/living/possible_target)
	return ishuman(possible_target)

/datum/action/ability/innate/xenomorph/transfer_plasma/get_aim_problem(mob/living/carbon/human/chosen)
	if(get_dist(owner, chosen) > 1)
		return "You need to be closer."
	if(isnull(chosen.get_plasma_vessel()))
		return "Their plasma vessel is missing."
	return null

/datum/action/ability/innate/xenomorph/transfer_plasma/choose_target(mob/living/carbon/human/user, atom/aimed_at)
	amount = abs(round(input(user, "Amount:", "Transfer Plasma to [aimed_at]") as num | null))
	if(!amount)
		return null
	if(user.get_plasma_vessel()?.stored_plasma < amount)
		to_chat(user, SPAN_WARNING("You don't have enough plasma stored to do that."))
		return null
	return aimed_at

/datum/action/ability/innate/xenomorph/transfer_plasma/perform(mob/living/carbon/human/user, mob/living/carbon/human/chosen)
	user.gain_plasma(-amount)
	chosen.gain_plasma(amount)
	to_chat(chosen, SPAN_ALIUM("[user] has transfered [amount] plasma to you."))
	to_chat(user, SPAN_ALIUM("You have transferred [amount] plasma to [chosen]."))

// Lays an egg, which produces facehuggers to impregnate prey with.
/datum/action/ability/innate/xenomorph/lay_egg
	name = "Lay Egg"
	button_icon_state = "lay_egg"

	plasma_cost = 75
	needs_organ = /obj/item/organ/internal/xenos/eggsac
	needs_foundation = TRUE

/datum/action/ability/innate/xenomorph/lay_egg/choose_target(mob/living/carbon/human/user, atom/aimed_at)
	if(!CONFIG_GET(/decl/configuration_entry/aliens_allowed))
		to_chat(user, "You begin to lay an egg, but hesitate. You suspect it isn't allowed.")
		return null
	var/turf/location = GET_TURF(user)
	if(locate(/obj/effect/alien/egg) in location)
		to_chat(user, "There's already an egg here.")
		return null
	return location

/datum/action/ability/innate/xenomorph/lay_egg/perform(mob/living/carbon/human/user, turf/chosen)
	user.visible_message(SPAN_RADIOACTIVE("[user] has laid an egg!"))
	new /obj/effect/alien/egg(chosen)

// Turns us into a queen, but only one can exist at a time.
/datum/action/ability/innate/xenomorph/evolve
	name = "Evolve"
	button_icon_state = "evolve_queen"

	plasma_cost = 500

/datum/action/ability/innate/xenomorph/evolve/choose_target(mob/living/carbon/human/user, atom/aimed_at)
	if(alien_queen_exists())
		to_chat(user, SPAN_NOTICE("We already have an active queen."))
		return null
	return user

/datum/action/ability/innate/xenomorph/evolve/perform(mob/living/carbon/human/user, chosen)
	user.visible_message(
		SPAN_RADIOACTIVE("[user] begins to twist and contort!"),
		SPAN_ALIUM("You begin to evolve!")
	)
	user.change_species(/decl/species/xenos/queen)

/datum/action/ability/innate/xenomorph/plant_weeds
	name = "Plant Weeds"
	button_icon_state = "plant_weeds"

	plasma_cost = 50
	needs_organ = /obj/item/organ/internal/xenos/resinspinner
	needs_foundation = TRUE

/datum/action/ability/innate/xenomorph/plant_weeds/perform(mob/living/carbon/human/user, chosen)
	user.visible_message(SPAN_RADIOACTIVE("[user] has planted some alien weeds!"))
	new /obj/effect/alien/weeds/node(GET_TURF(user))

// Drenches an object or a wall in acid, destroying it over time.
/datum/action/ability/innate/xenomorph/corrosive_acid
	name = "Corrosive Acid"
	button_icon_state = "corrosive_acid"
	aimed = TRUE

	plasma_cost = 200
	needs_organ = /obj/item/organ/internal/xenos/acidgland

/datum/action/ability/innate/xenomorph/corrosive_acid/get_aimed_target(atom/clicked)
	return isobj(clicked) || isturf(clicked) ? clicked : null

/datum/action/ability/innate/xenomorph/corrosive_acid/get_aim_problem(atom/chosen)
	if(!(chosen in oview(1, owner)))
		return "[chosen] is too far away."
	if(isobj(chosen))
		var/obj/chosen_obj = chosen
		if(HAS_OBJ_FLAGS(chosen_obj, OBJ_FLAG_UNACIDABLE)) // So the aliens don't destroy energy fields/singularies/other aliens/etc with their acid.
			return "You cannot dissolve this object."
	else if(!istype(chosen, /turf/closed/wall) || istype(chosen, /turf/closed/wall/reinforced))
		return "You cannot dissolve that."
	return null

/datum/action/ability/innate/xenomorph/corrosive_acid/perform(mob/living/carbon/human/user, atom/chosen)
	user.face_atom(chosen)
	new /obj/effect/alien/acid(GET_TURF(chosen), chosen)
	user.visible_message(
		SPAN_RADIOACTIVE("[user] vomits globs of vile stuff all over [chosen]. It begins to sizzle and melt under the bubbling mess of acid!")
	)

// Spits neurotoxin at somebody, which stuns them for a short time if they aren't wearing any protective gear.
/datum/action/ability/innate/xenomorph/neurotoxin
	name = "Spit Neurotoxin"
	button_icon_state = "neurotoxin"
	aimed = TRUE

	plasma_cost = 50
	needs_organ = /obj/item/organ/internal/xenos/acidgland

/datum/action/ability/innate/xenomorph/neurotoxin/get_aimed_target(atom/clicked)
	return clicked

/datum/action/ability/innate/xenomorph/neurotoxin/perform(mob/living/carbon/human/user, atom/chosen)
	user.face_atom(chosen)
	user.visible_message(
		SPAN_WARNING("[user] spits neurotoxin at [chosen]!"),
		SPAN_ALIUM("You spit neurotoxin at [chosen].")
	)
	var/obj/projectile/energy/neurotoxin/spit = new /obj/projectile/energy/neurotoxin(GET_TURF(user))
	spit.launch(chosen, user)

// Shapes something out of tough malleable resin.
/datum/action/ability/innate/xenomorph/resin
	name = "Secrete Resin"
	button_icon_state = "resin"

	plasma_cost = 75
	needs_organ = /obj/item/organ/internal/xenos/resinspinner
	needs_foundation = TRUE

	var/static/list/resin_types = list(
		"resin door" = /obj/structure/mineral_door/resin,
		"resin wall" = /obj/effect/alien/resin/wall,
		"resin membrane" = /obj/effect/alien/resin/membrane,
		"resin nest" = /obj/structure/stool/bed/nest
	)

/datum/action/ability/innate/xenomorph/resin/choose_target(mob/living/carbon/human/user, atom/aimed_at)
	return input(user, "Choose what you wish to shape.", "Resin building") as null | anything in resin_types

/datum/action/ability/innate/xenomorph/resin/perform(mob/living/carbon/human/user, chosen)
	user.visible_message(
		SPAN_DANGER("[user] vomits up a thick purple substance and begins to shape it!"),
		SPAN_ALIUM("You shape a [chosen].")
	)
	var/resin_type = resin_types[chosen]
	new resin_type(GET_TURF(user))