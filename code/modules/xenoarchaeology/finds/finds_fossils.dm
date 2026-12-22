
////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// fossils
/obj/item/fossil
	name = "fossil"
	icon = 'icons/obj/xenoarchaeology.dmi'
	icon_state = "bone"
	desc = "It's a fossil."

/obj/item/fossil/base/initialise()
	. = ..()
	var/list/paths = list(
		/obj/item/fossil/bone = 9,
		/obj/item/fossil/skull = 3,
		/obj/item/fossil/skull/horned = 2
	)
	var/path = pickweight(paths)
	new path(loc)
	return INITIALISE_QDEL

/obj/item/fossil/bone
	name = "fossilised bone"
	icon_state = "bone"
	desc = "It's a fossilised bone."

/obj/item/fossil/skull
	name = "fossilised skull"
	icon_state = "skull"
	desc = "It's a fossilised skull."

/obj/item/fossil/skull/horned
	icon_state = "hskull"
	desc = "It's a fossilised, horned skull."

/obj/item/fossil/skull/attack_by(obj/item/I, mob/user)
	if(istype(I, /obj/item/fossil/bone))
		var/obj/o = new /obj/structure/skeleton(GET_TURF(src))
		var/a = new /obj/item/fossil/bone()
		var/b = new type()
		o.contents.Add(a)
		o.contents.Add(b)
		qdel(I)
		qdel(src)
		return TRUE
	return ..()

/obj/structure/skeleton
	name = "incomplete skeleton"
	icon = 'icons/obj/xenoarchaeology.dmi'
	icon_state = "uskel"
	desc = "Incomplete skeleton."
	var/bnum = 1
	var/breq
	var/bstate = 0
	var/plaque_contents = "Unnamed alien creature"

/obj/structure/skeleton/initialise()
	. = ..()
	breq = rand(6) + 3
	desc = "An incomplete skeleton, looks like it could use [breq - bnum] more bones."

/obj/structure/skeleton/get_examine_text(mob/user)
	. = ..()
	if(bstate)
		. += SPAN_INFO("Its plaque can be written on with a pen.")

/obj/structure/skeleton/attack_by(obj/item/I, mob/user)
	if(istype(I, /obj/item/fossil/bone) && !bstate)
		bnum++
		contents.Add(new /obj/item/fossil/bone)
		qdel(I)
		if(bnum == breq)
			icon_state = "skel"
			bstate = 1
			density = TRUE
			name = "alien skeleton display"
			update_plaque()
		else
			desc = "Incomplete skeleton, looks like it could use [breq - bnum] more bones."
			to_chat(user, "Looks like it could use [breq - bnum] more bones.")
		return TRUE

	if(istype(I, /obj/item/pen) && bstate)
		if(!user.can_write())
			return TRUE
		var/new_plaque = input(user, "What would you like to write on the plaque:", "Skeleton plaque", html_decode(plaque_contents)) as null | text
		if(isnull(new_plaque) || GC_DESTROYED(src))
			return TRUE
		if(user.stat || user.restrained() || user.get_active_hand() != I || !in_range(src, user))
			return TRUE

		plaque_contents = sanitize(copytext(new_plaque, 1, MAX_MESSAGE_LEN))
		user.visible_message(
			"[user] writes something on the base of [src].",
			"You relabel the plaque on the base of [icon2html(src, viewers(src))] [src]."
		)
		update_plaque()
		return TRUE

	return ..()

// Updates the description of a finished skeleton.
/obj/structure/skeleton/proc/update_plaque()
	var/skull = (locate(/obj/item/fossil/skull/horned) in src) ? "horned skull" : "skull"
	desc = "A creature made of [length(contents) - 1] assorted bones and a [skull]. The plaque reads \'[plaque_contents]\'."

//shells and plants do not make skeletons
/obj/item/fossil/shell
	name = "fossilised shell"
	icon_state = "shell"
	desc = "It's a fossilised shell."

/obj/item/fossil/plant
	name = "fossilised plant"
	icon_state = "plant1"
	desc = "It's fossilised plant remains."

/obj/item/fossil/plant/initialise()
	. = ..()
	icon_state = "plant[rand(1, 4)]"