/*
 * Base Model
 */
/obj/item/robot_model
	name = "robot model"
	icon = 'icons/obj/items/module.dmi'
	icon_state = "std_module"
	w_class = 100
	item_state = "electronic"
	storage_type = /datum/storage/robot_modules
	obj_flags = OBJ_FLAG_CONDUCT

	// The visible display name of the model.
	var/display_name = "Unformatted"

	// The icon displayed on the "installed model" UI element.
	// This defaults to lowertext(display_name) if unset.
	var/model_icon = null

	// A list of typepaths for the basic modules this model has.
	var/list/basic_modules = list()
	// A list of typepaths for the modules this model gets when emagged.
	var/list/emag_modules = list(/obj/item/toy/sword)

	// A list containing all currently useable modules.
	var/list/modules = list()

	var/list/channels = list()
	var/list/camera_networks = list()

	var/sprite_path = null
	var/list/sprites = list() // Used to store the associations between sprite names and sprite index.
	var/model_select_sprite = null

	// What robots which were built on a flying endoskeleton use instead of the above.
	var/flying_sprite_path = null
	var/list/flying_sprites = list()
	var/flying_select_sprite = null

	var/can_be_pushed = TRUE // Whether this model can be pushed around.

	var/integrated_light_range = 4 // The range of this model's integrated light.
	var/integrated_light_colour = null // The colour of this model's integrated light. If null, it uses the default.

	var/list/advanced_huds = null // A list of SILICON_HUD_* types that this model will use the advanced version of.

	var/list/action_types = list() // The actions that robots using this model get, such as turning their meson vision on.
	var/list/datum/action/model_actions = list()

/obj/item/robot_model/New()
	. = ..()
	for(var/path in basic_modules)
		modules.Add(new path(src))

	if(isnull(model_select_sprite) && length(sprites))
		model_select_sprite = sprites[sprites[1]]

/obj/item/robot_model/Destroy()
	QDEL_LIST(model_actions)
	QDEL_LIST(modules)
	return ..()

/obj/item/robot_model/emp_act(severity)
	if(modules)
		for(var/obj/O in modules)
			O.emp_act(severity)
	. = ..()

// Returns every module which can be equipped, in the order that they're listed in.
/obj/item/robot_model/proc/get_stored_modules()
	RETURN_TYPE(/list/obj/item)

	. = list()
	var/mob/living/silicon/robot/robby = loc
	for(var/obj/item/module in modules)
		if(GC_DESTROYED(module) || (istype(robby) && (module in robby.module_slots)))
			continue
		. += module

// Switches us to our flying sprites, if we have any.
/obj/item/robot_model/proc/use_flying_sprites()
	if(isnull(flying_sprite_path))
		return
	sprite_path = flying_sprite_path
	sprites = flying_sprites

/obj/item/robot_model/proc/on_transform_to(mob/living/silicon/robot/robby)
	return

// Gives the robot using us all of our actions, which are taken away again when we're deleted.
/obj/item/robot_model/grant_actions(mob/living/silicon/robot/robby)
	for(var/model_action_type in action_types)
		var/datum/action/model_action = new model_action_type(src)
		model_action.grant(robby)
		model_actions.Add(model_action)

/obj/item/robot_model/proc/on_move(mob/living/silicon/robot/robby)
	return

// Puts any ore that we're standing on into our satchel, if it's equipped.
/obj/item/robot_model/proc/pick_up_ore(mob/living/silicon/robot/robby)
	var/turf/open/floor/plating/asteroid/new_loc = robby.loc
	if(!istype(new_loc))
		return
	var/obj/item/bag/ore/satchel = locate() in robby.module_slots
	if(isnotnull(satchel))
		new_loc.attack_by(satchel, robby)

/obj/item/robot_model/proc/respawn_consumable(mob/living/silicon/robot/robby)
	SHOULD_CALL_PARENT(TRUE)

	rebuild() // Clears out anything that's been used up, so that it can be replaced.

	var/obj/item/flash/flasher = locate() in modules
	if(isnotnull(flasher))
		if(flasher.broken)
			flasher.broken = 0
			flasher.times_used = 0
			flasher.icon_state = "flash"
		else if(flasher.times_used)
			flasher.times_used--

	var/obj/item/gun/energy/taser/robot/taser = locate() in modules
	if(isnotnull(taser) && taser.power_supply.charge < taser.power_supply.maxcharge)
		taser.power_supply.give(taser.charge_cost)

	var/obj/item/lightreplacer/replacer = locate() in modules
	replacer?.Charge(robby)

// Cleans the floor that a cyborg's standing on, and anything lying there.
/obj/item/robot_model/proc/clean_floor(mob/living/silicon/robot/robby)
	var/turf/tile = robby.loc
	if(!isturf(tile))
		return

	tile.clean_blood()
	if(isopenturf(tile))
		var/turf/open/S = tile
		S.dirt = 0

	for_no_type_check(var/atom/movable/A, tile)
		if(istype(A, /obj/effect))
			if(isrune(A) || istype(A, /obj/effect/decal/cleanable) || istype(A, /obj/effect/overlay))
				qdel(A)
			continue

		if(isitem(A))
			var/obj/item/cleaned_item = A
			cleaned_item.clean_blood()
			continue

		if(ishuman(A))
			var/mob/living/carbon/human/cleaned_human = A
			if(cleaned_human.lying)
				if(isnotnull(cleaned_human.head))
					cleaned_human.head.clean_blood()
					cleaned_human.update_inv_head(FALSE)
				if(isnotnull(cleaned_human.wear_suit))
					cleaned_human.wear_suit.clean_blood()
					cleaned_human.update_inv_wear_suit(FALSE)
				else if(isnotnull(cleaned_human.wear_uniform))
					cleaned_human.wear_uniform.clean_blood()
					cleaned_human.update_inv_wear_uniform(FALSE)
				if(isnotnull(cleaned_human.shoes))
					cleaned_human.shoes.clean_blood()
					cleaned_human.update_inv_shoes(FALSE)
				cleaned_human.clean_blood(TRUE)
				to_chat(cleaned_human, SPAN_WARNING("[robby] cleans your face!"))

// Adds one to a stack of materials, up to the provided maximum. This makes a new one if it's been used up.
/obj/item/robot_model/proc/refill_stack(stack_type, maximum)
	var/obj/item/stack/stack = locate(stack_type) in modules
	if(isnull(stack))
		modules.Add(new stack_type(src, 1))
	else if(stack.amount < maximum)
		stack.amount++

/obj/item/robot_model/proc/rebuild() // Rebuilds the list so it's possible to add/remove items from the module.
	var/list/temp_list = modules
	modules = list()
	for(var/obj/O in temp_list)
		if(!GC_DESTROYED(O))
			modules.Add(O)

/obj/item/robot_model/proc/add_languages(mob/living/silicon/robot/robby)
	SHOULD_CALL_PARENT(TRUE)

	robby.add_language(/decl/language/binary)
	robby.add_language(/decl/language/binary/drone, FALSE)
	robby.add_language(/decl/language/machine)

/obj/item/robot_model/proc/get_playstyle_string()
	SHOULD_CALL_PARENT(FALSE)

	return null

// Any model-specific behaviour to be performed when getting emagged.
/obj/item/robot_model/proc/on_emag(mob/living/silicon/robot/robby)
	SHOULD_CALL_PARENT(TRUE)

	for(var/path in emag_modules)
		modules.Add(new path(src))
	rebuild()

// Any model-specific behaviour to be performed when getting un-emagged.
/obj/item/robot_model/proc/on_unemag(mob/living/silicon/robot/robby)
	SHOULD_CALL_PARENT(TRUE)

	for(var/obj/module in modules)
		if(!(module.type in emag_modules))
			continue
		var/slot = robby.module_slots.Find(module)
		if(slot)
			robby.empty_module_slot(slot)
		modules.Remove(module)
		qdel(module)
	rebuild()