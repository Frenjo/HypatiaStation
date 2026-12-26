/obj/item/gun/projectile
	desc = "A classic revolver. Uses 357 ammo"
	name = "revolver"
	icon_state = "revolver"

	matter_amounts = alist(/decl/material/steel = 1000)
	origin_tech = alist(/decl/tech/materials = 2, /decl/tech/combat = 2)

	recoil = TRUE

	var/ammo_type = /obj/item/ammo_casing/a357
	var/calibre = "357"
	var/max_shells = 7
	var/load_method = SPEEDLOADER // SPEEDLOADER, FROM_BOX or MAGAZINE.
	var/mag_type = null

	var/list/loaded = list()
	var/obj/item/ammo_magazine/empty_mag = null

/obj/item/gun/projectile/New()
	. = ..()
	for(var/i in 1 to max_shells)
		loaded.Add(new ammo_type(src))
	if(load_method == MAGAZINE && isnotnull(mag_type))
		empty_mag = new mag_type(src)
	update_icon()

/obj/item/gun/projectile/load_into_chamber()
	if(isnotnull(in_chamber))
		return TRUE //{R}

	if(!length(loaded))
		return FALSE

	var/obj/item/ammo_casing/case = loaded[1] //load next casing.
	if(isnull(case) || !istype(case))
		return FALSE
	if(isnotnull(case.loaded_bullet))
		in_chamber = case.loaded_bullet //Load projectile into chamber.
		case.loaded_bullet.forceMove(src) //Set projectile loc to gun.
		return TRUE
	return FALSE

/obj/item/gun/projectile/use_up_casing()
	if(!length(loaded))
		return
	var/obj/item/ammo_casing/case = loaded[1]
	if(!istype(case))
		return
	loaded.Remove(case)
	case.spend()
	case.forceMove(GET_TURF(src)) // Ejects the casing onto the ground.

// Puts a bullet that's been chambered but not fired back in its casing, for when we're unloaded.
/obj/item/gun/projectile/proc/empty_chamber()
	if(isnull(in_chamber))
		return
	for(var/obj/item/ammo_casing/case in loaded)
		if(case.loaded_bullet == in_chamber)
			in_chamber.forceMove(case)
			break
	in_chamber = null

/obj/item/gun/projectile/AltClick(mob/user)
	if(length(fire_modes) < 2 || loc != user || user.incapacitated())
		return ..()
	next_fire_mode(user)

/obj/item/gun/projectile/attack_by(obj/item/I, mob/user)
	var/num_loaded = 0
	if(istype(I, /obj/item/ammo_magazine))
		if(load_method == MAGAZINE && length(loaded))
			return TRUE
		var/obj/item/ammo_magazine/mag = I
		if(!length(mag.stored_ammo))
			to_chat(user, SPAN_WARNING("The magazine is empty!"))
			return TRUE

		for_no_type_check(var/obj/item/ammo_casing/case, mag.stored_ammo)
			if(length(loaded) >= max_shells)
				break
			if(case.caliber == calibre && length(loaded) < max_shells)
				case.forceMove(src)
				mag.stored_ammo.Remove(case)
				loaded.Add(case)
				num_loaded++

		if(load_method == MAGAZINE)
			user.drop_from_inventory(mag, src)
			empty_mag = mag

	else if(istype(I, /obj/item/ammo_casing) && load_method == SPEEDLOADER)
		var/obj/item/ammo_casing/case = I
		if(case.caliber == calibre && length(loaded) < max_shells)
			user.drop_item()
			case.forceMove(src)
			loaded.Add(case)
			num_loaded++

	if(num_loaded)
		to_chat(user, SPAN_INFO("You load [num_loaded] shell\s into the gun!"))
		I.update_icon()
		update_icon()
		return TRUE

	return ..()

/obj/item/gun/projectile/attack_self(mob/user)
	if(aim_targets)
		return ..()
	if(!length(loaded))
		to_chat(user, SPAN_WARNING("There is nothing loaded in \the [src]!"))
		return

	empty_chamber()
	if(load_method == SPEEDLOADER)
		var/obj/item/ammo_casing/case = loaded[1]
		loaded.Remove(case)
		case.forceMove(GET_TURF(src)) // Ejects the casing onto the ground.
		to_chat(user, SPAN_INFO("You unload a shell from \the [src]!"))

	else if(load_method == MAGAZINE)
		var/obj/item/ammo_magazine/mag = empty_mag
		for(var/obj/item/ammo_casing/case in loaded)
			mag.stored_ammo.Add(case)
			loaded.Remove(case)
		mag.forceMove(GET_TURF(src))
		empty_mag = null
		update_icon()
		mag.update_icon()
		to_chat(user, SPAN_INFO("You unload the magazine from \the [src]!"))

// Drops our magazine onto the ground if we've run out of ammo. Returns TRUE if there was one to drop.
/obj/item/gun/projectile/proc/drop_empty_mag()
	if(length(loaded) || isnull(empty_mag))
		return FALSE
	empty_mag.forceMove(GET_TURF(src))
	empty_mag = null
	return TRUE

/obj/item/gun/projectile/get_examine_text()
	. = ..()
	if(length(fire_modes) > 1)
		. += SPAN_INFO("Its firing mode is set to <em>[fire_mode.name]</em>.")
	. += SPAN_INFO("It has <em>[getAmmo()]</em> round\s remaining.")
	/*
	if(in_chamber && !length(loaded))
		. += "However, it has a round chambered."
	else if(in_chamber && length(loaded))
		. += "It also has a round chambered."
	*/

/obj/item/gun/projectile/proc/getAmmo()
	var/bullets = 0
	for(var/obj/item/ammo_casing/AC in loaded)
		if(istype(AC))
			bullets += 1
	return bullets