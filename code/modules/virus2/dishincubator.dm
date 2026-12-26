/obj/machinery/disease_incubator
	name = "pathogenic incubator"
	density = TRUE
	anchored = TRUE
	icon = 'icons/obj/machines/virology.dmi'
	icon_state = "incubator"

	machinery_flags = MACHINERY_FLAG_HAS_PANEL | MACHINERY_FLAG_CAN_DISMANTLE
	board_path = /obj/item/circuitboard/disease_incubator

	var/obj/item/virusdish/dish
	var/obj/item/reagent_holder/glass/beaker = null
	var/radiation = 0

	var/on = 0
	var/power = 0

	var/foodsupply = 0
	var/toxins = 0

	var/virusing

/obj/machinery/disease_incubator/can_dismantle(mob/user)
	if(on)
		FEEDBACK_TURN_OFF_FIRST(user)
		return FALSE
	return ..()

/obj/machinery/disease_incubator/attack_by(obj/item/I, mob/user)
	if(istype(I, /obj/item/reagent_holder/glass) || istype(I, /obj/item/reagent_holder/syringe))
		var/is_beaker = istype(I, /obj/item/reagent_holder/glass)
		if(isnotnull(beaker))
			to_chat(user, SPAN_WARNING("A [is_beaker ? "beaker" : "syringe"] is already loaded into the machine."))
			return TRUE
		beaker = I
		user.drop_item()
		I.forceMove(src)
		user.visible_message(
			SPAN_INFO("[user] adds \the [is_beaker ? "beaker" : "syringe"] to the machine."),
			SPAN_INFO("You add the [is_beaker ? "beaker" : "syringe"] to the machine.")
		)
		updateUsrDialog()
		return TRUE

	if(istype(I, /obj/item/virusdish))
		if(isnotnull(dish))
			to_chat(user, SPAN_WARNING("A dish is already loaded into the machine."))
			return TRUE
		dish = I
		user.drop_item()
		I.forceMove(src)
		user.visible_message(
			SPAN_INFO("[user] adds \the [I] to the machine."),
			SPAN_INFO("You add \the [I] to the machine.")
		)
		updateUsrDialog()
		return TRUE

	return ..()

/obj/machinery/disease_incubator/Topic(href, href_list)
	if(..()) return

	if(usr) usr.set_machine(src)

	if (href_list["ejectchem"])
		if(beaker)
			beaker.forceMove(loc)
			beaker = null
	if(!dish)
		return
	if (href_list["power"])
		on = !on
		if(on)
			icon_state = "incubator_on"
		else
			icon_state = "incubator"
	if (href_list["ejectdish"])
		if(dish)
			dish.forceMove(loc)
			dish = null
	if (href_list["rad"])
		radiation += 10
	if (href_list["flush"])
		radiation = 0
		toxins = 0
		foodsupply = 0

	if(href_list["virus"])
		if (!dish)
			state("\The [src.name] buzzes, \"No viral culture sample detected.\"", "blue")
		else
			var/datum/reagent/blood/B = locate(/datum/reagent/blood) in beaker.reagents.reagent_list
			if (!B)
				state("\The [src.name] buzzes, \"No suitable breeding enviroment detected.\"", "blue")
			else
				if (!B.data["virus2"])
					B.data["virus2"] = list()
				var/list/virus = list("[dish.virus2.uniqueID]" = dish.virus2.getcopy())
				B.data["virus2"] = virus

				state("\The [src.name] pings, \"Injection complete.\"", "blue")


	src.add_fingerprint(usr)
	src.updateUsrDialog()

/obj/machinery/disease_incubator/attack_hand(mob/user)
	if(stat & BROKEN)
		return
	user.set_machine(src)
	var/dat = ""
	if(!dish)
		dat = "Please insert dish into the incubator.<BR>"
	var/string = "Off"
	if(on)
		string = "On"
	dat += "Power status : <A href='byond://?src=\ref[src];power=1'>[string]</a>"
	dat += "<BR>"
	dat += "Food supply : [foodsupply]"
	dat += "<BR>"
	dat += "Radiation Levels : [radiation] RADS : <A href='byond://?src=\ref[src];rad=1'>Radiate</a>"
	dat += "<BR>"
	dat += "Toxins : [toxins]"
	dat += "<BR><BR>"
	if(beaker)
		dat += "Eject chemicals : <A href='byond://?src=\ref[src];ejectchem=1'> Eject</a>"
		dat += "<BR>"
	if(dish)
		dat += "Eject Virus dish : <A href='byond://?src=\ref[src];ejectdish=1'> Eject</a>"
		dat += "<BR>"
		if(beaker)
			dat += "Breed viral culture in beaker : <A href='byond://?src=\ref[src];virus=1'> Start</a>"
			dat += "<BR>"
	dat += "<BR><BR>"
	dat += "<A href='byond://?src=\ref[src];flush=1'>Flush system</a><BR>"
	SHOW_BROWSER(user, "<TITLE>Pathogenic incubator</TITLE>incubator menu:<BR><BR>[dat]", "window=incubator;size=575x400")
	onclose(user, "incubator")
	return

/obj/machinery/disease_incubator/process()
	if(dish && on && dish.virus2)
		use_power(50,EQUIP)
		if(!powered(EQUIP))
			on = 0
			icon_state = "incubator"
		if(foodsupply)
			foodsupply -= 1
			dish.growth += 3
			if(dish.growth >= 100)
				state("The [src.name] pings", "blue")
		if(radiation)
			if(radiation > 50 & prob(5))
				dish.virus2.majormutate()
				if(dish.info)
					dish.info = "OUTDATED : [dish.info]"
					dish.analysed = 0
				state("The [src.name] beeps", "blue")

			else if(prob(5))
				dish.virus2.minormutate()
			radiation -= 1
		if(toxins && prob(5))
			dish.virus2.infectionchance -= 1
		if(toxins > 50)
			dish.virus2 = null
	else if(!dish)
		on = 0
		icon_state = "incubator"

	if(beaker)
		if(!beaker.reagents.remove_reagent(/datum/reagent/virus_food, 5))
			foodsupply += 10
		for(var/datum/reagent/toxin/T in beaker.reagents.reagent_list.Copy()) // Copied as emptied reagents are removed from the list.
			toxins += max(T.toxpwr, 1)
			beaker.reagents.remove_reagent(T.type, 1)
		var/datum/reagent/plasma/P = beaker.reagents.has_reagent(/datum/reagent/plasma)
		if(P)
			toxins += max(P.toxpwr, 1)
			beaker.reagents.remove_reagent(/datum/reagent/plasma, 1)

	src.updateUsrDialog()