// Originally from code/WorkInProgress/Cael_Aislinn/Rust/fuel_compressor.dm.
var/const/max_assembly_amount = 300

/obj/machinery/rust_wallmount/fuel_compressor
	name = "fuel compressor"
	icon_state = "fuel_compressor1"
	layer = 2.9

	open_icon_state = "fuel_compressor0"
	closed_icon_state = "fuel_compressor1"

	module_type = /obj/item/module/rust_fuel_compressor
	frame_type = /obj/item/frame/rust/fuel_compressor

	var/list/new_assembly_quantities = list("Deuterium" = 150,"Tritium" = 150,"Rodinium-6" = 0,"Stravium-7" = 0, "Pergium" = 0, "Dilithium" = 0)
	var/compressed_matter = 0

	var/locked = FALSE

/obj/machinery/rust_wallmount/fuel_compressor/can_open_cover(mob/user)
	if(compressed_matter > 0)
		to_chat(user, SPAN_WARNING("You cannot open the cover while there is compressed matter inside!"))
		return FALSE
	return TRUE

/obj/machinery/rust_wallmount/fuel_compressor/attack_ai(mob/user)
	attack_hand(user)

/obj/machinery/rust_wallmount/fuel_compressor/attack_hand(mob/user)
	add_fingerprint(user)
	/*if(stat & (BROKEN|NOPOWER))
		return*/
	interact(user)

/obj/machinery/rust_wallmount/fuel_compressor/attack_emag(obj/item/card/emag/emag, mob/user, uses)
	if(emagged)
		FEEDBACK_ALREADY_EMAGGED(user)
		return FALSE
	if(opened)
		to_chat(user, SPAN_WARNING("You must close the cover to swipe an ID card."))
		return FALSE

	flick("apc-spark", src)
	if(do_after(user, 6))
		if(prob(50))
			FEEDBACK_EMAG_GENERIC(user)
			emagged = TRUE
			locked = FALSE
		else
			to_chat(user, SPAN_WARNING("You fail to [locked ? "unlock" : "lock"] \the [src]."))
	return TRUE

/obj/machinery/rust_wallmount/fuel_compressor/attack_by(obj/item/I, mob/user)
	if(istype(I, /obj/item/card/id) || istype(I, /obj/item/pda)) // trying to unlock the interface with an ID card
		if(opened)
			to_chat(user, SPAN_WARNING("You must close the cover to swipe an ID card."))
		else
			if(allowed(user))
				locked = !locked
				FEEDBACK_TOGGLE_CONTROLS_LOCK(user, locked)
				update_icon()
			else
				FEEDBACK_ACCESS_DENIED(user)
		return TRUE

	if(istype(I, /obj/item/rcd_ammo))
		compressed_matter += 10
		qdel(I)
		return TRUE
	return ..()

/obj/machinery/rust_wallmount/fuel_compressor/interact(mob/user)
	if(!in_range(src, user) || (stat & (BROKEN|NOPOWER)))
		if (!issilicon(user))
			user.unset_machine()
			CLOSE_BROWSER(user, "window=fuelcomp")
			return

	var/t = "<B>Reactor Fuel Rod Compressor / Assembler</B><BR>"
	if(locked)
		t += "Swipe your ID to unlock this console."
	else
		t += "Compressed matter in storage: [compressed_matter] <A href='byond://?src=\ref[src];eject_matter=1'>\[Eject all\]</a><br>"
		t += "<A href='byond://?src=\ref[src];activate=1'><b>Activate Fuel Synthesis</b></A><BR> (fuel assemblies require no more than [max_assembly_amount] rods).<br>"
		t += "<hr>"
		t += "- New fuel assembly constituents:- <br>"
		for(var/reagent in new_assembly_quantities)
			t += "	[reagent] rods: [new_assembly_quantities[reagent]] \[<A href='byond://?src=\ref[src];change_reagent=[reagent]'>Modify</A>\]<br>"
	t += "<hr>"

	SHOW_BROWSER(user, t, "window=fuelcomp;size=500x300")
	user.set_machine(src)

	//var/locked
	//var/coverlocked

/obj/machinery/rust_wallmount/fuel_compressor/handle_topic(mob/user, datum/topic_input/topic, topic_result)
	. = ..()
	if(topic.has("eject_matter"))
		if(compressed_matter > 0)
			while(compressed_matter >= 10)
				new /obj/item/rcd_ammo(get_step(GET_TURF(src), dir))
				compressed_matter -= 10
			compressed_matter = 0 // Anything left isn't enough to fill a cartridge, so it's lost.
			to_chat(user, SPAN_INFO("[icon2html(src, user)] [src] ejects some compressed matter units."))
		else
			to_chat(user, SPAN_WARNING("[icon2html(src, user)] [src] contains no compressed matter units!"))

	else if(topic.has("activate"))
		var/fail = FALSE
		var/obj/item/fuel_assembly/assembly = new /obj/item/fuel_assembly(src)
		var/old_matter = compressed_matter
		for(var/reagent in new_assembly_quantities)
			var/req_matter = round(new_assembly_quantities[reagent] / 30)
			if(req_matter <= compressed_matter)
				assembly.rod_quantities[reagent] = new_assembly_quantities[reagent]
				compressed_matter -= req_matter
				if(compressed_matter < 1)
					compressed_matter = 0
			else
				fail = TRUE
				break
		if(fail)
			qdel(assembly)
			compressed_matter = old_matter
			to_chat(user, SPAN_WARNING("[icon2html(src, user)] [src] flashes red: \"Out of matter.\""))
		else
			assembly.forceMove(loc)
			assembly.percent_depleted = 0
			if(compressed_matter < 0.034)
				compressed_matter = 0

	else if(topic.has("change_reagent"))
		var/cur_reagent = topic.get_str("change_reagent")
		var/avail_rods = 300
		for(var/rod in new_assembly_quantities)
			avail_rods -= new_assembly_quantities[rod]
		avail_rods += new_assembly_quantities[cur_reagent]
		avail_rods = max(avail_rods, 0)

		var/new_amount = min(input(user, "Enter new [cur_reagent] rod amount (max [avail_rods])", "Fuel Assembly Rod Composition ([cur_reagent])") as num, avail_rods)
		new_assembly_quantities[cur_reagent] = new_amount

	updateDialog()