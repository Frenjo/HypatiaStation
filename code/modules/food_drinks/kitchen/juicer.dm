/obj/machinery/juicer
	name = "juicer"
	icon = 'icons/obj/kitchen.dmi'
	icon_state = "juicer1"
	layer = 2.9
	density = FALSE
	anchored = FALSE

	machinery_flags = MACHINERY_FLAG_HAS_PANEL | MACHINERY_FLAG_CAN_DISMANTLE
	board_path = /obj/item/circuitboard/juicer

	power_usage = alist(
		USE_POWER_IDLE = 5,
		USE_POWER_ACTIVE = 100
	)

	var/obj/item/reagent_holder/beaker = null
	var/static/list/allowed_items = list (
		/obj/item/reagent_holder/food/snacks/grown/tomato = /datum/reagent/drink/tomatojuice,
		/obj/item/reagent_holder/food/snacks/grown/carrot = /datum/reagent/drink/carrotjuice,
		/obj/item/reagent_holder/food/snacks/grown/berries = /datum/reagent/drink/berryjuice,
		/obj/item/reagent_holder/food/snacks/grown/banana = /datum/reagent/drink/banana,
		/obj/item/reagent_holder/food/snacks/grown/potato = /datum/reagent/drink/potato_juice,
		/obj/item/reagent_holder/food/snacks/grown/lemon = /datum/reagent/drink/lemonjuice,
		/obj/item/reagent_holder/food/snacks/grown/orange = /datum/reagent/drink/orangejuice,
		/obj/item/reagent_holder/food/snacks/grown/lime = /datum/reagent/drink/limejuice,
		/obj/item/reagent_holder/food/snacks/watermelonslice = /datum/reagent/drink/watermelonjuice,
		/obj/item/reagent_holder/food/snacks/grown/grapes = /datum/reagent/drink/grapejuice,
		/obj/item/reagent_holder/food/snacks/grown/poisonberries = /datum/reagent/drink/poisonberryjuice,
	)

/obj/machinery/juicer/initialise()
	. = ..()
	if(newly_built)
		verbs -= /obj/machinery/juicer/verb/detach
	else
		beaker = new /obj/item/reagent_holder/glass/beaker/large(src)
	update_icon()

/obj/machinery/juicer/update_icon()
	icon_state = "juicer" + num2text(isnotnull(beaker))
	return


/obj/machinery/juicer/attack_by(obj/item/I, mob/user)
	if(..())
		return TRUE

	if(istype(I, /obj/item/reagent_holder/glass) || istype(I, /obj/item/reagent_holder/food/drinks/drinkingglass))
		if(isnotnull(beaker))
			return TRUE
		user.drop_from_inventory(I, src)
		beaker = I
		verbs += /obj/machinery/juicer/verb/detach
		update_icon()
		updateUsrDialog()
		return TRUE

	if(!is_type_in_list(I, allowed_items))
		to_chat(user, SPAN_WARNING("\The [I] does not contain any juice."))
		return TRUE

	user.drop_from_inventory(I, src)
	updateUsrDialog()
	return TRUE

/obj/machinery/juicer/attack_ai(mob/user)
	return FALSE

/obj/machinery/juicer/attack_hand(mob/user)
	user.set_machine(src)
	interact(user)

/obj/machinery/juicer/interact(mob/user) // The microwave Menu
	var/is_chamber_empty = 0
	var/is_beaker_ready = 0
	var/processing_chamber = ""
	var/beaker_contents = ""

	for(var/i in allowed_items)
		for(var/obj/item/O in src.contents)
			if(!istype(O, i))
				continue
			processing_chamber+= "some <B>[O]</B><BR>"
			break
	if(!processing_chamber)
		is_chamber_empty = 1
		processing_chamber = "Nothing."
	if(!beaker)
		beaker_contents = "\The [src] has no beaker attached."
	else if(!beaker.reagents.total_volume)
		beaker_contents = "\The [src]  has attached an empty beaker."
		is_beaker_ready = 1
	else if(beaker.reagents.total_volume < beaker.reagents.maximum_volume)
		beaker_contents = "\The [src]  has attached a beaker with something."
		is_beaker_ready = 1
	else
		beaker_contents = "\The [src]  has attached a beaker and beaker is full!"

	var/dat = {"
<b>Processing chamber contains:</b><br>
[processing_chamber]<br>
[beaker_contents]<hr>
"}
	if(is_beaker_ready && !is_chamber_empty && !(stat & (NOPOWER|BROKEN)))
		dat += "<A href='byond://?src=\ref[src];action=juice'>Turn on!<BR>"
	if(beaker)
		dat += "<A href='byond://?src=\ref[src];action=detach'>Detach a beaker!<BR>"
	SHOW_BROWSER(user, "<HEAD><TITLE>Juicer</TITLE></HEAD><TT>[dat]</TT>", "window=juicer")
	onclose(user, "juicer")
	return

/obj/machinery/juicer/handle_topic(mob/user, datum/topic_input/topic, topic_result)
	. = ..()
	if(topic.has("action"))
		switch(topic.get_str("action"))
			if("juice")
				juice()

			if("detach")
				detach()

	updateUsrDialog()

/obj/machinery/juicer/verb/detach()
	set category = null
	set name = "Detach Beaker"
	set src in oview(1)

	if(usr.stat != 0)
		return
	if(!beaker)
		return
	src.verbs -= /obj/machinery/juicer/verb/detach
	beaker.forceMove(loc)
	beaker = null
	update_icon()

/obj/machinery/juicer/proc/get_juice_id(obj/item/reagent_holder/food/snacks/grown/O)
	for(var/i in allowed_items)
		if(istype(O, i))
			return allowed_items[i]

/obj/machinery/juicer/proc/get_juice_amount(obj/item/reagent_holder/food/snacks/grown/O)
	if(!istype(O))
		return 5
	else if(O.potency == -1)
		return 5
	else
		return round(5 * sqrt(O.potency))

/obj/machinery/juicer/proc/juice()
	power_change() //it is a portable machine
	if(stat & (NOPOWER|BROKEN))
		return
	if(!beaker || beaker.reagents.total_volume >= beaker.reagents.maximum_volume)
		return
	playsound(src, 'sound/machines/juicer.ogg', 50, 1)
	for(var/obj/item/reagent_holder/food/snacks/O in src.contents)
		var/r_id = get_juice_id(O)
		beaker.reagents.add_reagent(r_id, get_juice_amount(O))
		qdel(O)
		if(beaker.reagents.total_volume >= beaker.reagents.maximum_volume)
			break

/obj/structure/closet/crate/juice
	starts_with = list(
		/obj/machinery/juicer,
		/obj/item/reagent_holder/food/snacks/grown/tomato,
		/obj/item/reagent_holder/food/snacks/grown/carrot,
		/obj/item/reagent_holder/food/snacks/grown/berries,
		/obj/item/reagent_holder/food/snacks/grown/banana,
		/obj/item/reagent_holder/food/snacks/grown/tomato,
		/obj/item/reagent_holder/food/snacks/grown/carrot,
		/obj/item/reagent_holder/food/snacks/grown/berries,
		/obj/item/reagent_holder/food/snacks/grown/banana,
		/obj/item/reagent_holder/food/snacks/grown/tomato,
		/obj/item/reagent_holder/food/snacks/grown/carrot,
		/obj/item/reagent_holder/food/snacks/grown/berries,
		/obj/item/reagent_holder/food/snacks/grown/banana
	)