//This file was auto-corrected by findeclaration.exe on 25.5.2012 20:42:32

/*
 * RESOLVE_REAGENT_TYPE()
 * resolve_reagent_id()
 *
 * DEPRECATED: These allow reagent ids to be used in place of typepaths while they're being phased out.
 * A warning is logged the first time each proc passes each id.
 */
#define RESOLVE_REAGENT_TYPE(REAGENT) (ispath(REAGENT, /datum/reagent) ? REAGENT : resolve_reagent_id(REAGENT, callee, caller))
/proc/resolve_reagent_id(reagent, callee/holder_proc, callee/site)
	if(!istext(reagent))
		return null

	var/list/warned_procs = GLOBL.reagent_id_warnings[reagent]
	if(isnull(warned_procs))
		warned_procs = list()
		GLOBL.reagent_id_warnings[reagent] = warned_procs
	var/site_proc = site?.proc || "an unknown proc" // Null can't be an associative list key.
	if(!warned_procs[site_proc])
		warned_procs[site_proc] = TRUE
		warning("DEPRECATED: [site_proc] passed the reagent id '[reagent]' to [holder_proc?.proc], use its typepath instead.")

	var/datum/reagent/prototype = GLOBL.chemical_reagents_list[reagent]
	return prototype?.type

///////////////////////////////////////////////////////////////////////////////////

/datum/reagents
	var/list/datum/reagent/reagent_list = list()
	var/total_volume = 0
	var/maximum_volume = 100
	var/atom/my_atom = null

/datum/reagents/New(maximum = 100)
	maximum_volume = maximum

/datum/reagents/Destroy()
	QDEL_LIST(reagent_list)
	reagent_list = null
	if(my_atom?.reagents == src)
		my_atom.reagents = null
	return ..()

/datum/reagents/proc/remove_any(amount = 1)
	var/total_transfered = 0
	var/current_list_element = 1

	current_list_element = rand(1, length(reagent_list))

	while(total_transfered != amount)
		if(total_transfered >= amount)
			break
		if(total_volume <= 0 || !length(reagent_list))
			break

		if(current_list_element > length(reagent_list))
			current_list_element = 1
		var/datum/reagent/current_reagent = reagent_list[current_list_element]

		remove_reagent(current_reagent.type, 1)

		current_list_element++
		total_transfered++
		update_total()

	handle_reactions()
	return total_transfered

/datum/reagents/proc/get_master_reagent_name()
	var/the_name = null
	var/the_volume = 0
	for_no_type_check(var/datum/reagent/A, reagent_list)
		if(A.volume > the_volume)
			the_volume = A.volume
			the_name = A.name

	return the_name

/datum/reagents/proc/get_master_reagent_id()
	var/the_id = null
	var/the_volume = 0
	for_no_type_check(var/datum/reagent/A, reagent_list)
		if(A.volume > the_volume)
			the_volume = A.volume
			the_id = A.id

	return the_id

/datum/reagents/proc/trans_to(obj/target, amount = 1, multiplier = 1, preserve_data = 1)//if preserve_data=0, the reagents data will be lost. Usefull if you use data for some strange stuff and don't want it to be transferred.
	if(isnull(target?.reagents) || total_volume <= 0)
		return
	var/datum/reagents/R = target.reagents
	amount = min(min(amount, total_volume), R.maximum_volume - R.total_volume)
	var/part = amount / total_volume
	var/trans_data = null
	for_no_type_check(var/datum/reagent/current_reagent, reagent_list)
		if(isnull(current_reagent))
			continue
		if(istype(current_reagent, /datum/reagent/blood) && ishuman(target))
			var/mob/living/carbon/human/H = target
			H.inject_blood(my_atom, amount)
			continue
		var/current_reagent_transfer = current_reagent.volume * part
		if(preserve_data)
			trans_data = current_reagent.data

		R.add_reagent(current_reagent.type, (current_reagent_transfer * multiplier), trans_data, safety = 1)	//safety checks on these so all chemicals are transferred
		remove_reagent(current_reagent.type, current_reagent_transfer, safety = 1)							// to the target container before handling reactions

	update_total()
	R.update_total()
	R.handle_reactions()
	handle_reactions()
	return amount

/datum/reagents/proc/trans_to_ingest(obj/target, amount = 1, multiplier = 1, preserve_data = 1) // For items ingested. A delay is added between ingestion and addition of the reagents
	if(isnull(target?.reagents) || total_volume <= 0)
		return

	/*var/datum/reagents/R = target.reagents

	var/obj/item/reagent_holder/glass/beaker/noreact/B = new /obj/item/reagent_holder/glass/beaker/noreact //temporary holder

	amount = min(min(amount, total_volume), R.maximum_volume-R.total_volume)
	var/part = amount / total_volume
	var/trans_data = null
	for (var/datum/reagent/current_reagent in reagent_list)
		if (!current_reagent)
			continue
		//if (current_reagent.id == "blood" && ishuman(target))
		//	var/mob/living/carbon/human/H = target
		//	H.inject_blood(my_atom, amount)
		//	continue
		var/current_reagent_transfer = current_reagent.volume * part
		if(preserve_data)
			trans_data = current_reagent.data

		B.add_reagent(current_reagent.type, (current_reagent_transfer * multiplier), trans_data, safety = 1)	//safety checks on these so all chemicals are transferred
		remove_reagent(current_reagent.type, current_reagent_transfer, safety = 1)							// to the target container before handling reactions

	update_total()
	B.update_total()
	B.handle_reactions()
	handle_reactions()*/

	var/obj/item/reagent_holder/glass/beaker/noreact/B = new /obj/item/reagent_holder/glass/beaker/noreact //temporary holder
	B.volume = 1000

	var/datum/reagents/BR = B.reagents
	var/datum/reagents/R = target.reagents

	amount = min(min(amount, total_volume), R.maximum_volume - R.total_volume)

	trans_to(B, amount)

	spawn(95)
		BR.reaction(target, INGEST)
		spawn(5)
			BR.trans_to(target, BR.total_volume)
			qdel(B)

	return amount

/datum/reagents/proc/copy_to(obj/target, amount = 1, multiplier = 1, preserve_data = 1, safety = 0)
	if(isnull(target?.reagents) || total_volume <= 0)
		return
	var/datum/reagents/R = target.reagents
	amount = min(min(amount, total_volume), R.maximum_volume - R.total_volume)
	var/part = amount / total_volume
	var/trans_data = null
	for_no_type_check(var/datum/reagent/current_reagent, reagent_list)
		var/current_reagent_transfer = current_reagent.volume * part
		if(preserve_data)
			trans_data = current_reagent.data
		R.add_reagent(current_reagent.type, (current_reagent_transfer * multiplier), trans_data, safety = 1)	//safety check so all chemicals are transferred before reacting

	update_total()
	R.update_total()
	if(!safety)
		R.handle_reactions()
		handle_reactions()
	return amount

/datum/reagents/proc/trans_id_to(obj/target, reagent, amount = 1, preserve_data = 1)//Not sure why this proc didn't exist before. It does now! /N
	var/datum/reagent/current_reagent = get_reagent_by_type(RESOLVE_REAGENT_TYPE(reagent))
	if(isnull(target?.reagents) || total_volume <= 0 || !current_reagent?.volume)
		return

	var/datum/reagents/R = target.reagents
	amount = min(amount, current_reagent.volume, R.maximum_volume - R.total_volume)
	R.add_reagent(current_reagent.type, amount, preserve_data ? current_reagent.data : null)
	remove_reagent(current_reagent.type, amount, 1)

	update_total()
	R.update_total()
	R.handle_reactions()
	//handle_reactions() Don't need to handle reactions on the source since you're (presumably isolating and) transferring a specific reagent.
	return amount

/*
	if(!target)
		return
	var/total_transfered = 0
	var/current_list_element = 1
	var/datum/reagents/R = target.reagents
	var/trans_data = null
	//if(R.total_volume + amount > R.maximum_volume) return 0

	current_list_element = rand(1, length(reagent_list)) //Eh, bandaid fix.

	while(total_transfered != amount)
		if(total_transfered >= amount)
			break //Better safe than sorry.
		if(total_volume <= 0 || !length(reagent_list))
			break
		if(R.total_volume >= R.maximum_volume)
			break

		if(current_list_element > length(reagent_list)) current_list_element = 1
		var/datum/reagent/current_reagent = reagent_list[current_list_element]
		if(preserve_data)
			trans_data = current_reagent.data
		R.add_reagent(current_reagent.type, (1 * multiplier), trans_data)
		remove_reagent(current_reagent.type, 1)

		current_list_element++
		total_transfered++
		update_total()
		R.update_total()
	R.handle_reactions()
	handle_reactions()

	return total_transfered
*/

/datum/reagents/proc/metabolize(mob/living/carbon/C, alien)
	for_no_type_check(var/datum/reagent/R, reagent_list)
		if(isnotnull(C) && isnotnull(R))
			R.on_mob_life(C, alien)
	update_total()

/datum/reagents/proc/conditional_update_move(atom/A, Running = 0)
	for_no_type_check(var/datum/reagent/R, reagent_list)
		R.on_move(A, Running)
	update_total()

/datum/reagents/proc/conditional_update(atom/A)
	for_no_type_check(var/datum/reagent/R, reagent_list)
		R.on_update(A)
	update_total()

/datum/reagents/proc/handle_reactions()
	if(HAS_ATOM_FLAGS(my_atom, ATOM_FLAG_NO_REACT))
		return // Yup, no reactions here. No siree.

	var/reaction_occured = 0
	do
		reaction_occured = 0
		for_no_type_check(var/datum/reagent/R, reagent_list) // Usually a small list
			// Was a big list but now it should be smaller since we filtered it with our reagent type.
			for_no_type_check(var/datum/chemical_reaction/C, GLOBL.chemical_reactions_list[R.type])
				if(isnull(C))
					continue

				//check if this recipe needs to be heated to mix
				if(C.requires_heating)
					if(istype(my_atom.loc, /obj/machinery/bunsen_burner))
						var/obj/machinery/bunsen_burner/bunsen = my_atom.loc
						if(!bunsen.heated)
							continue
					else
						continue

				var/total_required_reagents = length(C.required_reagents)
				var/total_matching_reagents = 0
				var/total_required_catalysts = length(C.required_catalysts)
				var/total_matching_catalysts = 0
				var/matching_container = 0
				var/matching_other = 0
				var/list/multipliers = list()

				for_no_type_check_assoc(var/datum/reagent/required, required_amount, C.required_reagents)
					var/datum/reagent/present = has_reagent(required, required_amount)
					if(!present)
						break
					total_matching_reagents++
					multipliers += round(present.volume / required_amount)
				for_no_type_check_assoc(var/datum/reagent/required, required_amount, C.required_catalysts)
					if(!has_reagent(required, required_amount))
						break
					total_matching_catalysts++

				if(!C.required_container)
					matching_container = 1

				else
					if(my_atom.type == C.required_container)
						matching_container = 1

				if(!C.required_other)
					matching_other = 1

				else
					/*
					if(istype(my_atom, /obj/item/slime_core))
						var/obj/item/slime_core/M = my_atom

						if(M.POWERFLAG == C.required_other && M.u > 0) // added a limit to slime cores -- Muskets requested this
							matching_other = 1
					*/
					if(istype(my_atom, /obj/item/slime_extract))
						var/obj/item/slime_extract/M = my_atom
						if(M.uses > 0) // added a limit to slime cores -- Muskets requested this
							matching_other = 1


				if(total_matching_reagents == total_required_reagents && total_matching_catalysts == total_required_catalysts && matching_container && matching_other)
					var/multiplier = min(multipliers)
					var/preserved_data = null
					for_no_type_check_assoc(var/datum/reagent/required, required_amount, C.required_reagents)
						if(!preserved_data)
							preserved_data = get_data(required)
						remove_reagent(required, (multiplier * required_amount), safety = 1)

					var/created_volume = C.result_amount * multiplier
					if(isnotnull(C.result))
						// Feedback stats are still keyed by reagent id.
						var/datum/reagent/result_path = C.result
						feedback_add_details("chemical_reaction", "[result_path::id]|[C.result_amount * multiplier]")
						multiplier = max(multiplier, 1) //this shouldnt happen ...
						add_reagent(C.result, C.result_amount * multiplier)
						set_data(C.result, preserved_data)

						//add secondary products
						for_no_type_check_assoc(var/datum/reagent/secondary, secondary_amount, C.secondary_results)
							add_reagent(secondary, C.result_amount * secondary_amount * multiplier)

					my_atom.visible_message(SPAN_INFO("[icon2html(my_atom, viewers(my_atom))] The solution begins to bubble."))

				/*
					if(istype(my_atom, /obj/item/slime_core))
						var/obj/item/slime_core/ME = my_atom
						ME.Uses--
						if(ME.Uses <= 0) // give the notification that the slime core is dead
							for(var/mob/M in viewers(4, GET_TURF(my_atom)))
								M << "\blue [icon2html(my_atom, M)] The innards begin to boil!"
				*/

					if(istype(my_atom, /obj/item/slime_extract))
						var/obj/item/slime_extract/ME2 = my_atom
						ME2.uses--
						if(ME2.uses <= 0) // give the notification that the slime core is dead
							my_atom.visible_message(SPAN_INFO("[icon2html(my_atom, viewers(my_atom))] The [my_atom]'s power is consumed in the reaction."))
							ME2.name = "used slime extract"
							ME2.desc = "This extract has been used up."

					playsound(GET_TURF(my_atom), 'sound/effects/bubbles.ogg', 80, 1)

					C.on_reaction(src, created_volume)
					reaction_occured = 1
					break

	while(reaction_occured)
	update_total()
	return 0

// Returns the reagent that's exactly reagent_type, not a subtype.
/datum/reagents/proc/get_reagent_by_type(reagent_type)
	for_no_type_check(var/datum/reagent/R, reagent_list)
		if(R.type == reagent_type)
			return R

/datum/reagents/proc/isolate_reagent(reagent)
	var/reagent_type = RESOLVE_REAGENT_TYPE(reagent)
	for_no_type_check(var/datum/reagent/R, reagent_list)
		if(R.type != reagent_type)
			del_reagent(R.type)
			update_total()

/datum/reagents/proc/del_reagent(reagent)
	var/datum/reagent/R = get_reagent_by_type(RESOLVE_REAGENT_TYPE(reagent))
	if(isnull(R))
		return 1
	reagent_list.Remove(R)
	qdel(R)
	update_total()
	my_atom.on_reagent_change()
	return 0

/datum/reagents/proc/update_total()
	total_volume = 0
	for_no_type_check(var/datum/reagent/R, reagent_list)
		if(R.volume < 0.1)
			del_reagent(R.type)
		else
			total_volume += R.volume
	return 0

/datum/reagents/proc/clear_reagents()
	for_no_type_check(var/datum/reagent/R, reagent_list)
		del_reagent(R.type)
		return 0

/datum/reagents/proc/reaction(atom/A, method = TOUCH, volume_modifier = 0)
	switch(method)
		if(TOUCH)
			for_no_type_check(var/datum/reagent/R, reagent_list)
				if(ismob(A))
					spawn(0)
						if(isnull(R))
							return
						R.reaction_mob(A, TOUCH, R.volume + volume_modifier)
				if(isturf(A))
					spawn(0)
						if(isnull(R))
							return
						R.reaction_turf(A, R.volume + volume_modifier)
				if(isobj(A))
					spawn(0)
						if(isnull(R))
							return
						R.reaction_obj(A, R.volume + volume_modifier)
		if(INGEST)
			for_no_type_check(var/datum/reagent/R, reagent_list)
				if(ismob(A))
					spawn(0)
						if(isnull(R))
							return
						R.reaction_mob(A, INGEST, R.volume + volume_modifier)
				if(isturf(A))
					spawn(0)
						if(isnull(R))
							return
						R.reaction_turf(A, R.volume + volume_modifier)
				if(isobj(A))
					spawn(0)
						if(isnull(R))
							return
						R.reaction_obj(A, R.volume + volume_modifier)

/datum/reagents/proc/add_reagent(reagent, amount, list/data = null, safety = 0)
	if(!isnum(amount))
		return 1
	var/reagent_type = RESOLVE_REAGENT_TYPE(reagent)
	update_total()
	if(total_volume + amount > maximum_volume)
		amount = (maximum_volume - total_volume) //Doesnt fit in. Make it disappear. Shouldnt happen. Will happen.

	var/datum/reagent/existing = get_reagent_by_type(reagent_type)
	if(isnotnull(existing))
		existing.volume += amount
		update_total()
		my_atom.on_reagent_change()

		// mix dem viruses
		if(reagent_type == /datum/reagent/blood)
			if(isnotnull(existing.data) && isnotnull(data))
				if(existing.data["viruses"] || data["viruses"])
					var/list/mix1 = existing.data["viruses"]
					var/list/mix2 = data["viruses"]

					// Stop issues with the list changing during mixing.
					var/list/to_mix = list()

					for(var/datum/disease/advance/AD in mix1)
						to_mix.Add(AD)
					for(var/datum/disease/advance/AD in mix2)
						to_mix.Add(AD)

					var/datum/disease/advance/AD = Advance_Mix(to_mix)
					if(isnotnull(AD))
						var/list/preserve = list(AD)
						for(var/D in existing.data["viruses"])
							if(!istype(D, /datum/disease/advance))
								preserve += D
						existing.data["viruses"] = preserve

		if(!safety)
			handle_reactions()
		return 0

	if(isnotnull(reagent_type))
		var/datum/reagent/R = new reagent_type()
		reagent_list.Add(R)
		R.holder = src
		R.volume = amount
		SetViruses(R, data) // Includes setting data

		//debug
		//to_world("Adding data")
		//for(var/D in R.data)
			//to_world("Container data: [D] = [R.data[D]]")
		//debug
		update_total()
		my_atom.on_reagent_change()
		if(!safety)
			handle_reactions()
		return 0
	else
		warning("[my_atom] attempted to add a reagent called '[reagent]' which doesn't exist. ([usr])")

	if(!safety)
		handle_reactions()

	return 1

/datum/reagents/proc/remove_reagent(reagent, amount, safety = 0)//Added a safety check for the trans_id_to
	if(!isnum(amount))
		return 1

	var/datum/reagent/R = get_reagent_by_type(RESOLVE_REAGENT_TYPE(reagent))
	if(isnull(R))
		return 1
	R.volume -= amount
	update_total()
	if(!safety)//So it does not handle reactions when it need not to
		handle_reactions()
	my_atom.on_reagent_change()
	return 0

/datum/reagents/proc/has_reagent(reagent, amount = -1)
	var/datum/reagent/R = get_reagent_by_type(RESOLVE_REAGENT_TYPE(reagent))
	if(isnull(R))
		return 0
	if(!amount || R.volume >= amount)
		return R
	return 0

/datum/reagents/proc/get_reagent_amount(reagent)
	var/datum/reagent/R = get_reagent_by_type(RESOLVE_REAGENT_TYPE(reagent))
	return isnotnull(R) ? R.volume : 0

/datum/reagents/proc/get_reagents()
	var/res = ""
	for_no_type_check(var/datum/reagent/A, reagent_list)
		if(res != "")
			res += ","
		res += A.name

	return res

/datum/reagents/proc/remove_all_type(reagent_type, amount, strict = 0, safety = 1) // Removes all reagent of X type. @strict set to 1 determines whether the childs of the type are included.
	if(!isnum(amount))
		return 1

	var/has_removed_reagent = 0

	for_no_type_check(var/datum/reagent/R, reagent_list)
		var/matches = 0
		// Switch between how we check the reagent type
		if(strict)
			if(R.type == reagent_type)
				matches = 1
		else
			if(istype(R, reagent_type))
				matches = 1
		// We found a match, proceed to remove the reagent.	Keep looping, we might find other reagents of the same type.
		if(matches)
			// Have our other proc handle removement
			has_removed_reagent = remove_reagent(R.type, amount, safety)

	return has_removed_reagent

//two helper functions to preserve data across reactions (needed for xenoarch)
/datum/reagents/proc/get_data(reagent)
	var/datum/reagent/R = get_reagent_by_type(RESOLVE_REAGENT_TYPE(reagent))
	return R?.data

/datum/reagents/proc/set_data(reagent, new_data)
	var/datum/reagent/R = get_reagent_by_type(RESOLVE_REAGENT_TYPE(reagent))
	if(isnotnull(R))
		R.data = new_data

///////////////////////////////////////////////////////////////////////////////////

// Convenience proc to create a reagents holder for an atom
// Max vol is maximum volume of holder
/atom/proc/create_reagents(max_vol)
	reagents = new /datum/reagents(max_vol)
	reagents.my_atom = src