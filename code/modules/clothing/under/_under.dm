/*
 * Under Clothing
 */
/obj/item/clothing/under
	icon = 'icons/obj/items/clothing/uniforms.dmi'
	name = "under"
	body_parts_covered = UPPER_TORSO | LOWER_TORSO | LEGS | ARMS
	permeability_coefficient = 0.90
	slot_flags = SLOT_ICLOTHING
	w_class = WEIGHT_CLASS_NORMAL
	species_restricted = list( // They're either far too big or far too small for one.
		"exclude", /decl/species/obsedai,
		/decl/species/monkey, /decl/species/monkey/farwa,
		/decl/species/monkey/neaera, /decl/species/monkey/stok
	)

	var/has_sensor = 1 // For the crew computer, 2 = unable to change mode.
	var/sensor_mode = 0
	/*
	 * 1 = Report living/dead.
	 * 2 = Report detailed damages.
	 * 3 = Report location.
	 */
	var/obj/item/clothing/tie/hastie = null
	var/displays_id = 1

/obj/item/clothing/under/attack_by(obj/item/I, mob/user)
	if(I.storage?.use_to_pickup) // Lets bags pick this up, instead of just the accessory.
		return ..()

	if(isnotnull(hastie))
		return I.handle_attack(hastie, user)

	if(istype(I, /obj/item/clothing/tie))
		user.drop_item()
		hastie = I
		hastie.on_attached(src, user)

		if(ishuman(loc))
			var/mob/living/carbon/human/H = loc
			H.update_inv_wear_uniform()
		return TRUE

	return ..()

/obj/item/clothing/under/attack_hand(mob/user)
	// Only forward to the attached accessory if the clothing is equipped (not in a storage).
	if(isnotnull(hastie) && loc == user)
		hastie.attack_hand(user)
		return
	..()

// Includes the attached accessory, along with anything inside of it.
/obj/item/clothing/under/return_inv()
	. = ..()
	if(isnotnull(hastie))
		. += hastie
		. += hastie.return_inv()

// This is to ensure people can take off suits when there is an attached accessory
/obj/item/clothing/under/MouseDrop(obj/over_object)
	if(ishuman(usr) || isprimitive(usr))
		// Makes sure that the clothing is equipped so that we can't drag it into our hand from miles away.
		if(loc != usr)
			return

		if(!usr.restrained() && !usr.stat)
			switch(over_object.name)
				if("r_hand")
					usr.drop_from_inventory(src)
					usr.put_in_r_hand(src)
				if("l_hand")
					usr.drop_from_inventory(src)
					usr.put_in_l_hand(src)
			add_fingerprint(usr)
			return

/obj/item/clothing/under/get_examine_text()
	. = ..()
	switch(sensor_mode)
		if(0)
			. += SPAN_INFO("Its sensors appear to be disabled.")
		if(1)
			. += SPAN_INFO("Its binary life sensors appear to be enabled.")
		if(2)
			. += SPAN_INFO("Its vital tracker appears to be enabled.")
		if(3)
			. += SPAN_INFO("Its vital tracker and tracking beacon appear to be enabled.")
	if(isnotnull(hastie))
		. += SPAN_INFO("\A [hastie] is clipped to it.")

/obj/item/clothing/under/verb/toggle()
	set category = null
	set name = "Toggle Suit Sensors"

	var/mob/M = usr
	if(istype(M, /mob/dead))
		return
	if(usr.stat)
		return
	if(has_sensor >= 2)
		FEEDBACK_CONTROLS_LOCKED(usr)
		return FALSE
	if(has_sensor <= 0)
		to_chat(usr, "This suit does not have any sensors.")
		return FALSE

	var/list/modes = list("Off", "Binary sensors", "Vitals tracker", "Tracking beacon")
	var/switchMode = input(usr, "Select a sensor mode:", "Suit Sensor Mode", modes[sensor_mode + 1]) in modes
	sensor_mode = modes.Find(switchMode) - 1

	switch(sensor_mode)
		if(0)
			to_chat(usr, "You disable your suit's remote sensing equipment.")
		if(1)
			to_chat(usr, "Your suit will now report whether you are live or dead.")
		if(2)
			to_chat(usr, "Your suit will now report your vital lifesigns.")
		if(3)
			to_chat(usr, "Your suit will now report your vital lifesigns as well as your coordinate position.")

/obj/item/clothing/under/proc/remove_accessory(mob/user)
	if(isnull(hastie))
		return

	hastie.on_removed(user)
	hastie = null

	if(ishuman(loc))
		var/mob/living/carbon/human/H = loc
		H.update_inv_wear_uniform()

/obj/item/clothing/under/verb/removetie()
	set category = null
	set name = "Remove Accessory"

	if(!isliving(usr))
		return
	if(usr.stat)
		return

	remove_accessory(usr)

/obj/item/clothing/under/rank/initialise()
	. = ..()
	sensor_mode = pick(0, 1, 2, 3)