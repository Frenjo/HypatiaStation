/datum/data/vending_product
	var/product_name = "generic"
	var/product_path = null
	var/amount = 0
	var/price = 0
	var/display_color = "blue"

/obj/machinery/vending
	name = "\improper Vendomat"
	desc = "A generic vending machine."
	icon = 'icons/obj/vending.dmi'
	icon_state = "generic"
	var/icon_vend	// Icon_state when vending!
	var/icon_deny	// Icon_state when refusing to vend!

	layer = 2.9
	anchored = TRUE
	density = TRUE

	machinery_flags = MACHINERY_FLAG_HAS_PANEL

	// If emagged, it ignores if somebody doesn't have card access to the machine.

	// To be filled out at compile time.
	var/list/products	= list() // For each, use the following pattern:
	var/list/contraband	= list() // list(/type/path = amount, /type/path2 = amount2).
	var/list/premium 	= list() // No specified amount = only one in stock.
	var/list/prices		= list() // Prices for each item, list(/type/path = price), items not in the list don't have a price.

	var/list/slogan_list = list()	// Slogans, optional.
	var/list/ad_list = list()		// Small ad messages in the vending screen with a random chance of popping up whenever you open it.
	var/list/datum/data/vending_product/product_records = list()
	var/list/datum/data/vending_product/hidden_records = list()
	var/list/datum/data/vending_product/coin_records = list()

	var/datum/data/vending_product/currently_vending = null // A /datum/data/vending_product instance of what we're paying for right now.

	var/active = TRUE		// No sales pitches if off!
	var/vend_ready = TRUE	// Are we ready to vend?? Is it time??
	var/vend_delay = 10 	// How long does it take to vend?
	var/vend_reply			// Thank you for shopping!
	var/last_reply = 0
	var/last_slogan = 0		// When did we last pitch?
	var/slogan_delay = 6000	// How long until we can pitch again?

	var/seconds_electrified = 0		// Shock customers like an airlock.
	var/shoot_inventory = FALSE		// Fire items at customers! We're broken!
	var/shut_up = TRUE				// Stop spouting those godawful pitches!
	var/extended_inventory = FALSE	// Can we access the hidden inventory?
	var/obj/item/coin/coin

	var/check_accounts = 0	// 1 = requires PIN and checks accounts. 0 = You slide an ID, it vends, SPACE COMMUNISM!
	var/obj/item/cash/charge_card/cash_card

	var/datum/wires/vending/wires = null

/obj/machinery/vending/initialise()
	. = ..()
	wires = new /datum/wires/vending(src)

	// So not all machines speak at the exact same time.
	// The first time this machine says something will be at slogantime + this random value,
	// so if slogantime is 10 minutes, it will say it at somewhere between 10 and 20 minutes after the machine is crated.
	last_slogan = world.time + rand(0, slogan_delay)

	build_inventory(products)
	// Add hidden inventory.
	build_inventory(contraband, 1)
	build_inventory(premium, 0, 1)
	power_change()

/obj/machinery/vending/Destroy()
	QDEL_NULL(coin)
	QDEL_NULL(wires)
	return ..()

/obj/machinery/vending/ex_act(severity)
	switch(severity)
		if(EX_ACT_DEVASTATING)
			qdel(src)
			return
		if(EX_ACT_HEAVY)
			if(prob(50))
				qdel(src)
				return
		if(EX_ACT_LIGHT)
			if(prob(25))
				spawn(0)
					malfunction()
					return
				return
		else

/obj/machinery/vending/blob_act()
	if(prob(50))
		spawn(0)
			malfunction()
			qdel(src)
		return

/obj/machinery/vending/attack_emag(obj/item/card/emag/emag, mob/user, uses)
	if(stat & (BROKEN | NOPOWER))
		FEEDBACK_MACHINE_UNRESPONSIVE(user)
		return FALSE

	if(emagged)
		to_chat(user, SPAN_WARNING("\The [src]'s product lock is already shorted!"))
		return FALSE
	to_chat(user, SPAN_WARNING("You short out the product lock on \the [src]."))
	emagged = TRUE
	return TRUE

/obj/machinery/vending/on_panel_toggled(mob/user)
	cut_overlays()
	if(panel_open)
		add_overlay("[initial(icon_state)]-panel")
	updateUsrDialog()

/obj/machinery/vending/attack_tool(obj/item/tool, mob/user)
	if(ismultitool(tool) || iswirecutter(tool))
		if(panel_open)
			attack_hand(user)
		return TRUE

	return ..()

/obj/machinery/vending/attack_by(obj/item/I, mob/user)
	if(istype(I, /obj/item/coin) && length(premium))
		user.drop_item()
		I.forceMove(src)
		coin = I
		to_chat(user, SPAN_INFO("You insert \the [I] into \the [src]."))
		return TRUE

	if(istype(I, /obj/item/card) && currently_vending)
		scan_card(I)
		return TRUE

	if(istype(I, /obj/item/cash/charge_card))
		user.drop_item()
		I.forceMove(src)
		cash_card = I
		to_chat(user, SPAN_INFO("You insert \the [I] into \the [src]."))
		return TRUE

	if(panel_open)
		for_no_type_check(var/datum/data/vending_product/R, product_records)
			if(istype(I, R.product_path))
				stock(R, user)
				qdel(I)
				return TRUE

	return ..()

/obj/machinery/vending/attack_ai(mob/user)
	return attack_hand(user)

/obj/machinery/vending/attack_hand(mob/user)
	if(stat & (BROKEN | NOPOWER))
		return

	user.set_machine(src)

	if(seconds_electrified != 0)
		if(shock(user, 100))
			return

	// Displays the vendor's name and adds some spacing.
	var/list/content = list("<html><body><code><center><b>[name]</b></center><hr>")
	if(isnotnull(currently_vending))
		content += "<b>You have selected [currently_vending.product_name].</b>"
		content += "<b>Please swipe your ID to pay for the article.</b>"
		content += "<a href='byond://?src=\ref[src];cancel_buying=1'>Cancel</a></body></html>"
		SHOW_BROWSER(user, jointext(content, "<br>"), "window=vending")
		onclose(user, "")
		return

	content += "<b>Select an item:</b>"

	var/coin_string = isnotnull(coin) ? "[coin] (<a href='byond://?src=\ref[src];remove_coin=1'>Remove</a>)" : "No coin inserted!"
	content += "<b>Coin Slot:</b> [coin_string]"

	var/charge_card_string = isnotnull(cash_card) ? "[cash_card.worth]CR (<a href='byond://?src=\ref[src];remove_charge_card=1'>Remove</a>)" : "No charge card inserted!"
	content += "<b>Charge Card:</b> [charge_card_string]<br>" // Double usage of <br> here is intentional.

	if(!length(product_records))
		content += SPAN_WARNING("No product loaded!")
	else
		var/list/datum/data/vending_product/display_records = product_records
		if(extended_inventory)
			display_records = product_records + hidden_records
		if(isnotnull(coin))
			display_records = product_records + coin_records
		if(isnotnull(coin) && extended_inventory)
			display_records = product_records + hidden_records + coin_records

		for_no_type_check(var/datum/data/vending_product/R, display_records)
			var/product_info = "<font color='[R.display_color]'><b>[R.product_name]</b>: "
			product_info += "<b>[R.amount]</b></font> "
			if(R.price)
				product_info += "<b>(Price: [R.price])</b> "
			if(R.amount > 0)
				product_info += "<a href='byond://?src=\ref[src];vend=\ref[R]'>(Vend)</a>"
			else
				product_info += "<font color='red'>SOLD OUT</font>"
			content += product_info

	if(panel_open && length(slogan_list))
		content += "<hr>The speaker switch is [shut_up ? "off" : "on"]. <a href='byond://?src=\ref[src];togglevoice=1'>Toggle</a>"
	content += "</code></body></html>"

	SHOW_BROWSER(user, jointext(content, "<br>"), "window=vending")
	onclose(user, "")

	if(panel_open)
		wires.Interact(user)

/obj/machinery/vending/can_handle_topic(mob/user)
	. = ..()
	if(!.)
		return
	if(stat & (BROKEN | NOPOWER))
		return FALSE
	if(user.stat || user.restrained())
		return FALSE

/obj/machinery/vending/handle_topic(mob/user, datum/topic_input/topic, topic_result)
	. = ..()
	if(!issilicon(user))
		if(topic.has("remove_coin"))
			if(isnull(coin))
				to_chat(user, SPAN_WARNING("There is no coin in \the [src]."))
				return
			coin.forceMove(loc)
			if(!user.get_active_hand())
				user.put_in_hands(coin)
			to_chat(user, SPAN_INFO("You remove \the [coin] from \the [src]"))
			coin = null

		else if(topic.has("remove_charge_card"))
			if(isnull(cash_card))
				to_chat(user, SPAN_WARNING("There is no charge card in \the [src]."))
				return
			cash_card.forceMove(loc)
			if(!user.get_active_hand())
				user.put_in_hands(cash_card)
			to_chat(usr, SPAN_INFO("You remove \the [cash_card] from \the [src]"))
			cash_card = null

/obj/machinery/vending/Topic(href, href_list)
	. = ..()
	if(usr.contents.Find(src) || (in_range(src, usr) && isturf(loc)))
		usr.set_machine(src)
		if(href_list["vend"] && vend_ready && !currently_vending)
			if(issilicon(usr))
				if(isrobot(usr))
					var/mob/living/silicon/robot/R = usr
					if(!istype(R.model, /obj/item/robot_model/service))
						to_chat(usr, SPAN_WARNING("The vending machine refuses to interface with you, as you are not in its target demographic!"))
						return
				else
					to_chat(usr, SPAN_WARNING("The vending machine refuses to interface with you, as you are not in its target demographic!"))
					return

			if(!allowed(usr) && !emagged && !wires.IsIndexCut(VENDING_WIRE_IDSCAN)) //For SECURE VENDING MACHINES YEAH
				FEEDBACK_ACCESS_DENIED(usr) // Unless emagged of course.
				flick(icon_deny, src)
				return

			var/datum/data/vending_product/R = locate(href_list["vend"])
			if(isnull(R) || !istype(R) || !R.product_path || R.amount <= 0)
				return

			if(isnull(R.price))
				vend(R, usr)
			else
				if(isnotnull(cash_card))
					if(R.price <= cash_card.worth)
						cash_card.worth -= R.price
						vend(R, usr)
					else
						to_chat(usr, SPAN_WARNING("The charge card doesn't have enough money to pay for that."))
						currently_vending = R
						updateUsrDialog()
				else
					currently_vending = R
					updateUsrDialog()
			return

		else if(href_list["cancel_buying"])
			currently_vending = null
			updateUsrDialog()
			return

		else if((href_list["togglevoice"]) && (panel_open))
			shut_up = !shut_up

		add_fingerprint(usr)
		updateUsrDialog()
	else
		CLOSE_BROWSER(usr, "window=vending")
		return

/obj/machinery/vending/process()
	if(stat & (BROKEN|NOPOWER))
		return

	if(!active)
		return

	if(seconds_electrified > 0)
		seconds_electrified--

	//Pitch to the people!  Really sell it!
	if((last_slogan + slogan_delay) <= world.time && length(slogan_list) && !shut_up && prob(5))
		var/slogan = pick(slogan_list)
		speak(slogan)
		last_slogan = world.time

	if(shoot_inventory && prob(2))
		throw_item()

/obj/machinery/vending/power_change()
	if(stat & BROKEN)
		icon_state = "[initial(icon_state)]-broken"
		return
	else
		if(powered())
			icon_state = initial(icon_state)
			stat &= ~NOPOWER
		else
			spawn(rand(0, 15))
				if(powered()) // It could have come back by now.
					return
				icon_state = "[initial(icon_state)]-off"
				stat |= NOPOWER

/obj/machinery/vending/proc/build_inventory(list/productlist, hidden = 0, req_coin = 0)
	for(var/typepath in productlist)
		var/amount = productlist[typepath]
		var/price = prices[typepath]
		if(isnull(amount))
			amount = 1

		var/datum/data/vending_product/R = new /datum/data/vending_product()
		var/atom/temp = typepath
		R.product_name = initial(temp.name)
		R.product_path = typepath
		R.amount = amount
		R.price = price
		R.display_color = pick("red", "blue", "green")

		if(hidden)
			hidden_records.Add(R)
		else if(req_coin)
			coin_records.Add(R)
		else
			product_records.Add(R)
		//to_world("Added: [R.product_name]] - [R.amount] - [R.product_path]")

/obj/machinery/vending/proc/scan_card(obj/item/card/I)
	if(!currently_vending)
		return
	if(istype(I, /obj/item/card/id))
		var/obj/item/card/id/C = I
		visible_message(SPAN_INFO("[usr] swipes a card through [src]."))
		if(check_accounts)
			if(isnotnull(global.CTeconomy.vendor_account))
				var/attempt_pin = input(usr, "Enter pin code", "Vendor transaction") as num
				var/datum/money_account/D = attempt_account_access(C.associated_account_number, attempt_pin, 2)
				if(isnotnull(D))
					var/transaction_amount = currently_vending.price
					if(transaction_amount <= D.money)
						//transfer the money
						D.money -= transaction_amount
						global.CTeconomy.vendor_account.money += transaction_amount

						//create entries in the two account transaction logs
						var/datum/transaction/T = new /datum/transaction()
						T.target_name = "[global.CTeconomy.vendor_account.owner_name] (via [name])"
						T.purpose = "Purchase of [currently_vending.product_name]"
						if(transaction_amount > 0)
							T.amount = "([transaction_amount])"
						else
							T.amount = "[transaction_amount]"
						T.source_terminal = name
						T.date = global.CTeconomy.current_date_string
						T.time = worldtime2text()
						D.transaction_log.Add(T)
						//
						T = new /datum/transaction()
						T.target_name = D.owner_name
						T.purpose = "Purchase of [currently_vending.product_name]"
						T.amount = "[transaction_amount]"
						T.source_terminal = name
						T.date = global.CTeconomy.current_date_string
						T.time = worldtime2text()
						global.CTeconomy.vendor_account.transaction_log.Add(T)

						// Vend the item
						vend(currently_vending, usr)
						currently_vending = null
				else
					to_chat(usr, SPAN_WARNING("[icon2html(src, usr)] You don't have that much money!"))
			else
				to_chat(usr, SPAN_WARNING("[icon2html(src, usr)] Unable to access account. Check security settings and try again."))
		else
			//Just Vend it.
			vend(currently_vending, usr)
			currently_vending = null
	else
		to_chat(usr, SPAN_WARNING("[icon2html(src, usr)] Unable to access vendor account. Please record the machine ID and call CentCom Support."))

/obj/machinery/vending/proc/vend(datum/data/vending_product/R, mob/user)
	if(!allowed(user) && !emagged && !wires.IsIndexCut(VENDING_WIRE_IDSCAN)) //For SECURE VENDING MACHINES YEAH
		FEEDBACK_ACCESS_DENIED(user) // Unless emagged of course.
		flick(icon_deny, src)
		return

	vend_ready = FALSE //One thing at a time!!

	if(R in coin_records)
		if(isnull(coin))
			to_chat(user, SPAN_INFO("You need to insert a coin to get this item."))
			return
		if(coin.string_attached)
			if(prob(50))
				to_chat(user, SPAN_INFO("You successfully pull the coin out before \the [src] can swallow it."))
			else
				to_chat(user, SPAN_WARNING("You aren't able to pull the coin out fast enough! The machine eats it, string and all..."))
				qdel(coin)
		else
			qdel(coin)

	R.amount--

	if(((last_reply + (vend_delay + 200)) <= world.time) && vend_reply)
		spawn(0)
			speak(vend_reply)
			last_reply = world.time

	use_power(5)
	if(icon_vend) //Show the vending animation if needed
		flick(icon_vend, src)
	spawn(vend_delay)
		new R.product_path(GET_TURF(src))
		vend_ready = TRUE
		return

	updateUsrDialog()

/obj/machinery/vending/proc/stock(datum/data/vending_product/R, mob/user)
	if(panel_open)
		to_chat(usr, SPAN_INFO("You stock \the [src] with \a [R.product_name]"))
		R.amount++

	updateUsrDialog()

/obj/machinery/vending/proc/speak(message)
	if(stat & NOPOWER)
		return

	if(isnotnull(message))
		return

	visible_message("<span class='game say'><span class='name'>[src]</span> beeps, \"[message]\"")

//Oh no we're malfunctioning! Dump out some product and break.
/obj/machinery/vending/proc/malfunction()
	for_no_type_check(var/datum/data/vending_product/R, product_records)
		if(R.amount <= 0) //Try to use a record that actually has something to dump.
			continue
		var/dump_path = R.product_path
		if(isnull(dump_path))
			continue

		while(R.amount > 0)
			new dump_path(loc)
			R.amount--
		break

	stat |= BROKEN
	icon_state = "[initial(icon_state)]-broken"

//Somebody cut an important wire and now we're following a new definition of "pitch."
/obj/machinery/vending/proc/throw_item()
	var/obj/throw_item = null
	var/mob/living/target = locate() in view(7, src)
	if(isnull(target))
		return FALSE

	for_no_type_check(var/datum/data/vending_product/R, product_records)
		if(R.amount <= 0) //Try to use a record that actually has something to dump.
			continue
		var/dump_path = R.product_path
		if(isnull(dump_path))
			continue

		R.amount--
		throw_item = new dump_path(loc)
		break

	if(isnull(throw_item))
		return FALSE
	spawn(0)
		throw_item.throw_at(target, 16, 3)
	visible_message(SPAN_DANGER("\The [src] launches [throw_item.name] at [target.name]!"))
	return TRUE

/obj/machinery/vending/proc/shock(mob/user, prb)
	if(stat & (BROKEN | NOPOWER))	// unpowered, no shock
		return FALSE
	if(!prob(prb))
		return FALSE

	make_sparks(5, TRUE, src)
	if(electrocute_mob(user, GET_AREA(src), src, 0.7))
		return TRUE
	else
		return FALSE

/*
/obj/machinery/vending/[vendors name here]   // --vending machine template   :)
	name = ""
	desc = ""
	icon = ''
	icon_state = ""

	products = list()
	contraband = list()
	premium = list()

	vend_delay = 15
*/