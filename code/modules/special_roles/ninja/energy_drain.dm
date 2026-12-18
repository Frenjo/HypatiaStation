/*
===========================================================================================
<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<SPACE NINJA ENERGY DRAIN>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
===========================================================================================
Draining energy and downloading research with the gloves.
*/

/obj/item/clothing/gloves/ninja/proc/drain(target_type as text, target, obj/suit)
//Var Initialize
	var/obj/item/clothing/suit/space/ninja/S = suit
	var/mob/living/carbon/human/U = S.affecting
	var/obj/item/clothing/gloves/ninja/G = S.n_gloves

	var/drain = 0//To drain from battery.
	var/maxcapacity = 0//Safety check for full battery.
	var/totaldrain = 0//Total energy drained.

	G.draining = 1

	if(target_type!="RESEARCH")//I lumped research downloading here for ease of use.
		to_chat(U, SPAN_INFO("Now charging battery..."))

	switch(target_type)

		if("APC")
			var/obj/machinery/power/apc/A = target
			if(A.cell&&A.cell.charge)
				while(G.candrain&&A.cell.charge>0&&!maxcapacity)
					drain = rand(G.mindrain,G.maxdrain)
					if(A.cell.charge<drain)
						drain = A.cell.charge
					if(S.cell.charge+drain>S.cell.maxcharge)
						drain = S.cell.maxcharge-S.cell.charge
						maxcapacity = 1//Reached maximum battery capacity.
					if (do_after(U,10))
						make_sparks(5, FALSE, A.loc)
						playsound(A.loc, "sparks", 50, 1)
						A.cell.charge-=drain
						S.cell.charge+=drain
						totaldrain+=drain
					else	break
				to_chat(U, SPAN_INFO("Gained <B>[totaldrain]</B> energy from the APC."))
				if(!A.emagged)
					flick("apc-spark", src)
					A.emagged = 1
					A.locked = 0
					A.update_icon()
			else
				to_chat(U, SPAN_WARNING("This APC has run dry of power. You must find another source."))

		if("SMES")
			var/obj/machinery/power/smes/A = target
			if(A.charge)
				while(G.candrain&&A.charge>0&&!maxcapacity)
					drain = rand(G.mindrain,G.maxdrain)
					if(A.charge<drain)
						drain = A.charge
					if(S.cell.charge+drain>S.cell.maxcharge)
						drain = S.cell.maxcharge-S.cell.charge
						maxcapacity = 1
					if (do_after(U,10))
						make_sparks(5, FALSE, A.loc)
						playsound(A.loc, "sparks", 50, 1)
						A.charge-=drain
						S.cell.charge+=drain
						totaldrain+=drain
					else	break
				to_chat(U, SPAN_INFO("Gained <B>[totaldrain]</B> energy from the SMES cell."))
			else
				to_chat(U, SPAN_WARNING("This SMES cell has run dry of power. You must find another source."))

		if("CELL")
			var/obj/item/cell/A = target
			if(A.charge)
				if (G.candrain&&do_after(U,30))
					to_chat(U, SPAN_INFO("Gained <B>[A.charge]</B> energy from the cell."))
					if(S.cell.charge+A.charge>S.cell.maxcharge)
						S.cell.charge=S.cell.maxcharge
					else
						S.cell.charge+=A.charge
					A.charge = 0
					G.draining = 0
					A.corrupt()
					A.updateicon()
				else
					to_chat(U, SPAN_WARNING("Procedure interrupted. Protocol terminated."))
			else
				to_chat(U, SPAN_WARNING("This cell is empty and of no use."))

		if("MACHINERY")//Can be applied to generically to all powered machinery. I'm leaving this alone for now.
			var/obj/machinery/A = target
			if(A.powered())//If powered.
				var/obj/machinery/power/apc/B = A.loc.loc:get_apc()//Object.turf.area find APC
				if(B)//If APC exists. Might not if the area is unpowered like CentCom.
					var/datum/powernet/PN = B.terminal.powernet
					while(G.candrain&&!maxcapacity&&isnotnull(A))//And start a proc similar to drain from wire.
						drain = rand(G.mindrain,G.maxdrain)
						var/drained = 0
						if(PN&&do_after(U,10))
							drained = min(drain, PN.avail)
							PN.draw_power(drained)
							if(drained < drain)//if no power on net, drain apcs
								for(var/obj/machinery/power/terminal/T in PN.nodes)
									if(istype(T.master, /obj/machinery/power/apc))
										var/obj/machinery/power/apc/AP = T.master
										if(AP.operating && AP.cell && AP.cell.charge>0)
											AP.cell.charge = max(0, AP.cell.charge - 5)
											drained += 5
						else	break
						S.cell.charge += drained
						if(S.cell.charge>S.cell.maxcharge)
							totaldrain += (drained-(S.cell.charge-S.cell.maxcharge))
							S.cell.charge = S.cell.maxcharge
							maxcapacity = 1
						else
							totaldrain += drained
						make_sparks(5, FALSE, A.loc)
						if(drained==0)	break
					to_chat(U, SPAN_INFO("Gained <B>[totaldrain]</B> energy from the power network."))
				else
					to_chat(U, SPAN_WARNING("Power network could not be found. Aborting."))
			else
				to_chat(U, SPAN_WARNING("This recharger is not providing energy. You must find another source."))

		if("RESEARCH")
			var/obj/machinery/A = target
			to_chat(U, SPAN_INFO("Hacking \the [A]..."))
			spawn(0)
				var/turf/location = GET_TURF(U)
				for(var/mob/living/silicon/ai/ai in GLOBL.player_list)
					to_chat(ai, SPAN_DANGER("Network Alert: Hacking attempt detected[location ? " in [location]" : ". Unable to pinpoint location"]."))
			// These colons really need to be removed but I honestly don't feel like entirely rewriting this section right now.
			if(A:files && istype(A:files, /datum/research))
				var/datum/research/files = A:files
				for_no_type_check(var/decl/tech/T, GET_DECL_SUBTYPE_INSTANCES(/decl/tech))
					to_chat(U, SPAN_INFO("Checking \the [T.name] database."))
					if(do_after(U, S.suit_action_delay) && G.candrain && isnotnull(A))
						if(files.tech_levels[T.type] > S.stored_research[T.type])
							to_chat(U, "\blue Database: \black <b>UPDATED</b>.")
							S.stored_research[T.type] = files.tech_levels[T.type]
					else
						break //Otherwise, quit processing.
			to_chat(U, SPAN_INFO("Data analysed. Process finished."))

		if("WIRE")
			var/obj/structure/cable/A = target
			var/datum/powernet/PN = A.get_powernet()
			while(G.candrain&&!maxcapacity&&isnotnull(A))
				drain = (round((rand(G.mindrain,G.maxdrain))/2))
				var/drained = 0
				if(PN&&do_after(U,10))
					drained = min(drain, PN.avail)
					PN.draw_power(drained)
					if(drained < drain)//if no power on net, drain apcs
						for(var/obj/machinery/power/terminal/T in PN.nodes)
							if(istype(T.master, /obj/machinery/power/apc))
								var/obj/machinery/power/apc/AP = T.master
								if(AP.operating && AP.cell && AP.cell.charge>0)
									AP.cell.charge = max(0, AP.cell.charge - 5)
									drained += 5
				else	break
				S.cell.charge += drained
				if(S.cell.charge>S.cell.maxcharge)
					totaldrain += (drained-(S.cell.charge-S.cell.maxcharge))
					S.cell.charge = S.cell.maxcharge
					maxcapacity = 1
				else
					totaldrain += drained
				S.spark_system.start()
				if(drained==0)	break
			to_chat(U, SPAN_INFO("Gained <B>[totaldrain]</B> energy from the power network."))

		if("MECHA")
			var/obj/mecha/A = target
			A.occupant_message("\red Warning: Unauthorized access through sub-route 4, block H, detected.")
			if(A.get_charge())
				while(G.candrain&&A.cell.charge>0&&!maxcapacity)
					drain = rand(G.mindrain,G.maxdrain)
					if(A.cell.charge<drain)
						drain = A.cell.charge
					if(S.cell.charge+drain>S.cell.maxcharge)
						drain = S.cell.maxcharge-S.cell.charge
						maxcapacity = 1
					if (do_after(U,10))
						A.spark_system.start()
						playsound(A.loc, "sparks", 50, 1)
						A.cell.use(drain)
						S.cell.charge+=drain
						totaldrain+=drain
					else	break
				to_chat(U, SPAN_INFO("Gained <B>[totaldrain]</B> energy from [src]."))
			else
				to_chat(U, SPAN_WARNING("The exosuit's battery has run dry. You must find another source of power."))

		if("CYBORG")
			var/mob/living/silicon/robot/A = target
			to_chat(A, SPAN_WARNING("Warning: Unauthorized access through sub-route 12, block C, detected."))
			G.draining = 1
			if(A.cell&&A.cell.charge)
				while(G.candrain&&A.cell.charge>0&&!maxcapacity)
					drain = rand(G.mindrain,G.maxdrain)
					if(A.cell.charge<drain)
						drain = A.cell.charge
					if(S.cell.charge+drain>S.cell.maxcharge)
						drain = S.cell.maxcharge-S.cell.charge
						maxcapacity = 1
					if (do_after(U,10))
						A.spark_system.start()
						playsound(A.loc, "sparks", 50, 1)
						A.cell.charge-=drain
						S.cell.charge+=drain
						totaldrain+=drain
					else	break
				to_chat(U, SPAN_INFO("Gained <B>[totaldrain]</B> energy from [A]."))
			else
				to_chat(U, SPAN_WARNING("Their battery has run dry of power. You must find another source."))

		else//Else nothing :<

	G.draining = 0

	return