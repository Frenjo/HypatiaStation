/* SmartFridge.  Much todo
*/
/obj/machinery/smartfridge
	name = "\improper SmartFridge"
	icon = 'icons/obj/vending.dmi'
	icon_state = "smartfridge"
	layer = 2.9
	density = TRUE
	anchored = TRUE
	atom_flags = ATOM_FLAG_NO_REACT

	machinery_flags = MACHINERY_FLAG_HAS_PANEL | MACHINERY_FLAG_CAN_DISMANTLE
	board_path = /obj/item/circuitboard/smartfridge

	power_usage = alist(
		USE_POWER_IDLE = 5,
		USE_POWER_ACTIVE = 100
	)

	var/global/max_n_of_items = 999 // Sorry but the BYOND infinite loop detector doesn't look things over 1000.
	var/icon_on = "smartfridge"
	var/icon_off = "smartfridge-off"
	var/icon_panel = "smartfridge-panel"
	var/item_quants = list()
	var/ispowered = 1 //starts powered
	var/isbroken = 0

/obj/machinery/smartfridge/can_dismantle(mob/user)
	if(!isopenturf(loc))
		to_chat(user, SPAN_WARNING("\The [src] is built into the wall."))
		return FALSE
	return ..()

/obj/machinery/smartfridge/on_panel_toggled(mob/user)
	cut_overlays()
	if(panel_open)
		add_overlay(icon_panel)
	updateUsrDialog()

/obj/machinery/smartfridge/proc/accept_check(obj/item/O)
	return istype(O, /obj/item/reagent_holder/food/snacks/grown) || istype(O, /obj/item/seeds)

/obj/machinery/smartfridge/seeds
	name = "\improper MegaSeed Servitor"
	desc = "When you need seeds fast!"
	icon = 'icons/obj/vending.dmi'
	icon_state = "seeds"
	icon_on = "seeds"
	icon_off = "seeds-off"
	icon_panel = "seeds-panel"

/obj/machinery/smartfridge/seeds/accept_check(obj/item/O)
	return istype(O, /obj/item/seeds)

/obj/machinery/smartfridge/secure
	var/seconds_electrified = 0
	var/shoot_inventory = FALSE
	var/locked = 0 // 1 if the ID scan wire is cut, -1 if it's been pulsed, which bypasses the access check.

	var/datum/wires/smartfridge/wires = null

/obj/machinery/smartfridge/secure/initialise()
	. = ..()
	wires = new /datum/wires/smartfridge(src)

/obj/machinery/smartfridge/secure/Destroy()
	QDEL_NULL(wires)
	return ..()

// Taking this apart would get around its lock, as that drops everything inside.
/obj/machinery/smartfridge/secure/can_dismantle(mob/user)
	if(!allowed(user) && !emagged && locked != -1)
		FEEDBACK_ACCESS_DENIED(user)
		return FALSE
	return ..()

/obj/machinery/smartfridge/secure/extract
	name = "slime extract storage"
	desc = "A refrigerated storage unit for slime extracts."
	req_access = list(ACCESS_RESEARCH)

/obj/machinery/smartfridge/secure/extract/accept_check(obj/item/O)
	if(istype(O,/obj/item/slime_extract))
		return TRUE
	return FALSE

/obj/machinery/smartfridge/secure/medbay
	name = "refrigerated medicine storage"
	desc = "A refrigerated storage unit for storing medicine and chemicals."
	icon_state = "smartfridge" //To fix the icon in the map editor.
	icon_on = "smartfridge_chem"
	req_one_access = list(ACCESS_MEDICAL, ACCESS_CHEMISTRY)

/obj/machinery/smartfridge/secure/medbay/accept_check(obj/item/O)
	return istype(O, /obj/item/reagent_holder/glass) || istype(O, /obj/item/pill_bottle) || istype(O, /obj/item/reagent_holder/pill)

/obj/machinery/smartfridge/secure/virology
	name = "refrigerated virus storage"
	desc = "A refrigerated storage unit for storing viral material."
	req_access = list(ACCESS_VIROLOGY)
	icon_state = "smartfridge_virology"
	icon_on = "smartfridge_virology"
	icon_off = "smartfridge_virology-off"

/obj/machinery/smartfridge/secure/virology/accept_check(obj/item/O)
	return istype(O, /obj/item/reagent_holder/glass/beaker/vial) || istype(O, /obj/item/virusdish)

/obj/machinery/smartfridge/chemistry
	name = "smart chemical storage"
	desc = "A refrigerated storage unit for medicine and chemical storage."

/obj/machinery/smartfridge/chemistry/accept_check(obj/item/O)
	return istype(O, /obj/item/pill_bottle) || istype(O, /obj/item/reagent_holder)

/obj/machinery/smartfridge/chemistry/virology
	name = "smart virus storage"
	desc = "A refrigerated storage unit for volatile sample storage."

/obj/machinery/smartfridge/drinks
	name = "drink showcase"
	desc = "A refrigerated storage unit for tasty tasty alcohol."

/obj/machinery/smartfridge/drinks/accept_check(obj/item/O)
	return istype(O, /obj/item/reagent_holder/glass) || istype(O, /obj/item/reagent_holder/food/drinks) || istype(O, /obj/item/reagent_holder/food/condiment)

/obj/machinery/smartfridge/power_change()
	if( powered() )
		src.ispowered = 1
		stat &= ~NOPOWER
		if(!isbroken)
			icon_state = icon_on
	else
		spawn(rand(0, 15))
		src.ispowered = 0
		stat |= NOPOWER
		if(!isbroken)
			icon_state = icon_off


/*******************
*   Item Adding
********************/

/obj/machinery/smartfridge/attack_by(obj/item/I, mob/user)
	if(!ispowered)
		to_chat(user, SPAN_NOTICE("\The [src] is unpowered and useless."))
		return TRUE

	if(accept_check(I))
		if(length(contents) >= max_n_of_items)
			to_chat(user, SPAN_NOTICE("\The [src] is full."))
			return TRUE
		user.drop_from_inventory(I, src)
		if(item_quants[I.name])
			item_quants[I.name]++
		else
			item_quants[I.name] = 1
		user.visible_message(
			SPAN_NOTICE("[user] has added \the [I] to \the [src]."),
			SPAN_NOTICE("You add \the [I] to \the [src].")
		)
		updateUsrDialog()
		return TRUE

	if(istype(I, /obj/item/bag/plants))
		var/obj/item/bag/plants/P = I
		var/plants_loaded = 0
		for(var/obj/G in P.contents)
			if(accept_check(G))
				if(length(contents) >= max_n_of_items)
					to_chat(user, SPAN_NOTICE("\The [src] is full."))
					return TRUE
				P.storage.remove_from_storage(G, src)
				if(item_quants[G.name])
					item_quants[G.name]++
				else
					item_quants[G.name] = 1
				plants_loaded++
		if(plants_loaded)
			user.visible_message(
				SPAN_NOTICE("[user] loads \the [src] with \the [P]."),
				SPAN_NOTICE("You load \the [src] with \the [P].")
			)
			if(length(P.contents))
				to_chat(user, SPAN_NOTICE("Some items are refused."))
		updateUsrDialog()
		return TRUE

	if(..())
		return TRUE

	to_chat(user, SPAN_NOTICE("\The [src] smartly refuses [I]."))
	return TRUE

/obj/machinery/smartfridge/secure/attack_emag(obj/item/card/emag/emag, mob/user, uses)
	if(emagged)
		FEEDBACK_ALREADY_EMAGGED(user)
		return FALSE

	emagged = TRUE
	to_chat(user, SPAN_WARNING("You short out the product lock on \the [src]."))
	return TRUE

/obj/machinery/smartfridge/secure/attack_tool(obj/item/tool, mob/user)
	if(ismultitool(tool) || iswirecutter(tool))
		if(panel_open)
			attack_hand(user)
		return TRUE

	return ..()

/obj/machinery/smartfridge/attack_ai(mob/user)
	return FALSE

/obj/machinery/smartfridge/attack_hand(mob/user)
	user.set_machine(src)
	interact(user)

/*******************
*   SmartFridge Menu
********************/

/obj/machinery/smartfridge/interact(mob/user)
	if(!src.ispowered)
		return

	var/dat = "<TT><b>Select an item:</b><br>"

	if(!length(contents))
		dat += "<font color = 'red'>No product loaded!</font>"
	else
		for (var/O in item_quants)
			if(item_quants[O] > 0)
				var/N = item_quants[O]
				dat += "<FONT color = 'blue'><B>[capitalize(O)]</B>:"
				dat += " [N] </font>"
				dat += "<a href='byond://?src=\ref[src];vend=[O];amount=1'>Vend</A> "
				if(N > 5)
					dat += "(<a href='byond://?src=\ref[src];vend=[O];amount=5'>x5</A>)"
					if(N > 10)
						dat += "(<a href='byond://?src=\ref[src];vend=[O];amount=10'>x10</A>)"
						if(N > 25)
							dat += "(<a href='byond://?src=\ref[src];vend=[O];amount=25'>x25</A>)"
				if(N > 1)
					dat += "(<a href='byond://?src=\ref[src];vend=[O];amount=[N]'>All</A>)"
				dat += "<br>"

		dat += "</TT>"
	SHOW_BROWSER(user, "<HEAD><TITLE>[src] Supplies</TITLE></HEAD><TT>[dat]</TT>", "window=smartfridge")
	return

/obj/machinery/smartfridge/Topic(href, href_list)
	if(..())
		return
	usr.set_machine(src)

	if (href_list["vend"])
		var/N = href_list["vend"]
		var/amount = text2num(href_list["amount"])

		if(item_quants[N] <= 0) // Sanity check, there are probably ways to press the button when it shouldn't be possible.
			return

		item_quants[N] = max(item_quants[N] - amount, 0)

		var/i = amount
		for(var/obj/O in contents)
			if(O.name == N)
				O.forceMove(loc)
				i--
				if(i <= 0)
					break
	src.add_fingerprint(usr)
	src.updateUsrDialog()
	return

/************************
*   Secure SmartFridges
*************************/

/obj/machinery/smartfridge/secure/process()
	if(!src.ispowered)
		return
	if(src.seconds_electrified > 0)
		src.seconds_electrified--
	if(src.shoot_inventory && prob(2))
		src.throw_item()

/obj/machinery/smartfridge/secure/proc/throw_item()
	var/obj/throw_item = null
	var/mob/living/target = locate() in view(7,src)
	if(!target)
		return FALSE

	for (var/O in item_quants)
		if(item_quants[O] <= 0) //Try to use a record that actually has something to dump.
			continue

		item_quants[O]--
		for(var/obj/T in contents)
			if(T.name == O)
				T.forceMove(loc)
				throw_item = T
				break
		break
	if(!throw_item)
		return FALSE
	spawn(0)
		throw_item.throw_at(target,16,3)
	src.visible_message("\red <b>[src] launches [throw_item.name] at [target.name]!</b>")
	return TRUE

/obj/machinery/smartfridge/secure/proc/shock(mob/user, prb)
	if(!src.ispowered)		// unpowered, no shock
		return FALSE
	if(!prob(prb))
		return FALSE
	make_sparks(5, TRUE, src)
	if(electrocute_mob(user, GET_AREA(src), src, 0.7))
		return TRUE
	else
		return FALSE

/obj/machinery/smartfridge/secure/attack_hand(mob/user)
	user.set_machine(src)
	if(seconds_electrified != 0 && shock(user, 100))
		return
	return ..()

/obj/machinery/smartfridge/secure/Topic(href, href_list)
	usr.set_machine(src)
	if((usr.contents.Find(src) || (in_range(src, usr) && isturf(src.loc))))
		if ((!src.allowed(usr)) && (!src.emagged) && (src.locked != -1) && href_list["vend"]) //For SECURE VENDING MACHINES YEAH
			FEEDBACK_ACCESS_DENIED(usr) // Unless emagged of course.
			return
	..()
	return

/obj/machinery/smartfridge/secure/interact(mob/user)
	. = ..()
	if(ispowered && panel_open)
		wires.Interact(user)
