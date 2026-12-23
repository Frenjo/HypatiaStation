/obj/item/ammo_casing
	name = "bullet casing"
	desc = "A bullet casing."
	icon = 'icons/obj/weapons/ammo.dmi'
	icon_state = "s-casing"

	w_class = WEIGHT_CLASS_TINY
	obj_flags = OBJ_FLAG_CONDUCT
	slot_flags = SLOT_BELT

	throwforce = 1

	var/caliber = ""								// Which kind of guns it can be loaded into
	var/projectile_type = null						// The bullet type to create when New() is called
	var/obj/projectile/loaded_bullet = null 	// The loaded bullet

/obj/item/ammo_casing/New()
	. = ..()
	if(isnotnull(projectile_type))
		loaded_bullet = new projectile_type(src)
	pixel_x = rand(-10.0, 10)
	pixel_y = rand(-10.0, 10)
	dir = pick(GLOBL.cardinal)

/obj/item/ammo_casing/get_examine_text(mob/user)
	. = ..()
	if(can_inscribe())
		. += SPAN_INFO("The bullet can be inscribed with a screwdriver.")

// Called when our bullet has been fired.
/obj/item/ammo_casing/proc/spend()
	loaded_bullet = null
	desc += " This one is spent."

/obj/item/ammo_casing/proc/can_inscribe()
	return isnotnull(loaded_bullet) && initial(loaded_bullet.name) == "bullet"

/obj/item/ammo_casing/attack_tool(obj/item/tool, mob/user)
	if(isscrewdriver(tool))
		if(isnull(loaded_bullet))
			to_chat(user, SPAN_WARNING("There is no bullet in the casing to inscribe anything into."))
			return TRUE
		if(!can_inscribe())
			to_chat(user, SPAN_WARNING("You can only inscribe a metal bullet.")) //because inscribing beanbags is silly
			return TRUE

		var/tmp_label = ""
		var/label_text = sanitize(input(user, "Inscribe some text into \the [initial(loaded_bullet.name)]", "Inscription", tmp_label))
		if(length(label_text) > 20)
			to_chat(user, SPAN_WARNING("The inscription can be at most 20 characters long."))
			return TRUE
		if(isnull(loaded_bullet)) // Somebody could have fired it in the meantime.
			return TRUE

		var/decl/tool/screwdriver/screwdriver = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(label_text == "")
			if(screwdriver.do_job(tool, user, src, message = SPAN_INFO("You scratch the inscription off of \the [initial(loaded_bullet.name)].")))
				loaded_bullet.name = initial(loaded_bullet.name)
		else if(screwdriver.do_job(tool, user, src, message = SPAN_INFO("You inscribe \"[label_text]\" into \the [initial(loaded_bullet.name)].")))
			loaded_bullet.name = "[initial(loaded_bullet.name)] \"[label_text]\""
		return TRUE

	return ..()

//Boxes of ammo
/obj/item/ammo_magazine
	name = "ammo box"
	desc = "A box of ammunition."
	icon = 'icons/obj/weapons/ammo.dmi'
	icon_state = "357"
	item_state = "syringe_kit"

	obj_flags = OBJ_FLAG_CONDUCT
	slot_flags = SLOT_BELT
	matter_amounts = alist(/decl/material/steel = 50000)

	throwforce = 2
	w_class = WEIGHT_CLASS_TINY
	throw_speed = 4
	throw_range = 10

	var/list/stored_ammo = list()
	var/ammo_type = /obj/item/ammo_casing
	var/max_ammo = 7
	var/multiple_sprites = FALSE

/obj/item/ammo_magazine/New()
	. = ..()
	for(var/i in 1 to max_ammo)
		stored_ammo.Add(new ammo_type(src))
	update_icon()

/obj/item/ammo_magazine/update_icon()
	if(multiple_sprites)
		icon_state = "[initial(icon_state)]-[length(stored_ammo)]"

/obj/item/ammo_magazine/get_examine_text()
	. = ..()
	. += SPAN_INFO("There are [length(stored_ammo)] shell\s left!")