/obj/item/gun/projectile/shotgun/pump
	name = "shotgun"
	desc = "Useful for sweeping alleys."
	icon_state = "shotgun"
	item_state = "shotgun"

	w_class = WEIGHT_CLASS_BULKY
	obj_flags = OBJ_FLAG_CONDUCT
	slot_flags = SLOT_BACK
	origin_tech = alist(/decl/tech/materials = 2, /decl/tech/combat = 4)

	force = 10

	ammo_type = /obj/item/ammo_casing/shotgun/beanbag
	calibre = "shotgun"
	max_shells = 4

	var/recentpump = FALSE // to prevent spammage
	var/pumped = 0
	var/obj/item/ammo_casing/current_shell = null

/obj/item/gun/projectile/shotgun/pump/isHandgun()
	return FALSE

/obj/item/gun/projectile/shotgun/pump/load_into_chamber()
	if(isnotnull(in_chamber))
		return TRUE
	return FALSE

// The shell stays in the chamber until we're pumped again.
/obj/item/gun/projectile/shotgun/pump/use_up_casing()
	current_shell?.spend()

/obj/item/gun/projectile/shotgun/pump/attack_self(mob/living/user)
	if(recentpump)
		return

	pump(user)
	recentpump = TRUE
	spawn(10)
		recentpump = FALSE

/obj/item/gun/projectile/shotgun/pump/proc/pump(mob/M)
	playsound(M, 'sound/weapons/gun/shotgunpump.ogg', 60, 1)
	pumped = 0
	if(isnotnull(current_shell)) // We have a shell in the chamber
		current_shell.forceMove(GET_TURF(src)) // Eject casing
		current_shell = null
		if(in_chamber)
			in_chamber = null
	if(!length(loaded))
		return FALSE

	var/obj/item/ammo_casing/AC = loaded[1] //load next casing.
	loaded.Remove(AC) //Remove casing from loaded list.
	current_shell = AC
	if(isnotnull(AC.loaded_bullet))
		in_chamber = AC.loaded_bullet //Load projectile into chamber.
	update_icon()	//I.E. fix the desc
	return TRUE

/obj/item/gun/projectile/shotgun/pump/combat
	name = "combat shotgun"
	icon_state = "cshotgun"

	origin_tech = alist(/decl/tech/materials = 2, /decl/tech/combat = 5)

	ammo_type = /obj/item/ammo_casing/shotgun
	max_shells = 8

//this is largely hacky and bad :(	-Pete
/obj/item/gun/projectile/shotgun/doublebarrel
	name = "double-barreled shotgun"
	desc = "A true classic."
	icon_state = "dshotgun"
	item_state = "shotgun"

	w_class = WEIGHT_CLASS_BULKY
	obj_flags = OBJ_FLAG_CONDUCT
	slot_flags = SLOT_BACK
	origin_tech = alist(/decl/tech/materials = 1, /decl/tech/combat = 3)

	force = 10

	ammo_type = /obj/item/ammo_casing/shotgun/beanbag
	calibre = "shotgun"
	max_shells = 2

	fire_modes = list(/decl/fire_mode/ballistic/one_barrel, /decl/fire_mode/ballistic/both_barrels)

	// Items which can saw off the barrel.
	var/static/list/barrel_cutters = list(/obj/item/circular_saw, /obj/item/melee/energy, /obj/item/pickaxe/plasmacutter)

/obj/item/gun/projectile/shotgun/doublebarrel/load_into_chamber()
	. = ..()
	if(!. && length(loaded))
		loaded.Remove(loaded[1]) // This one can't be fired, so the other barrel is next.

// The shells stay inside until we're broken open.
/obj/item/gun/projectile/shotgun/doublebarrel/use_up_casing()
	if(!length(loaded))
		return
	var/obj/item/ammo_casing/case = loaded[1]
	loaded.Remove(case)
	case.spend()

/obj/item/gun/projectile/shotgun/doublebarrel/attack_self(mob/living/user)
	if(!(locate(/obj/item/ammo_casing/shotgun) in src) && !length(loaded))
		to_chat(user, SPAN_NOTICE("\The [src] is empty."))
		return

	empty_chamber()
	for(var/obj/item/ammo_casing/shotgun/shell in src)	//This feels like a hack.	//don't code at 3:30am kids!!
		if(shell in loaded)
			loaded.Remove(shell)
		shell.forceMove(GET_TURF(src))

	to_chat(user, SPAN_NOTICE("You break \the [src]."))
	update_icon()

/obj/item/gun/projectile/shotgun/doublebarrel/attack_by(obj/item/I, mob/user)
	if(!is_type_in_list(I, barrel_cutters))
		return ..()

	to_chat(user, SPAN_NOTICE("You begin to shorten the barrel of \the [src]."))
	if(length(loaded))
		// We fire both barrels, for twice the FUN.
		var/old_mode = fire_mode.type
		set_fire_mode(/decl/fire_mode/ballistic/both_barrels)
		afterattack(user, user)
		set_fire_mode(old_mode)
		playsound(user, fire_sound, 50, 1)
		user.visible_message(
			SPAN_DANGER("The shotgun goes off!"),
			SPAN_DANGER("The shotgun goes off in your face!")
		)
		return TRUE

	if(do_after(user, 3 SECONDS)) // SHIT IS STEALTHY EYYYYY
		icon_state = "sawnshotgun"
		w_class = 3
		item_state = "gun"
		slot_flags &= ~SLOT_BACK // You can't sling it on your back.
		slot_flags |= SLOT_BELT // But you can wear it on your belt (poorly concealed under a trenchcoat, ideally).
		name = "sawn-off shotgun"
		desc = "Omar's coming!"
		to_chat(user, SPAN_WARNING("You shorten the barrel of \the [src]!"))
	return TRUE