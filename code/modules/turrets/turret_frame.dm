/*
 * Turret Frame
 *
 * What portable turrets get built from.
 */
/obj/machinery/turret_frame
	name = "turret frame"
	icon = 'icons/obj/turrets.dmi'
	icon_state = "turret_frame"
	density=1
	var/build_step = 0 // the current step in the building process
	var/finish_name="turret" // the name applied to the product turret
	var/installation = null // the gun type installed
	var/gun_charge = 0 // the gun charge of the gun type installed



/obj/machinery/turret_frame/initialise()
	. = ..()
	add_component(/datum/component/renameable/unfinished, nameof(finish_name), MAX_MESSAGE_LEN) // you can rename turrets like bots!

/obj/machinery/turret_frame/attack_tool(obj/item/tool, mob/user)
	// this is a bit unweildy but self-explanitory
	switch(build_step)
		if(0) // first step
			if(iswrench(tool) && !anchored)
				var/decl/tool/wrench/wrench = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
				if(wrench.do_job(tool, user, src, message = SPAN_INFO("You secure the external bolts."), volume = 100))
					anchored = TRUE
					build_step = 1
				return TRUE

			if(iscrowbar(tool) && !anchored)
				var/decl/tool/crowbar/crowbar = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
				if(crowbar.do_job(tool, user, src, message = "You dismantle the turret construction.", volume = 75))
					new /obj/item/stack/sheet/steel(loc, 5)
					qdel(src)
				return TRUE

		if(1)
			if(iswrench(tool))
				var/decl/tool/wrench/wrench = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
				if(wrench.do_job(tool, user, src, message = "You unfasten the external bolts.", volume = 75))
					anchored = FALSE
					build_step = 0
				return TRUE

		if(2)
			if(iswrench(tool))
				var/decl/tool/wrench/wrench = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
				if(wrench.do_job(tool, user, src, message = SPAN_INFO("You bolt the metal armor into place."), volume = 100))
					build_step = 3
				return TRUE

			if(iswelder(tool))
				var/decl/tool/welder/welder = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
				if(welder.do_job(tool, user, src, 2 SECONDS, amount = 5) && build_step == 2 && welder.use_up(tool, 5))
					build_step = 1
					to_chat(user, "You remove the turret's interior steel armor.")
					new /obj/item/stack/sheet/steel(loc, 2)
				return TRUE

		if(3)
			if(iswrench(tool))
				var/decl/tool/wrench/wrench = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
				if(wrench.do_job(tool, user, src, message = "You remove the turret's metal armor bolts.", volume = 100))
					build_step = 2
				return TRUE

		if(5)
			if(isscrewdriver(tool))
				var/decl/tool/screwdriver/screwdriver = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
				if(screwdriver.do_job(tool, user, src, message = SPAN_INFO("You close the internal access hatch."), volume = 100))
					build_step = 6
				return TRUE

			// attack_hand() removes the prox sensor

		if(6)
			if(isscrewdriver(tool))
				var/decl/tool/screwdriver/screwdriver = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
				if(screwdriver.do_job(tool, user, src, message = "You open the internal access hatch.", volume = 100))
					build_step = 5
				return TRUE

		if(7)
			if(iswelder(tool))
				var/decl/tool/welder/welder = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
				if(welder.do_job(tool, user, src, 3 SECONDS, amount = 5) && build_step == 7 && welder.use_up(tool, 5))
					build_step = 8
					to_chat(user, SPAN_INFO("You weld the turret's armor down."))

					// The final step: create a full turret
					var/obj/machinery/turret/portable/turret = new /obj/machinery/turret/portable(loc)
					turret.name = finish_name
					turret.installation = installation
					turret.gun_charge = gun_charge
					turret.set_up_gun()
					qdel(src)
				return TRUE

			if(iscrowbar(tool))
				var/decl/tool/crowbar/crowbar = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
				if(crowbar.do_job(tool, user, src, message = "You pry off the turret's exterior armor.", volume = 75))
					new /obj/item/stack/sheet/steel(loc, 2)
					build_step = 6
				return TRUE

	return ..()

/obj/machinery/turret_frame/attack_by(obj/item/I, mob/user)
	switch(build_step)
		if(1)
			if(istype(I, /obj/item/stack/sheet/steel))
				var/obj/item/stack/sheet/steel/sheets = I
				if(sheets.use(2)) // requires 2 steel sheets
					to_chat(user, SPAN_INFO("You add some steel armor to the interior frame."))
					build_step = 2
					icon_state = "turret_frame2"
					return TRUE

		if(3)
			if(istype(I, /obj/item/gun/energy)) // the gun installation part
				var/obj/item/gun/energy/E = I // typecasts the item to an energy gun
				installation = I.type // installation becomes I.type
				gun_charge = E.power_supply.charge // the gun's charge is stored in src.gun_charge
				to_chat(user, SPAN_INFO("You add \the [I] to the turret."))
				build_step = 4
				qdel(I) // delete the gun :(
				return TRUE

		if(4)
			if(isprox(I))
				build_step = 5
				to_chat(user, SPAN_INFO("You add \the [I] to the turret."))
				qdel(I)
				return TRUE

			// attack_hand() removes the gun

		if(6)
			if(istype(I, /obj/item/stack/sheet/steel))
				var/obj/item/stack/sheet/steel/sheets = I
				if(sheets.use(2))
					to_chat(user, SPAN_INFO("You add some steel armor to the exterior frame."))
					build_step = 7
					return TRUE

	return ..()

/obj/machinery/turret_frame/attack_hand(mob/user)
	switch(build_step)
		if(4)
			if(!installation) return
			build_step = 3

			var/obj/item/gun/energy/Gun = new installation(src.loc)
			Gun.power_supply.charge=gun_charge
			Gun.update_icon()
			installation = null
			gun_charge = 0
			to_chat(user, "You remove \the [Gun] from the turret frame.")

		if(5)
			to_chat(user, "You remove the prox sensor from the turret frame.")
			new/obj/item/assembly/prox_sensor(locate(x,y,z))
			build_step = 4