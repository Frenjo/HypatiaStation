/*
 * Rapid Construction Device
 *
 * What it can build, along with the costs and timings, is in code/modules/rcd/rcd_modes.dm.
 */
/obj/item/rcd
	name = "rapid-construction-device (RCD)"
	desc = "A device used to rapidly build walls/floor."
	icon = 'icons/obj/items.dmi'
	icon_state = "rcd"
	opacity = FALSE
	density = FALSE
	anchored = FALSE
	obj_flags = OBJ_FLAG_CONDUCT
	force = 10.0
	throwforce = 10.0
	throw_speed = 1
	throw_range = 5
	matter_amounts = /datum/design/autolathe/rcd::materials
	origin_tech = alist(/decl/tech/materials = 2, /decl/tech/engineering = 4)

	var/datum/effect/system/spark_spread/spark_system
	var/matter = 0
	var/max_matter = 30

	// The typepaths of the modes that this can be set to, in menu order. It starts on the first one.
	var/list/modes = list(
		/decl/rcd_mode/floors_and_walls,
		/decl/rcd_mode/airlock,
		/decl/rcd_mode/deconstruct
	)
	var/decl/rcd_mode/mode

	var/can_deconstruct_reinforced = FALSE // Whether this can take down reinforced walls.
	var/disabled = FALSE // Set by malfunctioning AIs. This doesn't stop cyborgs.

/obj/item/rcd/New()
	mode = GET_DECL_INSTANCE(modes[1])
	spark_system = new /datum/effect/system/spark_spread()
	spark_system.set_up(5, 0, src)
	spark_system.attach(src)
	. = ..()
	update_matter_desc()

/obj/item/rcd/Destroy()
	QDEL_NULL(spark_system)
	return ..()

/obj/item/rcd/attack_by(obj/item/I, mob/user)
	if(istype(I, /obj/item/rcd_ammo))
		if((matter + 10) > max_matter)
			to_chat(user, SPAN_WARNING("The RCD can't hold any more matter-units."))
			return TRUE
		user.drop_item()
		qdel(I)
		matter += 10
		playsound(src, 'sound/machines/click.ogg', 50, 1)
		to_chat(user, SPAN_INFO("The RCD now holds [matter]/[max_matter] matter-units."))
		update_matter_desc()
		return TRUE
	return ..()

/obj/item/rcd/attack_self(mob/user)
	choose_mode(user)

// Lets the user pick a mode from a radial menu around themselves.
/obj/item/rcd/proc/choose_mode(mob/user)
	set waitfor = FALSE

	var/list/modes_by_name = list()
	var/list/choices = list()
	for(var/mode_type in modes)
		var/decl/rcd_mode/choice = GET_DECL_INSTANCE(mode_type)
		modes_by_name[choice.name] = choice
		choices[choice.name] = image(icon = 'icons/hud/radial.dmi', icon_state = choice.menu_icon_state)

	var/chosen_name = show_radial_menu(user, user, choices, held_item = src)
	if(isnull(chosen_name))
		return
	set_mode(modes_by_name[chosen_name], user)

/obj/item/rcd/proc/set_mode(decl/rcd_mode/new_mode, mob/user)
	mode = new_mode
	playsound(src, 'sound/effects/pop.ogg', 50, 0)
	to_chat(user, SPAN_NOTICE("Changed mode to '[mode.name]'"))
	if(prob(20))
		spark_system.start()

/obj/item/rcd/afterattack(atom/A, mob/user, proximity)
	if(!proximity)
		return
	if(disabled && !isrobot(user))
		return
	if(istype(A, /turf/space/transit))
		return

	var/decl/rcd_job/job = mode.get_job(A, src)
	if(isnull(job))
		return
	if(job.is_blocked(A))
		to_chat(user, SPAN_WARNING("There's something in the way."))
		return
	if(!has_matter(job.cost, user))
		warn_no_matter(user, job.cost)
		return

	to_chat(user, job.message)
	if(job.delay)
		playsound(src, 'sound/machines/click.ogg', 50, 1)
		if(!do_after(user, user.start_work(job.delay)))
			return
		if(disabled && !isrobot(user))
			return
		if(!job.can_finish(A, src))
			to_chat(user, SPAN_WARNING("\The [src] can't finish, as something has changed there."))
			return
	if(!use_matter(job.cost, user))
		warn_no_matter(user, job.cost)
		return
	playsound(src, 'sound/items/Deconstruct.ogg', 50, 1)
	job.finish(A, user)

/obj/item/rcd/proc/update_matter_desc()
	desc = "An RCD. It currently holds [matter]/[max_matter] matter-units."

/obj/item/rcd/proc/warn_no_matter(mob/user, amount)
	to_chat(user, SPAN_WARNING("\The [src] doesn't have enough matter."))

// Negative amounts give matter back, which we need to have room for.
/obj/item/rcd/proc/has_matter(amount, mob/user)
	return matter >= amount && matter - amount <= max_matter

// Returns TRUE if there was enough matter to use.
/obj/item/rcd/proc/use_matter(amount, mob/user)
	if(!has_matter(amount, user))
		return FALSE
	matter -= amount
	update_matter_desc()
	return TRUE

/*
 * Cyborg RCD
 *
 * This uses the cyborg's power instead of matter.
 */
/obj/item/rcd/robot
	can_deconstruct_reinforced = TRUE

/obj/item/rcd/robot/update_matter_desc()
	return

/obj/item/rcd/robot/warn_no_matter(mob/user, amount)
	to_chat(user, SPAN_WARNING("You don't have enough power to use \the [src]."))

/obj/item/rcd/robot/has_matter(amount, mob/user)
	if(!isrobot(user))
		return FALSE
	var/mob/living/silicon/robot/robby = user
	return robby.cell?.charge >= (amount * 30)

/obj/item/rcd/robot/use_matter(amount, mob/user)
	if(!isrobot(user))
		return FALSE
	var/mob/living/silicon/robot/robby = user
	return robby.cell?.use(amount * 30)

/*
 * Compressed Matter Cartridge
 */
/obj/item/rcd_ammo
	name = "compressed matter cartridge"
	desc = "Highly compressed matter for the RCD."
	icon = 'icons/obj/weapons/ammo.dmi'
	icon_state = "rcd"
	item_state = "rcdammo"
	opacity = FALSE
	density = FALSE
	anchored = FALSE
	matter_amounts = /datum/design/autolathe/compressed_matter::materials
	origin_tech = /datum/design/autolathe/compressed_matter::req_tech