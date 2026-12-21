/obj/mecha/attack_hand(mob/user)
	log_message("Attack by hand/paw. Attacker - [user].", 1)

	if(isliving(user))
		var/mob/living/L = user
		var/did_shock = FALSE
		for(var/obj/item/mecha_equipment/melee_defence_shocker/shocker in equipment)
			if(shocker.attack_react(L))
				did_shock = TRUE
				break
		if(did_shock)
			return

	var/deflection_chance = deflect_chance
	var/damage_coefficient = 1
	for(var/obj/item/mecha_equipment/melee_armour_booster/booster in equipment)
		if(booster.attack_react(user))
			deflection_chance *= booster.deflect_coeff
			damage_coefficient *= booster.damage_coeff
			break

	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		if(H.species.can_shred(user))
			if(!prob(deflection_chance))
				take_damage(round(15 * damage_coefficient))
				check_for_internal_damage(list(MECHA_INT_TEMP_CONTROL, MECHA_INT_TANK_BREACH, MECHA_INT_CONTROL_LOST))
				playsound(src, 'sound/weapons/melee/slash.ogg', 50, 1, -1)
				user.visible_message(
					SPAN_WARNING("\The [user] slashes at \the [src]'s armour!"),
					SPAN_WARNING("You slash at the armoured suit!")
				)
			else
				log_append_to_last("Armour saved.")
				playsound(src, 'sound/weapons/melee/slash.ogg', 50, 1, -1)
				user.visible_message(
					SPAN_INFO("\The [user] rebounds off of \the [src]'s armour!"),
					SPAN_ALIUM("Your claws have no effect on \the [src]!")
				)
				occupant_message(SPAN_INFO("\The [user]'s claws are stopped by the armour."))
		else
			user.visible_message(
				SPAN_DANGER("[user] hits \the [src]. Nothing happens."),
				SPAN_DANGER("You hit \the [src] with no visible effect.")
			)
			log_append_to_last("Armour saved.")
		return
	else if((MUTATION_HULK in user.mutations) && !prob(deflection_chance))
		take_damage(round(15 * damage_coefficient))
		check_for_internal_damage(list(MECHA_INT_TEMP_CONTROL, MECHA_INT_TANK_BREACH, MECHA_INT_CONTROL_LOST))
		user.visible_message(
			SPAN_DANGER("[user] hits \the [src], doing some damage."),
			SPAN_DANGER("You hit \the [src] with all your might. The metal creaks and bends."),
			SPAN_WARNING("You hear metal creaking and bending.")
		)
	else
		user.visible_message(
			SPAN_DANGER("[user] hits \the [src]. Nothing happens."),
			SPAN_DANGER("You hit \the [src] with no visible effect.")
		)
		log_append_to_last("Armour saved.")

/obj/mecha/attack_animal(mob/living/simple/user)
	log_message("Attack by simple animal. Attacker - [user].", 1)

	if(user.melee_damage_upper == 0)
		user.custom_emote(EMOTE_VISIBLE, "[user.friendly] [src].")
		return

	var/deflection_chance = deflect_chance
	var/damage_coefficient = 1
	for(var/obj/item/mecha_equipment/melee_armour_booster/booster in equipment)
		if(booster.attack_react(user))
			deflection_chance *= booster.deflect_coeff
			damage_coefficient *= booster.damage_coeff
			break

	if(!prob(deflection_chance))
		var/damage = rand(user.melee_damage_lower, user.melee_damage_upper)
		take_damage(round(damage * damage_coefficient))
		check_for_internal_damage(list(MECHA_INT_TEMP_CONTROL, MECHA_INT_TANK_BREACH, MECHA_INT_CONTROL_LOST))
		visible_message("\red <B>[user]</B> [user.attacktext] [src]!")
		user.attack_log += "\[[time_stamp()]\] <font color='red'>attacked [name]</font>"
	else
		log_append_to_last("Armour saved.")
		playsound(src, 'sound/weapons/melee/slash.ogg', 50, 1, -1)
		user.visible_message(
			SPAN_WARNING("\The [user] rebounds off of \the [src]'s armour!"),
			SPAN_WARNING("You rebound off of \the [src]'s armour!")
		)
		occupant_message(SPAN_INFO("The [user]'s attack is stopped by the armour."))
		user.attack_log += "\[[time_stamp()]\] <font color='red'>attacked [name]</font>"

//////////////////////
////// AttackBy //////
//////////////////////
/obj/mecha/attack_ninja(obj/item/clothing/gloves/ninja/gloves, mob/living/carbon/human/ninja, obj/item/clothing/suit/space/ninja/suit)
	occupant_message(SPAN_WARNING("Warning: Unauthorized access through sub-route 4, block H, detected."))
	gloves.drain_power(src, ninja, suit)
	return TRUE

/obj/mecha/drain_ninja_charge(amount)
	. = min(amount, get_charge())
	if(!use_power(.))
		return 0

/obj/mecha/attack_tool(obj/item/tool, mob/user)
	if(isliving(user)) // This needs to be moved to a future pre_attack() proc.
		var/mob/living/L = user
		var/did_shock = FALSE
		for(var/obj/item/mecha_equipment/melee_defence_shocker/shocker in equipment)
			if(shocker.attack_react(L))
				did_shock = TRUE
				break
		if(did_shock)
			return TRUE

	if(iswrench(tool))
		if(state == 1 || state == 2)
			var/decl/tool/wrench/wrench = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
			if(wrench.do_job(tool, user, src, message = SPAN_NOTICE("You [state == 1 ? "undo" : "tighten"] the securing bolts on \the [src].")))
				state = 3 - state
		return TRUE

	if(iscrowbar(tool))
		if(state == 2 || state == 3)
			var/decl/tool/crowbar/crowbar = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
			if(crowbar.do_job(tool, user, src, message = SPAN_NOTICE("You [state == 2 ? "open" : "close"] the hatch to \the [src]'s power unit.")))
				state = 5 - state
		return TRUE

	if(iscable(tool))
		if(state == 3 && internal_damage & MECHA_INT_SHORT_CIRCUIT)
			var/decl/tool/cable_coil/cable = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
			if(cable.do_job(tool, user, src, message = SPAN_NOTICE("You replace \the [src]'s fused wires."), amount = 2) && cable.use_up(tool, 2))
				clear_internal_damage(MECHA_INT_SHORT_CIRCUIT)
		return TRUE

	if(isscrewdriver(tool))
		var/decl/tool/screwdriver/screwdriver = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(internal_damage & MECHA_INT_TEMP_CONTROL)
			if(screwdriver.do_job(tool, user, src, message = SPAN_NOTICE("You repair \the [src]'s damaged temperature controller.")))
				clear_internal_damage(MECHA_INT_TEMP_CONTROL)
		else if(isnotnull(cell))
			if(state == 3)
				if(screwdriver.do_job(tool, user, src, message = SPAN_NOTICE("You unscrew and pry out \the [src]'s power cell.")))
					cell.forceMove(loc)
					cell = null
					state = 4
					log_message("Powercell removed")
			else if(state == 4)
				if(screwdriver.do_job(tool, user, src, message = SPAN_NOTICE("You screw \the [src]'s power cell into place.")))
					state = 3
		return TRUE

	if(iswelder(tool) && user.a_intent != INTENT_HARM)
		var/decl/tool/welder/welder = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(internal_damage & MECHA_INT_TANK_BREACH)
			if(welder.do_job(tool, user, src, message = SPAN_NOTICE("You repair \the [src]'s damaged gas tank.")))
				clear_internal_damage(MECHA_INT_TANK_BREACH)
		else if(health < initial(health))
			if(welder.do_job(tool, user, src, message = SPAN_NOTICE("You repair some damage on \the [src].")))
				health += min(10, initial(health) - health)
		else
			to_chat(user, SPAN_NOTICE("\The [src] is at full integrity."))
		return TRUE

	return ..()

/obj/mecha/attack_by(obj/item/I, mob/user)
	if(istype(I, /obj/item/mmi)) // This should also cover /obj/item/mmi/posibrain.
		var/obj/item/mmi/brain = I
		if(mmi_move_inside(brain, user))
			to_chat(user, SPAN_INFO("[src]-MMI interface initialised sucessfully."))
		else
			to_chat(user, SPAN_WARNING("[src]-MMI interface initialisation failed."))
		return TRUE

	if(istype(I, /obj/item/card/id) || istype(I, /obj/item/pda))
		if(add_req_access || maint_access)
			if(internals_access_allowed(user))
				var/obj/item/card/id/id_card
				if(istype(I, /obj/item/card/id))
					id_card = I
				else
					var/obj/item/pda/pda = I
					id_card = pda.id
				output_maintenance_dialog(id_card, user)
				return TRUE
			else
				to_chat(user, SPAN_WARNING("Invalid ID: Access denied."))
		else
			to_chat(user, SPAN_WARNING("Maintenance protocols disabled by operator."))
		return TRUE

	if(istype(I, /obj/item/cell))
		if(state == 4)
			if(isnull(cell))
				to_chat(user, SPAN_NOTICE("You install \the [I] into \the [src]."))
				user.drop_item()
				I.forceMove(src)
				cell = I
				log_message("Powercell installed")
			else
				to_chat(user, SPAN_WARNING("There's already a power cell installed in \the [src]."))
		return TRUE

	if(istype(I, /obj/item/mecha_equipment))
		var/obj/item/mecha_equipment/E = I
		if(E.can_attach(src))
			user.drop_item()
			E.attach(src)
			user.visible_message(
				SPAN_INFO("[user] attaches \the [I] to \the [src]."),
				SPAN_INFO("You attach \the [I] to \the [src]."),
				SPAN_INFO("You hear a clunk.")
			)
		else
			to_chat(user, SPAN_WARNING("You were unable to attach \the [I] to \the [src]."))
		return TRUE

	if(istype(I, /obj/item/mecha_part/tracking))
		user.drop_from_inventory(I)
		I.forceMove(src)
		user.visible_message(
			SPAN_INFO("[user] attaches \the [I] to \the [src]."),
			SPAN_INFO("You attach \the [I] to \the [src]."),
			SPAN_INFO("You hear a click.")
		)
		return TRUE

	return ..()

// This shows its own messages, so it only calls the parent for items which can't hit things.
/obj/mecha/attack_weapon(obj/item/W, mob/user)
	if(HAS_ITEM_FLAGS(W, ITEM_FLAG_NO_BLUDGEON))
		return ..()

	take_hit(W, W.force, W.damtype, user)
	return TRUE

/obj/mecha/attack_mecha(obj/mecha/mecha, mob/user)
	take_hit(mecha, mecha.force, mecha.damtype, user)

// Takes damage from being hit with something, unless the armour deflects it.
/obj/mecha/proc/take_hit(obj/weapon, force, damage_type, mob/user)
	log_message("Attacked by [weapon]. Attacker - [user]")
	var/deflection_chance = deflect_chance
	var/damage_coefficient = 1
	for(var/obj/item/mecha_equipment/melee_armour_booster/booster in equipment)
		if(booster.attack_react(user))
			deflection_chance *= booster.deflect_coeff
			damage_coefficient *= booster.damage_coeff
			break

	if(prob(deflection_chance))
		user.visible_message(
			SPAN_WARNING("\The [weapon] bounces off of \the [src]'s armour."),
			SPAN_WARNING("\The [weapon] bounces off of \the [src].")
		)
		log_append_to_last("Armour saved.")
		return

	if(!ismecha(weapon)) // Exosuits show their own message.
		user.visible_message(
			SPAN_DANGER("[user] hits \the [src] with \the [weapon]."),
			SPAN_DANGER("You hit \the [src] with \the [weapon].")
		)
	take_damage(round(force * damage_coefficient), damage_type)
	check_for_internal_damage(list(MECHA_INT_TEMP_CONTROL, MECHA_INT_TANK_BREACH, MECHA_INT_CONTROL_LOST))

/*
/obj/mecha/attack_ai(var/mob/living/silicon/ai/user)
	if(!isAI(user))
		return
	var/output = {"<b>Assume direct control over [src]?</b>
						<a href='byond://?src=\ref[src];ai_take_control=\ref[user];duration=3000'>Yes</a><br>
						"}
	SHOW_BROWSER(user, output, "window=mecha_attack_ai")
*/