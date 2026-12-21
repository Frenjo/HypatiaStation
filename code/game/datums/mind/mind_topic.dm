/datum/mind/can_handle_topic(mob/user)
	. = ..()
	if(!.)
		return
	if(!check_rights(R_ADMIN))
		return FALSE

/datum/mind/handle_topic(mob/user, datum/topic_input/topic, topic_result)
	. = ..()
	if(topic.has("role_edit"))
		var/new_job = input(user, "Select new role", "Assigned role", assigned_job?.title) as null | anything in GLOBL.all_jobs
		if(isnull(new_job))
			return FALSE
		assigned_job = global.CTjobs.get_job(new_job)
		log_admin("[key_name(user)] has changed [key_name(current)]'s assigned role to [new_job].")

	else if(topic.has("memory_edit"))
		var/new_memo = copytext(sanitize(input(user, "Write new memory", "Memory", memory) as null | message), 1, MAX_MESSAGE_LEN)
		if(isnull(new_memo))
			return FALSE
		memory = new_memo

	else if(topic.has("obj_edit") || topic.has("obj_add"))
		var/datum/objective/objective
		var/objective_pos
		var/def_value

		if(topic.has("obj_edit"))
			objective = topic.get_and_locate("obj_edit")
			if(!objective)
				return FALSE
			objective_pos = objectives.Find(objective)

			// Text strings are easy to manipulate. Revised for simplicity.
			var/temp_obj_type = "[objective.type]" // Convert path into a text string.
			def_value = copytext(temp_obj_type, 19) // Convert last part of path into an objective keyword.
			if(!def_value) // If it's a custom objective, it will be an empty string.
				def_value = "custom"

		var/new_obj_type = input(user, "Select objective type:", "Objective type", def_value) as null | anything in list("assassinate", "debrain", "protect", "prevent", "harm", "brig", "hijack", "escape", "survive", "steal", "download", "nuclear", "capture", "absorb", "custom")
		if(isnull(new_obj_type))
			return FALSE

		var/datum/objective/new_objective = null

		switch(new_obj_type)
			if("assassinate", "protect", "debrain", "harm", "brig")
				// To determine what to name the objective in explanation text.
				var/objective_type_capital = uppertext(copytext(new_obj_type, 1, 2)) // Capitalize first letter.
				var/objective_type_text = copytext(new_obj_type, 2) // Leave the rest of the text.
				var/objective_type = "[objective_type_capital][objective_type_text]" // Add them together into a text string.

				var/list/possible_targets = list("Free objective")
				for_no_type_check(var/datum/mind/possible_target, global.PCticker.minds)
					if((possible_target != src) && ishuman(possible_target.current))
						possible_targets.Add(possible_target.current)

				var/mob/def_target = null
				var/list/objective_list = list(/datum/objective/assassinate, /datum/objective/protect, /datum/objective/debrain)
				if(objective && (objective.type in objective_list) && objective.target)
					var/datum/objective/objec = objective
					def_target = objec.target.current

				var/new_target = input(user, "Select target:", "Objective target", def_target) as null|anything in possible_targets
				if(isnull(new_target))
					return FALSE

				var/objective_path = text2path("/datum/objective/[new_obj_type]")
				if(new_target == "Free objective")
					new_objective = new objective_path()
					new_objective.owner = src
					new_objective.target = null
					new_objective.explanation_text = "Free objective"
				else
					new_objective = new objective_path
					new_objective.owner = src
					var/mob/target_mob = new_target
					var/datum/mind/target_mind = target_mob.mind
					new_objective.target = target_mind
					// Will display as special role if the target is set as MODE. Ninjas/commandos/nuke ops.
					var/displayed_role = isnull(target_mind.assigned_job) ? target_mind.get_special_role_name() : target_mind.assigned_job.title
					new_objective.explanation_text = "[objective_type] [target_mob.real_name], the [displayed_role]."

			if("prevent")
				new_objective = new /datum/objective/block()
				new_objective.owner = src

			if("hijack")
				new_objective = new /datum/objective/hijack()
				new_objective.owner = src

			if("escape")
				new_objective = new /datum/objective/escape()
				new_objective.owner = src

			if("survive")
				new_objective = new /datum/objective/survive()
				new_objective.owner = src

			if("nuclear")
				new_objective = new /datum/objective/nuclear()
				new_objective.owner = src

			if("steal")
				if(!istype(objective, /datum/objective/steal))
					new_objective = new /datum/objective/steal()
					new_objective.owner = src
				else
					new_objective = objective
				var/datum/objective/steal/steal = new_objective
				if(!steal.select_target(user))
					return FALSE

			if("download", "capture", "absorb")
				var/def_num
				if(objective?.type == text2path("/datum/objective/[new_obj_type]"))
					def_num = objective.target_amount

				var/target_number = input(user, "Input target number:", "Objective", def_num) as num | null
				if(isnull(target_number)) // Ordinarily, you wouldn't need isnull. In this case, the value may already exist.
					return FALSE

				switch(new_obj_type)
					if("download")
						new_objective = new /datum/objective/download()
						new_objective.explanation_text = "Download [target_number] research levels."
					if("capture")
						new_objective = new /datum/objective/capture()
						new_objective.explanation_text = "Accumulate [target_number] capture points."
					if("absorb")
						new_objective = new /datum/objective/absorb()
						new_objective.explanation_text = "Absorb [target_number] compatible genomes."
				new_objective.owner = src
				new_objective.target_amount = target_number

			if("custom")
				var/expl = copytext(sanitize(input(user, "Custom objective:", "Objective", objective ? objective.explanation_text : "") as text | null), 1, MAX_MESSAGE_LEN)
				if(isnull(expl))
					return FALSE
				new_objective = new /datum/objective()
				new_objective.owner = src
				new_objective.explanation_text = expl

		if(isnull(new_objective))
			return FALSE

		if(isnotnull(objective))
			new_objective.special_role = objective.special_role
			objectives.Remove(objective)
			objectives.Insert(objective_pos, new_objective)
		else
			objectives.Add(new_objective)

	else if(topic.has("obj_delete"))
		var/datum/objective/objective = topic.get_and_locate("obj_delete")
		if(!istype(objective))
			return FALSE
		objectives.Remove(objective)

	else if(topic.has("obj_completed"))
		var/datum/objective/objective = topic.get_and_locate("obj_completed")
		if(!istype(objective))
			return FALSE
		objective.completed = !objective.completed

	else if(topic.has("implant"))
		if(!ishuman(current))
			return FALSE
		var/mob/living/carbon/human/H = current
		BITSET(H.hud_updateflag, IMPLOYAL_HUD)	// Updates that players HUD images so secHUD's pick up they are implanted or not.
		switch(topic.get_str("implant"))
			if("shieldremove")
				for(var/obj/item/implant/mindshield/I in H.contents)
					for(var/datum/organ/external/organs in H.organs)
						if(I in organs.implants)
							qdel(I)
							break
				to_chat(H, SPAN_INFO_B("<font size=3>Your mindshield implant has been deactivated.</font>"))

			if("shieldadd")
				var/obj/item/implant/mindshield/shield = new/obj/item/implant/mindshield(H)
				shield.imp_in = H
				shield.implanted = 1
				var/datum/organ/external/affected = H.organs_by_name["head"]
				affected.implants.Add(shield)
				shield.part = affected
				to_chat(H, SPAN_DANGER("<font size=3>You have somehow become the recipient of a mindshield implant, and it just activated!</font>"))

			if("loyaltyremove")
				for(var/obj/item/implant/loyalty/I in H.contents)
					for(var/datum/organ/external/organs in H.organs)
						if(I in organs.implants)
							qdel(I)
							break
				to_chat(H, SPAN_INFO_B("<font size=3>Your loyalty implant has been deactivated.</font>"))

			if("loyaltyadd")
				var/obj/item/implant/loyalty/L = new/obj/item/implant/loyalty(H)
				L.imp_in = H
				L.implanted = 1
				var/datum/organ/external/affected = H.organs_by_name["head"]
				affected.implants.Add(L)
				L.part = affected

				to_chat(H, SPAN_DANGER("<font size=3>You have somehow become the recipient of a loyalty implant, and it just activated!</font>"))
				for(var/role_path in special_roles.Copy())
					var/decl/special_role/role = GET_DECL_INSTANCE(role_path)
					if(isnull(role.loyalty_implant_text))
						continue
					role.remove_antagonist(src)
					to_chat(current, SPAN_DANGER("<font size=3>[role.loyalty_implant_text]</font>"))
					log_admin("[key_name_admin(user)] has de-[role.role_type]'ed [current].")

	else if(topic.has("monkey"))
		var/mob/living/L = current
		if(L.monkeyizing)
			return FALSE
		switch(topic.get_str("monkey"))
			if("healthy")
				if(user.client.holder.rights & R_ADMIN)
					var/mob/living/carbon/human/H = current
					var/mob/living/carbon/primitive/M = current
					if(istype(H))
						log_admin("[key_name(user)] attempting to monkeyize [key_name(current)].")
						message_admins(SPAN_INFO("[key_name_admin(user)] attempting to monkeyize [key_name_admin(current)]."))
						qdel(src)
						M = H.monkeyize()
						src = M.mind
						//to_world("DEBUG: \"healthy\": M=[M], M.mind=[M.mind], src=[src]!")
					else if(istype(M) && length(M.viruses))
						for(var/datum/disease/D in M.viruses)
							D.cure(0)
						sleep(0) //because deleting of virus is done through spawn(0)
			if("infected")
				if(user.client.holder.rights & R_ADMIN)
					var/mob/living/carbon/human/H = current
					var/mob/living/carbon/primitive/M = current
					if(istype(H))
						log_admin("[key_name(user)] attempting to monkeyize and infect [key_name(current)].")
						message_admins(SPAN_INFO("[key_name_admin(user)] attempting to monkeyize and infect [key_name_admin(current)]."), 1)
						qdel(src)
						M = H.monkeyize()
						src = M.mind
						current.contract_disease(new /datum/disease/jungle_fever, 1, 0)
					else if(istype(M))
						current.contract_disease(new /datum/disease/jungle_fever, 1, 0)
			if("human")
				var/mob/living/carbon/primitive/M = current
				if(istype(M))
					for(var/datum/disease/D in M.viruses)
						if(istype(D, /datum/disease/jungle_fever))
							D.cure(0)
							sleep(0) //because deleting of virus is doing throught spawn(0)
					log_admin("[key_name(user)] attempting to humanize [key_name(current)].")
					message_admins(SPAN_INFO("[key_name_admin(user)] attempting to humanize [key_name_admin(current)]."))
					var/obj/item/dnainjector/m2h/m2h = new
					var/obj/item/implant/mobfinder = new(M) //hack because humanizing deletes mind --rastaf0
					qdel(src)
					m2h.inject(M)
					var/mob/new_body = mobfinder.loc
					src = new_body.mind
					qdel(mobfinder)
					current.radiation -= 50
		ui_interact(user) // Changing species replaces the mind, which closes the old window.

	else if(topic.has("common"))
		switch(topic.get_str("common"))
			if("undress")
				for(var/obj/item/W in current)
					current.drop_from_inventory(W)
			if("crystals")
				if(user.client.holder.rights & R_FUN)
					var/obj/item/uplink/suplink = find_syndicate_uplink()
					var/crystals = suplink?.uses
					crystals = input(user, "Amount of telecrystals for [key]", "Syndicate uplink", crystals) as null | num
					if(isnotnull(crystals))
						suplink?.uses = crystals
			if("uplink")
				if(!ishuman(current) || isnull(get_uplink_role()))
					return FALSE
				var/mob/living/carbon/human/agent = current
				take_uplink()
				if(!agent.give_uplink())
					to_chat(user, SPAN_WARNING("Equipping a Syndicate failed!"))

	else if(topic.has("obj_announce"))
		var/obj_count = 1
		to_chat(current, SPAN_INFO("Your current objectives:"))
		for(var/datum/objective/objective in objectives)
			to_chat(current, "<B>Objective #[obj_count]</B>: [objective.explanation_text]")
			obj_count++

	else if(topic.has("special_role"))
		var/role_path = topic.get_path("special_role")
		if(!ispath(role_path, /decl/special_role))
			return FALSE
		var/decl/special_role/role = GET_DECL_INSTANCE(role_path)
		if(isnull(role))
			return FALSE
		role.update_role_hud(current)
		role.handle_panel_action(src, user, topic.get_str("role_action"))