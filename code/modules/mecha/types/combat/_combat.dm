/obj/mecha/combat
	force = 30

	custom_cursor = TRUE

	damage_resistance = alist(brute = 30, fire = 0, bullet = 30, laser = 15, energy = 0, bomb = 20)

	maint_access = FALSE

	var/melee_cooldown = 1 SECOND
	var/melee_can_hit = TRUE
	var/list/destroyable_obj = list(/obj/mecha, /obj/structure/window, /obj/structure/grille, /turf/closed/wall)

	// Zoom function.
	var/zoom_capable = FALSE
	var/zoom_mode = FALSE
	var/zoom_sound = 'sound/mecha/voice/image_enh.ogg'
	var/zoom_sound_volume = 50

	// Defence mode function.
	var/defence_mode_capable = FALSE
	var/defence_mode = FALSE
	var/defence_mode_deflect = 35
	var/defence_mode_action = /datum/action/mecha/defence_mode // The type of the action which toggles defence mode.

/obj/mecha/combat/get_action_types()
	. = ..()
	if(zoom_capable)
		. += /datum/action/mecha/zoom
	if(defence_mode_capable)
		. += defence_mode_action

/*
/obj/mecha/combat/range_action(atom/target)
	if(internal_damage&MECHA_INT_CONTROL_LOST)
		target = pick(view(3, target))
	if(selected_weapon)
		selected_weapon.fire(target)
	return
*/

/obj/mecha/combat/melee_action(atom/target)
	if(internal_damage & MECHA_INT_CONTROL_LOST)
		target = safepick(oview(1, src))
	if(!melee_can_hit || !isatom(target))
		return

	if(isliving(target))
		var/mob/living/M = target
		if(occupant.a_intent == INTENT_HARM)
			playsound(src, 'sound/weapons/melee/punch4.ogg', 50, 1)
			if(damtype == "brute")
				step_away(M, src, 15)
			/*
			if(M.stat>1)
				M.gib()
				do_melee_cooldown()
				return
			*/
			if(ishuman(target))
				var/mob/living/carbon/human/H = target
	//			if (M.health <= 0) return

				var/datum/organ/external/temp = H.get_organ(pick("chest", "chest", "chest", "head"))
				if(temp)
					var/update = 0
					switch(damtype)
						if(BRUTE)
							H.Paralyse(1)
							update |= temp.take_damage(rand(force / 2, force), 0)
						if(BURN)
							update |= temp.take_damage(0, rand(force / 2, force))
						if(TOX)
							if(H.reagents)
								if(H.reagents.get_reagent_amount(/datum/reagent/toxin/carpotoxin) + force < force * 2)
									H.reagents.add_reagent(/datum/reagent/toxin/carpotoxin, force)
								if(H.reagents.get_reagent_amount(/datum/reagent/cryptobiolin) + force < force * 2)
									H.reagents.add_reagent(/datum/reagent/cryptobiolin, force)
						else
							return
					if(update)
						H.UpdateDamageIcon()
				H.updatehealth()

			else
				switch(damtype)
					if(BRUTE)
						M.Paralyse(1)
						M.take_overall_damage(rand(force / 2, force))
					if(BURN)
						M.take_overall_damage(0, rand(force / 2, force))
					if(TOX)
						if(M.reagents)
							if(M.reagents.get_reagent_amount(/datum/reagent/toxin/carpotoxin) + force < force * 2)
								M.reagents.add_reagent(/datum/reagent/toxin/carpotoxin, force)
							if(M.reagents.get_reagent_amount(/datum/reagent/cryptobiolin) + force < force * 2)
								M.reagents.add_reagent(/datum/reagent/cryptobiolin, force)
					else
						return
				M.updatehealth()
			occupant_message(SPAN_DANGER("You hit [target]."))
			visible_message(SPAN_DANGER("[name] hits [target]!"))
		else
			step_away(M, src)
			occupant_message(SPAN_INFO("You push [target] out of the way."))
			visible_message(SPAN_INFO("\The [src] pushes [target] out of the way."))

		do_melee_cooldown()
		return

	else
		if(damtype == BRUTE)
			for(var/target_type in destroyable_obj)
				if(istype(target, target_type) && hascall(target, "attackby"))
					occupant_message(SPAN_DANGER("You hit [target]."))
					visible_message(SPAN_DANGER("[name] hits [target]!"))
					if(!istype(target, /turf/closed/wall))
						target.attackby(src, occupant)
					else if(prob(5))
						var/turf/closed/wall/wall = target
						wall.dismantle_wall(1)
						occupant_message(SPAN_INFO_B("You smash through the wall."))
						visible_message(SPAN_INFO_B("[name] smashes through the wall!"))
						playsound(src, 'sound/weapons/melee/smash.ogg', 50, 1)
					do_melee_cooldown()
					break
	return

/obj/mecha/combat/proc/do_melee_cooldown()
	melee_can_hit = FALSE
	if(do_after(occupant, melee_cooldown, progress = FALSE))
		melee_can_hit = TRUE

/*
/obj/mecha/combat/proc/mega_shake(target)
	if(!isobj(target) && !ismob(target)) return
	if(ismob(target))
		var/mob/M = target
		M.make_dizzy(3)
		M.adjustBruteLoss(1)
		M.updatehealth()
		for (var/mob/V in viewers(src))
			V.show_message("[name] shakes [M] like a rag doll.")
	return
*/

/*
	if(energy>0 && can_move)
		if(step(src,direction))
			can_move = 0
			spawn(step_in) can_move = 1
			if(overload)
				energy = energy-2
				health--
			else
				energy--
			return 1

	return 0
*/
/obj/mecha/combat/go_out()
	if(isnotnull(occupant?.client))
		occupant.client.view = world.view
		zoom_mode = FALSE
		CLOSE_BROWSER(occupant, "window=machine_spirit")
	. = ..()

/obj/mecha/combat/relaymove(mob/user, direction)
	if(zoom_mode)
		if(COOLDOWN_FINISHED(src, message_cooldown))
			occupant_message(SPAN_WARNING("Unable to move while in zoom mode."))
			COOLDOWN_START(src, message_cooldown, MECHA_MESSAGE_COOLDOWN)
		return FALSE
	if(defence_mode)
		if(COOLDOWN_FINISHED(src, message_cooldown))
			occupant_message(SPAN_WARNING("Unable to move while in defence mode."))
			COOLDOWN_START(src, message_cooldown, MECHA_MESSAGE_COOLDOWN)
		return FALSE
	return ..()

/obj/mecha/combat/proc/toggle_zoom_mode()
	if(isnull(occupant?.client))
		return

	zoom_mode = !zoom_mode
	balloon_alert(occupant, "[zoom_mode ? "en" : "dis"]abled zoom mode")
	log_message("Toggled zoom mode.")
	if(zoom_mode)
		occupant.client.view = 12
		SOUND_TO(occupant, sound(zoom_sound, volume = zoom_sound_volume))
	else
		occupant.client.view = world.view//world.view - default mob view size
	update_actions()

/obj/mecha/combat/proc/toggle_defence_mode()
	defence_mode = !defence_mode
	if(defence_mode)
		deflect_chance = defence_mode_deflect
	else
		deflect_chance = initial(deflect_chance)
	balloon_alert(occupant, "[defence_mode ? "en" : "dis"]abled defence mode")
	log_message("Toggled defence mode.")
	update_actions()

/datum/action/mecha/zoom
	name = "Toggle Zoom Mode"
	toggle_icon_state = "zoom"

/datum/action/mecha/zoom/is_active()
	var/obj/mecha/combat/mech = target
	return mech.zoom_mode

/datum/action/mecha/zoom/trigger()
	. = ..()
	if(!.)
		return
	var/obj/mecha/combat/mech = target
	mech.toggle_zoom_mode()

/datum/action/mecha/defence_mode
	name = "Toggle Defence Mode"
	toggle_icon_state = "defence_mode"

/datum/action/mecha/defence_mode/is_active()
	var/obj/mecha/combat/mech = target
	return mech.defence_mode

/datum/action/mecha/defence_mode/trigger()
	. = ..()
	if(!.)
		return
	var/obj/mecha/combat/mech = target
	mech.toggle_defence_mode()
