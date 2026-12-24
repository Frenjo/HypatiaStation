/*
 * Holders
 *
 * These are what small creatures are put inside when they're picked up, see /datum/component/scoopable.
 * They look like whoever's inside them, and let them go as soon as they're dropped.
 */
/obj/item/holder
	name = "holder"
	desc = "You shouldn't ever see this."
	icon = null // Whoever's inside is shown instead. The icon_state is only used while it's being worn or held.
	slot_flags = SLOT_HEAD

/obj/item/holder/initialise()
	. = ..()
	START_PROCESSING(PCobj, src)

// They might have left without being released, such as through a vent or by being gibbed.
/obj/item/holder/process()
	if(isnull(get_held_mob()))
		qdel(src)

// This waits in case we're only passing over the floor, as things are dropped before being put in most machines.
/obj/item/holder/on_moved(atom/old_loc)
	. = ..()
	if(isturf(loc))
		spawn(0)
			if(!GC_DESTROYED(src) && isturf(loc))
				release()

/obj/item/holder/attack_by(obj/item/I, mob/user)
	// Anything used on this is used on whoever's being held instead.
	var/mob/held = get_held_mob()
	if(isnull(held))
		return ..()
	I.handle_attack(held, user)
	return TRUE

/obj/item/holder/proc/get_held_mob()
	RETURN_TYPE(/mob/living)

	return locate(/mob/living) in src

// Puts somebody inside.
/obj/item/holder/proc/hold(mob/living/target)
	name = target.name
	target.set_dir(SOUTH)
	target.forceMove(src)
	target.vis_flags |= VIS_INHERIT_ID | VIS_INHERIT_LAYER | VIS_INHERIT_PLANE // This makes clicking on them click on us instead.
	vis_contents.Add(target)

// Lets out whoever's inside and deletes this, wherever it is.
// Returns whoever was let out, or null if nobody was inside.
/obj/item/holder/proc/release()
	RETURN_TYPE(/mob/living)

	var/mob/living/held = get_held_mob()
	if(isnull(held))
		qdel(src)
		return null

	var/atom/destination = get_release_loc()
	if(ismob(loc))
		var/mob/carrier = loc
		carrier.drop_from_inventory(src)
	else
		get_containing_storage()?.remove_from_storage(src, destination)

	vis_contents.Remove(held)
	held.vis_flags = initial(held.vis_flags)
	held.forceMove(destination)
	qdel(src)
	return held

// Returns the first thing around us that somebody could stand in, so not whoever's carrying us or their bag.
/obj/item/holder/proc/get_release_loc()
	RETURN_TYPE(/atom)

	. = loc
	while(ismob(.) || isitem(.))
		var/atom/container = .
		. = container.loc

/obj/item/holder/diona
	name = "diona nymph"
	desc = "It's a tiny plant critter."
	icon_state = "nymph"
	// Nymphs soak up radiation, so wearing one on your head works as well as a radiation hood.
	body_parts_covered = HEAD
	armor = list(melee = 0, bullet = 0, laser = 0, energy = 0, bomb = 0, bio = 60, rad = 100)
	origin_tech = alist(/decl/tech/magnets = 3, /decl/tech/biotech = 5)

/obj/item/holder/drone
	name = "maintenance drone"
	desc = "It's a small maintenance robot."
	icon_state = "drone"
	origin_tech = alist(/decl/tech/magnets = 3, /decl/tech/engineering = 5)

// These are too big to fit inside bags, as they could be somebody who's been turned into one.
/obj/item/holder/monkey
	name = "monkey"
	desc = "It's a wriggling monkey."
	icon_state = "monkey"
	w_class = WEIGHT_CLASS_HUGE

/obj/item/holder/monkey/farwa
	name = "farwa"
	desc = "It's a wriggling farwa."
	icon_state = "farwa"

/obj/item/holder/monkey/neaera
	name = "neaera"
	desc = "It's a wriggling neaera."
	icon_state = "neaera"

/obj/item/holder/monkey/stok
	name = "stok"
	desc = "It's a wriggling stok."
	icon_state = "stok"