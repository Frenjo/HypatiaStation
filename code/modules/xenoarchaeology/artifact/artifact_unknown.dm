/obj/machinery/artifact
	name = "alien artifact"
	desc = "A large alien device."
	icon = 'icons/obj/xenoarchaeology.dmi'
	icon_state = "ano00"
	density = TRUE

	var/static/list/all_effect_types = subtypesof(/datum/artifact_effect)
	var/datum/artifact_effect/my_effect
	var/datum/artifact_effect/secondary_effect

	var/icon_num = 0
	var/being_used = 0

/obj/machinery/artifact/initialise()
	. = ..()

	//setup primary effect - these are the main ones (mixed)
	var/effect_type = pick(all_effect_types)
	my_effect = new effect_type(src)

	//75% chance to have a secondary stealthy (and mostly bad) effect
	if(prob(75))
		effect_type = pick(all_effect_types)
		secondary_effect = new effect_type(src)
		if(prob(75))
			secondary_effect.ToggleActivate(0)

	icon_num = rand(0, 11)
	icon_state = "ano[icon_num]0"
	if(icon_num == 7 || icon_num == 8)
		name = "large crystal"
		desc = pick(\
			"It shines faintly as it catches the light.",\
			"It appears to have a faint inner glow.",\
			"It seems to draw you inward as you look it at.",\
			"Something twinkles faintly as you look at it.",\
			"It's mesmerizing to behold."\
		)
		if(prob(50))
			my_effect.trigger = TRIGGER_ENERGY
	else if(icon_num == 9)
		name = "alien computer"
		desc = "It is covered in strange markings."
		if(prob(75))
			my_effect.trigger = TRIGGER_TOUCH
	else if(icon_num == 10)
		desc = "A large alien device, there appear to be some kind of vents in the side."
		if(prob(50))
			my_effect.trigger = rand(6, 12)
	else if(icon_num == 11)
		name = "sealed alien pod"
		desc = "A strange alien device."
		if(prob(25))
			my_effect.trigger = rand(1, 4)

/obj/machinery/artifact/Destroy()
	QDEL_NULL(my_effect)
	QDEL_NULL(secondary_effect)
	return ..()

/obj/machinery/artifact/process()
	var/turf/L = loc
	if(isnull(L) || !istype(L)) 	// We're inside a container or on null turf, either way stop processing effects
		return

	if(my_effect)
		my_effect.process()
	if(secondary_effect)
		secondary_effect.process()

	if(pulledby)
		Bumped(pulledby)

	//if either of our effects rely on environmental factors, work that out
	if((my_effect.trigger >= TRIGGER_HEAT && my_effect.trigger <= TRIGGER_NITRO) || (secondary_effect?.trigger >= TRIGGER_HEAT && secondary_effect.trigger <= TRIGGER_NITRO))
		var/turf/T = GET_TURF(src)
		var/datum/gas_mixture/env = T.return_air()
		if(isnull(env))
			return
		update_environment_trigger(TRIGGER_COLD, env.temperature < 225)
		update_environment_trigger(TRIGGER_HEAT, env.temperature > 375)
		update_environment_trigger(TRIGGER_PLASMA, env.gas[/decl/xgm_gas/plasma] >= 10)
		update_environment_trigger(TRIGGER_OXY, env.gas[/decl/xgm_gas/oxygen] >= 10)
		update_environment_trigger(TRIGGER_CO2, env.gas[/decl/xgm_gas/carbon_dioxide] >= 10)
		update_environment_trigger(TRIGGER_NITRO, env.gas[/decl/xgm_gas/nitrogen] >= 10)

// Turns any effects which rely on the given environmental trigger on while it's present, and off while it isn't.
/obj/machinery/artifact/proc/update_environment_trigger(trigger, present)
	if(my_effect.trigger == trigger && my_effect.activated != present)
		my_effect.ToggleActivate()
	if(secondary_effect?.trigger == trigger && secondary_effect.activated != present)
		secondary_effect.ToggleActivate(0)

/obj/machinery/artifact/attack_hand(mob/user)
	if(get_dist(user, src) > 1)
		to_chat(user, SPAN_WARNING("You can't reach [src] from here."))
		return
	if(astype(user, /mob/living/carbon/human)?.gloves)
		to_chat(user, "<b>You touch [src]</b> with your gloved hands, [pick("but nothing of note happens", "but nothing happens", "but nothing interesting happens", "but you notice nothing different", "but nothing seems to have happened")].")
		return

	src.add_fingerprint(user)

	if(my_effect.trigger == TRIGGER_TOUCH)
		to_chat(user, "<b>You touch [src].<b>")
		my_effect.ToggleActivate()
	else
		to_chat(user, "<b>You touch [src],</b> [pick("but nothing of note happens", "but nothing happens", "but nothing interesting happens", "but you notice nothing different", "but nothing seems to have happened")].")

	if(prob(25) && secondary_effect && secondary_effect.trigger == TRIGGER_TOUCH)
		secondary_effect.ToggleActivate(0)

	if(my_effect.effect == EFFECT_TOUCH)
		my_effect.DoEffectTouch(user)

	if(secondary_effect && secondary_effect.effect == EFFECT_TOUCH && secondary_effect.activated)
		secondary_effect.DoEffectTouch(user)

/obj/machinery/artifact/attackby(obj/item/W, mob/living/user)
	if(istype(W, /obj/item/reagent_holder))
		if(W.reagents.has_reagent(/datum/reagent/hydrogen, 1) || W.reagents.has_reagent(/datum/reagent/water, 1))
			if(my_effect.trigger == TRIGGER_WATER)
				my_effect.ToggleActivate()
			if(secondary_effect && secondary_effect.trigger == TRIGGER_WATER && prob(25))
				secondary_effect.ToggleActivate(0)
		else if(W.reagents.has_reagent(/datum/reagent/toxin/acid, 1) || W.reagents.has_reagent(/datum/reagent/toxin/acid/polyacid, 1) || W.reagents.has_reagent(/datum/reagent/diethylamine, 1))
			if(my_effect.trigger == TRIGGER_ACID)
				my_effect.ToggleActivate()
			if(secondary_effect && secondary_effect.trigger == TRIGGER_ACID && prob(25))
				secondary_effect.ToggleActivate(0)
		else if(W.reagents.has_reagent(/datum/reagent/plasma, 1) || W.reagents.has_reagent(/datum/reagent/thermite, 1))
			if(my_effect.trigger == TRIGGER_VOLATILE)
				my_effect.ToggleActivate()
			if(secondary_effect && secondary_effect.trigger == TRIGGER_VOLATILE && prob(25))
				secondary_effect.ToggleActivate(0)
		else if(W.reagents.has_reagent(/datum/reagent/toxin, 1) || W.reagents.has_reagent(/datum/reagent/toxin/cyanide, 1) || W.reagents.has_reagent(/datum/reagent/toxin/amatoxin, 1) || W.reagents.has_reagent(/datum/reagent/neurotoxin, 1))
			if(my_effect.trigger == TRIGGER_TOXIN)
				my_effect.ToggleActivate()
			if(secondary_effect && secondary_effect.trigger == TRIGGER_TOXIN && prob(25))
				secondary_effect.ToggleActivate(0)
	else if(astype(W, /obj/item/melee/baton)?.status ||\
			istype(W,/obj/item/melee/energy) ||\
			istype(W,/obj/item/melee/cultblade) ||\
			istype(W,/obj/item/card/emag) ||\
			ismultitool(W))
		if(my_effect.trigger == TRIGGER_ENERGY)
			my_effect.ToggleActivate()
		if(secondary_effect && secondary_effect.trigger == TRIGGER_ENERGY && prob(25))
			secondary_effect.ToggleActivate(0)

	else if(astype(W, /obj/item/match)?.lit ||\
			astype(W, /obj/item/welding_torch)?.welding ||\
			astype(W, /obj/item/lighter)?.lit)
		if(my_effect.trigger == TRIGGER_HEAT)
			my_effect.ToggleActivate()
		if(secondary_effect && secondary_effect.trigger == TRIGGER_HEAT && prob(25))
			secondary_effect.ToggleActivate(0)
	else
		..()
		if(my_effect.trigger == TRIGGER_FORCE && W.force >= 10)
			my_effect.ToggleActivate()
		if(secondary_effect && secondary_effect.trigger == TRIGGER_FORCE && prob(25))
			secondary_effect.ToggleActivate(0)

/obj/machinery/artifact/Bumped(atom/movable/M)
	..()
	if(isobj(M))
		var/obj/thrown_object = M
		if(thrown_object.throwforce >= 10)
			if(my_effect.trigger == TRIGGER_FORCE)
				my_effect.ToggleActivate()
			if(secondary_effect && secondary_effect.trigger == TRIGGER_FORCE && prob(25))
				secondary_effect.ToggleActivate(0)
	else if(ishuman(M) && !istype(astype(M, /mob/living/carbon/human).gloves, /obj/item/clothing/gloves))
		var/warn = 0

		if(my_effect.trigger == TRIGGER_TOUCH && prob(50))
			my_effect.ToggleActivate()
			warn = 1
		if(secondary_effect && secondary_effect.trigger == TRIGGER_TOUCH && prob(25))
			secondary_effect.ToggleActivate(0)
			warn = 1

		if(my_effect.effect == EFFECT_TOUCH && prob(50))
			my_effect.DoEffectTouch(M)
			warn = 1
		if(secondary_effect && secondary_effect.effect == EFFECT_TOUCH && secondary_effect.activated && prob(50))
			secondary_effect.DoEffectTouch(M)
			warn = 1

		if(warn)
			to_chat(M, "<b>You accidentally touch [src].<b>")
	..()

/obj/machinery/artifact/bullet_act(obj/projectile/P)
	if(istype(P,/obj/projectile/bullet) ||\
		istype(P,/obj/projectile/hivebotbullet))
		if(my_effect.trigger == TRIGGER_FORCE)
			my_effect.ToggleActivate()
		if(secondary_effect && secondary_effect.trigger == TRIGGER_FORCE && prob(25))
			secondary_effect.ToggleActivate(0)

	else if(istype(P, /obj/projectile/energy) || istype(P, /obj/projectile/ion))
		if(my_effect.trigger == TRIGGER_ENERGY)
			my_effect.ToggleActivate()
		if(secondary_effect && secondary_effect.trigger == TRIGGER_ENERGY && prob(25))
			secondary_effect.ToggleActivate(0)

/obj/machinery/artifact/ex_act(severity)
	switch(severity)
		if(EX_ACT_DEVASTATING)
			qdel(src)
		if(EX_ACT_HEAVY)
			if(prob(50))
				qdel(src)
			else
				if(my_effect.trigger == TRIGGER_FORCE || my_effect.trigger == TRIGGER_HEAT)
					my_effect.ToggleActivate()
				if(secondary_effect && (secondary_effect.trigger == TRIGGER_FORCE || secondary_effect.trigger == TRIGGER_HEAT) && prob(25))
					secondary_effect.ToggleActivate(0)
		if(EX_ACT_LIGHT)
			if(my_effect.trigger == TRIGGER_FORCE || my_effect.trigger == TRIGGER_HEAT)
				my_effect.ToggleActivate()
			if(secondary_effect && (secondary_effect.trigger == TRIGGER_FORCE || secondary_effect.trigger == TRIGGER_HEAT) && prob(25))
				secondary_effect.ToggleActivate(0)
	return

/obj/machinery/artifact/Move()
	..()
	if(my_effect)
		my_effect.UpdateMove()
	if(secondary_effect)
		secondary_effect.UpdateMove()