/*
===========================================================================================
<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<SUIT ITEMS>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
===========================================================================================
Putting cells, disks, beakers, AIs and pAIs into the suit.
*/

/obj/item/clothing/suit/space/ninja/attackby(obj/item/I, mob/U)
	if(U==affecting)//Safety, in case you try doing this without wearing the suit/being the person with the suit.
		if(istype(I, /obj/item/aicard))//If it's an AI card.
			if(controller == NINJA_WEARER_CONTROL)
				I:transfer_ai("NINJASUIT","AICARD",src,U)
			else
				to_chat(U, "\red <b>ERROR</b>: \black Remote access channel disabled.")
			return//Return individually so that ..() can run properly at the end of the proc.
		else if(istype(I, /obj/item/paicard) && !pai)//If it's a pai card.
			U:drop_item()
			I.forceMove(src)
			pai = I
			to_chat(U, SPAN_INFO("You slot \the [I] into \the [src]."))
			updateUsrDialog()
			return
		else if(istype(I, /obj/item/reagent_holder/glass))//If it's a glass beaker.
			var/total_reagent_transfer//Keep track of this stuff.
			for(var/reagent_id in reagent_list)
				var/datum/reagent/R = I.reagents.has_reagent(reagent_id)//Mostly to pull up the name of the reagent after calculating. Also easier to use than writing long proc paths.
				if(R&&reagents.get_reagent_amount(reagent_id)<adrenaline_max_volume+(reagent_id == /datum/reagent/radium?(adrenaline_boosts*adrenaline_inject_volume):0)&&R.volume>=adrenaline_inject_volume)//Radium is always special.
					//Here we determine how much reagent will actually transfer if there is enough to transfer or there is a need of transfer. Minimum of max amount available (using adrenaline_inject_volume) or amount needed.
					var/amount_to_transfer = min( (adrenaline_max_volume+(reagent_id == /datum/reagent/radium?(adrenaline_boosts*adrenaline_inject_volume):0)-reagents.get_reagent_amount(reagent_id)) ,(round(R.volume/adrenaline_inject_volume))*adrenaline_inject_volume)//In the end here, we round the amount available, then multiply it again.
					R.volume -= amount_to_transfer//Remove from reagent volume. Don't want to delete the reagent now since we need to perserve the name.
					reagents.add_reagent(reagent_id, amount_to_transfer)//Add to suit. Reactions are not important.
					total_reagent_transfer += amount_to_transfer//Add to total reagent trans.
					to_chat(U, "Added [amount_to_transfer] units of [R.name].") // Reports on the specific reagent added.
					I.reagents.update_total()//Now we manually update the total to make sure everything is properly shoved under the rug.

			to_chat(U, "Replenished a total of [total_reagent_transfer ? total_reagent_transfer : "zero"] chemical units.") // Let the player know how much total volume was added.
			return
		else if(istype(I, /obj/item/cell))
			if(I:maxcharge > cell.maxcharge && n_gloves?.candrain)
				to_chat(U, "\blue Higher maximum capacity detected.<br>Upgrading...")
				if (n_gloves?.candrain && do_after(U, suit_action_delay))
					U.drop_item()
					I.forceMove(src)
					I:charge = min(I:charge+cell.charge, I:maxcharge)
					var/obj/item/cell/old_cell = cell
					old_cell.charge = 0
					U.put_in_hands(old_cell)
					old_cell.add_fingerprint(U)
					old_cell.corrupt()
					old_cell.updateicon()
					cell = I
					to_chat(U, SPAN_INFO("Upgrade complete. Maximum capacity: <b>[round(cell.maxcharge / 100)]</b>%"))
				else
					to_chat(U, SPAN_WARNING("Procedure interrupted. Protocol terminated."))
			return
		else if(istype(I, /obj/item/disk/tech))//If it's a data disk, we want to copy the research on to the suit.
			var/obj/item/disk/tech/TD = I
			if(TD.stored)//If it has something on it.
				to_chat(U, "Research information detected, processing...")
				if(do_after(U, suit_action_delay))
					stored_research[TD.stored] = max(stored_research[TD.stored], TD.stored_level)
					TD.stored = null
					TD.stored_level = 0
					to_chat(U, SPAN_INFO("Data analysed and updated. Disk erased."))
				else
					to_chat(U, "\red <b>ERROR</b>: \black Procedure interrupted. Process terminated.")
			else if(isnotnull(t_disk))
				to_chat(U, SPAN_WARNING("There is already a disk in \the [src]."))
			else
				U.drop_item()
				I.forceMove(src)
				t_disk = I
				to_chat(U, SPAN_INFO("You slot \the [I] into \the [src]."))
			return
	..()