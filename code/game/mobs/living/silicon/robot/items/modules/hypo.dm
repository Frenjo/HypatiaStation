/obj/item/reagent_holder/robot_hypo
	name = "robot hypospray"
	desc = "An advanced chemical synthesizer and injection system, designed for heavy-duty medical equipment."
	icon = 'icons/obj/items/robot_modules.dmi'
	icon_state = "hypo"
	item_state = "hypo"

	amount_per_transfer_from_this = 5
	volume = 30
	possible_transfer_amounts = null

	var/mode = 1
	var/charge_cost = 50
	var/charge_tick = 0
	var/recharge_time = 5 //Time it takes for shots to recharge (in seconds)

	var/list/datum/reagents/reagent_list = list()
	//var/list/reagent_types = list(/datum/reagent/tricordrazine, /datum/reagent/inaprovaline, /datum/reagent/spaceacillin)
	var/list/reagent_types = list(/datum/reagent/dexalin, /datum/reagent/kelotane, /datum/reagent/bicaridine, /datum/reagent/dylovene, /datum/reagent/inaprovaline, /datum/reagent/spaceacillin)

/obj/item/reagent_holder/robot_hypo/initialise()
	. = ..()
	for(var/reagent_type in reagent_types)
		add_reagent(reagent_type)
	START_PROCESSING(PCobj, src)

/obj/item/reagent_holder/robot_hypo/Destroy()
	STOP_PROCESSING(PCobj, src)
	return ..()

/obj/item/reagent_holder/robot_hypo/process() //Every [recharge_time] seconds, recharge some reagents for the cyborg
	charge_tick++
	if(charge_tick < recharge_time)
		return 0
	charge_tick = 0

	if(isrobot(loc))
		var/mob/living/silicon/robot/robby = loc
		if(robby?.cell)
			var/datum/reagents/reagent = reagent_list[mode]
			if(reagent.total_volume < reagent.maximum_volume) // Don't recharge reagents and drain power if the storage is full.
				robby.cell.use(charge_cost) // Take power from borg...
				reagent.add_reagent(reagent_types[mode], 5) // And fill hypo with reagent.
	//update_icon()
	return 1

// Use this to add more chemicals for the robot hypospray to produce.
/obj/item/reagent_holder/robot_hypo/proc/add_reagent(reagent_type)
	reagent_types |= reagent_type
	var/datum/reagents/holder = new /datum/reagents(30)
	holder.my_atom = src
	holder.add_reagent(reagent_type, 30)
	reagent_list.Add(holder)

/obj/item/reagent_holder/robot_hypo/attack(mob/M, mob/user)
	var/datum/reagents/R = reagent_list[mode]
	if(!R.total_volume)
		to_chat(user, SPAN_WARNING("The injector is empty."))
		return
	if(!ismob(M))
		return
	if(R.total_volume)
		to_chat(user, SPAN_INFO("You inject [M] with the injector."))
		to_chat(M, SPAN_WARNING("You feel a tiny prick!"))

		R.reaction(M, INGEST)
		if(M.reagents)
			var/trans = R.trans_to(M, amount_per_transfer_from_this)
			to_chat(user, SPAN_INFO("[trans] units injected. [R.total_volume] units remaining."))
	return

/obj/item/reagent_holder/robot_hypo/attack_self(mob/user)
	playsound(src, 'sound/effects/pop.ogg', 50, 0)		//Change the mode
	mode++
	if(mode > length(reagent_list))
		mode = 1

	charge_tick = 0 //Prevents wasted chems/cell charge if you're cycling through modes.
	var/datum/reagent/reagent_type = reagent_types[mode]
	to_chat(user, SPAN_INFO("Synthesizer is now producing '[reagent_type::name]'."))
	return

/obj/item/reagent_holder/robot_hypo/get_examine_text(mob/user)
	. = ..()
	if(!in_range(src, user))
		return

	var/empty = TRUE
	for_no_type_check(var/datum/reagents/holder, reagent_list)
		var/datum/reagent/reagent = locate() in holder.reagent_list
		if(isnotnull(reagent))
			. += SPAN_INFO("It currently has [reagent.volume] units of [reagent.name] stored.")
			empty = FALSE

	if(empty)
		. += SPAN_INFO("It is currently empty. Allow some time for the internal syntheszier to produce more.")

// Peace hypospray
/obj/item/reagent_holder/robot_hypo/peace
	name = "peace hypospray"

	reagent_types = list(/datum/reagent/cryptobiolin)

// Emagged (poison) hypospray
/obj/item/reagent_holder/robot_hypo/emagged
	icon_state = "hypo_s"

	reagent_types = list(/datum/reagent/toxin/chloralhydrate, /datum/reagent/toxin/cyanide, /datum/reagent/toxin/lexorin, /datum/reagent/toxin/soporific, /datum/reagent/toxin)