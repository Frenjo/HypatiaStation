/obj
	animate_movement = SLIDE_STEPS

	// Stores object-specific bitflag values.
	// Overridden on subtypes or manipulated with *_OBJ_FLAGS(OBJECT, FLAGS) macros.
	var/obj_flags

	//var/datum/module/mod		//not used

	// Associative list of the materials this object recycles into. list(/decl/material/* = 500) etc.
	var/alist/matter_amounts

	var/storage_type // The type of storage datum to create, if this can hold items.
	var/datum/storage/storage

	var/reliability = 100	//Used by SOME devices to determine how reliable they are.
	var/crit_fail = FALSE
	var/throwforce = 1
	var/list/attack_verb //Used in attack() to say how something was attacked "[x] has been [z.attack_verb] by [y] with [z]"
	var/sharp = 0	// whether this object cuts
	var/edge = 0	// whether this object is more likely to dismember

	var/damtype = "brute"
	var/force = 0

/obj/New()
	. = ..()
	if(isnotnull(storage_type))
		storage = new storage_type(src)
		create_starting_items()

// Creates whatever this should have inside of it when it's made. This is only called for things which have storage.
/obj/proc/create_starting_items()
	return

/obj/Destroy()
	STOP_PROCESSING(PCobj, src)
	if(isnotnull(storage))
		QDEL_NULL(storage)
	return ..()

// Returns everything that would be found by searching this, not including itself.
/obj/proc/return_inv()
	RETURN_TYPE(/list)

	return isnotnull(storage) ? storage.return_inv() : list()

/obj/attack_hand(mob/user)
	if(storage?.handle_attack_hand(user))
		return
	return ..()

/obj/attack_by(obj/item/I, mob/user)
	if(..())
		return TRUE
	return isnotnull(storage) ? storage.handle_attack_by(I, user) : FALSE

/obj/MouseDrop(atom/over)
	if(isnotnull(storage) && !storage.handle_mouse_drop(usr, over))
		return
	return ..()

// Moves the sprite this far in a direction, so that it looks like it's mounted on the wall there.
// Things which face away from their wall need a negative distance.
/obj/proc/offset_to_wall(direction, distance)
	pixel_x = (direction & (NORTH | SOUTH)) ? 0 : (direction == EAST ? distance : -distance)
	pixel_y = (direction & (NORTH | SOUTH)) ? (direction == NORTH ? distance : -distance) : 0

/obj/emp_act(severity)
	storage?.handle_emp_act(severity)
	return ..()

/obj/assume_air(datum/gas_mixture/giver)
	return isnotnull(loc) ? loc.assume_air(giver) : null

/obj/remove_air(amount)
	return isnotnull(loc) ? loc.remove_air(amount) : null

/obj/return_air()
	return isnotnull(loc) ? loc.return_air() : null

/obj/get_examine_text(mob/user)
	. = ..()
	if(isnotnull(matter_amounts))
		var/list/material_names = list()
		for_no_type_check(var/decl/material/material_type, matter_amounts)
			material_names += "<em>[lowertext(material_type::name)]</em>"
		. += SPAN_INFO("It is made from [english_list(material_names)].")

/*
 * destroy_by_explosion()
 *
 * The usual result of an explosion, for things which don't do anything special.
 * Devastating ones always destroy this, heavy ones do so half of the time and light ones have the provided chance to.
 */
/obj/proc/destroy_by_explosion(severity, light_chance = 0)
	switch(severity)
		if(EX_ACT_DEVASTATING)
			qdel(src)
		if(EX_ACT_HEAVY)
			if(prob(50))
				qdel(src)
		if(EX_ACT_LIGHT)
			if(prob(light_chance))
				qdel(src)

/obj/proc/process()
	return PROCESS_KILL

/obj/proc/handle_internal_lifeform(mob/lifeform_inside_me, breath_request)
	//Return: (NONSTANDARD)
	//		null if object handles breathing logic for lifeform
	//		datum/air_group to tell lifeform to process using that breath return
	//DEFAULT: Take air from turf to give to have mob process
	return (breath_request > 0) ? remove_air(breath_request) : null

/atom/movable/proc/updateUsrDialog()
	if(in_use)
		var/is_in_use = FALSE
		var/list/nearby = viewers(1, src)
		for(var/mob/M in nearby)
			if(isnotnull(M.client) && M.machine == src)
				is_in_use = TRUE
				attack_hand(M)
		if(isAI(usr) || isrobot(usr))
			if(!(usr in nearby))
				if(isnotnull(usr.client) && usr.machine == src) // && M.machine == src is omitted because if we triggered this by using the dialog, it doesn't matter if our machine changed in between triggering it and this - the dialog is probably still supposed to refresh.
					is_in_use = TRUE
					attack_ai(usr)

		// check for TK users
		if(ishuman(usr))
			if(istype(usr.l_hand, /obj/item/tk_grab) || istype(usr.r_hand, /obj/item/tk_grab))
				if(!(usr in nearby))
					if(isnotnull(usr.client) && usr.machine == src)
						is_in_use = TRUE
						attack_hand(usr)
		in_use = is_in_use

/atom/movable/proc/updateDialog()
	// Check that people are actually using the machine. If not, don't update anymore.
	if(in_use)
		var/list/nearby = viewers(1, src)
		var/is_in_use = FALSE
		for(var/mob/M in nearby)
			if(isnotnull(M.client) && M.machine == src)
				is_in_use = TRUE
				interact(M)
		var/ai_in_use = AutoUpdateAI(src)

		if(!ai_in_use && !is_in_use)
			in_use = FALSE

/atom/movable/proc/interact(mob/user)
	return

/obj/proc/update_icon()
	return

/mob/proc/unset_machine()
	machine = null

/mob/proc/set_machine(atom/movable/O)
	if(isnotnull(machine))
		unset_machine()
	machine = O
	if(istype(O))
		O.in_use = TRUE

/obj/item/proc/updateSelfDialog()
	var/mob/M = loc
	if(istype(M) && isnotnull(M.client) && M.machine == src)
		attack_self(M)

/obj/proc/alter_health()
	return 1

/obj/proc/hide(h)
	return

// Called by the renameable component when our label changes. The label is null if it was removed.
/obj/proc/on_labelled(label)
	return

/obj/proc/hear_talk(mob/speaker, message, verbage, decl/language/speaking, alt_name, italics)
/*
	var/mob/mo = locate(/mob) in src
	if(mo)
		var/rendered = "<span class='game say'><span class='name'>[speaker.name]: </span> <span class='message'>[message]</span></span>"
		mo.show_message(rendered, 2)
		*/
	for_no_type_check(var/datum/component/component, datum_components)
		component.on_hear_talk(speaker, message, speaking)
	storage?.handle_hear_talk(speaker, message, verbage, speaking, alt_name, italics)