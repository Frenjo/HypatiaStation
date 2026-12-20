
///////////////////////////////////////////////Condiments
//Notes by Darem: The condiments food-subtype is for stuff you don't actually eat but you use to modify existing food. They all
//	leave empty containers when used up and can be filled/re-filled with other items. Formatting for first section is identical
//	to mixed-drinks code. If you want an object that starts pre-loaded, you need to make it in addition to the other code.

//Food items that aren't eaten normally and leave an empty container behind.
/obj/item/reagent_holder/food/condiment
	name = "Condiment Container"
	desc = "Just your average condiment container."
	icon = 'icons/obj/items/food.dmi'
	icon_state = "emptycondiment"
	atom_flags = ATOM_FLAG_OPEN_CONTAINER
	possible_transfer_amounts = list(1, 5, 10)
	volume = 50

/obj/item/reagent_holder/food/condiment/attackby(obj/item/W, mob/user)
	return

/obj/item/reagent_holder/food/condiment/attack_self(mob/user)
	return

/obj/item/reagent_holder/food/condiment/attack(mob/M, mob/user, def_zone)
	var/datum/reagents/R = src.reagents

	if(!R || !R.total_volume)
		to_chat(user, SPAN_WARNING("None of [src] left, oh no!"))
		return 0

	if(M == user)
		to_chat(M, SPAN_INFO("You swallow some of contents of the [src]."))
		if(reagents.total_volume)
			reagents.trans_to_ingest(M, 10)

		playsound(M.loc, 'sound/items/drink.ogg', rand(10, 50), 1)
		return 1

	else if(ishuman(M))
		for(var/mob/O in viewers(world.view, user))
			O.show_message(SPAN_WARNING("[user] attempts to feed [M] [src]."), 1)
		if(!do_mob(user, M))
			return
		for(var/mob/O in viewers(world.view, user))
			O.show_message(SPAN_WARNING("[user] feeds [M] [src]."), 1)

		M.attack_log += "\[[time_stamp()]\] <font color='orange'>Has been fed [src.name] by [user.name] ([user.ckey]) Reagents: [reagentlist(src)]</font>"
		user.attack_log += "\[[time_stamp()]\] <font color='red'>Fed [src.name] by [M.name] ([M.ckey]) Reagents: [reagentlist(src)]</font>"
		msg_admin_attack("[user.name] ([user.ckey]) fed [M.name] ([M.ckey]) with [src.name] (INTENT: [uppertext(user.a_intent)]) (<A href='byond://?_src_=holder;adminplayerobservecoodjump=1;X=[user.x];Y=[user.y];Z=[user.z]'>JMP</a>)")

		if(reagents.total_volume)
			reagents.trans_to_ingest(M, 10)

		playsound(M.loc, 'sound/items/drink.ogg', rand(10, 50), 1)
		return 1
	return 0

/obj/item/reagent_holder/food/condiment/attackby(obj/item/I, mob/user)
		return

/obj/item/reagent_holder/food/condiment/afterattack(obj/target, mob/user, flag)
	if(istype(target, /obj/structure/reagent_dispenser)) //A dispenser. Transfer FROM it TO us.
		if(!target.reagents.total_volume)
			to_chat(user, SPAN_WARNING("[target] is empty."))
			return

		if(reagents.total_volume >= reagents.maximum_volume)
			to_chat(user, SPAN_WARNING("[src] is full."))
			return

		var/obj/structure/reagent_dispenser/dispenser = target
		var/trans = dispenser.reagents.trans_to(src, dispenser.amount_per_transfer_from_this)
		to_chat(user, SPAN_INFO("You fill [src] with [trans] units of the contents of [target]."))

	//Something like a glass or a food item. Player probably wants to transfer TO it.
	else if(target.is_open_container() || istype(target, /obj/item/reagent_holder/food/snacks))
		if(!reagents.total_volume)
			to_chat(user, SPAN_WARNING("[src] is empty."))
			return
		if(target.reagents.total_volume >= target.reagents.maximum_volume)
			to_chat(user, SPAN_WARNING("You can't add any more to [target]."))
			return
		var/trans = src.reagents.trans_to(target, amount_per_transfer_from_this)
		to_chat(user, SPAN_INFO("You transfer [trans] units of the condiment to [target]."))

/obj/item/reagent_holder/food/condiment/on_reagent_change()
	var/datum/reagent/master = reagents.get_master_reagent()
	if(isnull(master))
		name = "Condiment Bottle"
		desc = "An empty condiment bottle."
		icon_state = "emptycondiment"
	else if(master.condiment_icon_state)
		name = master.condiment_name
		desc = master.condiment_desc
		icon_state = master.condiment_icon_state
	else
		name = "Misc Condiment Bottle"
		if(length(reagents.reagent_list) == 1)
			desc = "Looks like it is [master.name], but you are not sure."
		else
			desc = "A mixture of various condiments. [master.name] is one of them."
		icon_state = "mixedcondiments"


/obj/item/reagent_holder/food/condiment/enzyme
	name = "Universal Enzyme"
	desc = "Used in cooking various dishes."
	icon_state = "enzyme"
	starting_reagents = alist(/datum/reagent/enzyme = 50)

/obj/item/reagent_holder/food/condiment/sugar
	starting_reagents = alist(/datum/reagent/sugar = 50)

/obj/item/reagent_holder/food/condiment/saltshaker		//Seperate from above since it's a small shaker rather then
	name = "Salt Shaker"											//	a large one.
	desc = "Salt. From space oceans, presumably."
	icon_state = "saltshakersmall"
	possible_transfer_amounts = list(1, 20) //for clown turning the lid off
	amount_per_transfer_from_this = 1
	volume = 20
	starting_reagents = alist(/datum/reagent/sodiumchloride = 20)

/obj/item/reagent_holder/food/condiment/saltshaker/on_reagent_change()
	return

/obj/item/reagent_holder/food/condiment/peppermill
	name = "Pepper Mill"
	desc = "Often used to flavor food or make people sneeze."
	icon_state = "peppermillsmall"
	possible_transfer_amounts = list(1, 20) //for clown turning the lid off
	amount_per_transfer_from_this = 1
	volume = 20
	starting_reagents = alist(/datum/reagent/blackpepper = 20)

/obj/item/reagent_holder/food/condiment/peppermill/on_reagent_change()
	return