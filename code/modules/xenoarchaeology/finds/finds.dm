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

// Digs up whatever this is, and returns the finished item.
/datum/find/proc/create_find(atom/location)
	RETURN_TYPE(/obj/item)

	var/decl/archaeological_find/find = GET_DECL_INSTANCE(find_type)
	return find.create_find(location)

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
		var/decl/archaeological_find/find = GET_DECL_INSTANCE(inside_item_type)
		inside = find.create_find(src)

/*/obj/item/ore/strangerock/ex_act(var/severity)
	if(severity && prob(30))
		src.visible_message("The [src] crumbles away, leaving some dust and gravel behind.")*/

/obj/item/ore/strangerock/attack_tool(obj/item/tool, mob/user)
	if(iswelder(tool))
		var/obj/item/welding_torch/torch = tool
		var/burns_away = !method && torch.get_fuel() >= 4
		var/fuel_used = burns_away ? 4 : 1
		var/decl/tool/welder/welder = GET_DECL_INSTANCE(__IMPLIED_TYPE__)
		if(!welder.do_job(tool, user, src, amount = fuel_used) || !welder.use_up(tool, fuel_used))
			return TRUE

		if(!burns_away)
			for(var/mob/M in viewers(world.view, user))
				M.show_message(SPAN_INFO("A few sparks fly off [src], but nothing else happens."), 1)
			return TRUE
		if(isnotnull(inside))
			inside.forceMove(GET_TURF(src))
			for(var/mob/M in viewers(world.view, user))
				M.show_message(SPAN_INFO("[src] burns away revealing [inside]."), 1)
		else
			for(var/mob/M in viewers(world.view, user))
				M.show_message(SPAN_INFO("[src] burns away into nothing."), 1)
		qdel(src)
		return TRUE

	return ..()

/obj/item/ore/strangerock/attack_by(obj/item/I, mob/user)
	if(istype(I, /obj/item/core_sampler))
		var/obj/item/core_sampler/S = I
		S.sample_item(src, user)
		return TRUE

	return ..()

/obj/item/ore/strangerock/attack_weapon(obj/item/W, mob/user)
	. = ..()
	if(. && prob(33))
		visible_message(SPAN_WARNING("[src] crumbles away, leaving some dust and gravel behind."))
		qdel(src)

////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// Archaeological finds

// An object that nobody recognises, which is what finds are if they don't have an item of their own.
/obj/item/archaeological_find
	name = "object"
	icon = 'icons/obj/xenoarchaeology.dmi'
	icon_state = "ano01"

/obj/item/archaeological_find/New()
	. = ..()
	icon_state = "unknown[rand(1, 4)]"