//This file was auto-corrected by findeclaration.exe on 25.5.2012 20:42:32

/* Tools!
 *
 * Contains:
 *	Wrench
 *	Screwdriver
 *	Wirecutters
 *	Welding Torch
 *	Crowbar
 *	Multitool
 */

/*
 * Wrench
 */
/obj/item/wrench
	name = "wrench"
	desc = "A wrench with many common uses. Can be usually found in your hand."
	icon = 'icons/obj/items.dmi'
	icon_state = "wrench"

	obj_flags = OBJ_FLAG_CONDUCT
	slot_flags = SLOT_BELT
	tool_types = alist(/decl/tool/wrench = 1)

	force = 5.0
	throwforce = 7.0
	w_class = WEIGHT_CLASS_SMALL
	matter_amounts = /datum/design/autolathe/wrench::materials
	origin_tech = /datum/design/autolathe/wrench::req_tech
	attack_verb = list("bashed", "battered", "bludgeoned", "whacked")

/*
 * Screwdriver
 */
/obj/item/screwdriver
	name = "screwdriver"
	desc = "You can be totally screwwy with this."
	icon = 'icons/obj/items.dmi'
	icon_state = "screwdriver"

	obj_flags = OBJ_FLAG_CONDUCT
	slot_flags = SLOT_BELT
	tool_types = alist(/decl/tool/screwdriver = 1)

	force = 5.0
	w_class = WEIGHT_CLASS_TINY
	throwforce = 5.0
	throw_speed = 3
	throw_range = 5
	matter_amounts = /datum/design/autolathe/screwdriver::materials
	origin_tech = /datum/design/autolathe/screwdriver::req_tech
	attack_verb = list("stabbed")

/obj/item/screwdriver/suicide_act(mob/user)
	user.visible_message(pick( \
		SPAN_DANGER("[user] is stabbing the [src.name] into \his temple! It looks like \he's trying to commit suicide."), \
		SPAN_DANGER("[user] is stabbing the [src.name] into \his heart! It looks like \he's trying to commit suicide.") \
		)
	)
	return(BRUTELOSS)

/obj/item/screwdriver/New()
	switch(pick("red", "blue", "purple", "brown", "green", "cyan", "yellow"))
		if("red")
			icon_state = "screwdriver2"
			item_state = "screwdriver"
		if("blue")
			icon_state = "screwdriver"
			item_state = "screwdriver_blue"
		if("purple")
			icon_state = "screwdriver3"
			item_state = "screwdriver_purple"
		if("brown")
			icon_state = "screwdriver4"
			item_state = "screwdriver_brown"
		if("green")
			icon_state = "screwdriver5"
			item_state = "screwdriver_green"
		if("cyan")
			icon_state = "screwdriver6"
			item_state = "screwdriver_cyan"
		if("yellow")
			icon_state = "screwdriver7"
			item_state = "screwdriver_yellow"

	if(prob(75))
		src.pixel_y = rand(0, 16)
	..()

/obj/item/screwdriver/attack(mob/living/carbon/M, mob/living/carbon/user)
	if(!istype(M))
		return ..()
	if(user.get_target_zone() != "eyes" && user.get_target_zone() != "head")
		return ..()
	if(user.fumbles())
		M = user
	return eyestab(M, user)

/*
 * Wirecutters
 */
/obj/item/wirecutters
	name = "wirecutters"
	desc = "This cuts wires."
	icon = 'icons/obj/items.dmi'
	icon_state = "cutters"

	obj_flags = OBJ_FLAG_CONDUCT
	slot_flags = SLOT_BELT
	tool_types = alist(/decl/tool/wirecutters = 1)

	force = 6.0
	throw_speed = 2
	throw_range = 9
	w_class = WEIGHT_CLASS_SMALL
	matter_amounts = /datum/design/autolathe/wirecutters::materials
	origin_tech = /datum/design/autolathe/wirecutters::req_tech
	attack_verb = list("pinched", "nipped")
	sharp = 1
	edge = 1

/obj/item/wirecutters/New()
	if(prob(50))
		icon_state = "cutters-y"
		item_state = "cutters_yellow"
	..()

/obj/item/wirecutters/attack(mob/living/carbon/C, mob/user)
	if(iscarbon(C) && istype(C.handcuffed, /obj/item/handcuffs/cable)) // Animals and robots can't be cuffed.
		user.visible_message(
			"\The [user] cuts \the [C]'s restraints with \the [src]!",
			"You cut \the [C]'s restraints with \the [src]!",
			"You hear cable being cut."
		)
		qdel(C.handcuffed)
		return
	else
		..()

/*
 * Welding Torch
 */
#define WELDING_TORCH_OFF 0
#define WELDING_TORCH_ON 1
#define WELDING_TORCH_WELDING 2
/obj/item/welding_torch
	name = "welding torch"
	icon = 'icons/obj/items.dmi'
	icon_state = "welder"

	obj_flags = OBJ_FLAG_CONDUCT
	slot_flags = SLOT_BELT
	tool_types = alist(/decl/tool/welder = 1)

	//Amount of OUCH when it's thrown
	force = 3.0
	throwforce = 5.0
	throw_speed = 1
	throw_range = 5
	w_class = WEIGHT_CLASS_SMALL

	//Cost to make in the autolathe
	matter_amounts = /datum/design/autolathe/welding_torch::materials

	//R&D tech level
	origin_tech = /datum/design/autolathe/welding_torch::req_tech

	//Welding torch specific stuff
	var/welding = WELDING_TORCH_OFF	//Whether or not the welding torch is off(0), on(1) or currently welding(2)
	var/status = 1					//Whether the welder is secured or unsecured (able to attach rods to it to make a flamethrower)
	var/max_fuel = 20				//The max amount of fuel the welder can hold

/obj/item/welding_torch/initialise()
	. = ..()
	create_reagents(max_fuel)
	reagents.add_reagent(/datum/reagent/fuel, max_fuel)

/obj/item/welding_torch/get_examine_text(mob/user)
	. = ..()
	if(!in_range(src, user))
		return
	. += SPAN_INFO("It has <em>[get_fuel()]/[max_fuel]</em> units of fuel left!")

/obj/item/welding_torch/attack_tool(obj/item/tool, mob/user)
	if(isscrewdriver(tool))
		if(welding)
			FEEDBACK_TURN_OFF_FIRST(user)
			return TRUE
		var/decl/tool/screwdriver/screwdriver = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(screwdriver.do_job(tool, user, src, message = SPAN_NOTICE("[status ? "The welder can now be attached and modified" : "You resecure the welder"].")))
			status = !status
			add_fingerprint(user)
		return TRUE

	return ..()

/obj/item/welding_torch/attack_by(obj/item/I, mob/user)
	if(!status && istype(I, /obj/item/stack/rods))
		var/obj/item/stack/rods/R = I
		R.use(1)
		var/obj/item/flamethrower/F = new/obj/item/flamethrower(user.loc)
		F.weldtool = src
		master = F
		user.drop_from_inventory(src, F)
		add_fingerprint(user)
		return TRUE
	return ..()

/obj/item/welding_torch/process()
	switch(welding)
		//If off
		if(WELDING_TORCH_OFF)
			if(src.icon_state != "welder") //Check that the sprite is correct, if it isnt, it means toggle() was not called
				src.force = 3
				src.damtype = "brute"
				src.icon_state = "welder"
				src.welding = 0
			return PROCESS_KILL
		//Welders left on now use up fuel, but lets not have them run out quite that fast
		if(WELDING_TORCH_ON)
			if(src.icon_state != "welder1") //Check that the sprite is correct, if it isnt, it means toggle() was not called
				src.force = 15
				src.damtype = "fire"
				src.icon_state = "welder1"
			if(prob(5))
				remove_fuel(1)

		//If you're actually actively welding, use fuel faster.
		//Is this actually used or set anywhere? - Nodrak
		if(WELDING_TORCH_WELDING)
			if(prob(75))
				remove_fuel(1)

	//I'm not sure what this does. I assume it has to do with starting fires...
	//...but it doesnt check to see if the welder is on or not.
	var/turf/location = src.loc
	if(ismob(location))
		var/mob/M = location
		if(M.l_hand == src || M.r_hand == src)
			location = GET_TURF(M)
	location?.hotspot_expose(700, 5)

/obj/item/welding_torch/afterattack(obj/O, mob/user, proximity)
	if(!proximity)
		return
	if(istype(O, /obj/structure/reagent_dispenser/fueltank) && get_dist(src, O) <= 1 && !src.welding)
		O.reagents.trans_to(src, max_fuel)
		to_chat(user, SPAN_INFO("Welder refueled."))
		playsound(src, 'sound/effects/refill.ogg', 50, 1, -6)
		return
	else if(istype(O, /obj/structure/reagent_dispenser/fueltank) && get_dist(src, O) <= 1 && src.welding)
		message_admins("[key_name_admin(user)] triggered a fueltank explosion.")
		log_game("[key_name(user)] triggered a fueltank explosion.")
		to_chat(user, SPAN_WARNING("That was stupid of you."))
		var/obj/structure/reagent_dispenser/fueltank/tank = O
		tank.explode()
		return
	if(src.welding)
		remove_fuel(1)
		var/turf/location = GET_TURF(user)
		if(isliving(O))
			var/mob/living/L = O
			L.IgniteMob()
		location?.hotspot_expose(700, 50, 1)
	return

/obj/item/welding_torch/attack_self(mob/user)
	toggle()
	return

//Returns the amount of fuel in the welder
/obj/item/welding_torch/proc/get_fuel()
	return reagents.get_reagent_amount(/datum/reagent/fuel)

//Removes fuel from the welding torch. If a mob is passed, it will perform an eyecheck on the mob. This should probably be renamed to use()
/obj/item/welding_torch/proc/remove_fuel(amount = 1, mob/M = null)
	if(!welding || !check_fuel())
		return FALSE
	if(get_fuel() >= amount)
		reagents.remove_reagent(/datum/reagent/fuel, amount)
		check_fuel()
		if(isnotnull(M))
			eyecheck(M)
		return TRUE
	else
		if(isnotnull(M))
			FEEDBACK_NOT_ENOUGH_WELDING_FUEL(M)
		return FALSE

//Returns whether or not the welding torch is currently on.
/obj/item/welding_torch/proc/isOn()
	return src.welding

//Sets the welding state of the welding torch. If you see W.welding = 1 anywhere, please change it to W.setWelding(1)
//so that the welding torch updates accordingly
/obj/item/welding_torch/proc/setWelding(temp_welding)
	//If we're turning it on
	if(temp_welding > 0)
		if(remove_fuel(1))
			to_chat(usr, SPAN_INFO("The [src] switches on."))
			src.force = 15
			src.damtype = "fire"
			src.icon_state = "welder1"
			START_PROCESSING(PCobj, src)
		else
			to_chat(usr, SPAN_INFO("Need more fuel!"))
			src.welding = WELDING_TORCH_OFF
			return
	//Otherwise
	else
		to_chat(usr, SPAN_INFO("The [src] switches off."))
		src.force = 3
		src.damtype = "brute"
		src.icon_state = "welder"
		src.welding = WELDING_TORCH_OFF

//Turns off the welder if there is no more fuel (does this really need to be its own proc?)
/obj/item/welding_torch/proc/check_fuel()
	if(get_fuel() <= 0 && welding)
		toggle(1)
		return FALSE
	return TRUE

//Toggles the welder off and on
/obj/item/welding_torch/proc/toggle(message = 0)
	if(!status)
		return
	src.welding = !src.welding
	if(src.welding)
		if(remove_fuel(1))
			to_chat(usr, SPAN_INFO("You switch the [src] on."))
			src.force = 15
			src.damtype = "fire"
			src.icon_state = "welder1"
			START_PROCESSING(PCobj, src)
		else
			to_chat(usr, SPAN_INFO("Need more fuel!"))
			src.welding = WELDING_TORCH_OFF
			return
	else
		if(!message)
			to_chat(usr, SPAN_INFO("You switch the [src] off."))
		else
			to_chat(usr, SPAN_INFO("The [src] shuts off!"))
		src.force = 3
		src.damtype = "brute"
		src.icon_state = "welder"
		src.welding = WELDING_TORCH_OFF

//Decides whether or not to damage a player's eyes based on what they're wearing as protection
//Note: This should probably be moved to mob
/obj/item/welding_torch/proc/eyecheck(mob/user)
	if(!iscarbon(user))
		return 1
	var/mob/living/carbon/C = user
	var/safety = C.eyecheck()
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		var/obj/item/organ/internal/E = H.get_organ_by_function(/decl/organ_function/sight)
		switch(safety)
			if(1)
				to_chat(H, SPAN_WARNING("Your eyes sting a little."))
				E.damage += rand(1, 2)
				if(E.damage > 12)
					H.adjust_blurriness(rand(3, 6))
			if(0)
				to_chat(H, SPAN_WARNING("Your eyes burn."))
				E.damage += rand(2, 4)
				if(E.damage > 10)
					E.damage += rand(4, 10)
			if(-INFINITY to -1)
				if(istype(H.glasses, /obj/item/clothing/glasses/thermal))
					to_chat(H, SPAN_WARNING("Your thermals intensify the welder's glow. Your eyes itch and burn severely."))
				else
					to_chat(H, SPAN_WARNING("The welder's glow is far too bright for you. Your eyes itch and burn severely."))
				H.adjust_blurriness(rand(12, 20))
				E.damage += rand(12, 16)
		if(safety < 2)
			if(E.damage > 10)
				to_chat(H, SPAN_WARNING("Your eyes are really starting to hurt. This can't be good for you!"))
			if(E.damage >= E.min_broken_damage)
				to_chat(H, SPAN_WARNING("You go blind!"))
				H.add_trait(/decl/trait/blind, /obj/item/welding_torch)
			else if(E.damage >= E.min_bruised_damage)
				to_chat(H, SPAN_WARNING("You go blind!"))
				H.set_blindness(5)
				H.set_blurriness(5)
				H.add_temporary_trait(/decl/trait/nearsighted, /obj/item/welding_torch, 10 SECONDS)
	return

/obj/item/welding_torch/attack(mob/M, mob/user)
	if(hasorgans(M))
		var/mob/living/carbon/human/H = M
		var/obj/item/organ/external/S = H.organs_by_name[user.get_target_zone()]
		if(!S)
			return
		if(!(S.status & ORGAN_ROBOT) || user.a_intent != INTENT_HELP)
			return ..()
		if(S.brute_dam)
			S.heal_damage(15, 0, 0, 1)
			if(user != M)
				user.visible_message(
					SPAN_WARNING("\The [user] patches some dents on \the [M]'s [S.display_name] with \the [src]."),
					SPAN_WARNING("You patch some dents on \the [M]'s [S.display_name]."),
					"You hear a welder."
				)
			else
				user.visible_message(
					SPAN_WARNING("\The [user] patches some dents on their [S.display_name] with \the [src]."),
					SPAN_WARNING("You patch some dents on your [S.display_name]."),
					"You hear a welder."
				)
		else
			to_chat(user, "Nothing to fix!")
	else
		return ..()
#undef WELDING_TORCH_OFF
#undef WELDING_TORCH_ON
#undef WELDING_TORCH_WELDING

/obj/item/welding_torch/industrial
	name = "industrial welding torch"
	max_fuel = 40
	matter_amounts = /datum/design/autolathe/industrial_welding_torch::materials
	origin_tech = alist(/decl/tech/engineering = 2)

/obj/item/welding_torch/upgraded
	name = "upgraded welding torch"
	max_fuel = 80
	w_class = WEIGHT_CLASS_NORMAL
	matter_amounts = alist(/decl/material/steel = QUARTER_SHEET_MATERIAL_AMOUNT * 0.7, /decl/material/glass = QUARTER_SHEET_MATERIAL_AMOUNT * 1.2)
	origin_tech = alist(/decl/tech/engineering = 3)

/obj/item/welding_torch/experimental
	name = "experimental welding torch"
	max_fuel = 40
	w_class = WEIGHT_CLASS_NORMAL
	matter_amounts = /datum/design/experimental_welder::materials
	origin_tech = /datum/design/experimental_welder::req_tech

	var/last_gen = 0 // The time that fuel has been generated up to.
	var/gen_delay = 2.5 SECONDS // How long it takes to generate a unit of fuel.

/obj/item/welding_torch/experimental/get_fuel()
	fuel_gen()
	return ..()

// Generates the fuel for however long it's been since this was last called, so that it doesn't need to process.
/obj/item/welding_torch/experimental/proc/fuel_gen()
	var/gen_amount = round((world.time - last_gen) / gen_delay)
	if(gen_amount < 1)
		return

	last_gen += gen_amount * gen_delay
	reagents.add_reagent(/datum/reagent/fuel, min(gen_amount, max_fuel - reagents.total_volume))

/*
 * Crowbar
 */
/obj/item/crowbar
	name = "crowbar"
	desc = "Used to remove floors and to pry open doors."
	icon = 'icons/obj/items.dmi'
	icon_state = "crowbar"

	obj_flags = OBJ_FLAG_CONDUCT
	slot_flags = SLOT_BELT
	tool_types = alist(/decl/tool/crowbar = 1)

	force = 5.0
	throwforce = 7.0
	item_state = "crowbar"
	w_class = WEIGHT_CLASS_SMALL
	matter_amounts = /datum/design/autolathe/crowbar::materials
	origin_tech = /datum/design/autolathe/crowbar::req_tech
	attack_verb = list("attacked", "bashed", "battered", "bludgeoned", "whacked")

/obj/item/crowbar/red
	icon = 'icons/obj/items.dmi'
	icon_state = "red_crowbar"
	item_state = "crowbar_red"

/**
 * Multitool -- A multitool is used for hacking electronic devices.
 * TO-DO -- Using it as a power measurement tool for cables etc. Nannek.
 *
 */
/obj/item/multitool
	name = "multitool"
	desc = "Used for pulsing wires to test which to cut. Not recommended by doctors."
	icon = 'icons/obj/items/devices/device.dmi'
	icon_state = "multitool"

	obj_flags = OBJ_FLAG_CONDUCT
	tool_types = alist(/decl/tool/multitool = 1)

	force = 5.0
	w_class = WEIGHT_CLASS_SMALL
	throwforce = 5.0
	throw_range = 15
	throw_speed = 3
	desc = "You can use this on airlocks or APCs to try to hack them without cutting wires."
	matter_amounts = /datum/design/autolathe/multitool::materials
	origin_tech = /datum/design/autolathe/multitool::req_tech
	var/obj/machinery/telecoms/buffer // simple machine buffer for device linkage