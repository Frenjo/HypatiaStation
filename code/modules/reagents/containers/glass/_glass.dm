
////////////////////////////////////////////////////////////////////////////////
/// (Mixing)Glass.
////////////////////////////////////////////////////////////////////////////////
/obj/item/reagent_holder/glass
	name = " "
	var/base_name = " "
	desc = " "
	icon = 'icons/obj/chemical.dmi'
	icon_state = "null"
	item_state = "null"
	atom_flags = ATOM_FLAG_OPEN_CONTAINER
	amount_per_transfer_from_this = 10
	possible_transfer_amounts = list(5, 10, 15, 25, 30, 50)
	volume = 50

	var/label_text = ""

	var/list/can_be_placed_into = list(
		/obj/machinery/chem_master,
		/obj/machinery/chem_dispenser,
		/obj/machinery/reagentgrinder,
		/obj/structure/table,
		/obj/structure/closet,
		/obj/structure/sink,
		/obj/machinery/atmospherics/unary/cryo_cell,
		/obj/machinery/dna_scannernew,
		/obj/item/grenade/chemical,
		/mob/living/bot/medbot,
		/obj/machinery/computer/pandemic,
		/obj/machinery/iv_drip,
		/obj/machinery/disease_incubator,
		/obj/machinery/disposal,
		/obj/machinery/apiary,
		/mob/living/simple/cow,
		/mob/living/simple/hostile/retaliate/goat,
		/obj/machinery/computer/disease_centrifuge,
		/obj/machinery/sleeper,
		/obj/machinery/smartfridge/,
		/obj/machinery/biogenerator,
		/obj/machinery/hydroponics,
		/obj/machinery/constructable_frame
	)

/obj/item/reagent_holder/glass/initialise()
	. = ..()
	base_name = name

/obj/item/reagent_holder/glass/get_examine_text(mob/user)
	. = ..()
	if(!in_range(src, user))
		return

	if(length(reagents?.reagent_list))
		. += SPAN_INFO("It contains <em>[reagents.total_volume]</em> units of liquid.")
	else
		. += SPAN_INFO("It is empty.")
	if(!is_open_container())
		. += SPAN_INFO("It is sealed with an airtight lid.")

/obj/item/reagent_holder/glass/attack_self()
	..()
	if(is_open_container())
		to_chat(usr, SPAN_NOTICE("You put the lid on \the [src]."))
		UNSET_ATOM_FLAGS(src, ATOM_FLAG_OPEN_CONTAINER)
	else
		to_chat(usr, SPAN_NOTICE("You take the lid off \the [src]."))
		SET_ATOM_FLAGS(src, ATOM_FLAG_OPEN_CONTAINER)
	update_icon()

/obj/item/reagent_holder/glass/afterattack(obj/target, mob/user, flag)
	if(!is_open_container() || !flag)
		return

	if(isnotnull(target.get_storage())) // It's been put inside instead.
		return
	for(var/type in src.can_be_placed_into)
		if(istype(target, type))
			return

	if(ismob(target) && target.reagents && reagents.total_volume)
		to_chat(user, SPAN_INFO("You splash the solution onto [target]."))

		var/mob/living/M = target
		var/list/injected = list()
		for_no_type_check(var/datum/reagent/R, reagents.reagent_list)
			injected += R.name
		var/contained = english_list(injected)
		M.attack_log += "\[[time_stamp()]\] <font color='orange'>Has been splashed with [src.name] by [user.name] ([user.ckey]). Reagents: [contained]</font>"
		user.attack_log += "\[[time_stamp()]\] <font color='red'>Used the [src.name] to splash [M.name] ([M.key]). Reagents: [contained]</font>"
		msg_admin_attack("[user.name] ([user.ckey]) splashed [M.name] ([M.key]) with [src.name]. Reagents: [contained] (INTENT: [uppertext(user.a_intent)]) (<A href='byond://?_src_=holder;adminplayerobservecoodjump=1;X=[user.x];Y=[user.y];Z=[user.z]'>JMP</a>)")

		for(var/mob/O in viewers(world.view, user))
			O.show_message(SPAN_WARNING("[target] has been splashed with something by [user]!"), 1)
		src.reagents.reaction(target, TOUCH)
		spawn(5)
			src.reagents.clear_reagents()
		return
	else if(istype(target, /obj/structure/reagent_dispenser)) //A dispenser. Transfer FROM it TO us.
		if(!target.reagents.total_volume && target.reagents)
			to_chat(user, SPAN_WARNING("[target] is empty."))
			return

		if(reagents.total_volume >= reagents.maximum_volume)
			to_chat(user, SPAN_WARNING("[src] is full."))
			return

		var/obj/structure/reagent_dispenser/dispenser = target
		var/trans = dispenser.reagents.trans_to(src, dispenser.amount_per_transfer_from_this)
		to_chat(user, SPAN_INFO("You fill [src] with [trans] units of the contents of [target]."))

	else if(target.is_open_container() && target.reagents) //Something like a glass. Player probably wants to transfer TO it.
		if(!reagents.total_volume)
			to_chat(user, SPAN_WARNING("[src] is empty."))
			return

		if(target.reagents.total_volume >= target.reagents.maximum_volume)
			to_chat(user, SPAN_WARNING("[target] is full."))
			return

		var/trans = src.reagents.trans_to(target, amount_per_transfer_from_this)
		to_chat(user, SPAN_INFO("You transfer [trans] units of the solution to [target]."))

	//Safety for dumping stuff into a ninja suit. It handles everything through attackby() and this is unnecessary.
	else if(istype(target, /obj/item/clothing/suit/space/ninja))
		return

	else if(istype(target, /obj/machinery/bunsen_burner))
		return

	else if(istype(target, /obj/machinery/smartfridge))
		return

	else if(istype(target, /obj/machinery/radiocarbon_spectrometer))
		return

	else if(reagents.total_volume)
		to_chat(user, SPAN_INFO("You splash the solution onto [target]."))
		src.reagents.reaction(target, TOUCH)
		spawn(5)
			src.reagents.clear_reagents()
		return

/obj/item/reagent_holder/glass/attackby(obj/item/W, mob/user)
	if(istype(W, /obj/item/pen) || istype(W, /obj/item/flashlight/pen))
		var/tmp_label = sanitize(input(user, "Enter a label for [src.name]", "Label", src.label_text))
		if(length(tmp_label) > 10)
			to_chat(user, SPAN_WARNING("The label can be at most 10 characters long."))
		else
			to_chat(user, SPAN_INFO("You set the label to \"[tmp_label]\"."))
			src.label_text = tmp_label
			src.update_name_label()

/obj/item/reagent_holder/glass/proc/update_name_label()
	if(src.label_text == "")
		src.name = src.base_name
	else
		src.name = "[src.base_name] ([src.label_text])"

// vials are defined twice, what?
/*
/obj/item/reagent_holder/glass/beaker/vial
	name = "vial"
	desc = "Small glass vial. Looks fragile."
	icon_state = "vial"
	g_amt = 500
	volume = 15
	amount_per_transfer_from_this = 5
	possible_transfer_amounts = list(1,5,15)
	flags = FPRINT | TABLEPASS | OPENCONTAINER */

/*
/obj/item/reagent_holder/glass/blender_jug
	name = "Blender Jug"
	desc = "A blender jug, part of a blender."
	icon = 'icons/obj/kitchen.dmi'
	icon_state = "blender_jug_e"
	volume = 100

	on_reagent_change()
		switch(src.reagents.total_volume)
			if(0)
				icon_state = "blender_jug_e"
			if(1 to 75)
				icon_state = "blender_jug_h"
			if(76 to 100)
				icon_state = "blender_jug_f"

/obj/item/reagent_holder/glass/canister		//not used apparantly
	desc = "It's a canister. Mainly used for transporting fuel."
	name = "canister"
	icon = 'icons/obj/atmospherics/tank.dmi'
	icon_state = "canister"
	item_state = "canister"
	m_amt = 300
	g_amt = 0
	w_class = 4.0

	amount_per_transfer_from_this = 20
	possible_transfer_amounts = list(10,20,30,60)
	volume = 120
	flags = FPRINT

/obj/item/reagent_holder/glass/dispenser
	name = "reagent glass"
	desc = "A reagent glass."
	icon = 'icons/obj/chemical.dmi'
	icon_state = "beaker0"
	amount_per_transfer_from_this = 10
	flags = FPRINT | TABLEPASS | OPENCONTAINER

/obj/item/reagent_holder/glass/dispenser/surfactant
	name = "reagent glass (surfactant)"
	icon_state = "liquid"

	New()
		..()
		reagents.add_reagent("fluorosurfactant", 20)
*/