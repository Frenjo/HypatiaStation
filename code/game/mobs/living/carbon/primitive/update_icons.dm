//Primitive Overlays Indexes/////
#define M_HEAD_LAYER			1
#define M_BACK_LAYER			2
#define TARGETED_LAYER			3
#define M_FIRE_LAYER			4
#define M_TOTAL_LAYERS			4
/////////////////////////////////

/mob/living/carbon/primitive
	var/list/overlays_lying[M_TOTAL_LAYERS]
	var/list/overlays_standing[M_TOTAL_LAYERS]

/mob/living/carbon/primitive/regenerate_icons()
	..()
	update_inv_head(0)
	update_inv_back(0)
	update_inv_r_hand(0)
	update_fire(0)
	update_icons()
	//Hud Stuff
	update_hud()
	return

/mob/living/carbon/primitive/update_icons()
	update_hud()
	lying_prev = lying	//so we don't update overlays for lying/standing unless our stance changes again
	cut_overlays()
	for(var/image/I in overlays_standing)
		add_overlay(I)

	if(lying)
		var/matrix/M = matrix()
		M.Turn(90)
		M.Translate(1,-6)
		src.transform = M
	else
		var/matrix/M = matrix()
		src.transform = M

////////
// Hats are drawn for people, so they get moved down onto our head.
/mob/living/carbon/primitive/update_inv_head(update_icons = 1)
	if(isnotnull(head))
		var/image/standing = image(head.icon_override || 'icons/mob/on_mob/head.dmi', head.icon_state)
		if(head.blood_DNA)
			var/image/blood = image('icons/effects/decals/blood.dmi', "helmetblood")
			blood.color = head.blood_color
			standing.add_overlay(blood)
		standing.pixel_y = -8
		overlays_standing[M_HEAD_LAYER] = standing
	else
		overlays_standing[M_HEAD_LAYER] = null
	if(update_icons)
		update_icons()

// Whatever's in our mouth can't be seen from the outside.
/mob/living/carbon/primitive/update_inv_r_hand(update_icons = 1)
	r_hand?.screen_loc = UI_NYMPH_MOUTH
	if(update_icons)
		update_icons()

/mob/living/carbon/primitive/update_inv_back(var/update_icons=1)
	if(back)
		overlays_standing[M_BACK_LAYER]	= image("icon" = 'icons/mob/on_mob/back.dmi', "icon_state" = "[back.icon_state]")
	else
		overlays_standing[M_BACK_LAYER]	= null
	if(update_icons)
		update_icons()

/mob/living/carbon/primitive/update_hud()
	if(client)
		client.screen |= contents
		hud_used?.update_inventory()

//Call when target overlay should be added/removed
/mob/living/carbon/primitive/update_targeted(var/update_icons=1)
	if (targeted_by && target_locked)
		overlays_standing[TARGETED_LAYER] = target_locked
	else if (!targeted_by && target_locked)
		qdel(target_locked)
	if (!targeted_by)
		overlays_standing[TARGETED_LAYER] = null
	if(update_icons)
		update_icons()

/mob/living/carbon/primitive/update_fire(var/update_icons=1)
	if(on_fire)
		overlays_standing[M_FIRE_LAYER] = mutable_appearance('icons/mob/on_fire.dmi', "standing", layer = -M_FIRE_LAYER)
	else
		overlays_standing[M_FIRE_LAYER] = null
	if(update_icons)
		update_icons()

// Nymphs have their own sprites for lying down, so they don't get turned on their side.
/mob/living/carbon/primitive/nymph/update_icons()
	update_hud()
	lying_prev = lying
	cut_overlays()

	if(stat == DEAD)
		icon_state = "nymph_dead"
	else if(lying)
		icon_state = "nymph_sleeping"
	else
		icon_state = "nymph"
		if(isnotnull(flower_colour))
			add_overlay("flower_back")
			var/mutable_appearance/petals = mutable_appearance(icon, "flower_fore")
			petals.color = flower_colour
			add_overlay(petals)

	for(var/index in 1 to M_TOTAL_LAYERS)
		var/image/worn = overlays_standing[index]
		if(isnull(worn))
			continue
		if(icon_state == "nymph")
			add_overlay(worn)
			continue
		var/mutable_appearance/lowered = new /mutable_appearance(worn) // They're flatter when they're lying down.
		lowered.pixel_y -= 5
		if(index == M_HEAD_LAYER && stat == DEAD) // Their head is off to one side.
			lowered.pixel_x += 9
		add_overlay(lowered)

//Primitive Overlays Indexes/////
#undef M_HEAD_LAYER
#undef M_BACK_LAYER
#undef TARGETED_LAYER
#undef M_FIRE_LAYER
#undef M_TOTAL_LAYERS
