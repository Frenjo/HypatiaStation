//original code and idea from Alfie275 (luna era) and ISaidNo (goonservers) - with thanks

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// Xenoarchaeological finds

/datum/find
	var/find_type = null			//the type of /decl/archaeological_find, random according to the digsite type
	var/excavation_required = 0		//random 5-95%
	var/view_range = 20				//how close excavation has to come to show an overlay on the turf
	var/clearance_range = 3			//how close excavation has to come to extract the item
									//if excavation hits var/excavation_required exactly, it's contained find is extracted cleanly without the ore
	var/prob_delicate = 90			//probability it requires an active suspension field to not insta-crumble
	var/dissonance_spread = 1		//proportion of the tile that is affected by this find
									//used in conjunction with analysis machines to determine correct suspension field type

/datum/find/New(decl/xenoarch_digsite/digsite, exc_req)
	excavation_required = exc_req
	find_type = pickweight(digsite.finds)
	clearance_range = rand(2, 6)
	dissonance_spread = rand(1500, 2500) / 100

// Returns the type of suspension field that's needed to stop this from crumbling.
/datum/find/proc/get_responsive_reagent()
	var/decl/archaeological_find/find = GET_DECL_INSTANCE(find_type)
	return find.responsive_reagent

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// Strange rocks

//have all strange rocks be cleared away using welders for now
/obj/item/ore/strangerock
	name = "strange rock"
	desc = "Seems to have some unusal strata evident throughout it."
	icon = 'icons/obj/xenoarchaeology.dmi'
	icon_state = "strange"
	origin_tech = alist(/decl/tech/materials = 5)

	var/obj/item/inside
	var/method = 0// 0 = fire, 1 = brush, 2 = pick

/obj/item/ore/strangerock/New(loc, inside_item_type = null)
	. = ..(loc)

	//method = rand(0,2)
	if(inside_item_type)
		new /obj/item/archaeological_find(src, new_item_type = inside_item_type)
		inside = locate(/obj/item) in src // Most finds replace themselves with a different item.

/*/obj/item/ore/strangerock/ex_act(var/severity)
	if(severity && prob(30))
		src.visible_message("The [src] crumbles away, leaving some dust and gravel behind.")*/

/obj/item/ore/strangerock/attackby(obj/item/W, mob/user)
	if(iswelder(W))
		var/obj/item/welding_torch/w = W
		if(w.isOn())
			if(w.get_fuel() >= 4 && !src.method)
				if(inside)
					inside.forceMove(GET_TURF(src))
					for(var/mob/M in viewers(world.view, user))
						M.show_message(SPAN_INFO("[src] burns away revealing [inside]."), 1)
				else
					for(var/mob/M in viewers(world.view, user))
						M.show_message(SPAN_INFO("[src] burns away into nothing."), 1)
				qdel(src)
				w.remove_fuel(4)
			else
				for(var/mob/M in viewers(world.view, user))
					M.show_message(SPAN_INFO("A few sparks fly off [src], but nothing else happens."), 1)
				w.remove_fuel(1)
			return

	else if(istype(W,/obj/item/core_sampler))
		var/obj/item/core_sampler/S = W
		S.sample_item(src, user)
		return

	..()
	if(prob(33))
		visible_message(SPAN_WARNING("[src] crumbles away, leaving some dust and gravel behind."))
		qdel(src)

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// Archaeological finds

// Finds start off as one of these, but most of them are replaced by a different item.
/obj/item/archaeological_find
	name = "object"
	icon = 'icons/obj/xenoarchaeology.dmi'
	icon_state = "ano01"

/obj/item/archaeological_find/New(loc, new_item_type)
	. = ..()
	icon_state = "unknown[rand(1, 4)]"

	var/decl/archaeological_find/find = isnotnull(new_item_type) ? GET_DECL_INSTANCE(new_item_type) : pick(GET_DECL_SUBTYPE_INSTANCES(/decl/archaeological_find))
	var/obj/item/found_item = find.setup_find(src)
	if(found_item == src)
		return
	name = found_item.name // Whatever dug this up still shows our name.

	var/turf/closed/rock/rock = GET_TURF(src)
	if(istype(rock))
		rock.last_find = found_item
	qdel(src)