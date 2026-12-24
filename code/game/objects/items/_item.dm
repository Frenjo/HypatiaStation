/obj/item
	name = "item"
	icon = 'icons/obj/items.dmi'
	mouse_drag_pointer = MOUSE_ACTIVE_POINTER
	pass_flags = PASS_FLAG_TABLE
	pressure_resistance = 5

	var/slot_flags // This is used to determine on which slots an item can fit.

	// Stores item-specific bitflag values.
	// Overridden on subtypes or manipulated with *_ITEM_FLAGS(ITEM, FLAGS) macros.
	var/item_flags
	// Stores inventory-specific bitflag values.
	// Overridden on subtypes or manipulated with *_INV_FLAGS(ITEM, FLAGS) macros.
	// This flag is used to determine when items in someone's inventory cover others. IE helmets making it so you can't see glasses, etc.
	var/inv_flags
	// An associative list of the types of tool that this counts as, and how long each takes to do a job compared to normal.
	// IE alist(/decl/tool/wrench = 1, /decl/tool/crowbar = 2) is a normal wrench which is also a crowbar that takes twice as long.
	// This is null if it isn't a tool. The times aren't used by anything yet.
	var/alist/tool_types = null

	var/alist/origin_tech = null // Used by R&D to determine what research bonuses this item grants.

	var/image/blood_overlay = null //this saves our blood splatter overlay, which will be processed not to go over the edges of the sprite
	var/abstract = 0
	var/item_state = null
	var/r_speed = 1.0
	var/health = null
	var/burn_point = null
	var/burning = null
	var/hitsound = null
	var/w_class = WEIGHT_CLASS_NORMAL
//	causeerrorheresoifixthis
	var/obj/item/master = null

	// If this is set then the item gives an action button to whoever is holding or wearing it.
	// This should be a typepath of /datum/action/item_action.
	var/action_type = null
	var/datum/action/item_action/action = null // Created the first time that the item is equipped.

	//Since any item can now be a piece of clothing, this has to be put here so all items share it.
	var/item_color = null
	var/body_parts_covered = 0 //see setup.dm for appropriate bit flags
	var/list/armor = null // How much this protects the body parts that it covers from each type of damage, if it does at all.

	// An associative list of typepaths of things the item will spawn with and their quantities.
	// If an entry isn't associative, the quantity is assumed to be one.
	// This is only used if the item has storage.
	var/list/starts_with = null

	var/obj/item/uplink/hidden_uplink = null // All items can have an uplink hidden inside, just remember to add the triggers.
	/* Species-specific sprites, concept stolen from Paradise//vg/.
	ex:
	sprite_sheets = list(
		/decl/species/tajaran = 'icons/cat/are/bad'
	)
	If index term exists and icon_override is not set, this sprite sheet will be used.
	*/
	var/list/sprite_sheets = null
	var/icon_override = null  //Used to override hardcoded clothing dmis in human clothing proc.

// Spawns the items in the starts_with list.
/obj/item/create_starting_items()
	if(isnull(starts_with))
		return

	for(var/type in starts_with)
		// If the entry isn't associative, then assume we just want a single one.
		var/count = starts_with[type] || 1
		for(var/i in 1 to count)
			new type(src)

/obj/item/Destroy()
	QDEL_NULL(hidden_uplink)
	QDEL_NULL(action)
	if(ismob(loc))
		var/mob/M = loc
		M.drop_from_inventory(src)
	return ..()

/obj/item/ex_act(severity)
	switch(severity)
		if(EX_ACT_DEVASTATING)
			qdel(src)
			return
		if(EX_ACT_HEAVY)
			if(prob(50))
				qdel(src)
				return
		if(EX_ACT_LIGHT)
			if(prob(5))
				qdel(src)
				return
		else
	return

/obj/item/blob_act()
	return

//user: The mob that is suiciding
//damagetype: The type of damage the item will inflict on the user
//BRUTELOSS = 1
//FIRELOSS = 2
//TOXLOSS = 4
//OXYLOSS = 8
//Output a creative message and then return the damagetype done
/obj/item/proc/suicide_act(mob/user)
	return

/obj/item/verb/move_to_top()
	set category = null
	set name = "Move To Top"
	set src in oview(1)

	if(!isturf(src.loc) || usr.stat || usr.restrained())
		return

	var/turf/T = src.loc

	forceMove(null)

	forceMove(T)

/obj/item/get_examine_text(mob/user)
	// This fuckery allows for some reordering to ensure that size appears first for items.
	var/list/parent_result = ..()
	. = list()

	var/size
	switch(w_class)
		if(WEIGHT_CLASS_TINY)
			size = "tiny"
		if(WEIGHT_CLASS_SMALL)
			size = "small"
		if(WEIGHT_CLASS_NORMAL)
			size = "normal-sized"
		if(WEIGHT_CLASS_BULKY)
			size = "bulky"
		if(WEIGHT_CLASS_HUGE)
			size = "huge"
	//if((MUTATION_CLUMSY in usr.mutations) && prob(50)) t = "funny-looking"
	. += SPAN_INFO("It is a <em>[size]</em> item.")

	. += parent_result

/obj/item/attack_hand(mob/user)
	if(isnull(user))
		return
	if(storage?.handle_attack_hand(user))
		return
	var/obj/item/organ/external/temp = user.get_active_hand_organ()
	if(temp && !temp.is_usable())
		to_chat(user, SPAN_NOTICE("You try to move your [temp.display_name], but cannot!"))
		return

	get_containing_storage()?.remove_from_storage(src)

	throwing = THROW_NONE
	if(loc == user)
		if(istype(src, /obj/item/clothing))
			var/obj/item/clothing/C = src
			//canremove==0 means that object may not be removed. You can still wear it. This only applies to clothing. /N
			if(!C.can_remove)
				return
		user.u_equip(src)
	else
		if(isliving(loc))
			return
		user.next_move = max(user.next_move + 2, world.time + 2)
	pickup(user)
	add_fingerprint(user)
	user.put_in_active_hand(src)

/obj/item/attack_paw(mob/user)
	var/datum/storage/containing_storage = get_containing_storage()
	if(isnotnull(containing_storage))
		for(var/mob/M in range(1, src.loc))
			if(M.s_active == containing_storage)
				if(M.client)
					M.client.screen -= src
	throwing = THROW_NONE
	if(src.loc == user)
		//canremove==0 means that object may not be removed. You can still wear it. This only applies to clothing. /N
		if(istype(src, /obj/item/clothing))
			var/obj/item/clothing/C = src
			if(!C.can_remove)
				return
		user.u_equip(src)
	else
		if(isliving(src.loc))
			return
		src.pickup(user)
		user.next_move = max(user.next_move + 2, world.time + 2)

	user.put_in_active_hand(src)
	return

/obj/item/attack_by(obj/item/I, mob/user)
	if(pick_up_with(I, user))
		return TRUE
	return ..()

// Tries to pick this up with a bag, or everything on the same tile if the bag is set to do that.
// Returns TRUE if anything was picked up.
/obj/item/proc/pick_up_with(obj/item/bag, mob/user)
	var/datum/storage/bag_storage = bag.storage
	if(!bag_storage?.use_to_pickup)
		return FALSE

	if(!bag_storage.collection_mode)
		return bag_storage.can_be_inserted(src) && bag_storage.handle_item_insertion(src)

	if(!isturf(loc))
		return FALSE

	var/list/rejections = list()
	var/success = FALSE
	var/failure = FALSE
	for(var/obj/item/I in loc)
		if(I.type in rejections) // To limit bag spamming: any given type only complains once.
			continue
		if(!bag_storage.can_be_inserted(I)) // This still makes noise when the answer is no, so full bags are still a little spammy.
			rejections.Add(I.type)
			failure = TRUE
			continue
		success = TRUE
		bag_storage.handle_item_insertion(I, TRUE) // The TRUE stops the "You put \the [src] into [bag]" message from being shown.

	if(success && !failure)
		to_chat(user, SPAN_NOTICE("You put everything in [bag]."))
	else if(success)
		to_chat(user, SPAN_NOTICE("You put some things in [bag]."))
	else
		to_chat(user, SPAN_NOTICE("You fail to pick anything up with [bag]."))
	return success

/obj/item/proc/is_used_on(obj/O, mob/user)
	return

/obj/item/proc/talk_into(mob/M, text)
	return

/obj/item/proc/moved(mob/user, turf/old_loc)
	return

// apparently called whenever an item is removed from a slot, container, or anything else.
/obj/item/proc/dropped(mob/user)
	return

// called just as an item is picked up (loc is not yet changed)
/obj/item/proc/pickup(mob/user)
	return

// called when this item is removed from storage, which is passed on as S. The loc variable is already set to the new destination before this is called.
/obj/item/proc/on_exit_storage(datum/storage/S)
	return

// called when this item is added into storage, which is passed on as S. The loc variable is already set to the storage item.
/obj/item/proc/on_enter_storage(datum/storage/S)
	return

// called when "found" in pockets and storage items. Returns TRUE if the search should end.
/obj/item/proc/on_found(mob/finder)
	return

// called after an item is placed in an equipment slot
// user is mob that equipped it
// slot uses the slot_X defines found in setup.dm
// for items that can be placed in multiple slots
// note this isn't called during the initial dressing of a player
/obj/item/proc/equipped(mob/user, slot)
	SHOULD_CALL_PARENT(TRUE)

	abstract_move(user)
	layer_to_hud()

	if(isliving(user))
		grant_actions(user)

// Gives this item's actions to whoever just picked it up or put it on.
/obj/item/proc/grant_actions(mob/living/user)
	if(isnull(action_type))
		return
	if(isnull(action))
		action = new action_type(src)
	action.grant(user)

// Takes this item's actions away again, called when it leaves the user.
/obj/item/proc/remove_actions(mob/living/user)
	if(action?.owner == user)
		action.remove()

// Returns TRUE if this item could be worn by the provided species.
/obj/item/proc/fits_species(decl/species/wearer)
	return TRUE

//the mob M is attempting to equip this item into the slot passed through as 'slot'. Return TRUE if it can do this and FALSE if it can't.
//If you are making custom procs but would like to retain partial or complete functionality of this one, include a 'return ..()' to where you want this to happen.
//Set disable_warning to TRUE if you wish it to not give you outputs.
/obj/item/proc/mob_can_equip(mob/M, slot, disable_warning = FALSE)
	if(!slot)
		return FALSE
	if(isnull(M))
		return FALSE
	if(!M.can_use_slot(slot))
		return FALSE

	if(isprimitive(M) && slot == SLOT_ID_R_HAND)
		var/mob/living/carbon/primitive/primitive = M
		return isnull(primitive.r_hand) && primitive.fits_in_mouth(src)

	if(iscarbon(M))
		// START CARBON
		var/mob/living/carbon/C = M
		switch(slot)
			if(SLOT_ID_L_HAND)
				if(isnotnull(C.l_hand))
					return FALSE
				return TRUE
			if(SLOT_ID_R_HAND)
				if(isnotnull(C.r_hand))
					return FALSE
				return TRUE
			if(SLOT_ID_WEAR_MASK)
				if(isnotnull(C.wear_mask))
					return FALSE
				if(!(slot_flags & SLOT_MASK))
					return FALSE
				return TRUE
			if(SLOT_ID_BACK)
				if(isnotnull(C.back))
					return FALSE
				if(!(slot_flags & SLOT_BACK))
					return FALSE
				return TRUE
		// END CARBON

	if(isprimitive(M) && slot == SLOT_ID_HEAD)
		var/mob/living/carbon/primitive/primitive = M
		// They're too small to carry anybody else on their head.
		return isnull(primitive.head) && (slot_flags & SLOT_HEAD) && !istype(src, /obj/item/holder)

	if(ishuman(M))
		//START HUMAN
		var/mob/living/carbon/human/H = M
		switch(slot)
			if(SLOT_ID_WEAR_SUIT)
				if(isnotnull(H.wear_suit))
					return FALSE
				if(!(slot_flags & SLOT_OCLOTHING))
					return FALSE
				return TRUE
			if(SLOT_ID_GLOVES)
				if(isnotnull(H.gloves))
					return FALSE
				if(!(slot_flags & SLOT_GLOVES))
					return FALSE
				return TRUE
			if(SLOT_ID_SHOES)
				if(isnotnull(H.shoes))
					return FALSE
				if(!(slot_flags & SLOT_FEET))
					return FALSE
				return TRUE
			if(SLOT_ID_BELT)
				if(isnotnull(H.belt))
					return FALSE
				if(!H.has_uniform_slots())
					if(!disable_warning)
						to_chat(H, SPAN_WARNING("You need a jumpsuit before you can attach this [name]."))
					return FALSE
				if(!(slot_flags & SLOT_BELT))
					return FALSE
				return TRUE
			if(SLOT_ID_GLASSES)
				if(isnotnull(H.glasses))
					return FALSE
				if(!(slot_flags & SLOT_EYES))
					return FALSE
				return TRUE
			if(SLOT_ID_HEAD)
				if(isnotnull(H.head))
					return FALSE
				if(!(slot_flags & SLOT_HEAD))
					return FALSE
				return TRUE
			if(SLOT_ID_L_EAR)
				if(isnotnull(H.l_ear))
					return FALSE
				if(w_class < 2)
					return TRUE
				if(!(slot_flags & SLOT_EARS))
					return FALSE
				if((slot_flags & SLOT_TWOEARS) && isnotnull(H.r_ear))
					return FALSE
				return TRUE
			if(SLOT_ID_R_EAR)
				if(isnotnull(H.r_ear))
					return FALSE
				if(w_class < 2)
					return TRUE
				if(!(slot_flags & SLOT_EARS))
					return FALSE
				if((slot_flags & SLOT_TWOEARS) && isnotnull(H.l_ear))
					return FALSE
				return TRUE
			if(SLOT_ID_WEAR_UNIFORM)
				if(isnotnull(H.wear_uniform))
					return FALSE
				if(!(slot_flags & SLOT_ICLOTHING))
					return FALSE
				return TRUE
			if(SLOT_ID_ID_STORE)
				if(isnotnull(H.id_store))
					return FALSE
				if(!H.has_uniform_slots())
					if(!disable_warning)
						to_chat(H, SPAN_WARNING("You need a jumpsuit before you can attach this [name]."))
					return FALSE
				if(!(slot_flags & SLOT_ID))
					return FALSE
				return TRUE
			if(SLOT_ID_L_POCKET)
				if(isnotnull(H.l_pocket))
					return FALSE
				if(!H.has_uniform_slots())
					if(!disable_warning)
						to_chat(H, SPAN_WARNING("You need a jumpsuit before you can attach this [name]."))
					return FALSE
				if(slot_flags & SLOT_DENYPOCKET)
					return FALSE
				if(w_class <= 2 || (slot_flags & SLOT_POCKET))
					return TRUE
				return FALSE
			if(SLOT_ID_R_POCKET)
				if(isnotnull(H.r_pocket))
					return FALSE
				if(!H.has_uniform_slots())
					if(!disable_warning)
						to_chat(H, SPAN_WARNING("You need a jumpsuit before you can attach this [name]."))
					return FALSE
				if(slot_flags & SLOT_DENYPOCKET)
					return FALSE
				if(w_class <= 2 || (slot_flags & SLOT_POCKET))
					return TRUE
				return FALSE
			if(SLOT_ID_SUIT_STORE)
				if(isnotnull(H.suit_store))
					return FALSE
				if(isnull(H.wear_suit))
					if(!disable_warning)
						to_chat(H, SPAN_WARNING("You need a suit before you can attach this [name]."))
					return FALSE
				if(!H.wear_suit.can_store)
					if(!disable_warning)
						to_chat(usr, "You somehow have a suit with no defined allowed items for suit storage, stop that.")
					return FALSE
				if(istype(src, /obj/item/pda) || istype(src, /obj/item/pen) || is_type_in_list(src, H.wear_suit.can_store))
					return TRUE
				return FALSE
			if(SLOT_ID_HANDCUFFED)
				if(isnotnull(H.handcuffed))
					return FALSE
				if(!istype(src, /obj/item/handcuffs))
					return FALSE
				return TRUE
			if(SLOT_ID_LEGCUFFED)
				if(isnotnull(H.legcuffed))
					return FALSE
				if(!istype(src, /obj/item/legcuffs))
					return FALSE
				return TRUE
			if(SLOT_ID_IN_BACKPACK)
				if(isnotnull(H.back) && (istype(H.back, /obj/item/backpack) || istype(H.back, /obj/item/satchel)))
					var/obj/item/store = H.back
					if(length(store.contents) < store.storage.storage_slots && w_class <= store.storage.max_w_class)
						return TRUE
				return FALSE
		return FALSE //Unsupported slot
		//END HUMAN

/obj/item/verb/verb_pickup()
	set category = null
	set src in oview(1)
	set name = "Pick Up"

	if(!(usr)) //BS12 EDIT
		return
	if(!usr.canmove || usr.stat || usr.restrained() || !Adjacent(usr))
		return
	if(!iscarbon(usr) || isbrain(usr))	//Is humanoid, and is not a brain
		to_chat(usr, SPAN_WARNING("You can't pick things up!"))
		return
	if(usr.stat || usr.restrained())	//Is not asleep/dead and is not restrained
		to_chat(usr, SPAN_WARNING("You can't pick things up!"))
		return
	if(src.anchored) 			//Object isn't anchored
		to_chat(usr, SPAN_WARNING("You can't pick that up!"))
		return
	if(!usr.hand && usr.r_hand) //Right hand is not full
		to_chat(usr, SPAN_WARNING("Your right hand is full."))
		return
	if(usr.hand && usr.l_hand) //Left hand is not full
		to_chat(usr, SPAN_WARNING("Your left hand is full."))
		return
	if(!isturf(src.loc)) 		//Object is on a turf
		to_chat(usr, SPAN_WARNING("You can't pick that up!"))
		return
	//All checks are done, time to pick it up!
	usr.UnarmedAttack(src)
	return

// Called when someone clicks this item's action button, see /datum/action/item_action.
// All of the checks have already been made by this point.
/obj/item/proc/ui_action_click(mob/living/user)
	attack_self(user)

/obj/item/proc/IsShield()
	return FALSE

/obj/item/proc/eyestab(mob/living/carbon/M, mob/living/carbon/user)
	var/mob/living/carbon/human/H = M
	if(istype(H) && H.are_eyes_covered())
		// you can't stab someone in the eyes wearing a mask!
		to_chat(user, SPAN_WARNING("You're going to need to remove the eye covering first."))
		return

	var/mob/living/carbon/primitive/mo = M
	if(istype(mo) && mo.are_eyes_covered())
		// you can't stab someone in the eyes wearing a mask!
		to_chat(user, SPAN_WARNING("You're going to need to remove the eye covering first."))
		return

	if(isalien(M) || isslime(M) || (istype(H) && isnull(H.internal_organs_by_name["eyes"])))//Aliens don't have eyes./N     slimes also don't have eyes!
		to_chat(user, SPAN_WARNING("You cannot locate any eyes on this creature!"))
		return

	user.attack_log += "\[[time_stamp()]\]<font color='red'> Attacked [M.name] ([M.ckey]) with [src.name] (INTENT: [uppertext(user.a_intent)])</font>"
	M.attack_log += "\[[time_stamp()]\]<font color='orange'> Attacked by [user.name] ([user.ckey]) with [src.name] (INTENT: [uppertext(user.a_intent)])</font>"
	msg_admin_attack("[user.name] ([user.ckey]) attacked [M.name] ([M.ckey]) with [src.name] (INTENT: [uppertext(user.a_intent)]) (<A href='byond://?_src_=holder;adminplayerobservecoodjump=1;X=[user.x];Y=[user.y];Z=[user.z]'>JMP</a>)") //BS12 EDIT ALG

	M.was_attacked(user)
	src.add_fingerprint(user)
	//if((MUTATION_CLUMSY in user.mutations) && prob(50))
	//	M = user
		/*
		to_chat(M, "\red You stab yourself in the eye.")
		M.sdisabilities |= BLIND
		M.weakened += 4
		M.adjustBruteLoss(10)
		*/
	if(M != user)
		for(var/mob/O in (viewers(M) - user - M))
			O.show_message(SPAN_WARNING("[M] has been stabbed in the eye with [src] by [user]."), 1)
		to_chat(M, SPAN_WARNING("[user] stabs you in the eye with [src]!"))
		to_chat(user, SPAN_WARNING("You stab [M] in the eye with [src]!"))
	else
		user.visible_message( \
			SPAN_WARNING("[user] has stabbed themself with [src]!"), \
			SPAN_WARNING("You stab yourself in the eyes with [src]!") \
		)

	if(ishuman(M))
		var/obj/item/organ/internal/eyes/eyes = H.internal_organs_by_name["eyes"]
		eyes.damage += rand(3, 4)
		if(eyes.damage >= eyes.min_bruised_damage)
			if(M.stat != DEAD)
				if(eyes.robotic <= 1) //robot eyes bleeding might be a bit silly
					to_chat(M, SPAN_WARNING("Your eyes start to bleed profusely!"))
			if(prob(50))
				if(M.stat != DEAD)
					to_chat(M, SPAN_WARNING("You drop what you're holding and clutch at your eyes!"))
					M.drop_item()
				M.adjust_blurriness(10)
				M.Paralyse(1)
				M.Weaken(4)
			if(eyes.damage >= eyes.min_broken_damage)
				if(M.stat != DEAD)
					to_chat(M, SPAN_WARNING("You go blind!"))
		var/obj/item/organ/external/affecting = H.get_organ("head")
		if(affecting.take_damage(7))
			H.UpdateDamageIcon()
	else
		M.take_organ_damage(7)
	M.adjust_blurriness(rand(3, 4))
	return

/obj/item/clean_blood()
	. = ..()
	if(blood_overlay)
		remove_overlay(blood_overlay)

/obj/item/clothing/gloves/clean_blood()
	. = ..()
	transfer_blood = FALSE

/obj/item/add_blood(mob/living/carbon/human/M)
	if(!..())
		return FALSE

	if(istype(src, /obj/item/melee/energy))
		return

	//if we haven't made our blood_overlay already
	if(!blood_overlay)
		generate_blood_overlay()

	//apply the blood-splatter overlay if it isn't already in there
	if(!length(blood_DNA))
		blood_overlay.color = blood_color
		add_overlay(blood_overlay)

	//if this blood isn't already in the list, add it

	if(blood_DNA[M.dna.unique_enzymes])
		return FALSE //already bloodied with this blood. Cannot add more.
	blood_DNA[M.dna.unique_enzymes] = M.dna.b_type
	return TRUE //we applied blood to the item

/obj/item/proc/generate_blood_overlay()
	if(blood_overlay)
		return

	// Blending icons is slow, so items which look the same share one.
	var/static/list/blood_icons = list()
	var/icon_key = "[type]-[icon_state]"
	var/icon/blood_icon = blood_icons[icon_key]
	if(isnull(blood_icon))
		blood_icon = new /icon(icon, icon_state)
		blood_icon.Blend(new /icon('icons/effects/decals/blood.dmi', rgb(255, 255, 255)), ICON_ADD) //fills the icon_state with white (except where it's transparent)
		blood_icon.Blend(new /icon('icons/effects/decals/blood.dmi', "itemblood"), ICON_MULTIPLY) //adds blood and the remaining white areas become transparant
		blood_icons[icon_key] = blood_icon

	// Every item needs its own image, as they're coloured separately.
	blood_overlay = image(blood_icon)

/obj/item/proc/showoff(mob/user)
	for(var/mob/M in view(user))
		M.show_message("[user] holds up [src]. <a href=byond://?src=\ref[M];lookitem=\ref[src]>Take a closer look.</a>", 1)

/mob/living/carbon/verb/showoff()
	set category = PANEL_OBJECT
	set name = "Show Held Item"

	var/obj/item/I = get_active_hand()
	if(I && !I.abstract)
		I.showoff(src)

/obj/item/proc/pwr_drain()
	return FALSE // Process Kill