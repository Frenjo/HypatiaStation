/obj/item/gun/rocketlauncher
	name = "rocket launcher"
	desc = "MAGGOT."
	icon_state = "rocket"
	item_state = "rocket"

	w_class = WEIGHT_CLASS_BULKY
	obj_flags = OBJ_FLAG_CONDUCT
	item_flags = ITEM_FLAG_HAS_USE_DELAY
	slot_flags = null
	origin_tech = alist(/decl/tech/materials = 5, /decl/tech/combat = 8)

	throw_speed = 2
	throw_range = 10

	var/missile_speed = 2
	var/missile_range = 30
	var/max_rockets = 1
	var/list/rockets = list()

	var/projectile = /obj/item/missile

/obj/item/gun/rocketlauncher/get_examine_text(mob/user)
	. = ..()
	if(!in_range(src, user))
		return
	. += SPAN_INFO("It has [length(rockets)]/[max_rockets] rockets.")

/obj/item/gun/rocketlauncher/attack_by(obj/item/I, mob/user)
	if(istype(I, /obj/item/ammo_casing/rocket))
		if(length(rockets) < max_rockets)
			user.drop_item()
			I.forceMove(src)
			rockets += I
			to_chat(user, SPAN_INFO("You put the rocket in [src]."))
			to_chat(user, SPAN_INFO("[length(rockets)] / [max_rockets] rockets."))
		else
			to_chat(user, SPAN_WARNING("[src] cannot hold more rockets."))
		return TRUE

	return ..()

/obj/item/gun/rocketlauncher/can_fire()
	return length(rockets)

/obj/item/gun/rocketlauncher/Fire(atom/target, mob/living/user, params, point_blank = FALSE, reflex = FALSE)
	if(length(rockets))
		var/obj/item/ammo_casing/rocket/I = rockets[1]
		var/obj/item/missile/M = new projectile(user.loc)
		playsound(user.loc, 'sound/effects/bang.ogg', 50, 1)
		M.primed = TRUE
		M.throw_at(target, missile_range, missile_speed, user)
		message_admins("[key_name_admin(user)] fired a rocket from a rocket launcher ([name]).")
		log_game("[key_name_admin(user)] used a rocket launcher ([name]).")
		rockets.Remove(I)
		qdel(I)
		return
	else
		to_chat(usr, SPAN_WARNING("[src] is empty."))