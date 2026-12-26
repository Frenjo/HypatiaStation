/*
 * Mint
 */
/obj/machinery/mint
	name = "coin press"
	icon = 'icons/obj/stationobjs.dmi'
	icon_state = "coinpress0"

	machinery_flags = MACHINERY_FLAG_HAS_PANEL | MACHINERY_FLAG_CAN_DISMANTLE
	board_path = /obj/item/circuitboard/coin_press

	var/turf/input_turf = null
	var/turf/output_turf = null
	var/newCoins = 0	//how many coins the machine made in it's last load
	var/processing = FALSE
	var/decl/material/chosen = /decl/material/iron	//which material will be used to make coins
	var/coinsToProduce = 10

/obj/machinery/mint/initialise()
	. = ..()
	add_component(/datum/component/material_container, list(
		/decl/material/iron, /decl/material/steel, /decl/material/silver,
		/decl/material/gold, /decl/material/diamond, /decl/material/uranium,
		/decl/material/plasma, /decl/material/bananium, /decl/material/tranquilite,
		/decl/material/adamantine, /decl/material/mythril
	))
	GET_COMPONENT(container, /datum/component/material_container)
	container.set_max_capacity(INFINITY)
	input_turf = get_step(src, WEST)
	output_turf = get_step(src, EAST)

/obj/machinery/mint/can_dismantle(mob/user)
	if(processing)
		FEEDBACK_WAIT_TO_FINISH(user)
		return FALSE
	return ..()

/obj/machinery/mint/process()
	if(isnotnull(input_turf))
		var/obj/item/stack/sheet/O = locate(/obj/item/stack/sheet, input_turf)
		if(isnotnull(O))
			GET_COMPONENT(container, /datum/component/material_container)
			container.add_sheets(O)

/obj/machinery/mint/attack_hand(mob/user)
	var/dat = "<b>Coin Press</b><br>"

	if(isnull(input_turf))
		dat += "input connection status: "
		dat += "<b><font color='red'>NOT CONNECTED</font></b><br>"
	if(isnull(output_turf))
		dat += "<br>output connection status: "
		dat += "<b><font color='red'>NOT CONNECTED</font></b><br>"

	GET_COMPONENT(container, /datum/component/material_container)
	var/list/materials = container.get_all_materials()
	for_no_type_check_assoc(var/decl/material/material_type, material_amount, materials)
		dat += "<br><font color='[material_type::colour_code]'><b>[material_type::name] inserted: </b>[material_amount]cm<sup>3</sup></font> "
		if(chosen == material_type)
			dat += "chosen"
		else
			dat += "<A href='byond://?src=\ref[src];choose=[material_type]'>Choose</A>"

	dat += "<br><br>Will produce [coinsToProduce] [chosen] coins if enough materials are available.<br>"
	//dat += "The dial which controls the number of coins to produce seems to be stuck. A technician has already been dispatched to fix this."
	dat += "<A href='byond://?src=\ref[src];chooseAmt=-10'>-10</A> "
	dat += "<A href='byond://?src=\ref[src];chooseAmt=-5'>-5</A> "
	dat += "<A href='byond://?src=\ref[src];chooseAmt=-1'>-1</A> "
	dat += "<A href='byond://?src=\ref[src];chooseAmt=1'>+1</A> "
	dat += "<A href='byond://?src=\ref[src];chooseAmt=5'>+5</A> "
	dat += "<A href='byond://?src=\ref[src];chooseAmt=10'>+10</A> "

	dat += "<br><br>In total this machine produced <font color='green'><b>[newCoins]</b></font> coins."
	dat += "<br><A href='byond://?src=\ref[src];makeCoins=[1]'>Make coins</A>"
	SHOW_BROWSER(user, dat, "window=\ref[src]")

/obj/machinery/mint/can_handle_topic(mob/user)
	. = ..()
	if(!.)
		return
	if(processing)
		to_chat(user, SPAN_INFO("The machine is processing."))
		return FALSE

/obj/machinery/mint/handle_topic(mob/user, datum/topic_input/topic, topic_result)
	. = ..()
	if(topic.has("choose"))
		chosen = topic.get_path("choose")

	else if(topic.has("chooseAmt"))
		coinsToProduce = clamp(coinsToProduce + topic.get_num("chooseAmt"), 0, 1000)

	else if(topic.has("makeCoins"))
		var/temp_coins = coinsToProduce
		if(isnotnull(output_turf))
			processing = TRUE
			icon_state = "coinpress1"
			var/obj/item/moneybag/M
			GET_COMPONENT(container, /datum/component/material_container)
			while(container.can_remove_amount(chosen, 20) && coinsToProduce > 0)
				if(locate(/obj/item/moneybag, output_turf))
					M = locate(/obj/item/moneybag, output_turf)
				else
					M = new /obj/item/moneybag(output_turf)
				var/coin_type = initial(chosen.coin_path)
				new coin_type(M)
				container.remove_amount(chosen, 20)
				coinsToProduce--
				newCoins++
				updateUsrDialog()
				sleep(0.5 SECONDS)
			icon_state = "coinpress0"
			processing = FALSE
			coinsToProduce = temp_coins

	updateUsrDialog()