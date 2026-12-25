//switch this out to use a database at some point
//list of ckey/ real_name and item paths
//gives item to specific people when they join if it can
//for multiple items just add mutliple entries, unless i change it to be a listlistlist
//yes, it has to be an item, you can't pick up nonitems

/proc/EquipCustomItems(mob/living/carbon/human/M)
	// load lines
	var/file = file2text("config/custom_items.txt")
	var/lines = splittext(file, "\n")

	for(var/line in lines)
		// split & clean up
		var/list/Entry = splittext(line, ":")
		for(var/i in 1 to Entry.len)
			Entry[i] = trim(Entry[i])

		if(Entry.len < 3)
			continue;

		if(Entry[1] == M.ckey && Entry[2] == M.real_name)
			var/list/Paths = splittext(Entry[3], ",")
			for(var/P in Paths)
				var/ok = 0  // 1 if the item was placed successfully
				P = trim(P)
				var/path = text2path(P)
				var/obj/item/Item = new path()
				if(istype(Item,/obj/item/card/id))
					//id card needs to replace the original ID
					if(M.ckey == "nerezza" && M.real_name == "Asher Spock" && M.mind.job_alt_title && M.mind.job_alt_title != "Emergency Physician")
						//only spawn ID if asher is joining as an emergency physician
						qdel(Item)
						continue
					var/obj/item/card/id/I = Item
					for(var/obj/item/card/id/C in M)
						//default settings
						I.name = "[M.real_name]'s ID Card ([M.mind.job_alt_title ? M.mind.job_alt_title : M.mind.assigned_job.title])"
						I.registered_name = M.real_name
						I.access = C.access
						I.assignment = C.assignment
						I.blood_type = C.blood_type
						I.dna_hash = C.dna_hash
						I.fingerprint_hash = C.fingerprint_hash
						//I.pin = C.pin

						//custom stuff
						if(M.ckey == "fastler" && M.real_name == "Fastler Greay") //This is a Lifetime ID
							I.name = "[M.real_name]'s Lifetime ID Card ([M.mind.job_alt_title ? M.mind.job_alt_title : M.mind.assigned_job.title])"
						else if(M.ckey == "nerezza" && M.real_name == "Asher Spock") //This is an Odysseus Specialist ID
							I.name = "[M.real_name]'s Odysseus Specialist ID Card ([M.mind.job_alt_title ? M.mind.job_alt_title : M.mind.assigned_job.title])"
							I.access += list(ACCESS_ROBOTICS) //Station-based mecha pilots need this to access the recharge bay.
						else if(M.ckey == "roaper" && M.real_name == "Ian Colm") //This is a Technician ID
							I.name = "[M.real_name]'s Technician ID ([M.mind.job_alt_title ? M.mind.job_alt_title : M.mind.assigned_job.title])"

						//replace old ID
						qdel(C)
						ok = M.equip_to_slot_if_possible(I, SLOT_ID_ID_STORE, FALSE, TRUE) // if TRUE, the third argument deletes on fail
						break
				else if(istype(Item,/obj/item/belt))
					if(M.ckey == "jakksergal" && M.real_name == "Nashi Ra'hal" && M.mind.job_alt_title && M.mind.job_alt_title != "Nurse" && M.mind.job_alt_title != "Chemist")
						qdel(Item)
						continue
					var/obj/item/belt/medical/fluff/nashi_belt/I = Item
					if(istype(M.belt,/obj/item/belt))
						for(var/obj/item/belt/B in M)
							qdel(B)
							M.belt = null
						ok = M.equip_to_slot_if_possible(I, SLOT_ID_BELT, FALSE, TRUE)
						break
					if(istype(M.belt, /obj/item/pda))
						for(var/obj/item/pda/Pda in M)
							M.belt = null
							M.equip_to_slot_if_possible(Pda, SLOT_ID_L_POCKET, FALSE, TRUE)
						ok = M.equip_to_slot_if_possible(I, SLOT_ID_BELT, FALSE, TRUE)
				else if(isnotnull(M.back?.storage)) // Try to place it in something on the mob's back
					if(length(M.back.contents) < M.back.storage.storage_slots)
						Item.forceMove(M.back)
						ok = 1

				else
					for(var/obj/item/container in M.contents) // Try to place it in any item that can store stuff, on the mob.
						if(container.storage?.can_be_inserted(Item, TRUE))
							Item.forceMove(container)
							ok = 1
							break

				if (ok == 0) // Finally, since everything else failed, place it on the ground
					Item.forceMove(GET_TURF(M))
